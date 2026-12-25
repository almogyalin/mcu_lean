import Mcu.Canon
import Mcu.Consistency
import Mcu.KnownIssues

namespace Mcu

def Entails (fs : List Fact) (P : Model → Prop) : Prop :=
  ∀ m : Model, m.blip = 60 → (∀ f ∈ fs, f.holds m) → P m

def earth616OnlyFact : Fact → Bool
  | .At e _ | .Year e _ | .Range e _ _ => decide (Event.universe e = .earth616)
  | .OffsetConst a _ _ => decide (Event.universe a = .earth616)
  | .Within a b _ _ => decide (Event.universe a = .earth616 ∧ Event.universe b = .earth616)
  | .Offset a b _ | .Before a b => decide (Event.universe a = .earth616 ∧ Event.universe b = .earth616)
  | .Age _ e _ _ => decide (Event.universe e = .earth616)
  | .Dies _ _ | .Alive _ _ | .UniqueActive _ _ _ | .AllowDuplicate _ _ | .Frozen _ _ | .Causes _ _ => true
  | .Claim _ _ _ | .Born _ _ | .Blip _ | .Same _ _
  | .SplitAt _ _ _ | .OnBranch _ _ | .SameBranch _ _ | .Pruned _ => true

def repairInvariant (P : Model → Prop) : Prop := Entails repairedFacts P

theorem blip_is_five_years : repairInvariant (fun m => m.time .unSnap - m.time .snap = 60) := by
  intro m hblip h
  simp [Fact.holds, Model.time, repairedFacts, List.mem_cons] at h ⊢
  omega

theorem peter_birth_month : repairInvariant (fun m => m.birth .peter = month 2001 8) := by
  intro m hblip h
  simp [Fact.holds, Model.birth, month, repairedFacts, List.mem_cons] at h ⊢
  omega

theorem peter_biological_age_noWayHome_is_18 :
    repairInvariant (fun m => 12 * 18 ≤ m.time .noWayHome - m.birth .peter - m.blip ∧
                              m.time .noWayHome - m.birth .peter - m.blip ≤ 12 * 18 + 11) := by
  intro m hblip h
  simp [Fact.holds, Model.time, Model.birth, repairedFacts, List.mem_cons] at h ⊢
  omega

theorem repaired_entails_not_age16_ffh :
    repairInvariant (fun m => ¬ (Fact.Age .peter .farFromHome 16 true).holds m) := by
  intro m hblip h
  simp [Fact.holds, Model.time, Model.birth, repairedFacts, List.mem_cons] at h ⊢
  omega

theorem repaired_entails_not_age17_nwh :
    repairInvariant (fun m => ¬ (Fact.Age .peter .noWayHome 17 true).holds m) := by
  intro m hblip h
  simp [Fact.holds, Model.time, Model.birth, repairedFacts, List.mem_cons] at h ⊢
  omega

theorem repaired_entails_ironMan2_at_least_6_months_after_ironMan :
    repairInvariant (fun m => 6 ≤ m.time .ironMan2 - m.time .ironMan) := by
  intro m hblip h
  simp [Fact.holds, Model.time, repairedFacts, List.mem_cons] at h ⊢
  omega

theorem post_secretInvasion_2025 :
    Entails [.Year .captainMarvel 1995, .Offset .secretInvasion .captainMarvel 360]
      (fun m => m.time .secretInvasion ≤ month 2025 12 ∧
                ¬ (Fact.Year .secretInvasion 2026).holds m) := by
  intro m hblip h
  simp [Fact.holds, Model.time, month, List.mem_cons] at h ⊢
  omega

theorem post_braveNewWorld_before_august_2026 :
    Entails [.Range .fatws (month 2024 4) (month 2024 7), .Offset .braveNewWorld .fatws 24]
      (fun m => m.time .braveNewWorld ≤ month 2026 7 ∧
                ¬ (Fact.Range .braveNewWorld (month 2026 11) (month 2027 4)).holds m) := by
  intro m hblip h
  simp [Fact.holds, Model.time, month, List.mem_cons] at h ⊢
  omega

theorem repairedFacts_are_earth616_only :
    repairedFacts.all earth616OnlyFact = true := by
  decide

def coreReportLengths : List Nat := coreReport.map (fun c => c.1.length)

theorem every_minimal_core_has_at_least_two_facts :
    coreReportLengths.all (fun n => decide (2 ≤ n)) = true := by
  decide

