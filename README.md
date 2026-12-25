# mcu_lean

A machine-checked Lean 4.35.0 formalisation of Marvel Cinematic Universe (MCU) timeline
constraints, minimal contradiction cores, and maximal consistent repair. Uses Lean core only
(no Mathlib, no external solver).

## Reproduce

```sh
python3 scripts/generate_lean.py
lake build
lake exe mcu_lean
```

`scripts/mcu_data.py` is the single source of truth; `scripts/generate_lean.py` regenerates
every Lean module, `README.md`, and `docs/analysis.txt`.

## Formalisation

- Dates are integer months: `month(y, m) = 12*y + m`, `m ∈ 1..12`.
- `Mcu.Events`: 88 `Event`s (each tagged with a `Universe`), 12 `Person`s,
  4 `Claim` variables, and a 214-field `Model`.
- `Fact` has 22 constructors: `At`, `Year`, `Range`, `Claim`, `Offset`, `Within`, `OffsetConst`,
  `Before`, `Born`, `Blip`, `Same`, `Age`, branch-identity `SplitAt`, `OnBranch`,
  `SameBranch`, `Pruned`, and existence/causal `Dies`, `Alive`, `UniqueActive`, `AllowDuplicate`,
  `Frozen`, `Causes`. `Within a b lo hi` expresses a fuzzy/tolerant offset;
  `Age p e n blipped` means the biological age is `n`
  (12*n ≤ time e - birth p (Event.defaultBranch e) - (blipped ? blip : 0) ≤ 12*n + 11).
- `Branch` (`earth616`, `steveBranch`, `loki2012Branch`, `tvA`, `void`) is encoded as an integer
  code in `Model.branch : Event → Int`; `Event.pruned` marks TVA-pruned events.
- `Consistent fs := ∃ m : Model, m.blip = 60 ∧ ∀ f ∈ fs, f.holds m`.
- The Blip duration is a fixed 60-month background constant (`P_blipLength`).

## What was checked

- 111 sourced facts covering canonical placements, on-screen/official relative claims,
  officially acknowledged Redline Alerts, biological ages, minor-character biographies,
  branch-identity/pruning claims (Endgame/Loki), and existence/absence dual-instance checks.
- Fact metadata includes `scope` (within/across/global), `rule` (data/rule/override), and `source_kind`;
  per-claim offset tolerance is supported in Python soft mode (`tolerance` / `FUZZY_OFFSETS`).
- `scripts/mcu_data.py` solves the difference constraints exactly via Bellman-Ford and enumerates
  minimal unsatisfiable subsets (MUSes): 110 distinct verified minimal cores
  (bounded catalogue, not exhaustive), including a 3-fact branch-identity core for K17/D06.
- An exact minimum hitting-set repair (MILP + implicit MUS separation) accepts
  90 facts and drops the minimum 21:
  `A_homecoming`, `A_ironMan2_2010`, `A_ironMan3`, `A_ironMan_2008`, `A_secretInvasion_2026`, `B_oldSteveOn616`, `C_braveNewWorld2yr`, `C_civilWar8IronMan`, `C_homecoming8`, `C_ironMan3_13yr`, `E_lokiOnly616Avengers`, `K25_furyBigWeek2012`, `P_peterBirth`, `R_anton1966`, `R_bucky1945`, `R_decathlonOct`, `R_hulkEmail2008`, `R_hulkOrders2007`, `R_thor1500eq`, `R_tony21Takeover`, `R_wanda1988`.
- 28 catalogued known issues (`K01`–`K28`) and 6
  formally derived findings (`D01`–`D06`), all cross-referenced to published coverage.

## What was proven

| Module | Result |
| --- | --- |
| `Mcu/Contradictions.lean` | `110` `unsat_NNN` theorems (each core unsatisfiable by `omega`, including branch-code arithmetic) and `755` `minimal_NNN_JJ` theorems (explicit integer/branch-code witnesses for every proper subset) |
| `Mcu/Consistency.lean` | `repaired_consistent`, `full_facts_inconsistent` |
| `Mcu/Invariants.lean` | `21` `repair_maximal_<id>` theorems (adding any dropped fact to `repairedFacts` is inconsistent) |
| `Mcu/Invariants.lean` | `blip_about_five_years`, `snap_at_infinityWar_and_blipEnd_at_endgame`, `endgame_fall2023_compatible_with_blip`, `d01_peter_birth_month`, `d01_peter_biological_age_noWayHome_is_18`, `d01_entails_not_age16_ffh`, `d01_entails_not_age17_nwh`, `repaired_entails_ironMan2_at_least_6_months_after_ironMan` |
| `Mcu/Invariants.lean` | Conditional postconditions `post_secretInvasion_2025` (30-year clock ⇒ ≤ 2025-12, not 2026) and `post_braveNewWorld_before_august_2026` (`+2yr` ⇒ ≤ 2026-07) |
| `Mcu/Invariants.lean` | `repairedFacts_are_earth616_only`, `every_minimal_core_has_at_least_two_facts`, and the `Entails`/`repairInvariant` framework |

## Scope and honest caveats

- `D01`–`D06` are **not novel plot holes**; they are already discussed online (see references in
  `Mcu/KnownIssues.lean` and `docs/analysis.txt`). The contribution is the machine-checked
  minimal-core/repair analysis and the Lean-proven entailments and postconditions.
- `K01`–`K13` match the 13 Miss Minutes "Redline Alerts" in Marvel Studios' *An Official Timeline*;
  `K14`–`K28` cover press/fan-discussed issues, newer-project timelines, and minor-character
  biographies (Sterns' 16-year imprisonment, Daredevil: Born Again's 7-year gap).
- P0-A tolerance probe: 16 exact offsets are tagged as fuzzy; under per-claim
  tolerance intervals 15 of the 110 hard cores become satisfiable (precision
  artefacts) while 95 remain genuine contradictions. The Lean project
  stays on exact offsets; see `docs/analysis.txt` for the full classification.
- Blip anchoring: `snap = infinityWar` and `unSnap = endgame` are exact scene links; the
  five-year dialogue claim (`C_blip5years`) is tolerant (`Within 54..72` months) so it is
  compatible with the canonical Fall-2023 Endgame placement. `P_peterBirth` is dropped by
  the resulting minimum repair, so the D01 Peter-age entailments are proved conditionally
  over `d01Facts` rather than over `repairedFacts`.
- P0-B branch identity: `B_sameSteve` is dropped by the exact minimum repair; the Russo
  branch ruling is inconsistent with Old Steve returning to Earth-616 in 2023, while
  writers Markus & McFeely reject the branch (two Steve Rogers in the main timeline).
- Constraint-solving is over integer months; qualitative/physical contradictions (e.g. Pym
  particles, quantum realm, overpowering transitivity) are catalogued but not formalised.
- Full core-by-core listing and sources: `docs/analysis.txt`.

## Next checks

- Entailed upper/lower bounds on every event month over `repairedFacts`.
- Formalise `K21` (`kingpinSuit`) and `K22` (`blipTerm`) claim constraints.
- Directed `OverpowersAt a b e` relation and transitivity-violation search.
- Lean/Python parity for `Frozen` exclusion, prune-forward `SameBranch`, and `Causes` causal-loop detection.
- Populate and enforce fact metadata (`scope`/`rule`/`source_kind`) and the source-classification ruling.
