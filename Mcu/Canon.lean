import Mcu.Events

namespace Mcu

def background : List Fact := [.Blip 60]

def facts : List (String × Fact) := [
  ("A_avengers", .Year .avengers 2012),
  ("A_winterSoldier", .Offset .winterSoldier .avengers 24),
  ("A_ironMan_2008", .Year .ironMan 2008),
  ("A_ironMan_2010", .Year .ironMan 2010),
  ("A_ironMan2_2010", .Year .ironMan2 2010),
  ("A_ironMan2_2011", .Year .ironMan2 2011),
  ("A_hulk_2010", .Year .incredibleHulk 2010),
  ("A_captainMarvel", .Year .captainMarvel 1995),
  ("A_homecoming", .Range .homecoming 24201 24204),
  ("A_civilWar", .Year .civilWar 2016),
  ("A_ragnarok", .Year .ragnarok 2017),
  ("A_darkWorld", .Year .darkWorld 2013),
  ("A_ironMan3", .Range .ironMan3 24168 24169),
  ("A_infinityWar", .Year .infinityWar 2018),
  ("A_endgame", .Year .endgame 2023),
  ("A_wandaVision", .Year .wandaVision 2023),
  ("A_hawkeye", .Range .hawkeye 24300 24300),
  ("A_echo", .Range .echo 24305 24305),
  ("A_ironheart", .Year .ironheart 2025),
  ("A_wakandaForever", .Year .wakandaForever 2025),
  ("A_agatha", .Year .agathaAllAlong 2026),
  ("A_secretInvasion_2026", .Year .secretInvasion 2026),
  ("A_secretInvasion_2025", .Year .secretInvasion 2025),
  ("A_brandNewDay", .Year .brandNewDay 2028),
  ("A_doomsday", .Year .doomsday 2028),
  ("A_thunderbolts", .Year .thunderbolts 2027),
  ("A_fatws", .Range .fatws 24292 24295),
  ("A_farFromHome", .Range .farFromHome 24294 24297),
  ("A_noWayHome", .Range .noWayHome 24298 24300),
  ("A_braveNewWorld", .Range .braveNewWorld 24323 24328),
  ("A_bornAgainS1", .Range .bornAgainS1 24322 24327),
  ("A_quantumania", .Year .quantumania 2026),
  ("C_homecoming8", .Offset .homecoming .avengers 96),
  ("C_ironMan2_6mo", .Offset .ironMan2 .ironMan 6),
  ("C_ironMan3_6mo", .Offset .ironMan3 .avengers 6),
  ("C_ironMan3_13yr", .OffsetConst .ironMan3 24000 156),
  ("C_civilWar8IronMan", .Offset .civilWar .ironMan 96),
  ("C_infinityWar6NY", .Offset .infinityWar .avengers 72),
  ("C_infinityWar2CW", .Offset .infinityWar .civilWar 24),
  ("C_civilWar1AoU", .Offset .civilWar .ageOfUltron 12),
  ("C_ragnarok4DW", .Offset .ragnarok .darkWorld 48),
  ("C_ragnarok2AoU", .Offset .ragnarok .ageOfUltron 24),
  ("C_antManWasp2CW", .Offset .antManWasp .civilWar 24),
  ("C_blip5years", .Offset .unSnap .snap 60),
  ("C_wandaVision3weeks", .Range .wandaVision 24286 24288),
  ("C_fatws6mo", .Offset .fatws .endgame 6),
  ("C_farFromHome8mo", .Offset .farFromHome .endgame 8),
  ("C_hawkeye1yr", .Offset .hawkeye .endgame 12),
  ("C_echo5mo", .Offset .echo .hawkeye 5),
  ("C_ironheart6mo", .Offset .ironheart .wakandaForever 6),
  ("C_agatha3yr", .Offset .agathaAllAlong .wandaVision 36),
  ("C_secretInvasion30yr", .Offset .secretInvasion .captainMarvel 360),
  ("C_marvelsAfterSI", .Before .secretInvasion .theMarvels),
  ("C_bornAgain2_6mo", .Offset .bornAgainS2 .bornAgainS1 6),
  ("C_braveNewWorld2yr", .Offset .braveNewWorld .fatws 24),
  ("C_brandNewDay4yr", .Offset .brandNewDay .noWayHome 48),
  ("C_visionQuest18mo", .Offset .visionQuest .agathaAllAlong 18),
  ("C_doomsday14mo", .Offset .doomsday .thunderbolts 14),
  ("C_doomsdayAfterBND", .Before .brandNewDay .doomsday),
  ("R_bucky1944", .Year .buckyFall 1944),
  ("R_bucky1945", .Year .buckyFall 1945),
  ("R_tonyBirth", .Born .tony 23645),
  ("R_starkDeath", .At .howardMariaDeath 23904),
  ("R_tony21AtDeath", .Age .tony .howardMariaDeath 21 false),
  ("R_tony21Takeover", .Age .tony .ironMan 21 false),
  ("R_anton1963", .Claim .antonDefection 23557 23568),
  ("R_anton1966", .Claim .antonDefection 23602 23602),
  ("R_decathlonSept", .Claim .decathlon 24201 24201),
  ("R_decathlonOct", .Claim .decathlon 24202 24202),
  ("R_hulkEmail2008", .Year .incredibleHulk 2008),
  ("R_hulkOrders2007", .Year .incredibleHulk 2007),
  ("R_aaronDOB", .Born .aaronDavis 23812),
  ("R_aaronAge33", .Age .aaronDavis .homecoming 33 false),
  ("R_wanda1989", .Born .wanda 23874),
  ("R_wanda1988", .Born .wanda 23862),
  ("R_thor1500", .Born .thor1500 6301),
  ("R_thor595", .Born .thor595 7141),
  ("R_thor1500eq", .Same .thor1500 .thor595),
  ("P_peterBirth", .Born .peter 24020),
  ("P_age14CW", .Age .peter .civilWar 14 false),
  ("P_age15HC", .Age .peter .homecoming 15 false),
  ("P_age16FFH", .Age .peter .farFromHome 16 true),
  ("P_age17NWH", .Age .peter .noWayHome 17 true),
  ("B_billyHexAge10", .Age .billyHex .wandaVision 10 false),
  ("B_billyKaplanAge13", .Age .billyKaplan .wandaVision 13 false),
  ("B_billyKaplanAge16", .Age .billyKaplan .agathaAllAlong 16 false),
  ("M_monicaAge11", .Age .monica .captainMarvel 11 false),
  ("K25_sterns16yr", .Offset .braveNewWorld .sternsCapture 192),
  ("K25_captureAtHulk", .Offset .sternsCapture .incredibleHulk 0),
  ("K25_furyBigWeek2012", .Year .sternsCapture 2012),
  ("K25_rossElectionNov2026", .Range .braveNewWorld 24323 24323),
  ("K26_daredevilS3_2018", .Year .daredevilS3 2018),
  ("K26_bornAgainPrologue7yr", .Offset .bornAgainS1Prologue .daredevilS3 84),
  ("K26_bornAgainPrologue1yr", .Offset .bornAgainS1 .bornAgainS1Prologue 12),
  ("B_lokiSplit", .SplitAt .earth616 .loki2012Branch .avengers),
  ("B_lokiEscape", .OnBranch .loki2012Escape .loki2012Branch),
  ("B_lokiPruneEvent", .Pruned .loki2012BranchPruned),
  ("B_lokiPruneBranch", .OnBranch .loki2012BranchPruned .loki2012Branch),
  ("B_steveSplit", .SplitAt .earth616 .steveBranch .avengers),
  ("B_steveOnBranch", .OnBranch .steveStays1948 .steveBranch),
  ("B_oldSteveOn616", .OnBranch .oldSteveBench .earth616),
  ("B_sameSteve", .SameBranch .steveStays1948 .oldSteveBench),
]

