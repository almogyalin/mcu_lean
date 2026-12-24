"""Generate the Lean 4 project from mcu_data.py (no external dependencies)."""

from __future__ import annotations

import json
from pathlib import Path

import mcu_data as m

ROOT = Path("/home/almog/projects/mcu_lean")
LEAN = ROOT / "Mcu"
LEAN.mkdir(parents=True, exist_ok=True)


def q(s: str) -> str:
    return json.dumps(s, ensure_ascii=False)


def fields():
    return (
        [f"t_{e}" for e in m.EVENTS]
        + [f"b_{p}" for p in m.PERSONS]
        + [f"c_{c}" for c in m.CLAIM_VARS]
        + ["blip"]
    )


def fact_term(f) -> str:
    k, a = f["kind"], f["args"]
    if k == "At":
        return f".At .{a[0]} {a[1]}"
    if k == "Year":
        return f".Year .{a[0]} {a[1]}"
    if k == "Range":
        return f".Range .{a[0]} {a[1]} {a[2]}"
    if k == "Claim":
        return f".Claim .{a[0]} {a[1]} {a[2]}"
    if k == "Offset":
        return f".Offset .{a[0]} .{a[1]} {a[2]}"
    if k == "OffsetConst":
        return f".OffsetConst .{a[0]} {a[1]} {a[2]}"
    if k == "Before":
        return f".Before .{a[0]} .{a[1]}"
    if k == "Born":
        return f".Born .{a[0]} {a[1]}"
    if k == "Blip":
        return f".Blip {a[0]}"
    if k == "Same":
        return f".Same .{a[0]} .{a[1]}"
    if k == "Age":
        return f".Age .{a[0]} .{a[1]} {a[2]} {'true' if a[3] else 'false'}"
    raise ValueError(k)


def list_term(facts) -> str:
    return "[" + ", ".join(fact_term(f) for f in facts) + "]"


def model_term(model) -> str:
    shift = -model.get(("origin",), 0)
    parts = []
    for e in m.EVENTS:
        parts.append(f"t_{e} := {model.get(('event', e), 0) + shift}")
    for p in m.PERSONS:
        parts.append(f"b_{p} := {model.get(('birth', p), 0) + shift}")
    for c in m.CLAIM_VARS:
        parts.append(f"c_{c} := {model.get(('claim', c), 0) + shift}")
    parts.append(f"blip := {model.get(('blip',), 0) + shift}")
    return "{ " + ", ".join(parts) + " }"


