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
        + [f"b_{p}_{b}" for p in m.PERSONS for b in m.BRANCHES]
        + [f"d_{p}_{b}" for p in m.PERSONS for b in m.BRANCHES]
        + [f"c_{c}" for c in m.CLAIM_VARS]
        + ["blip"]
        + ["branch"]
    )


def fact_term(f) -> str:
    k, a = f["kind"], f["args"]
    if k == "At":
        return f"(Fact.At .{a[0]} ({a[1]}))"
    if k == "Year":
        return f"(Fact.Year .{a[0]} ({a[1]}))"
    if k == "Range":
        return f"(Fact.Range .{a[0]} ({a[1]}) ({a[2]}))"
    if k == "Claim":
        return f"(Fact.Claim .{a[0]} ({a[1]}) ({a[2]}))"
    if k == "Offset":
        return f"(Fact.Offset .{a[0]} .{a[1]} ({a[2]}))"
    if k == "Within":
        return f"(Fact.Within .{a[0]} .{a[1]} ({a[2]}) ({a[3]}))"
    if k == "OffsetConst":
        return f"(Fact.OffsetConst .{a[0]} ({a[1]}) ({a[2]}))"
    if k == "Before":
        return f"(Fact.Before .{a[0]} .{a[1]})"
    if k == "Born":
        return f"(Fact.Born .{a[0]} ({a[1]}))"
    if k == "Blip":
        return f"(Fact.Blip ({a[0]}))"
    if k == "Same":
        return f"(Fact.Same .{a[0]} .{a[1]})"
    if k == "Age":
        return f"(Fact.Age .{a[0]} .{a[1]} {a[2]} {'true' if a[3] else 'false'})"
    if k == "SplitAt":
        return f"(Fact.SplitAt .{a[0]} .{a[1]} .{a[2]})"
    if k == "OnBranch":
        return f"(Fact.OnBranch .{a[0]} .{a[1]})"
    if k == "SameBranch":
        return f"(Fact.SameBranch .{a[0]} .{a[1]})"
    if k == "Pruned":
        return f"(Fact.Pruned .{a[0]})"
    if k == "Dies":
        return f"(Fact.Dies .{a[0]} .{a[1]})"
    if k == "Alive":
        return f"(Fact.Alive .{a[0]} .{a[1]})"
    if k == "UniqueActive":
        return f"(Fact.UniqueActive .{a[0]} .{a[1]} .{a[2]})"
    if k == "AllowDuplicate":
        return f"(Fact.AllowDuplicate .{a[0]} .{a[1]})"
    if k == "Frozen":
        return f"(Fact.Frozen .{a[0]} .{a[1]})"
    if k == "Causes":
        return f"(Fact.Causes .{a[0]} .{a[1]})"
    raise ValueError(k)


def branch_simp_extra(facts, branch_map_idx=None) -> str:
    extra = ", branchCode, Event.pruned" if any(f["branch"] for f in facts) else ""
    if branch_map_idx is not None:
        extra += f", branchMap_{branch_map_idx}"
    return extra


def list_term(facts) -> str:
    return "[" + ", ".join(fact_term(f) for f in facts) + "]"


BRANCH_MAP_DEFS = {}


def register_branch_map(branch_map):
    codes = tuple(
        m.BRANCHES.index(branch_map.get(e, m.EVENT_BRANCH.get(e, "earth616")))
        for e in m.EVENTS
    )
    for idx, existing in BRANCH_MAP_DEFS.items():
        if existing == codes:
            return idx
    idx = len(BRANCH_MAP_DEFS)
    BRANCH_MAP_DEFS[idx] = codes
    return idx