def factById (id : String) : Option Fact :=
  facts.findSome? (fun (i, f) => if i = id then some f else none)

def allFacts : List Fact := facts.map Prod.snd ++ background

def branchMap_0 : Event → Int
  | .eyesOfWakanda1 => 0
  | .eyesOfWakanda2 => 0
  | .eyesOfWakanda3 => 0
  | .eyesOfWakanda4 => 0
  | .firstAvenger => 0
  | .buckyFall => 0
  | .agentCarter => 0
  | .howardMariaDeath => 0
  | .captainMarvel => 0
  | .ironMan => 0
  | .ironMan2 => 0
  | .incredibleHulk => 0
  | .thor => 0
  | .funnyThing => 0
  | .consultant => 0
  | .avengers => 0
  | .item47 => 0
  | .darkWorld => 0
  | .ironMan3 => 0
  | .allHailTheKing => 0
  | .winterSoldier => 0
  | .gotg => 0
  | .gotg2 => 0
  | .daredevilS1 => 0
  | .jessicaJonesS1 => 0
  | .ageOfUltron => 0
  | .antMan => 0
  | .daredevilS2 => 0
  | .daredevilS3 => 0
  | .lukeCageS1 => 0
  | .ironFistS1 => 0
  | .defenders => 0
  | .civilWar => 0
  | .blackWidow => 0
  | .blackPanther => 0
  | .homecoming => 0
  | .punisherS1 => 0
  | .doctorStrange => 0
  | .ragnarok => 0
  | .antManWasp => 0
  | .infinityWar => 0
  | .snap => 0
  | .endgame => 0
  | .unSnap => 0
  | .wandaVision => 0
  | .shangChi => 0
  | .fatws => 0
  | .farFromHome => 0
  | .eternals => 0
  | .noWayHome => 0
  | .multiverseOfMadness => 0
  | .hawkeye => 0
  | .moonKnight => 0
  | .wakandaForever => 0
  | .echo => 0
  | .sheHulk => 0
  | .msMarvel => 0
  | .loveAndThunder => 0
  | .ironheart => 0
  | .holidaySpecial => 0
  | .quantumania => 0
  | .gotg3 => 0
  | .secretInvasion => 0
  | .agathaAllAlong => 0
  | .theMarvels => 0
  | .wonderMan => 0
  | .bornAgainS1Prologue => 0
  | .bornAgainS1 => 0
  | .braveNewWorld => 0
  | .sternsCapture => 0
  | .bornAgainS2 => 0
  | .punisherOneLastKill => 0
  | .thunderbolts => 0
  | .visionQuest => 0
  | .brandNewDay => 0
  | .doomsday => 0
  | .lokiS1 => 0
  | .lokiS2 => 0
  | .whatIfS1 => 0
  | .deadpoolWolverine => 0
  | .fantasticFourFirstSteps => 0
  | .yourFriendlyNeighborhoodSpiderMan => 0
  | .marvelZombies => 0
  | .werewolfByNight => 0
  | .steveStays1948 => 0
  | .oldSteveBench => 0
  | .loki2012Escape => 0
  | .loki2012BranchPruned => 0

