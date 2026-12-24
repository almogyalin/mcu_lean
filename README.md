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
- `Mcu.Events`: 84 `Event`s (each tagged with a `Universe`), 9 `Person`s,
  4 `Claim` variables, and a 98-field `Model`.
- `Fact` has 11 constructors: `At`, `Year`, `Range`, `Claim`, `Offset`, `OffsetConst`,
  `Before`, `Born`, `Blip`, `Same`, `Age`. `Age p e n blipped` means the biological age is `n`
  (12*n ≤ time e - birth p - (blipped ? blip : 0) ≤ 12*n + 11).
- `Consistent fs := ∃ m : Model, m.blip = 60 ∧ ∀ f ∈ fs, f.holds m`.
- The Blip duration is a fixed 60-month background constant (`P_blipLength`).

## What was checked

- 94 sourced facts covering canonical placements, on-screen/official relative claims,
  officially acknowledged Redline Alerts, biological ages, and minor-character biographies.
- `scripts/mcu_data.py` solves the difference constraints exactly via Bellman-Ford and enumerates
  minimal unsatisfiable subsets (MUSes): 62 distinct minimal cores.
- A greedy maximal consistent repair accepts 74 facts and drops 20:
  `A_ironMan2_2011`, `A_ironMan_2010`, `A_secretInvasion_2026`, `C_braveNewWorld2yr`, `C_homecoming8`, `C_ironMan2_6mo`, `C_ironMan3_13yr`, `C_ironMan3_6mo`, `K25_furyBigWeek2012`, `P_age16FFH`, `P_age17NWH`, `R_aaronDOB`, `R_anton1966`, `R_bucky1945`, `R_decathlonSept`, `R_hulkEmail2008`, `R_hulkOrders2007`, `R_thor595`, `R_tony21Takeover`, `R_wanda1988`.
- 28 catalogued known issues (`K01`–`K28`) and 5
  formally derived findings (`D01`–`D05`), all cross-referenced to published coverage.

## What was proven

| Module | Result |
| --- | --- |
| `Mcu/Contradictions.lean` | `62` `unsat_NNN` theorems (each core unsatisfiable by `omega`) and `316` `minimal_NNN_JJ` theorems (explicit integer witnesses for every proper subset) |
| `Mcu/Consistency.lean` | `repaired_consistent`, `full_facts_inconsistent` |
| `Mcu/Invariants.lean` | `20` `repair_maximal_<id>` theorems (adding any dropped fact to `repairedFacts` is inconsistent) |
| `Mcu/Invariants.lean` | `blip_is_five_years`, `peter_birth_month`, `peter_biological_age_noWayHome_is_18`, `repaired_entails_not_age16_ffh`, `repaired_entails_not_age17_nwh`, `repaired_entails_ironMan2_at_least_13_months_after_ironMan` |
| `Mcu/Invariants.lean` | Conditional postconditions `post_secretInvasion_2025` (30-year clock ⇒ ≤ 2025-12, not 2026) and `post_braveNewWorld_before_august_2026` (`+2yr` ⇒ ≤ 2026-07) |
| `Mcu/Invariants.lean` | `repairedFacts_are_earth616_only`, `every_minimal_core_has_at_least_two_facts`, and the `Entails`/`repairInvariant` framework |

## Scope and honest caveats

- `D01`–`D05` are **not novel plot holes**; they are already discussed online (see references in
  `Mcu/KnownIssues.lean` and `docs/analysis.txt`). The contribution is the machine-checked
  minimal-core/repair analysis and the Lean-proven entailments and postconditions.
- `K01`–`K13` match the 13 Miss Minutes "Redline Alerts" in Marvel Studios' *An Official Timeline*;
  `K14`–`K28` cover press/fan-discussed issues, newer-project timelines, and minor-character
  biographies (Sterns' 16-year imprisonment, Daredevil: Born Again's 7-year gap).
- Constraint-solving is over integer months; qualitative/physical contradictions (e.g. Pym
  particles, quantum realm, overpowering transitivity) are catalogued but not formalised.
- Full core-by-core listing and sources: `docs/analysis.txt`.

## Next checks

- Link `snap` to `infinityWar` and `unSnap` to the Blip-end scene; compare 5 years with the
  canonical Fall-2023 `endgame` placement.
- Entailed upper/lower bounds on every event month over `repairedFacts`.
- Formalise `K21` (`kingpinSuit`) and `K22` (`blipTerm`) claim constraints.
- Per-variant character identities and `branchFrom` constraints for Endgame/Loki branching.
- Directed `OverpowersAt a b e` relation and transitivity-violation search.