def model_term(model, branch_map=None) -> str:
    shift = -model.get(("origin",), 0)

    def val(v, default):
        return model.get(v, 0) + shift if v in model else default

    parts = []
    for e, (cm, _, _, _) in m.EVENTS.items():
        parts.append(f"t_{e} := {val(('event', e), cm)}")
    for p, (cb, _, _) in m.PERSONS.items():
        for b in m.BRANCHES:
            parts.append(f"b_{p}_{b} := {val(('birth', p, b), val(('birth', p), cb))}")
    for p, (cb, _, _) in m.PERSONS.items():
        for b in m.BRANCHES:
            parts.append(f"d_{p}_{b} := {val(('death', p, b), val(('death', p), cb + 120000))}")
    for c in m.CLAIM_VARS:
        parts.append(f"c_{c} := {val(('claim', c), 0)}")
    parts.append(f"blip := {val(('blip',), 60)}")
    parts.append(f"branch := branchMap_{register_branch_map(branch_map)}")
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
        "def Event.universe : Event → Universe",
        *[f"  | .{e} => .{u}" for e, (_, u, _, _) in m.EVENTS.items()],
        "",
        "inductive Branch where",
        *[f"  | {b}" for b in m.BRANCHES],
        "deriving DecidableEq, Repr",
        "",
        "def branchCode : Branch → Int",
        *[f"  | .{b} => {i}" for i, b in enumerate(m.BRANCHES)],
        "",
        "def branchOfCode : Int → Branch",
        *[f"  | {i} => .{b}" for i, b in enumerate(m.BRANCHES)],
        "  | _ => .earth616",
        "",
        "def Event.defaultBranch : Event → Branch",
        *[f"  | .{e} => .{m.EVENT_BRANCH.get(e, 'earth616')}" for e in m.EVENTS],
        "",
        "def Event.pruned : Event → Bool",
        *[f"  | .{e} => {'true' if e in m.PRUNED_EVENTS else 'false'}" for e in m.EVENTS],
        "",
        "def canonicalMonth : Event → Month",
        *[f"  | .{e} => {cm}" for e, (cm, _, _, _) in m.EVENTS.items()],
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
        *[f"  {f} : Int" for f in fields() if f != "branch"],
        "  branch : Event → Int",
        "",
        "def Model.time (m : Model) : Event → Int",
        *[f"  | .{e} => m.t_{e}" for e in m.EVENTS],
        "",
        "def Model.birth (m : Model) : Person → Branch → Int",
        *[f"  | .{p}, .{b} => m.b_{p}_{b}" for p in m.PERSONS for b in m.BRANCHES],
        "",
        "def Model.death (m : Model) : Person → Branch → Int",
        *[f"  | .{p}, .{b} => m.d_{p}_{b}" for p in m.PERSONS for b in m.BRANCHES],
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
        "  | Within (a b : Event) (lo hi : Int)",
        "  | OffsetConst (a : Event) (c : Int) (k : Int)",
        "  | Before (a b : Event)",
        "  | Born (p : Person) (t : Int)",
        "  | Blip (k : Int)",
        "  | Same (a b : Person)",
        "  | Age (p : Person) (e : Event) (n : Int) (blipped : Bool)",
        "  | SplitAt (parent child : Branch) (e : Event)",
        "  | OnBranch (e : Event) (b : Branch)",
        "  | SameBranch (a b : Event)",
        "  | Pruned (e : Event)",
        "  | Dies (p : Person) (e : Event)",
        "  | Alive (p : Person) (e : Event)",
        "  | UniqueActive (p : Person) (anchor other : Event)",
        "  | AllowDuplicate (p : Person) (e : Event)",
        "  | Frozen (p : Person) (e : Event)",
        "  | Causes (a b : Event)",
        "deriving DecidableEq, Repr",
        "",
        "def Fact.holds (m : Model) : Fact → Prop",
        "  | .At e t => m.time e = t",
        "  | .Year e y => 12 * y < m.time e ∧ m.time e ≤ 12 * y + 12",
        "  | .Range e lo hi => lo ≤ m.time e ∧ m.time e ≤ hi",
        "  | .Claim c lo hi => lo ≤ m.claim c ∧ m.claim c ≤ hi",
        "  | .Offset a b k => m.time a - m.time b = k",
        "  | .Within a b lo hi => lo ≤ m.time a - m.time b ∧ m.time a - m.time b ≤ hi",
        "  | .OffsetConst a c k => m.time a = c + k",
        "  | .Before a b => m.time a < m.time b",
        "  | .Born p t => m.birth p .earth616 = t",
        "  | .Blip k => m.blip = k",
        "  | .Same a b => m.birth a .earth616 = m.birth b .earth616",
        "  | .Age p e n blipped => let bb := Event.defaultBranch e; let d := m.time e - m.birth p bb - (if blipped then m.blip else 0); 12 * n ≤ d ∧ d ≤ 12 * n + 11",
        "  | .SplitAt parent child e => parent ≠ child ∧ m.branch e = branchCode parent",
        "  | .OnBranch e b => m.branch e = branchCode b",
        "  | .SameBranch a b => m.branch a = m.branch b",
        "  | .Pruned e => decide (Event.pruned e = true)",
        "  | .Dies p e => m.death p (Event.defaultBranch e) = m.time e",
        "  | .Alive p e => m.birth p (Event.defaultBranch e) ≤ m.time e ∧ m.time e < m.death p (Event.defaultBranch e)",
        "  | .UniqueActive p anchor other =>",
        "      m.branch anchor = m.branch other ∧",
        "      m.birth p (Event.defaultBranch anchor) ≤ m.time anchor ∧ m.time anchor < m.death p (Event.defaultBranch anchor) ∧",
        "      m.birth p (Event.defaultBranch other) ≤ m.time other ∧ m.time other < m.death p (Event.defaultBranch other)",
        "  | .AllowDuplicate _ _ => True",
        "  | .Frozen p e => m.birth p (Event.defaultBranch e) ≤ m.time e ∧ m.time e < m.death p (Event.defaultBranch e)",
        "  | .Causes a b => m.time a < m.time b",
        "",
        "def Consistent (fs : List Fact) : Prop :=",
        "  ∃ m : Model, m.blip = 60 ∧ ∀ f ∈ fs, f.holds m",
        "",
        "end Mcu",
        "",
    ]
    (LEAN / "Events.lean").write_text("\n".join(lines), encoding="utf-8")


