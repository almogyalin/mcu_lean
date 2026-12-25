import Mcu.Canon

namespace Mcu

theorem repaired_consistent : Consistent repairedFacts := by
  refine ⟨canonicalModel, rfl, ?_⟩
  simp [Fact.holds, Model.time, Model.birth, Model.death, Model.claim, branchCode, Event.pruned, branchMap_5, repairedFacts, canonicalModel, List.mem_cons]

theorem full_facts_inconsistent : ¬ Consistent allFacts := by
  rintro ⟨m, hblip, h⟩
  rcases m with ⟨t_eyesOfWakanda1, t_eyesOfWakanda2, t_eyesOfWakanda3, t_eyesOfWakanda4, t_firstAvenger, t_buckyFall, t_agentCarter, t_howardMariaDeath, t_captainMarvel, t_ironMan, t_ironMan2, t_incredibleHulk, t_thor, t_funnyThing, t_consultant, t_avengers, t_item47, t_darkWorld, t_ironMan3, t_allHailTheKing, t_winterSoldier, t_gotg, t_gotg2, t_daredevilS1, t_jessicaJonesS1, t_ageOfUltron, t_antMan, t_daredevilS2, t_daredevilS3, t_lukeCageS1, t_ironFistS1, t_defenders, t_civilWar, t_blackWidow, t_blackPanther, t_homecoming, t_punisherS1, t_doctorStrange, t_ragnarok, t_antManWasp, t_infinityWar, t_snap, t_endgame, t_unSnap, t_wandaVision, t_shangChi, t_fatws, t_farFromHome, t_eternals, t_noWayHome, t_multiverseOfMadness, t_hawkeye, t_moonKnight, t_wakandaForever, t_echo, t_sheHulk, t_msMarvel, t_loveAndThunder, t_ironheart, t_holidaySpecial, t_quantumania, t_gotg3, t_secretInvasion, t_agathaAllAlong, t_theMarvels, t_wonderMan, t_bornAgainS1Prologue, t_bornAgainS1, t_braveNewWorld, t_sternsCapture, t_bornAgainS2, t_punisherOneLastKill, t_thunderbolts, t_visionQuest, t_brandNewDay, t_doomsday, t_lokiS1, t_lokiS2, t_whatIfS1, t_deadpoolWolverine, t_fantasticFourFirstSteps, t_yourFriendlyNeighborhoodSpiderMan, t_marvelZombies, t_werewolfByNight, t_steveStays1948, t_oldSteveBench, t_loki2012Escape, t_loki2012BranchPruned, b_tony, b_peter, b_wanda, b_monica, b_aaronDavis, b_thor1500, b_thor595, b_billyKaplan, b_billyHex, b_steve, b_loki, b_gamora, d_tony, d_peter, d_wanda, d_monica, d_aaronDavis, d_thor1500, d_thor595, d_billyKaplan, d_billyHex, d_steve, d_loki, d_gamora, c_antonDefection, c_decathlon, c_kingpinSuit, c_blipTerm, blip, branch⟩
  simp at hblip
  simp [allFacts, facts, background, Fact.holds, Model.time, Model.birth, Model.death, Model.claim, List.mem_cons] at h
  omega

end Mcu
