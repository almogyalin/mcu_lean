import Mcu.Events

namespace Mcu

def background : List Fact := [(Fact.Blip (60))]

def facts : List (String × Fact) := [
  ("A_avengers", (Fact.Year .avengers (2012))),
  ("A_winterSoldier", (Fact.Offset .winterSoldier .avengers (24))),
  ("A_ironMan_2008", (Fact.Year .ironMan (2008))),
  ("A_ironMan_2010", (Fact.Year .ironMan (2010))),
  ("A_ironMan2_2010", (Fact.Year .ironMan2 (2010))),
  ("A_ironMan2_2011", (Fact.Year .ironMan2 (2011))),
  ("A_hulk_2010", (Fact.Year .incredibleHulk (2010))),
  ("A_captainMarvel", (Fact.Year .captainMarvel (1995))),
  ("A_homecoming", (Fact.Range .homecoming (24201) (24204))),
  ("A_civilWar", (Fact.Year .civilWar (2016))),
  ("A_ragnarok", (Fact.Year .ragnarok (2017))),
  ("A_darkWorld", (Fact.Year .darkWorld (2013))),
  ("A_ironMan3", (Fact.Range .ironMan3 (24168) (24169))),
  ("A_infinityWar", (Fact.Year .infinityWar (2018))),
  ("A_endgame", (Fact.Year .endgame (2023))),
  ("A_wandaVision", (Fact.Year .wandaVision (2023))),
  ("A_hawkeye", (Fact.Range .hawkeye (24300) (24300))),
  ("A_echo", (Fact.Range .echo (24305) (24305))),
  ("A_ironheart", (Fact.Year .ironheart (2025))),
  ("A_wakandaForever", (Fact.Year .wakandaForever (2025))),
  ("A_agatha", (Fact.Year .agathaAllAlong (2026))),
  ("A_secretInvasion_2026", (Fact.Year .secretInvasion (2026))),
  ("A_secretInvasion_2025", (Fact.Year .secretInvasion (2025))),
  ("A_brandNewDay", (Fact.Year .brandNewDay (2028))),
  ("A_doomsday", (Fact.Year .doomsday (2028))),
  ("A_thunderbolts", (Fact.Year .thunderbolts (2027))),
  ("A_fatws", (Fact.Range .fatws (24292) (24295))),
  ("A_farFromHome", (Fact.Range .farFromHome (24294) (24297))),
  ("A_noWayHome", (Fact.Range .noWayHome (24298) (24300))),
  ("A_braveNewWorld", (Fact.Range .braveNewWorld (24323) (24328))),
  ("A_bornAgainS1", (Fact.Range .bornAgainS1 (24322) (24327))),
  ("A_quantumania", (Fact.Year .quantumania (2026))),
  ("C_homecoming8", (Fact.Offset .homecoming .avengers (96))),
  ("C_ironMan2_6mo", (Fact.Offset .ironMan2 .ironMan (6))),
  ("C_ironMan3_6mo", (Fact.Offset .ironMan3 .avengers (6))),
  ("C_ironMan3_13yr", (Fact.OffsetConst .ironMan3 (24000) (156))),
  ("C_civilWar8IronMan", (Fact.Offset .civilWar .ironMan (96))),
  ("C_infinityWar6NY", (Fact.Offset .infinityWar .avengers (72))),
  ("C_infinityWar2CW", (Fact.Offset .infinityWar .civilWar (24))),
  ("C_civilWar1AoU", (Fact.Offset .civilWar .ageOfUltron (12))),
  ("C_ragnarok4DW", (Fact.Offset .ragnarok .darkWorld (48))),
  ("C_ragnarok2AoU", (Fact.Offset .ragnarok .ageOfUltron (24))),
  ("C_antManWasp2CW", (Fact.Offset .antManWasp .civilWar (24))),
  ("C_blip5years", (Fact.Within .unSnap .snap (54) (72))),
  ("A_snapInfinityWar", (Fact.Offset .snap .infinityWar (0))),
  ("A_blipEndEndgame", (Fact.Offset .unSnap .endgame (0))),
  ("C_wandaVision3weeks", (Fact.Range .wandaVision (24286) (24288))),
  ("C_fatws6mo", (Fact.Offset .fatws .endgame (6))),
  ("C_farFromHome8mo", (Fact.Offset .farFromHome .endgame (8))),
  ("C_hawkeye1yr", (Fact.Offset .hawkeye .endgame (12))),
  ("C_echo5mo", (Fact.Offset .echo .hawkeye (5))),
  ("C_ironheart6mo", (Fact.Offset .ironheart .wakandaForever (6))),
  ("C_agatha3yr", (Fact.Offset .agathaAllAlong .wandaVision (36))),
  ("C_secretInvasion30yr", (Fact.Offset .secretInvasion .captainMarvel (360))),
  ("C_marvelsAfterSI", (Fact.Before .secretInvasion .theMarvels)),
  ("C_bornAgain2_6mo", (Fact.Offset .bornAgainS2 .bornAgainS1 (6))),
  ("C_braveNewWorld2yr", (Fact.Offset .braveNewWorld .fatws (24))),
  ("C_brandNewDay4yr", (Fact.Offset .brandNewDay .noWayHome (48))),
  ("C_visionQuest18mo", (Fact.Offset .visionQuest .agathaAllAlong (18))),
  ("C_doomsday14mo", (Fact.Offset .doomsday .thunderbolts (14))),
  ("C_doomsdayAfterBND", (Fact.Before .brandNewDay .doomsday)),
  ("R_bucky1944", (Fact.Year .buckyFall (1944))),
  ("R_bucky1945", (Fact.Year .buckyFall (1945))),
  ("R_tonyBirth", (Fact.Born .tony (23645))),
  ("R_starkDeath", (Fact.At .howardMariaDeath (23904))),
  ("R_tony21AtDeath", (Fact.Age .tony .howardMariaDeath 21 false)),
  ("R_tony21Takeover", (Fact.Age .tony .ironMan 21 false)),
  ("R_anton1963", (Fact.Claim .antonDefection (23557) (23568))),
  ("R_anton1966", (Fact.Claim .antonDefection (23602) (23602))),
  ("R_decathlonSept", (Fact.Claim .decathlon (24201) (24201))),
  ("R_decathlonOct", (Fact.Claim .decathlon (24202) (24202))),
  ("R_hulkEmail2008", (Fact.Year .incredibleHulk (2008))),
  ("R_hulkOrders2007", (Fact.Year .incredibleHulk (2007))),
  ("R_aaronDOB", (Fact.Born .aaronDavis (23812))),
  ("R_aaronAge33", (Fact.Age .aaronDavis .homecoming 33 false)),
  ("R_wanda1989", (Fact.Born .wanda (23874))),
  ("R_wanda1988", (Fact.Born .wanda (23862))),
  ("R_thor1500", (Fact.Born .thor1500 (6301))),
  ("R_thor595", (Fact.Born .thor595 (7141))),
  ("R_thor1500eq", (Fact.Same .thor1500 .thor595)),
  ("P_peterBirth", (Fact.Born .peter (24020))),
  ("P_age14CW", (Fact.Age .peter .civilWar 14 false)),
  ("P_age15HC", (Fact.Age .peter .homecoming 15 false)),
  ("P_age16FFH", (Fact.Age .peter .farFromHome 16 true)),
  ("P_age17NWH", (Fact.Age .peter .noWayHome 17 true)),
  ("B_billyHexAge10", (Fact.Age .billyHex .wandaVision 10 false)),
  ("B_billyKaplanAge13", (Fact.Age .billyKaplan .wandaVision 13 false)),
  ("B_billyKaplanAge16", (Fact.Age .billyKaplan .agathaAllAlong 16 false)),
  ("M_monicaAge11", (Fact.Age .monica .captainMarvel 11 false)),
  ("K25_sterns16yr", (Fact.Offset .braveNewWorld .sternsCapture (192))),
  ("K25_captureAtHulk", (Fact.Offset .sternsCapture .incredibleHulk (0))),
  ("K25_furyBigWeek2012", (Fact.Year .sternsCapture (2012))),
  ("K25_rossElectionNov2026", (Fact.Range .braveNewWorld (24323) (24323))),
  ("K26_daredevilS3_2018", (Fact.Year .daredevilS3 (2018))),
  ("K26_bornAgainPrologue7yr", (Fact.Offset .bornAgainS1Prologue .daredevilS3 (84))),
  ("K26_bornAgainPrologue1yr", (Fact.Offset .bornAgainS1 .bornAgainS1Prologue (12))),
  ("B_lokiSplit", (Fact.SplitAt .earth616 .loki2012Branch .avengers)),
  ("B_lokiEscape", (Fact.OnBranch .loki2012Escape .loki2012Branch)),
  ("B_lokiPruneEvent", (Fact.Pruned .loki2012BranchPruned)),
  ("B_lokiPruneBranch", (Fact.OnBranch .loki2012BranchPruned .loki2012Branch)),
  ("B_steveSplit", (Fact.SplitAt .earth616 .steveBranch .avengers)),
  ("B_steveOnBranch", (Fact.OnBranch .steveStays1948 .steveBranch)),
  ("B_oldSteveOn616", (Fact.OnBranch .oldSteveBench .earth616)),
  ("B_sameSteve", (Fact.SameBranch .steveStays1948 .oldSteveBench)),
  ("E_steveBorn", (Fact.Born .steve (23023))),
  ("E_lokiBorn", (Fact.Born .loki (-11579))),
  ("E_steveOnBench2023", (Fact.Alive .steve .oldSteveBench)),
  ("E_steveStayed1948", (Fact.Alive .steve .steveStays1948)),
  ("E_steveOnly616Bench", (Fact.UniqueActive .steve .oldSteveBench .steveStays1948)),
  ("E_lokiEscapes2012", (Fact.Alive .loki .loki2012Escape)),
  ("E_lokiOnly616Avengers", (Fact.UniqueActive .loki .avengers .loki2012Escape)),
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
  | .avengers => 2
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
  | .loki2012Escape => 2
  | .loki2012BranchPruned => 0

def branchMap_4 : Event → Int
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
  | .loki2012Escape => 2
  | .loki2012BranchPruned => 0

def branchMap_5 : Event → Int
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
  | .loki2012Escape => 2
  | .loki2012BranchPruned => 2

def canonicalModel : Model := { t_eyesOfWakanda1 := -15119, t_eyesOfWakanda2 := -14399, t_eyesOfWakanda3 := 16801, t_eyesOfWakanda4 := 22753, t_firstAvenger := 23334, t_buckyFall := 23340, t_agentCarter := 23358, t_howardMariaDeath := 23904, t_captainMarvel := 23952, t_ironMan := 24132, t_ironMan2 := 24138, t_incredibleHulk := 24131, t_thor := 24124, t_funnyThing := 24124, t_consultant := 24127, t_avengers := 24156, t_item47 := 24150, t_darkWorld := 24168, t_ironMan3 := 24162, t_allHailTheKing := 24170, t_winterSoldier := 24180, t_gotg := 24175, t_gotg2 := 24178, t_daredevilS1 := 24182, t_jessicaJonesS1 := 24183, t_ageOfUltron := 24192, t_antMan := 24187, t_daredevilS2 := 24191, t_daredevilS3 := 24228, t_lukeCageS1 := 24193, t_ironFistS1 := 24195, t_defenders := 24197, t_civilWar := 24204, t_blackWidow := 24197, t_blackPanther := 24198, t_homecoming := 24219, t_punisherS1 := 24203, t_doctorStrange := 24205, t_ragnarok := 24216, t_antManWasp := 24228, t_infinityWar := 24228, t_snap := 24228, t_endgame := 24288, t_unSnap := 24288, t_wandaVision := 24288, t_shangChi := 24292, t_fatws := 24294, t_farFromHome := 24296, t_eternals := 24298, t_noWayHome := 24298, t_multiverseOfMadness := 24299, t_hawkeye := 24300, t_moonKnight := 24303, t_wakandaForever := 24306, t_echo := 24305, t_sheHulk := 24307, t_msMarvel := 24310, t_loveAndThunder := 24310, t_ironheart := 24312, t_holidaySpecial := 24312, t_quantumania := 24324, t_gotg3 := 24317, t_secretInvasion := 24312, t_agathaAllAlong := 24324, t_theMarvels := 24347, t_wonderMan := 24318, t_bornAgainS1Prologue := 24312, t_bornAgainS1 := 24324, t_braveNewWorld := 24323, t_sternsCapture := 24131, t_bornAgainS2 := 24330, t_punisherOneLastKill := 24331, t_thunderbolts := 24333, t_visionQuest := 24342, t_brandNewDay := 24346, t_doomsday := 24347, t_lokiS1 := 24150, t_lokiS2 := 24294, t_whatIfS1 := 24289, t_deadpoolWolverine := 24294, t_fantasticFourFirstSteps := 23575, t_yourFriendlyNeighborhoodSpiderMan := 24196, t_marvelZombies := 24282, t_werewolfByNight := 24310, t_steveStays1948 := 24346, t_oldSteveBench := 24346, t_loki2012Escape := 24346, t_loki2012BranchPruned := 24150, b_tony_earth616 := 23645, b_tony_steveBranch := 24347, b_tony_loki2012Branch := 24347, b_tony_tvA := 24347, b_tony_void := 24347, b_peter_earth616 := 24034, b_peter_steveBranch := 24347, b_peter_loki2012Branch := 24347, b_peter_tvA := 24347, b_peter_void := 24347, b_wanda_earth616 := 23874, b_wanda_steveBranch := 24347, b_wanda_loki2012Branch := 24347, b_wanda_tvA := 24347, b_wanda_void := 24347, b_monica_earth616 := 23820, b_monica_steveBranch := 24347, b_monica_loki2012Branch := 24347, b_monica_tvA := 24347, b_monica_void := 24347, b_aaronDavis_earth616 := 23812, b_aaronDavis_steveBranch := 24347, b_aaronDavis_loki2012Branch := 24347, b_aaronDavis_tvA := 24347, b_aaronDavis_void := 24347, b_thor1500_earth616 := 6301, b_thor1500_steveBranch := 24347, b_thor1500_loki2012Branch := 24347, b_thor1500_tvA := 24347, b_thor1500_void := 24347, b_thor595_earth616 := 7141, b_thor595_steveBranch := 24347, b_thor595_loki2012Branch := 24347, b_thor595_tvA := 24347, b_thor595_void := 24347, b_billyKaplan_earth616 := 24132, b_billyKaplan_steveBranch := 24347, b_billyKaplan_loki2012Branch := 24347, b_billyKaplan_tvA := 24347, b_billyKaplan_void := 24347, b_billyHex_earth616 := 24168, b_billyHex_steveBranch := 24347, b_billyHex_loki2012Branch := 24347, b_billyHex_tvA := 24347, b_billyHex_void := 24347, b_steve_earth616 := 23023, b_steve_steveBranch := 24346, b_steve_loki2012Branch := 24347, b_steve_tvA := 24347, b_steve_void := 24347, b_loki_earth616 := -11579, b_loki_steveBranch := 24347, b_loki_loki2012Branch := 24346, b_loki_tvA := 24347, b_loki_void := 24347, b_gamora_earth616 := 24347, b_gamora_steveBranch := 24347, b_gamora_loki2012Branch := 24347, b_gamora_tvA := 24347, b_gamora_void := 24347, d_tony_earth616 := 24347, d_tony_steveBranch := 24347, d_tony_loki2012Branch := 24347, d_tony_tvA := 24347, d_tony_void := 24347, d_peter_earth616 := 24347, d_peter_steveBranch := 24347, d_peter_loki2012Branch := 24347, d_peter_tvA := 24347, d_peter_void := 24347, d_wanda_earth616 := 24347, d_wanda_steveBranch := 24347, d_wanda_loki2012Branch := 24347, d_wanda_tvA := 24347, d_wanda_void := 24347, d_monica_earth616 := 24347, d_monica_steveBranch := 24347, d_monica_loki2012Branch := 24347, d_monica_tvA := 24347, d_monica_void := 24347, d_aaronDavis_earth616 := 24347, d_aaronDavis_steveBranch := 24347, d_aaronDavis_loki2012Branch := 24347, d_aaronDavis_tvA := 24347, d_aaronDavis_void := 24347, d_thor1500_earth616 := 24347, d_thor1500_steveBranch := 24347, d_thor1500_loki2012Branch := 24347, d_thor1500_tvA := 24347, d_thor1500_void := 24347, d_thor595_earth616 := 24347, d_thor595_steveBranch := 24347, d_thor595_loki2012Branch := 24347, d_thor595_tvA := 24347, d_thor595_void := 24347, d_billyKaplan_earth616 := 24347, d_billyKaplan_steveBranch := 24347, d_billyKaplan_loki2012Branch := 24347, d_billyKaplan_tvA := 24347, d_billyKaplan_void := 24347, d_billyHex_earth616 := 24347, d_billyHex_steveBranch := 24347, d_billyHex_loki2012Branch := 24347, d_billyHex_tvA := 24347, d_billyHex_void := 24347, d_steve_earth616 := 24347, d_steve_steveBranch := 24347, d_steve_loki2012Branch := 24347, d_steve_tvA := 24347, d_steve_void := 24347, d_loki_earth616 := 24347, d_loki_steveBranch := 24347, d_loki_loki2012Branch := 24347, d_loki_tvA := 24347, d_loki_void := 24347, d_gamora_earth616 := 24347, d_gamora_steveBranch := 24347, d_gamora_loki2012Branch := 24347, d_gamora_tvA := 24347, d_gamora_void := 24347, c_antonDefection := 23568, c_decathlon := 24201, c_kingpinSuit := 0, c_blipTerm := 0, blip := 60, branch := branchMap_5 }

def repairedFacts : List Fact := [(Fact.Year .avengers (2012)), (Fact.Offset .winterSoldier .avengers (24)), (Fact.Year .ironMan (2010)), (Fact.Year .ironMan2 (2011)), (Fact.Year .incredibleHulk (2010)), (Fact.Year .captainMarvel (1995)), (Fact.Year .civilWar (2016)), (Fact.Year .ragnarok (2017)), (Fact.Year .darkWorld (2013)), (Fact.Year .infinityWar (2018)), (Fact.Year .endgame (2023)), (Fact.Year .wandaVision (2023)), (Fact.Range .hawkeye (24300) (24300)), (Fact.Range .echo (24305) (24305)), (Fact.Year .ironheart (2025)), (Fact.Year .wakandaForever (2025)), (Fact.Year .agathaAllAlong (2026)), (Fact.Year .secretInvasion (2025)), (Fact.Year .brandNewDay (2028)), (Fact.Year .doomsday (2028)), (Fact.Year .thunderbolts (2027)), (Fact.Range .fatws (24292) (24295)), (Fact.Range .farFromHome (24294) (24297)), (Fact.Range .noWayHome (24298) (24300)), (Fact.Range .braveNewWorld (24323) (24328)), (Fact.Range .bornAgainS1 (24322) (24327)), (Fact.Year .quantumania (2026)), (Fact.Offset .ironMan2 .ironMan (6)), (Fact.Offset .ironMan3 .avengers (6)), (Fact.Offset .infinityWar .avengers (72)), (Fact.Offset .infinityWar .civilWar (24)), (Fact.Offset .civilWar .ageOfUltron (12)), (Fact.Offset .ragnarok .darkWorld (48)), (Fact.Offset .ragnarok .ageOfUltron (24)), (Fact.Offset .antManWasp .civilWar (24)), (Fact.Within .unSnap .snap (54) (72)), (Fact.Offset .snap .infinityWar (0)), (Fact.Offset .unSnap .endgame (0)), (Fact.Range .wandaVision (24286) (24288)), (Fact.Offset .fatws .endgame (6)), (Fact.Offset .farFromHome .endgame (8)), (Fact.Offset .hawkeye .endgame (12)), (Fact.Offset .echo .hawkeye (5)), (Fact.Offset .ironheart .wakandaForever (6)), (Fact.Offset .agathaAllAlong .wandaVision (36)), (Fact.Offset .secretInvasion .captainMarvel (360)), (Fact.Before .secretInvasion .theMarvels), (Fact.Offset .bornAgainS2 .bornAgainS1 (6)), (Fact.Offset .brandNewDay .noWayHome (48)), (Fact.Offset .visionQuest .agathaAllAlong (18)), (Fact.Offset .doomsday .thunderbolts (14)), (Fact.Before .brandNewDay .doomsday), (Fact.Year .buckyFall (1944)), (Fact.Born .tony (23645)), (Fact.At .howardMariaDeath (23904)), (Fact.Age .tony .howardMariaDeath 21 false), (Fact.Claim .antonDefection (23557) (23568)), (Fact.Claim .decathlon (24201) (24201)), (Fact.Born .aaronDavis (23812)), (Fact.Age .aaronDavis .homecoming 33 false), (Fact.Born .wanda (23874)), (Fact.Born .thor1500 (6301)), (Fact.Born .thor595 (7141)), (Fact.Age .peter .civilWar 14 false), (Fact.Age .peter .homecoming 15 false), (Fact.Age .peter .farFromHome 16 true), (Fact.Age .peter .noWayHome 17 true), (Fact.Age .billyHex .wandaVision 10 false), (Fact.Age .billyKaplan .wandaVision 13 false), (Fact.Age .billyKaplan .agathaAllAlong 16 false), (Fact.Age .monica .captainMarvel 11 false), (Fact.Offset .braveNewWorld .sternsCapture (192)), (Fact.Offset .sternsCapture .incredibleHulk (0)), (Fact.Range .braveNewWorld (24323) (24323)), (Fact.Year .daredevilS3 (2018)), (Fact.Offset .bornAgainS1Prologue .daredevilS3 (84)), (Fact.Offset .bornAgainS1 .bornAgainS1Prologue (12)), (Fact.SplitAt .earth616 .loki2012Branch .avengers), (Fact.OnBranch .loki2012Escape .loki2012Branch), (Fact.Pruned .loki2012BranchPruned), (Fact.OnBranch .loki2012BranchPruned .loki2012Branch), (Fact.SplitAt .earth616 .steveBranch .avengers), (Fact.OnBranch .steveStays1948 .steveBranch), (Fact.SameBranch .steveStays1948 .oldSteveBench), (Fact.Born .steve (23023)), (Fact.Born .loki (-11579)), (Fact.Alive .steve .oldSteveBench), (Fact.Alive .steve .steveStays1948), (Fact.UniqueActive .steve .oldSteveBench .steveStays1948), (Fact.Alive .loki .loki2012Escape)]

end Mcu