def maximal_repair():
    import numpy as np
    from scipy.optimize import Bounds, LinearConstraint, milp

    ids = [f["id"] for f in m.FACTS]
    idx = {fid: k for k, fid in enumerate(ids)}
    cores = [tuple(f["id"] for f in c) for c in m.enumerate_mus(m.FACTS)]
    while True:
        A = np.zeros((len(cores), len(ids)))
        for r, core in enumerate(cores):
            for fid in core:
                A[r, idx[fid]] = 1
        res = milp(
            c=np.ones(len(ids)),
            constraints=LinearConstraint(A, lb=1, ub=np.inf),
            integrality=np.ones(len(ids)),
            bounds=Bounds(0, 1),
        )
        dropped = {ids[k] for k, v in enumerate(res.x) if v > 0.5}
        accepted = [f for f in m.FACTS if f["id"] not in dropped]
        ok, model = m.solve(accepted)
        if ok:
            return accepted, model
        core = tuple(f["id"] for f in m.find_mus(accepted))
        assert core not in cores
        cores.append(core)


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
        *[
            line
            for idx, codes in sorted(BRANCH_MAP_DEFS.items())
            for line in [f"def branchMap_{idx} : Event → Int"]
            + [f"  | .{e} => {code}" for e, code in zip(m.EVENTS, codes)]
            + [""]
        ],
        "def canonicalModel : Model := " + model_term(repair_model, m.branch_assignment(repair_facts)),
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
            "  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, Event.defaultBranch" + branch_simp_extra(core) + ", List.mem_cons] at h",
            "  omega",
            "",
        ]
        for j, dropped in enumerate(core, 1):
            subset = [f for f in core if f["id"] != dropped["id"]]
            ok, model = m.solve(subset)
            assert ok, ("no witness for minimality", idx, dropped["id"])
            lines += [
                f"theorem minimal_{idx:03d}_{j:02d} : Consistent {list_term(subset)} := by",
                "  refine ⟨" + model_term(model, m.branch_assignment(subset)) + ", rfl, ?_⟩",
                "  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, Event.defaultBranch"
                + branch_simp_extra(subset, register_branch_map(m.branch_assignment(subset)))
                + ", List.mem_cons]",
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
        "  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, Event.defaultBranch"
        + branch_simp_extra(repair_facts, register_branch_map(m.branch_assignment(repair_facts)))
        + ", repairedFacts, canonicalModel, List.mem_cons]",
        "",
        "theorem full_facts_inconsistent : ¬ Consistent allFacts := by",
        "  rintro ⟨m, hblip, h⟩",
        "  rcases m with ⟨" + ", ".join(fields()) + "⟩",
        "  simp at hblip",
        "  simp [allFacts, facts, background, Fact.holds, Model.time, Model.birth, Model.death, Model.claim, Event.defaultBranch, List.mem_cons] at h",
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
        tags.add("D02")
    if {"A_farFromHome", "A_braveNewWorld", "C_fatws6mo", "C_farFromHome8mo", "C_braveNewWorld2yr"} <= ids:
        tags.add("D03")
    if {"A_fatws", "A_braveNewWorld", "C_braveNewWorld2yr"} <= ids:
        tags.add("D05")
    if "C_ironMan2_6mo" in ids and any(i.startswith("A_ironMan") for i in ids):
        tags.add("D04")
    return sorted(tags)


def emit_invariants(repair_facts, dropped, bounds):
    lines = [
        "import Mcu.Canon",
        "import Mcu.Consistency",
        "import Mcu.KnownIssues",
        "",
        "namespace Mcu",
        "",
        "def Entails (fs : List Fact) (P : Model → Prop) : Prop :=",
        "  ∀ m : Model, m.blip = 60 → (∀ f ∈ fs, f.holds m) → P m",
        "",
        "def earth616OnlyFact : Fact → Bool",
        "  | .At e _ | .Year e _ | .Range e _ _ => decide (Event.universe e = .earth616)",
        "  | .OffsetConst a _ _ => decide (Event.universe a = .earth616)",
        "  | .Within a b _ _ => decide (Event.universe a = .earth616 ∧ Event.universe b = .earth616)",
        "  | .Offset a b _ | .Before a b => decide (Event.universe a = .earth616 ∧ Event.universe b = .earth616)",
        "  | .Age _ e _ _ => decide (Event.universe e = .earth616)",
        "  | .Dies _ _ | .Alive _ _ | .UniqueActive _ _ _ | .AllowDuplicate _ _ | .Frozen _ _ | .Causes _ _ => true",
        "  | .Claim _ _ _ | .Born _ _ | .Blip _ | .Same _ _",
        "  | .SplitAt _ _ _ | .OnBranch _ _ | .SameBranch _ _ | .Pruned _ => true",
        "",
        "def repairInvariant (P : Model → Prop) : Prop := Entails repairedFacts P",
        "",
        "theorem blip_about_five_years :",
        "    repairInvariant (fun m => 54 ≤ m.time .unSnap - m.time .snap ∧",
        "                              m.time .unSnap - m.time .snap ≤ 72) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, repairedFacts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem snap_at_infinityWar_and_blipEnd_at_endgame :",
        "    repairInvariant (fun m => m.time .snap = m.time .infinityWar ∧",
        "                              m.time .unSnap = m.time .endgame) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, repairedFacts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem endgame_fall2023_compatible_with_blip :",
        "    repairInvariant (fun m => 12 * 2018 < m.time .infinityWar ∧",
        "                              m.time .infinityWar ≤ 12 * 2018 + 12 ∧",
        "                              12 * 2023 < m.time .endgame ∧",
        "                              m.time .endgame ≤ 12 * 2023 + 12) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, repairedFacts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "def d01Facts : List Fact :=",
        "  [.Born .peter (month 2001 8), .Range .noWayHome (month 2024 10) (month 2024 12),",
        "   .Offset .farFromHome .endgame 8, .Within .unSnap .snap 54 72,",
        "   .Offset .snap .infinityWar 0, .Offset .unSnap .endgame 0, .Year .endgame 2023, .Blip 60]",
        "",
        "theorem d01_peter_birth_month :",
        "    Entails d01Facts (fun m => m.birth .peter .earth616 = month 2001 8) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.birth, Event.defaultBranch, month, d01Facts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem d01_peter_biological_age_noWayHome_is_18 :",
        "    Entails d01Facts (fun m => 12 * 18 ≤ m.time .noWayHome - m.birth .peter .earth616 - m.blip ∧",
        "                              m.time .noWayHome - m.birth .peter .earth616 - m.blip ≤ 12 * 18 + 11) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, Model.birth, Event.defaultBranch, month, d01Facts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem d01_entails_not_age16_ffh :",
        "    Entails d01Facts (fun m => ¬ (Fact.Age .peter .farFromHome 16 true).holds m) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, Model.birth, Event.defaultBranch, month, d01Facts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem d01_entails_not_age17_nwh :",
        "    Entails d01Facts (fun m => ¬ (Fact.Age .peter .noWayHome 17 true).holds m) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, Model.birth, Event.defaultBranch, month, d01Facts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem repaired_entails_ironMan2_at_least_6_months_after_ironMan :",
        "    repairInvariant (fun m => 6 ≤ m.time .ironMan2 - m.time .ironMan) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, repairedFacts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem post_secretInvasion_2025 :",
        "    Entails [.Year .captainMarvel 1995, .Offset .secretInvasion .captainMarvel 360]",
        "      (fun m => m.time .secretInvasion ≤ month 2025 12 ∧",
        "                ¬ (Fact.Year .secretInvasion 2026).holds m) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, Event.defaultBranch, month, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem post_braveNewWorld_before_august_2026 :",
        "    Entails [.Range .fatws (month 2024 4) (month 2024 7), .Offset .braveNewWorld .fatws 24]",
        "      (fun m => m.time .braveNewWorld ≤ month 2026 7 ∧",
        "                ¬ (Fact.Range .braveNewWorld (month 2026 11) (month 2027 4)).holds m) := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, Event.defaultBranch, month, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "theorem repairedFacts_are_earth616_only :",
        "    repairedFacts.all earth616OnlyFact = true := by",
        "  decide",
        "",
        "def coreReportLengths : List Nat := coreReport.map (fun c => c.1.length)",
        "",
        "theorem every_minimal_core_has_at_least_two_facts :",
        "    coreReportLengths.all (fun n => decide (2 ≤ n)) = true := by",
        "  decide",
        "",
    ]
    for fid in dropped:
        f = next(f for f in m.FACTS if f["id"] == fid)
        lines += [
            f"-- Maximality: adding {fid} to repairedFacts is inconsistent",
            f"theorem repair_maximal_{fid} : ¬ Consistent (repairedFacts ++ [{fact_term(f)}]) := by",
            "  rintro ⟨m, hblip, h⟩",
            "  rcases m with ⟨" + ", ".join(fields()) + "⟩",
            "  simp at hblip",
            "  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, Event.defaultBranch"
            + branch_simp_extra(repair_facts + [f])
            + ", repairedFacts, List.mem_cons] at h",
            "  omega",
            "",
        ]
    bound_clauses = " ∧\n      ".join(
        f"({lo} ≤ m.time .{e} ∧ m.time .{e} ≤ {hi})"
        for e, (lo, hi) in sorted(bounds.items())
    )
    lines += [
        f"theorem repaired_event_bounds : repairInvariant (fun m =>",
        "      " + bound_clauses + ") := by",
        "  intro m hblip h",
        "  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, Event.defaultBranch"
        + branch_simp_extra(repair_facts)
        + ", repairedFacts, List.mem_cons] at h ⊢",
        "  omega",
        "",
        "end Mcu",
        "",
    ]
    (LEAN / "Invariants.lean").write_text("\n".join(lines), encoding="utf-8")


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
        "def derivedIssues : List (String × String × String) := [",
        *[f"  ({q(k)}, {q(v[0])}, {q(v[1])})," for k, v in m.DERIVED_ISSUES.items()],
        "]",
        "",
        "def coreReport : List (List String × List String) := [",
    ]
    for idx, core in enumerate(cores, 1):
        tags = core_tags(core)
        lines.append(f"  ([{', '.join(q(f['id']) for f in core)}], {json.dumps(tags)}),")
    lines += ["]", "", "end Mcu", ""]
    (LEAN / "KnownIssues.lean").write_text("\n".join(lines), encoding="utf-8")