def emit_events():
    universes = sorted({u for _, u, _, _ in m.EVENTS.values()})
    lines = [
        "import Lean.Elab.Tactic.Omega",
        "import Lean.Elab.Tactic.Decide",
        "",
        "namespace Mcu",
        "",
        "abbrev Month := Int",
        "",
        "def month (y m : Int) : Month := 12 * y + m",
        "",
        "inductive Universe where",
        *[f"  | {u}" for u in universes],
        "deriving DecidableEq, Repr",
        "",
        "inductive Event where",
        *[f"  | {e}" for e in m.EVENTS],
        "deriving DecidableEq, Repr",
        "",
        "inductive Person where",
        *[f"  | {p}" for p in m.PERSONS],
        "deriving DecidableEq, Repr",
        "",
        "inductive Claim where",
        *[f"  | {c}" for c in m.CLAIM_VARS],
        "deriving DecidableEq, Repr",
        "",
        "structure Model where",
        *[f"  {f} : Int" for f in fields()],
        "deriving DecidableEq, Repr",
        "",
        "def Model.time (m : Model) : Event → Int",
        *[f"  | .{e} => m.t_{e}" for e in m.EVENTS],
        "",
        "def Model.birth (m : Model) : Person → Int",
        *[f"  | .{p} => m.b_{p}" for p in m.PERSONS],
        "",
        "def Model.claim (m : Model) : Claim → Int",
        *[f"  | .{c} => m.c_{c}" for c in m.CLAIM_VARS],
        "",
        "inductive Fact where",
        "  | At (e : Event) (t : Int)",
        "  | Year (e : Event) (y : Int)",
        "  | Range (e : Event) (lo hi : Int)",
        "  | Claim (c : Claim) (lo hi : Int)",
        "  | Offset (a b : Event) (k : Int)",
        "  | OffsetConst (a : Event) (c : Int) (k : Int)",
        "  | Before (a b : Event)",
        "  | Born (p : Person) (t : Int)",
        "  | Blip (k : Int)",
        "  | Same (a b : Person)",
        "  | Age (p : Person) (e : Event) (n : Int) (blipped : Bool)",
        "deriving DecidableEq, Repr",
        "",
        "def Fact.holds (m : Model) : Fact → Prop",
        "  | .At e t => m.time e = t",
        "  | .Year e y => 12 * y < m.time e ∧ m.time e ≤ 12 * y + 12",
        "  | .Range e lo hi => lo ≤ m.time e ∧ m.time e ≤ hi",
        "  | .Claim c lo hi => lo ≤ m.claim c ∧ m.claim c ≤ hi",
        "  | .Offset a b k => m.time a - m.time b = k",
        "  | .OffsetConst a c k => m.time a = c + k",
        "  | .Before a b => m.time a < m.time b",
        "  | .Born p t => m.birth p = t",
        "  | .Blip k => m.blip = k",
        "  | .Same a b => m.birth a = m.birth b",
        "  | .Age p e n blipped => let d := m.time e - m.birth p - (if blipped then m.blip else 0); 12 * n ≤ d ∧ d ≤ 12 * n + 11",
        "",
        "def Consistent (fs : List Fact) : Prop :=",
        "  ∃ m : Model, m.blip = 60 ∧ ∀ f ∈ fs, f.holds m",
        "",
        "end Mcu",
        "",
    ]
    (LEAN / "Events.lean").write_text("\n".join(lines), encoding="utf-8")


def maximal_repair():
    order = {"canonical": 0, "dialogue": 1, "prop": 2}
    candidates = sorted(m.FACTS, key=lambda f: (order.get(f["tier"], 3), f["id"]))
    accepted = []
    for f in candidates:
        ok, model = m.solve(accepted + [f])
        if ok:
            accepted.append(f)
            last_model = model
    return accepted, last_model


def emit_canon(repair_facts, repair_model):
    lines = [
        "import Mcu.Events",
        "",
        "namespace Mcu",
        "",
        "def background : List Fact := [" + ", ".join(fact_term(f) for f in m.BACKGROUND) + "]",
        "",
        "def facts : List (String × Fact) := [",
        *[f"  ({q(f['id'])}, {fact_term(f)})," for f in m.FACTS],
        "]",
        "",
        "def factById (id : String) : Option Fact :=",
        "  facts.findSome? (fun (i, f) => if i = id then some f else none)",
        "",
        "def allFacts : List Fact := facts.map Prod.snd ++ background",
        "",
        "def canonicalModel : Model := " + model_term(repair_model),
        "",
        f"def repairedFacts : List Fact := {list_term(repair_facts)}",
        "",
        "end Mcu",
        "",
    ]
    (LEAN / "Canon.lean").write_text("\n".join(lines), encoding="utf-8")


def emit_contradictions(cores):
    lines = [
        "import Mcu.Canon",
        "",
        "namespace Mcu",
        "",
    ]
    for idx, core in enumerate(cores, 1):
        fs = list_term(core)
        names = ", ".join(f["id"] for f in core)
        lines += [
            f"-- Core {idx:03d}: {names}",
            f"theorem unsat_{idx:03d} : ¬ Consistent {fs} := by",
            "  rintro ⟨m, hblip, h⟩",
            "  rcases m with ⟨" + ", ".join(fields()) + "⟩",
            "  simp at hblip",
            "  simp [Fact.holds, Model.time, Model.birth, Model.claim, List.mem_cons] at h",
            "  omega",
            "",
        ]
        for j, dropped in enumerate(core, 1):
            subset = [f for f in core if f["id"] != dropped["id"]]
            ok, model = m.solve(subset)
            assert ok, ("no witness for minimality", idx, dropped["id"])
            lines += [
                f"theorem minimal_{idx:03d}_{j:02d} : Consistent {list_term(subset)} := by",
                "  refine ⟨" + model_term(model) + ", rfl, ?_⟩",
                "  simp [Fact.holds, Model.time, Model.birth, Model.claim, List.mem_cons]",
                "",
            ]
    lines += ["end Mcu", ""]
    (LEAN / "Contradictions.lean").write_text("\n".join(lines), encoding="utf-8")