def branchMap_1 : Event → Int
  | .eyesOfWakanda1 => 0
  | .eyesOfWakanda2 => 0
  | .eyesOfWakanda3 => 0
  | .eyesOfWakanda4 => 0
  | .firstAvenger => 0
  | .buckyFall => 0
  | .agentCarter => 0
  | .howardMariaDeath => 0
  | .captainMarvel => 0
  | .ironMan => 0
  | .ironMan2 => 0
  | .incredibleHulk => 0
  | .thor => 0
  | .funnyThing => 0
  | .consultant => 0
  | .avengers => 0
  | .item47 => 0
  | .darkWorld => 0
  | .ironMan3 => 0
  | .allHailTheKing => 0
  | .winterSoldier => 0
  | .gotg => 0
  | .gotg2 => 0
  | .daredevilS1 => 0
  | .jessicaJonesS1 => 0
  | .ageOfUltron => 0
  | .antMan => 0
  | .daredevilS2 => 0
  | .daredevilS3 => 0
  | .lukeCageS1 => 0
  | .ironFistS1 => 0
  | .defenders => 0
  | .civilWar => 0
  | .blackWidow => 0
  | .blackPanther => 0
  | .homecoming => 0
  | .punisherS1 => 0
  | .doctorStrange => 0
  | .ragnarok => 0
  | .antManWasp => 0
  | .infinityWar => 0
  | .snap => 0
  | .endgame => 0
  | .unSnap => 0
  | .wandaVision => 0
  | .shangChi => 0
  | .fatws => 0
  | .farFromHome => 0
  | .eternals => 0
  | .noWayHome => 0
  | .multiverseOfMadness => 0
  | .hawkeye => 0
  | .moonKnight => 0
  | .wakandaForever => 0
  | .echo => 0
  | .sheHulk => 0
  | .msMarvel => 0
  | .loveAndThunder => 0
  | .ironheart => 0
  | .holidaySpecial => 0
  | .quantumania => 0
  | .gotg3 => 0
  | .secretInvasion => 0
  | .agathaAllAlong => 0
  | .theMarvels => 0
  | .wonderMan => 0
  | .bornAgainS1Prologue => 0
  | .bornAgainS1 => 0
  | .braveNewWorld => 0
  | .sternsCapture => 0
  | .bornAgainS2 => 0
  | .punisherOneLastKill => 0
  | .thunderbolts => 0
  | .visionQuest => 0
  | .brandNewDay => 0
  | .doomsday => 0
  | .lokiS1 => 0
  | .lokiS2 => 0
  | .whatIfS1 => 0
  | .deadpoolWolverine => 0
  | .fantasticFourFirstSteps => 0
  | .yourFriendlyNeighborhoodSpiderMan => 0
  | .marvelZombies => 0
  | .werewolfByNight => 0
  | .steveStays1948 => 1
  | .oldSteveBench => 1
  | .loki2012Escape => 0
  | .loki2012BranchPruned => 0