def emit_analysis(cores, dropped, bounds):
    lines = [
        "MCU Lean continuity analysis (Lean 4.35.0, no external dependencies)",
        "=" * 72,
        f"Events: {len(m.EVENTS)}  Persons: {len(m.PERSONS)}  Facts: {len(m.FACTS)}  Minimal contradiction cores: {len(cores)}",
        f"Maximal consistent repair: {len(m.FACTS) - len(dropped)} facts accepted, {len(dropped)} dropped",
        "",
        "Dates are integer months (12*y + m); Blip duration is a fixed 60-month background constant.",
        "Every core below is proven unsatisfiable by omega in Mcu/Contradictions.lean,",
        "and every proper subset has an explicit integer/branch-code model witness proving minimality.",
        "",
        "KNOWN (FORMALLY DERIVED) FINDINGS — NOT NOVEL",
        "-" * 72,
    ]
    for k, v in m.DERIVED_ISSUES.items():
        lines.append(f"{k}: {v[0]}")
        lines.append(f"   References: {v[1]}")
    lines += ["", "KNOWN ISSUES CATALOGUE", "-" * 72]
    for k, v in m.KNOWN_ISSUES.items():
        lines.append(f"{k}: {v}")
    artefacts = [c for c in cores if m.solve(c, soft=True)[0]]
    artefact_keys = {tuple(sorted(f["id"] for f in c)) for c in artefacts}
    lines += [
        "",
        "MUS RECLASSIFICATION (P0-A: FUZZY-OFFSET TOLERANCE)",
        "-" * 72,
        f"{len(m.FUZZY_OFFSETS)} exact offsets tagged as fuzzy and widened to per-claim tolerance intervals.",
        f"{len(artefacts)} of {len(cores)} hard MUS become satisfiable under tolerance (precision artefacts);",
        f"{len(cores) - len(artefacts)} remain unsatisfiable (genuine hard contradictions).",
        "Precision artefacts (disappear under tolerance):",
    ]
    for c in artefacts:
        lines.append("  - " + ", ".join(f["id"] for f in c))
    lines += ["", "MINIMAL CONTRADICTION CORES", "-" * 72]
    for idx, core in enumerate(cores, 1):
        key = tuple(sorted(f["id"] for f in core))
        kind = "precision artefact" if key in artefact_keys else "genuine"
        lines.append(f"Core {idx:03d}  {kind}  tags={core_tags(core)}")
        for f in core:
            lines.append(f"  - {f['id']}: {f['claim']} [{f['source']}]")
        lines.append("")
    lines += [
        "KNOWN-ISSUE SURVEY (ADDITIONAL SOURCES / THEMES)",
        "-" * 72,
        "Marvel Studios' official timeline 'Redline Alerts' (SlashFilm list by Jeremy Mathai, 2023-11-08,",
        "of the 13 Miss Minutes alerts by Anthony Breznican, Amy Ratcliffe, Rebecca Theodore-Vachon;",
        "exactly K01-K13 above, incl. Bucky 1944/1945, Tony age 21, Vanko 1963/1966,",
        "Incredible Hulk 2007/2008/2010, Thor's age/decades, Homecoming 8 years, Decathlon Sept/Oct,",
        "Mark XLII, Aaron Davis age 33, Wanda 1988/1989, Mysterio Earth-616):",
        "https://www.slashfilm.com/1441049/mcu-timeline-mistakes-that-marvel-studios-has-officially-acknowledged/",
        "Brave New World / Sterns '16 years' (K25):",
        "https://tvtropes.org/pmwiki/pmwiki.php/Headscratchers/CaptainAmericaBraveNewWorld",
        "https://www.cbr.com/mcu-the-leader-between-the-incredible-hulk-captain-america-brave-new-world-explained/",
        "https://www.slashfilm.com/1790956/captain-america-brave-new-world-villain-plan-explained/",
        "Daredevil: Born Again timeline (K26):",
        "https://movieweb.com/daredevil-born-again-mcu-timeline-explained/",
        "https://screenrant.com/daredevil-born-again-mcu-timeline-explained/",
        "She-Hulk finale / Thor age follow-ups (K27, K28):",
        "https://www.slashfilm.com/1441750/how-does-marvel-classify-she-hulk-meta-season-finale/",
        "https://www.slashfilm.com/1687551/thor-marvel-avengers-infinity-war-mistake-age/",
        "Endgame branching-rule violations (Old Man Cap in the present, time-travel rules):",
        "https://screenrant.com/avengers-endgame-mcu-time-travel-rules-broken/",
        "Endgame Steve branch identity (Russo brothers vs Markus & McFeely) and Loki 2012 branch:",
        "https://www.gamespot.com/articles/avengers-endgames-creators-dont-seem-to-agree-abou/1100-6466690/",
        "https://www.hollywoodreporter.com/movies/movie-news/avengers-endgame-captain-america-ending-time-travel-1235518748/",
        "https://collider.com/avengers-endgame-cap-timeline-explained-russo-brothers-answer/",
        "https://www.esquire.com/entertainment/movies/a27152352/avengers-endgame-captain-america-ending-explained/",
        "https://comicbook.com/marvel/news/avengers-endgame-writers-always-two-captain-americas-steve-rogers-in-mcu-time-travel/",
        "https://www.marvel.com/articles/tv-shows/loki-episode-1-event-report-recap",
        "Secret Invasion 30-year clock (1995 -> 2025 vs 2026 placement):",
        "https://www.radiotimes.com/tv/sci-fi/secret-invasion-captain-marvel-connection/",
        "https://time.com/6289141/secret-invasion-captain-marvel-refresher/",
        "Peter Parker age / Far From Home timeline problem:",
        "https://screenrant.com/spiderman-far-home-plot-hole-marvel-timeline-problem/",
        "https://comicbook.com/marvel/news/spider-man-far-from-home-ruins-mcu-timeline-again/",
        "https://www.bustle.com/p/how-old-is-peter-parker-in-spider-man-far-from-home-the-snap-complicates-his-high-school-class-in-a-big-way-17227122",
        "Brave New World timeline / Iron Man 2 retcon:",
        "https://www.gamesradar.com/entertainment/marvel-movies/captain-america-brave-new-world-timeline-mcu/",
        "https://screenrant.com/iron-man-2-mcu-retcon-captain-america-brave-new-world-factoid/",
        "",
        "INVARIANTS AND POSTCONDITIONS (Mcu/Invariants.lean)",
        "-" * 72,
        "Implemented:",
        "  - minor-character biographical facts (K25 Sterns/Ross, K26 Daredevil/Born Again)",
        "  - P0-B branch identity/pruning: Branch, branchCode, Event.pruned, shared branchMap_N defs,",
        "    SplitAt / OnBranch / SameBranch / Pruned facts and the K17/D06 branch core",
        "  - repairInvariant / Entails framework over Consistent-style models",
        "  - blip_about_five_years, snap_at_infinityWar_and_blipEnd_at_endgame,",
        "    endgame_fall2023_compatible_with_blip, d01_peter_birth_month",
        "  - d01_peter_biological_age_noWayHome_is_18",
        "  - d01_entails_not_age16_ffh, d01_entails_not_age17_nwh",
        "  - repaired_entails_ironMan2_at_least_6_months_after_ironMan",
        "  - post_secretInvasion_2025, post_braveNewWorld_before_august_2026",
        "  - repairedFacts_are_earth616_only, every_minimal_core_has_at_least_two_facts",
        "  - repaired_event_bounds: entailed lower/upper month bounds on all",
        f"    {len(bounds)} timing-constrained events over repairedFacts",
        f"  - repair_maximal_<id> for every dropped fact ({len(dropped)} maximality theorems)",
        "Proposed next checks (P1-A and beyond):",
        "  - Conditional postconditions for K02/K03/K04/K09/K12/K15 core subsets.",
        "  - Formalise K21 (kingpinSuit) and K22 (blipTerm) claim-variable constraints.",
         "  - Minimum-drop characterization done; check uniqueness of minimum hitting sets.",

        "",
        "ENTAILED EVENT-MONTH BOUNDS OVER repairedFacts (Mcu/Invariants.lean)",
        "-" * 72,
        f"{len(bounds)} of {len(m.EVENTS)} events have finite entailed bounds;",
        "the remaining events are timing-unconstrained by repairedFacts.",
        f"{'event':<28} {'lower':>8} {'upper':>8} {'canonical':>10}  in-range",
    ]
    for e, (lo, hi) in sorted(bounds.items(), key=lambda kv: kv[1][0]):
        cm = m.EVENTS[e][0]
        lines.append(
            f"{e:<28} {lo:>8} {hi:>8} {cm:>10}  {'yes' if lo <= cm <= hi else 'NO'}"
        )
    lines += [
        "",
        "SOURCES",
        "-" * 72,
    ]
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