def emit_consistency(repair_facts, repair_model):
    lines = [
        "import Mcu.Canon",
        "",
        "namespace Mcu",
        "",
        "theorem repaired_consistent : Consistent repairedFacts := by",
        "  refine ⟨canonicalModel, rfl, ?_⟩",
        "  simp [Fact.holds, Model.time, Model.birth, Model.claim, repairedFacts, canonicalModel, List.mem_cons]",
        "",
        "theorem full_facts_inconsistent : ¬ Consistent allFacts := by",
        "  rintro ⟨m, hblip, h⟩",
        "  rcases m with ⟨" + ", ".join(fields()) + "⟩",
        "  simp at hblip",
        "  simp [allFacts, facts, background, Fact.holds, Model.time, Model.birth, Model.claim, List.mem_cons] at h",
        "  omega",
        "",
        "end Mcu",
        "",
    ]
    (LEAN / "Consistency.lean").write_text("\n".join(lines), encoding="utf-8")


def core_tags(core):
    tags = {f["known"] for f in core if f["known"] and f["known"] != "K24"}
    ids = {f["id"] for f in core}
    if {"A_captainMarvel", "A_secretInvasion_2026", "C_secretInvasion30yr"} <= ids:
        tags.add("N02")
    if {"A_farFromHome", "A_braveNewWorld", "C_fatws6mo", "C_farFromHome8mo", "C_braveNewWorld2yr"} <= ids:
        tags.add("N03")
    if {"A_fatws", "A_braveNewWorld", "C_braveNewWorld2yr"} <= ids:
        tags.add("N05")
    if "C_ironMan2_6mo" in ids and any(i.startswith("A_ironMan") for i in ids):
        tags.add("N04")
    return sorted(tags)


def emit_issues(cores):
    lines = [
        "import Mcu.Events",
        "",
        "namespace Mcu",
        "",
        "def knownIssues : List (String × String) := [",
        *[f"  ({q(k)}, {q(v)})," for k, v in m.KNOWN_ISSUES.items()],
        "]",
        "",
        "def novelIssues : List (String × String) := [",
        *[f"  ({q(k)}, {q(v)})," for k, v in m.NOVEL_ISSUES.items()],
        "]",
        "",
        "def coreReport : List (List String × List String) := [",
    ]
    for idx, core in enumerate(cores, 1):
        tags = core_tags(core)
        lines.append(f"  ([{', '.join(q(f['id']) for f in core)}], {json.dumps(tags)}),")
    lines += ["]", "", "end Mcu", ""]
    (LEAN / "KnownIssues.lean").write_text("\n".join(lines), encoding="utf-8")