def branchMap_2 : Event → Int
  | .eyesOfWakanda1 => 0
  | .eyesOfWakanda2 => 0
  | .eyesOfWakanda3 => 0
  | .eyesOfWakanda4 => 0
  | .firstAvenger => 0
  | .buckyFall => 0
  | .agentCarter => 0
  | .howardMariaDeath => 0
  | .captainMarvel => 0
  | .ironMan => 0
  | .ironMan2 => 0
  | .incredibleHulk => 0
  | .thor => 0
  | .funnyThing => 0
  | .consultant => 0
  | .avengers => 0
  | .item47 => 0
  | .darkWorld => 0
  | .ironMan3 => 0
  | .allHailTheKing => 0
  | .winterSoldier => 0
  | .gotg => 0
  | .gotg2 => 0
  | .daredevilS1 => 0
  | .jessicaJonesS1 => 0
  | .ageOfUltron => 0
  | .antMan => 0
  | .daredevilS2 => 0
  | .daredevilS3 => 0
  | .lukeCageS1 => 0
  | .ironFistS1 => 0
  | .defenders => 0
  | .civilWar => 0
  | .blackWidow => 0
  | .blackPanther => 0
  | .homecoming => 0
  | .punisherS1 => 0
  | .doctorStrange => 0
  | .ragnarok => 0
  | .antManWasp => 0
  | .infinityWar => 0
  | .snap => 0
  | .endgame => 0
  | .unSnap => 0
  | .wandaVision => 0
  | .shangChi => 0
  | .fatws => 0
  | .farFromHome => 0
  | .eternals => 0
  | .noWayHome => 0
  | .multiverseOfMadness => 0
  | .hawkeye => 0
  | .moonKnight => 0
  | .wakandaForever => 0
  | .echo => 0
  | .sheHulk => 0
  | .msMarvel => 0
  | .loveAndThunder => 0
  | .ironheart => 0
  | .holidaySpecial => 0
  | .quantumania => 0
  | .gotg3 => 0
  | .secretInvasion => 0
  | .agathaAllAlong => 0
  | .theMarvels => 0
  | .wonderMan => 0
  | .bornAgainS1Prologue => 0
  | .bornAgainS1 => 0
  | .braveNewWorld => 0
  | .sternsCapture => 0
  | .bornAgainS2 => 0
  | .punisherOneLastKill => 0
  | .thunderbolts => 0
  | .visionQuest => 0
  | .brandNewDay => 0
  | .doomsday => 0
  | .lokiS1 => 0
  | .lokiS2 => 0
  | .whatIfS1 => 0
  | .deadpoolWolverine => 0
  | .fantasticFourFirstSteps => 0
  | .yourFriendlyNeighborhoodSpiderMan => 0
  | .marvelZombies => 0
  | .werewolfByNight => 0
  | .steveStays1948 => 1
  | .oldSteveBench => 0
  | .loki2012Escape => 0
  | .loki2012BranchPruned => 0