def emit_readme(cores, dropped):
    artefacts = [c for c in cores if m.solve(c, soft=True)[0]]
    lines = [
        "# mcu_lean",
        "",
        "A machine-checked Lean 4.35.0 formalisation of Marvel Cinematic Universe (MCU) timeline",
        "constraints, minimal contradiction cores, and maximal consistent repair. Uses Lean core only",
        "(no Mathlib, no external solver).",
        "",
        "## Reproduce",
        "",
        "```sh",
        "python3 scripts/generate_lean.py",
        "lake build",
        "lake exe mcu_lean",
        "```",
        "",
        "`scripts/mcu_data.py` is the single source of truth; `scripts/generate_lean.py` regenerates",
        "every Lean module, `README.md`, and `docs/analysis.txt`.",
        "",
        "## Formalisation",
        "",
        "- Dates are integer months: `month(y, m) = 12*y + m`, `m ∈ 1..12`.",
        f"- `Mcu.Events`: {len(m.EVENTS)} `Event`s (each tagged with a `Universe`), {len(m.PERSONS)} `Person`s,",
        f"  {len(m.CLAIM_VARS)} `Claim` variables, and a {len(fields())}-field `Model`.",
        "- `Fact` has 22 constructors: `At`, `Year`, `Range`, `Claim`, `Offset`, `Within`, `OffsetConst`,",
        "  `Before`, `Born`, `Blip`, `Same`, `Age`, branch-identity `SplitAt`, `OnBranch`,",
        "  `SameBranch`, `Pruned`, and existence/causal `Dies`, `Alive`, `UniqueActive`, `AllowDuplicate`,",
        "  `Frozen`, `Causes`. `Within a b lo hi` expresses a fuzzy/tolerant offset;",
        "  `Age p e n blipped` means the biological age is `n`",
        "  (12*n ≤ time e - birth p (Event.defaultBranch e) - (blipped ? blip : 0) ≤ 12*n + 11).",
        "- `Branch` (`earth616`, `steveBranch`, `loki2012Branch`, `tvA`, `void`) is encoded as an integer",
        "  code in `Model.branch : Event → Int`; `Event.pruned` marks TVA-pruned events.",
        "- `Consistent fs := ∃ m : Model, m.blip = 60 ∧ ∀ f ∈ fs, f.holds m`.",
        "- The Blip duration is a fixed 60-month background constant (`P_blipLength`).",
        "",
        "## What was checked",
        "",
        f"- {len(m.FACTS)} sourced facts covering canonical placements, on-screen/official relative claims,",
        "  officially acknowledged Redline Alerts, biological ages, minor-character biographies,",
        "  branch-identity/pruning claims (Endgame/Loki), and existence/absence dual-instance checks.",
        "- Fact metadata includes `scope` (within/across/global), `rule` (data/rule/override), and `source_kind`;",
        "  per-claim offset tolerance is supported in Python soft mode (`tolerance` / `FUZZY_OFFSETS`).",
        f"- `scripts/mcu_data.py` solves the difference constraints exactly via Bellman-Ford and enumerates",
        f"  minimal unsatisfiable subsets (MUSes): {len(cores)} distinct verified minimal cores",
        "  (bounded catalogue, not exhaustive), including a 3-fact branch-identity core for K17/D06.",
        f"- An exact minimum hitting-set repair (MILP + implicit MUS separation) accepts",
        f"  {len(m.FACTS) - len(dropped)} facts and drops the minimum {len(dropped)}:",
        "  " + ", ".join(f"`{d}`" for d in dropped) + ".",
        f"- {len(m.KNOWN_ISSUES)} catalogued known issues (`K01`–`K28`) and {len(m.DERIVED_ISSUES)}",
        "  formally derived findings (`D01`–`D06`), all cross-referenced to published coverage.",
        "",
        "## What was proven",
        "",
        "| Module | Result |",
        "| --- | --- |",
        f"| `Mcu/Contradictions.lean` | `{len(cores)}` `unsat_NNN` theorems (each core unsatisfiable by `omega`, including branch-code arithmetic) and `{sum(len(c) for c in cores)}` `minimal_NNN_JJ` theorems (explicit integer/branch-code witnesses for every proper subset) |",
        "| `Mcu/Consistency.lean` | `repaired_consistent`, `full_facts_inconsistent` |",
        f"| `Mcu/Invariants.lean` | `{len(dropped)}` `repair_maximal_<id>` theorems (adding any dropped fact to `repairedFacts` is inconsistent) |",
        "| `Mcu/Invariants.lean` | `blip_about_five_years`, `snap_at_infinityWar_and_blipEnd_at_endgame`, `endgame_fall2023_compatible_with_blip`, `d01_peter_birth_month`, `d01_peter_biological_age_noWayHome_is_18`, `d01_entails_not_age16_ffh`, `d01_entails_not_age17_nwh`, `repaired_entails_ironMan2_at_least_6_months_after_ironMan` |",
        "| `Mcu/Invariants.lean` | Conditional postconditions `post_secretInvasion_2025` (30-year clock ⇒ ≤ 2025-12, not 2026) and `post_braveNewWorld_before_august_2026` (`+2yr` ⇒ ≤ 2026-07) |",
        "| `Mcu/Invariants.lean` | `repairedFacts_are_earth616_only`, `every_minimal_core_has_at_least_two_facts`, `repaired_event_bounds`, and the `Entails`/`repairInvariant` framework |",
        "",
        "## Scope and honest caveats",
        "",
        "- `D01`–`D06` are **not novel plot holes**; they are already discussed online (see references in",
        "  `Mcu/KnownIssues.lean` and `docs/analysis.txt`). The contribution is the machine-checked",
        "  minimal-core/repair analysis and the Lean-proven entailments and postconditions.",
        f"- `K01`–`K13` match the 13 Miss Minutes \"Redline Alerts\" in Marvel Studios' *An Official Timeline*;",
        "  `K14`–`K28` cover press/fan-discussed issues, newer-project timelines, and minor-character",
        "  biographies (Sterns' 16-year imprisonment, Daredevil: Born Again's 7-year gap).",
        f"- P0-A tolerance probe: {len(m.FUZZY_OFFSETS)} exact offsets are tagged as fuzzy; under per-claim",
        f"  tolerance intervals {len(artefacts)} of the {len(cores)} hard cores become satisfiable (precision",
        f"  artefacts) while {len(cores) - len(artefacts)} remain genuine contradictions. The Lean project",
        "  stays on exact offsets; see `docs/analysis.txt` for the full classification.",
        "- Blip anchoring: `snap = infinityWar` and `unSnap = endgame` are exact scene links; the",
        "  five-year dialogue claim (`C_blip5years`) is tolerant (`Within 54..72` months) so it is",
        "  compatible with the canonical Fall-2023 Endgame placement. `P_peterBirth` is dropped by",
        "  the resulting minimum repair, so the D01 Peter-age entailments are proved conditionally",
        "  over `d01Facts` rather than over `repairedFacts`.",
        "- P0-B branch identity: `B_sameSteve` is dropped by the exact minimum repair; the Russo",
        "  branch ruling is inconsistent with Old Steve returning to Earth-616 in 2023, while",
        "  writers Markus & McFeely reject the branch (two Steve Rogers in the main timeline).",
        "- Constraint-solving is over integer months; qualitative/physical contradictions (e.g. Pym",
        "  particles, quantum realm, overpowering transitivity) are catalogued but not formalised.",
        "- Full core-by-core listing and sources: `docs/analysis.txt`.",
        "",
        "## Next checks",
        "",
        "- Formalise `K21` (`kingpinSuit`) and `K22` (`blipTerm`) claim constraints.",
        "- Directed `OverpowersAt a b e` relation and transitivity-violation search.",
        "- Lean/Python parity for `Frozen` exclusion, prune-forward `SameBranch`, and `Causes` causal-loop detection.",
        "- Populate and enforce fact metadata (`scope`/`rule`/`source_kind`) and the source-classification ruling.",
        "",
    ]
    (ROOT / "README.md").write_text("\n".join(lines), encoding="utf-8")