def emit_analysis(cores, dropped):
    lines = [
        "MCU Lean continuity analysis (Lean 4.35.0, no external dependencies)",
        "=" * 72,
        f"Events: {len(m.EVENTS)}  Persons: {len(m.PERSONS)}  Facts: {len(m.FACTS)}  Minimal contradiction cores: {len(cores)}",
        f"Maximal consistent repair: {len(m.FACTS) - len(dropped)} facts accepted, {len(dropped)} dropped",
        "",
        "Dates are integer months (12*y + m); Blip duration is a fixed 60-month background constant.",
        "Every core below is proven unsatisfiable by omega in Mcu/Contradictions.lean,",
        "and every proper subset has an explicit integer model witness proving minimality.",
        "",
        "NOVEL FINDINGS",
        "-" * 72,
    ]
    for k, v in m.NOVEL_ISSUES.items():
        lines.append(f"{k}: {v}")
    lines += ["", "KNOWN ISSUES CATALOGUE", "-" * 72]
    for k, v in m.KNOWN_ISSUES.items():
        lines.append(f"{k}: {v}")
    lines += ["", "MINIMAL CONTRADICTION CORES", "-" * 72]
    for idx, core in enumerate(cores, 1):
        lines.append(f"Core {idx:03d}  tags={core_tags(core)}")
        for f in core:
            lines.append(f"  - {f['id']}: {f['claim']} [{f['source']}]")
        lines.append("")
    lines += ["SOURCES", "-" * 72]
    lines += [
        "https://www.marvel.com/articles/movies/mcu-timeline-order-disney-plus",
        "https://en.wikipedia.org/wiki/Marvel_Cinematic_Universe_timeline",
        "https://www.slashfilm.com/1441049/mcu-timeline-mistakes-that-marvel-studios-has-officially-acknowledged/",
        "https://movies.stackexchange.com/questions/76068/is-spider-man-homecoming-correct-in-saying-it-takes-place-8-years-after-the-bat",
        "https://time.com/6289141/secret-invasion-captain-marvel-refresher/",
        "https://en.wikipedia.org/wiki/Tony_Stark_(Marvel_Cinematic_Universe)",
        "https://en.wikipedia.org/wiki/Peter_Parker_(Marvel_Cinematic_Universe)",
        "https://davidmdaut.com/2018/12/23/marvel-timeline-iron-man-2/",
        "https://www.buzzfeed.com/evelinamedina/mcu-chronological-order",
        "https://www.moviemistakes.com/film9661/questions",
        "https://www.digitalspy.com/movies/a859332/marvel-cinematic-universe-errors-mistakes-continuity-mcu/",
        "https://www.digitalspy.com/movies/a838573/marvel-mcu-plot-holes/",
        "https://screenrant.com/mcu-movies-continuity-errors/",
        "https://www.latimes.com/entertainment-arts/tv/story/2024-10-15/agatha-all-along-teen-joe-locke-billy-wiccan-episode-5-episode-6-backstory",
        "https://screenrant.com/agatha-all-along-teen-wiccan-clues/",
        "https://www.techradar.com/news/when-is-wandavision-set-in-the-marvel-cinematic-universe-timeline",
        "",
    ]
    (ROOT / "docs").mkdir(parents=True, exist_ok=True)
    (ROOT / "docs" / "analysis.txt").write_text("\n".join(lines), encoding="utf-8")


def main():
    (ROOT / "lean-toolchain").write_text("4.35.0\n", encoding="utf-8")
    (ROOT / "lakefile.toml").write_text(
        'name = "mcu_lean"\nversion = "0.1.0"\ndefaultTargets = ["Mcu"]\n\n[[lean_lib]]\nname = "Mcu"\n\n[[lean_exe]]\nname = "mcu_lean"\nroot = "Main"\n',
        encoding="utf-8",
    )
    (ROOT / "Mcu.lean").write_text(
        "import Mcu.Events\nimport Mcu.Canon\nimport Mcu.Contradictions\nimport Mcu.Consistency\nimport Mcu.KnownIssues\n",
        encoding="utf-8",
    )
    (ROOT / "Main.lean").write_text(
        'import Mcu\n\ndef main : IO Unit := do\n'
        '  IO.println s!"MCU formalisation: {Mcu.facts.length} facts, {Mcu.knownIssues.length} known issues, {Mcu.novelIssues.length} novel findings, {Mcu.coreReport.length} minimal contradiction cores"\n'
        '  for (tag, claim) in Mcu.novelIssues do\n'
        '    IO.println s!"{tag}: {claim}"\n',
        encoding="utf-8",
    )

    emit_events()
    cores = m.enumerate_mus(m.FACTS)
    repair_facts, repair_model = maximal_repair()
    dropped = sorted({f["id"] for f in m.FACTS} - {f["id"] for f in repair_facts})
    emit_canon(repair_facts, repair_model)
    emit_contradictions(cores)
    emit_consistency(repair_facts, repair_model)
    emit_issues(cores)
    emit_analysis(cores, dropped)
    print(f"Generated Lean project: {len(cores)} cores, {len(repair_facts)} repaired facts")
    print("Dropped from repaired model:", ", ".join(dropped))


if __name__ == "__main__":
    main()