-- Maximality: adding A_ironMan2_2011 to repairedFacts is inconsistent
theorem repair_maximal_A_ironMan2_2011 : ¬ Consistent (repairedFacts ++ [(Fact.Year .ironMan2 (2011))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding A_ironMan3 to repairedFacts is inconsistent
theorem repair_maximal_A_ironMan3 : ¬ Consistent (repairedFacts ++ [(Fact.Range .ironMan3 (24168) (24169))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding A_ironMan_2008 to repairedFacts is inconsistent
theorem repair_maximal_A_ironMan_2008 : ¬ Consistent (repairedFacts ++ [(Fact.Year .ironMan (2008))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding A_secretInvasion_2026 to repairedFacts is inconsistent
theorem repair_maximal_A_secretInvasion_2026 : ¬ Consistent (repairedFacts ++ [(Fact.Year .secretInvasion (2026))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding B_oldSteveOn616 to repairedFacts is inconsistent
theorem repair_maximal_B_oldSteveOn616 : ¬ Consistent (repairedFacts ++ [(Fact.OnBranch .oldSteveBench .earth616)]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding C_braveNewWorld2yr to repairedFacts is inconsistent
theorem repair_maximal_C_braveNewWorld2yr : ¬ Consistent (repairedFacts ++ [(Fact.Offset .braveNewWorld .fatws (24))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding C_civilWar8IronMan to repairedFacts is inconsistent
theorem repair_maximal_C_civilWar8IronMan : ¬ Consistent (repairedFacts ++ [(Fact.Offset .civilWar .ironMan (96))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding C_homecoming8 to repairedFacts is inconsistent
theorem repair_maximal_C_homecoming8 : ¬ Consistent (repairedFacts ++ [(Fact.Offset .homecoming .avengers (96))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding E_lokiOnly616Avengers to repairedFacts is inconsistent
theorem repair_maximal_E_lokiOnly616Avengers : ¬ Consistent (repairedFacts ++ [(Fact.UniqueActive .loki .avengers .loki2012Escape)]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding K25_furyBigWeek2012 to repairedFacts is inconsistent
theorem repair_maximal_K25_furyBigWeek2012 : ¬ Consistent (repairedFacts ++ [(Fact.Year .sternsCapture (2012))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding P_age16FFH to repairedFacts is inconsistent
theorem repair_maximal_P_age16FFH : ¬ Consistent (repairedFacts ++ [(Fact.Age .peter .farFromHome 16 true)]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding P_age17NWH to repairedFacts is inconsistent
theorem repair_maximal_P_age17NWH : ¬ Consistent (repairedFacts ++ [(Fact.Age .peter .noWayHome 17 true)]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_aaronAge33 to repairedFacts is inconsistent
theorem repair_maximal_R_aaronAge33 : ¬ Consistent (repairedFacts ++ [(Fact.Age .aaronDavis .homecoming 33 false)]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_anton1966 to repairedFacts is inconsistent
theorem repair_maximal_R_anton1966 : ¬ Consistent (repairedFacts ++ [(Fact.Claim .antonDefection (23602) (23602))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_bucky1945 to repairedFacts is inconsistent
theorem repair_maximal_R_bucky1945 : ¬ Consistent (repairedFacts ++ [(Fact.Year .buckyFall (1945))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_decathlonOct to repairedFacts is inconsistent
theorem repair_maximal_R_decathlonOct : ¬ Consistent (repairedFacts ++ [(Fact.Claim .decathlon (24202) (24202))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_hulkEmail2008 to repairedFacts is inconsistent
theorem repair_maximal_R_hulkEmail2008 : ¬ Consistent (repairedFacts ++ [(Fact.Year .incredibleHulk (2008))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_hulkOrders2007 to repairedFacts is inconsistent
theorem repair_maximal_R_hulkOrders2007 : ¬ Consistent (repairedFacts ++ [(Fact.Year .incredibleHulk (2007))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_thor1500eq to repairedFacts is inconsistent
theorem repair_maximal_R_thor1500eq : ¬ Consistent (repairedFacts ++ [(Fact.Same .thor1500 .thor595)]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_tony21Takeover to repairedFacts is inconsistent
theorem repair_maximal_R_tony21Takeover : ¬ Consistent (repairedFacts ++ [(Fact.Age .tony .ironMan 21 false)]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

-- Maximality: adding R_wanda1988 to repairedFacts is inconsistent
theorem repair_maximal_R_wanda1988 : ¬ Consistent (repairedFacts ++ [(Fact.Born .wanda (23862))]) := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, repairedFacts, List.mem_cons] at h
  omega

end Mcu