def main():
    (ROOT / "lean-toolchain").write_text("4.35.0\n", encoding="utf-8")
    (ROOT / "lakefile.toml").write_text(
        'name = "mcu_lean"\nversion = "0.1.0"\ndefaultTargets = ["Mcu"]\n\n[[lean_lib]]\nname = "Mcu"\n\n[[lean_exe]]\nname = "mcu_lean"\nroot = "Main"\n',
        encoding="utf-8",
    )
    (ROOT / "Mcu.lean").write_text(
        "import Mcu.Events\nimport Mcu.Canon\nimport Mcu.Contradictions\nimport Mcu.Consistency\nimport Mcu.KnownIssues\nimport Mcu.Invariants\n",
        encoding="utf-8",
    )
    (ROOT / "Main.lean").write_text(
        'import Mcu\n\ndef main : IO Unit := do\n'
        '  IO.println s!"MCU formalisation: {Mcu.facts.length} facts, {Mcu.knownIssues.length} known issues, {Mcu.derivedIssues.length} known formally derived findings, {Mcu.coreReport.length} minimal contradiction cores"\n'
        '  for (tag, claim, refs) in Mcu.derivedIssues do\n'
        '    IO.println s!"{tag}: {claim}"\n'
        '    IO.println s!"   References: {refs}"\n',
        encoding="utf-8",
    )

    emit_events()
    cores = m.enumerate_mus(m.FACTS)
    repair_facts, repair_model = maximal_repair()
    dropped = sorted({f["id"] for f in m.FACTS} - {f["id"] for f in repair_facts})
    for core in cores:
        for f in core:
            subset = [g for g in core if g["id"] != f["id"]]
            register_branch_map(m.branch_assignment(subset))
    register_branch_map(m.branch_assignment(repair_facts))
    emit_canon(repair_facts, repair_model)
    emit_contradictions(cores)
    emit_consistency(repair_facts, repair_model)
    emit_issues(cores)
    bounds = m.entailed_event_bounds(repair_facts)
    emit_invariants(repair_facts, dropped, bounds)
    emit_analysis(cores, dropped, bounds)
    emit_readme(cores, dropped)
    print(f"Generated Lean project: {len(cores)} cores, {len(repair_facts)} repaired facts")
    print("Dropped from repaired model:", ", ".join(dropped))


if __name__ == "__main__":
    main()