def branchMap_3 : Event → Int
  | .eyesOfWakanda1 => 0
  | .eyesOfWakanda2 => 0
  | .eyesOfWakanda3 => 0
  | .eyesOfWakanda4 => 0
  | .firstAvenger => 0
  | .buckyFall => 0
  | .agentCarter => 0
  | .howardMariaDeath => 0
  | .captainMarvel => 0
  | .ironMan => 0
  | .ironMan2 => 0
  | .incredibleHulk => 0
  | .thor => 0
  | .funnyThing => 0
  | .consultant => 0
  | .avengers => 0
  | .item47 => 0
  | .darkWorld => 0
  | .ironMan3 => 0
  | .allHailTheKing => 0
  | .winterSoldier => 0
  | .gotg => 0
  | .gotg2 => 0
  | .daredevilS1 => 0
  | .jessicaJonesS1 => 0
  | .ageOfUltron => 0
  | .antMan => 0
  | .daredevilS2 => 0
  | .daredevilS3 => 0
  | .lukeCageS1 => 0
  | .ironFistS1 => 0
  | .defenders => 0
  | .civilWar => 0
  | .blackWidow => 0
  | .blackPanther => 0
  | .homecoming => 0
  | .punisherS1 => 0
  | .doctorStrange => 0
  | .ragnarok => 0
  | .antManWasp => 0
  | .infinityWar => 0
  | .snap => 0
  | .endgame => 0
  | .unSnap => 0
  | .wandaVision => 0
  | .shangChi => 0
  | .fatws => 0
  | .farFromHome => 0
  | .eternals => 0
  | .noWayHome => 0
  | .multiverseOfMadness => 0
  | .hawkeye => 0
  | .moonKnight => 0
  | .wakandaForever => 0
  | .echo => 0
  | .sheHulk => 0
  | .msMarvel => 0
  | .loveAndThunder => 0
  | .ironheart => 0
  | .holidaySpecial => 0
  | .quantumania => 0
  | .gotg3 => 0
  | .secretInvasion => 0
  | .agathaAllAlong => 0
  | .theMarvels => 0
  | .wonderMan => 0
  | .bornAgainS1Prologue => 0
  | .bornAgainS1 => 0
  | .braveNewWorld => 0
  | .sternsCapture => 0
  | .bornAgainS2 => 0
  | .punisherOneLastKill => 0
  | .thunderbolts => 0
  | .visionQuest => 0
  | .brandNewDay => 0
  | .doomsday => 0
  | .lokiS1 => 0
  | .lokiS2 => 0
  | .whatIfS1 => 0
  | .deadpoolWolverine => 0
  | .fantasticFourFirstSteps => 0
  | .yourFriendlyNeighborhoodSpiderMan => 0
  | .marvelZombies => 0
  | .werewolfByNight => 0
  | .steveStays1948 => 1
  | .oldSteveBench => 0
  | .loki2012Escape => 2
  | .loki2012BranchPruned => 2

def canonicalModel : Model := { t_eyesOfWakanda1 := -15119, t_eyesOfWakanda2 := -14399, t_eyesOfWakanda3 := 16801, t_eyesOfWakanda4 := 22753, t_firstAvenger := 23334, t_buckyFall := 23340, t_agentCarter := 23358, t_howardMariaDeath := 23904, t_captainMarvel := 23952, t_ironMan := 24126, t_ironMan2 := 24132, t_incredibleHulk := 24131, t_thor := 24124, t_funnyThing := 24124, t_consultant := 24127, t_avengers := 24150, t_item47 := 24150, t_darkWorld := 24162, t_ironMan3 := 24156, t_allHailTheKing := 24170, t_winterSoldier := 24174, t_gotg := 24175, t_gotg2 := 24178, t_daredevilS1 := 24182, t_jessicaJonesS1 := 24183, t_ageOfUltron := 24186, t_antMan := 24187, t_daredevilS2 := 24191, t_daredevilS3 := 24228, t_lukeCageS1 := 24193, t_ironFistS1 := 24195, t_defenders := 24197, t_civilWar := 24198, t_blackWidow := 24197, t_blackPanther := 24198, t_homecoming := 24204, t_punisherS1 := 24203, t_doctorStrange := 24205, t_ragnarok := 24210, t_antManWasp := 24222, t_infinityWar := 24222, t_snap := 24287, t_endgame := 24288, t_unSnap := 24347, t_wandaVision := 24288, t_shangChi := 24292, t_fatws := 24294, t_farFromHome := 24296, t_eternals := 24298, t_noWayHome := 24298, t_multiverseOfMadness := 24299, t_hawkeye := 24300, t_moonKnight := 24303, t_wakandaForever := 24306, t_echo := 24305, t_sheHulk := 24307, t_msMarvel := 24310, t_loveAndThunder := 24310, t_ironheart := 24312, t_holidaySpecial := 24312, t_quantumania := 24324, t_gotg3 := 24317, t_secretInvasion := 24312, t_agathaAllAlong := 24324, t_theMarvels := 24347, t_wonderMan := 24318, t_bornAgainS1Prologue := 24312, t_bornAgainS1 := 24324, t_braveNewWorld := 24323, t_sternsCapture := 24131, t_bornAgainS2 := 24330, t_punisherOneLastKill := 24331, t_thunderbolts := 24333, t_visionQuest := 24342, t_brandNewDay := 24346, t_doomsday := 24347, t_lokiS1 := 24150, t_lokiS2 := 24294, t_whatIfS1 := 24289, t_deadpoolWolverine := 24294, t_fantasticFourFirstSteps := 23575, t_yourFriendlyNeighborhoodSpiderMan := 24196, t_marvelZombies := 24282, t_werewolfByNight := 24310, t_steveStays1948 := 23377, t_oldSteveBench := 24286, t_loki2012Escape := 24149, t_loki2012BranchPruned := 24150, b_tony := 23645, b_peter := 24020, b_wanda := 23874, b_monica := 23820, b_aaronDavis := 23812, b_thor1500 := 6301, b_thor595 := 7141, b_billyKaplan := 24132, b_billyHex := 24168, c_antonDefection := 23568, c_decathlon := 24201, c_kingpinSuit := 0, c_blipTerm := 0, blip := 60, branch := branchMap_3 }

def repairedFacts : List Fact := [.Year .avengers 2012, .Offset .winterSoldier .avengers 24, .Year .ironMan 2010, .Year .ironMan2 2010, .Year .incredibleHulk 2010, .Year .captainMarvel 1995, .Range .homecoming 24201 24204, .Year .civilWar 2016, .Year .ragnarok 2017, .Year .darkWorld 2013, .Year .infinityWar 2018, .Year .endgame 2023, .Year .wandaVision 2023, .Range .hawkeye 24300 24300, .Range .echo 24305 24305, .Year .ironheart 2025, .Year .wakandaForever 2025, .Year .agathaAllAlong 2026, .Year .secretInvasion 2025, .Year .brandNewDay 2028, .Year .doomsday 2028, .Year .thunderbolts 2027, .Range .fatws 24292 24295, .Range .farFromHome 24294 24297, .Range .noWayHome 24298 24300, .Range .braveNewWorld 24323 24328, .Range .bornAgainS1 24322 24327, .Year .quantumania 2026, .Offset .ironMan2 .ironMan 6, .Offset .ironMan3 .avengers 6, .OffsetConst .ironMan3 24000 156, .Offset .infinityWar .avengers 72, .Offset .infinityWar .civilWar 24, .Offset .civilWar .ageOfUltron 12, .Offset .ragnarok .darkWorld 48, .Offset .ragnarok .ageOfUltron 24, .Offset .antManWasp .civilWar 24, .Offset .unSnap .snap 60, .Range .wandaVision 24286 24288, .Offset .fatws .endgame 6, .Offset .farFromHome .endgame 8, .Offset .hawkeye .endgame 12, .Offset .echo .hawkeye 5, .Offset .ironheart .wakandaForever 6, .Offset .agathaAllAlong .wandaVision 36, .Offset .secretInvasion .captainMarvel 360, .Before .secretInvasion .theMarvels, .Offset .bornAgainS2 .bornAgainS1 6, .Offset .brandNewDay .noWayHome 48, .Offset .visionQuest .agathaAllAlong 18, .Offset .doomsday .thunderbolts 14, .Before .brandNewDay .doomsday, .Year .buckyFall 1944, .Born .tony 23645, .At .howardMariaDeath 23904, .Age .tony .howardMariaDeath 21 false, .Claim .antonDefection 23557 23568, .Claim .decathlon 24201 24201, .Born .aaronDavis 23812, .Born .wanda 23874, .Born .thor1500 6301, .Born .thor595 7141, .Born .peter 24020, .Age .peter .civilWar 14 false, .Age .peter .homecoming 15 false, .Age .billyHex .wandaVision 10 false, .Age .billyKaplan .wandaVision 13 false, .Age .billyKaplan .agathaAllAlong 16 false, .Age .monica .captainMarvel 11 false, .Offset .braveNewWorld .sternsCapture 192, .Offset .sternsCapture .incredibleHulk 0, .Range .braveNewWorld 24323 24323, .Year .daredevilS3 2018, .Offset .bornAgainS1Prologue .daredevilS3 84, .Offset .bornAgainS1 .bornAgainS1Prologue 12, .SplitAt .earth616 .loki2012Branch .avengers, .OnBranch .loki2012Escape .loki2012Branch, .Pruned .loki2012BranchPruned, .OnBranch .loki2012BranchPruned .loki2012Branch, .SplitAt .earth616 .steveBranch .avengers, .OnBranch .steveStays1948 .steveBranch, .OnBranch .oldSteveBench .earth616]

end Mcu
