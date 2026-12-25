import Lean.Elab.Tactic.Omega
import Lean.Elab.Tactic.Decide

namespace Mcu

abbrev Month := Int

def month (y m : Int) : Month := 12 * y + m

inductive Universe where
  | branch
  | earth10005
  | earth616
  | earth828
  | earth86445
  | tvA
  | undated616
  | zombiesBranch
deriving DecidableEq, Repr

inductive Event where
  | eyesOfWakanda1
  | eyesOfWakanda2
  | eyesOfWakanda3
  | eyesOfWakanda4
  | firstAvenger
  | buckyFall
  | agentCarter
  | howardMariaDeath
  | captainMarvel
  | ironMan
  | ironMan2
  | incredibleHulk
  | thor
  | funnyThing
  | consultant
  | avengers
  | item47
  | darkWorld
  | ironMan3
  | allHailTheKing
  | winterSoldier
  | gotg
  | gotg2
  | daredevilS1
  | jessicaJonesS1
  | ageOfUltron
  | antMan
  | daredevilS2
  | daredevilS3
  | lukeCageS1
  | ironFistS1
  | defenders
  | civilWar
  | blackWidow
  | blackPanther
  | homecoming
  | punisherS1
  | doctorStrange
  | ragnarok
  | antManWasp
  | infinityWar
  | snap
  | endgame
  | unSnap
  | wandaVision
  | shangChi
  | fatws
  | farFromHome
  | eternals
  | noWayHome
  | multiverseOfMadness
  | hawkeye
  | moonKnight
  | wakandaForever
  | echo
  | sheHulk
  | msMarvel
  | loveAndThunder
  | ironheart
  | holidaySpecial
  | quantumania
  | gotg3
  | secretInvasion
  | agathaAllAlong
  | theMarvels
  | wonderMan
  | bornAgainS1Prologue
  | bornAgainS1
  | braveNewWorld
  | sternsCapture
  | bornAgainS2
  | punisherOneLastKill
  | thunderbolts
  | visionQuest
  | brandNewDay
  | doomsday
  | lokiS1
  | lokiS2
  | whatIfS1
  | deadpoolWolverine
  | fantasticFourFirstSteps
  | yourFriendlyNeighborhoodSpiderMan
  | marvelZombies
  | werewolfByNight
  | steveStays1948
  | oldSteveBench
  | loki2012Escape
  | loki2012BranchPruned
deriving DecidableEq, Repr

def Event.universe : Event → Universe
  | .eyesOfWakanda1 => .earth616
  | .eyesOfWakanda2 => .earth616
  | .eyesOfWakanda3 => .earth616
  | .eyesOfWakanda4 => .earth616
  | .firstAvenger => .earth616
  | .buckyFall => .earth616
  | .agentCarter => .earth616
  | .howardMariaDeath => .earth616
  | .captainMarvel => .earth616
  | .ironMan => .earth616
  | .ironMan2 => .earth616
  | .incredibleHulk => .earth616
  | .thor => .earth616
  | .funnyThing => .earth616
  | .consultant => .earth616
  | .avengers => .earth616
  | .item47 => .earth616
  | .darkWorld => .earth616
  | .ironMan3 => .earth616
  | .allHailTheKing => .earth616
  | .winterSoldier => .earth616
  | .gotg => .earth616
  | .gotg2 => .earth616
  | .daredevilS1 => .earth616
  | .jessicaJonesS1 => .earth616
  | .ageOfUltron => .earth616
  | .antMan => .earth616
  | .daredevilS2 => .earth616
  | .daredevilS3 => .earth616
  | .lukeCageS1 => .earth616
  | .ironFistS1 => .earth616
  | .defenders => .earth616
  | .civilWar => .earth616
  | .blackWidow => .earth616
  | .blackPanther => .earth616
  | .homecoming => .earth616
  | .punisherS1 => .earth616
  | .doctorStrange => .earth616
  | .ragnarok => .earth616
  | .antManWasp => .earth616
  | .infinityWar => .earth616
  | .snap => .earth616
  | .endgame => .earth616
  | .unSnap => .earth616
  | .wandaVision => .earth616
  | .shangChi => .earth616
  | .fatws => .earth616
  | .farFromHome => .earth616
  | .eternals => .earth616
  | .noWayHome => .earth616
  | .multiverseOfMadness => .earth616
  | .hawkeye => .earth616
  | .moonKnight => .earth616
  | .wakandaForever => .earth616
  | .echo => .earth616
  | .sheHulk => .earth616
  | .msMarvel => .earth616
  | .loveAndThunder => .earth616
  | .ironheart => .earth616
  | .holidaySpecial => .earth616
  | .quantumania => .earth616
  | .gotg3 => .earth616
  | .secretInvasion => .earth616
  | .agathaAllAlong => .earth616
  | .theMarvels => .earth616
  | .wonderMan => .earth616
  | .bornAgainS1Prologue => .earth616
  | .bornAgainS1 => .earth616
  | .braveNewWorld => .earth616
  | .sternsCapture => .earth616
  | .bornAgainS2 => .earth616
  | .punisherOneLastKill => .earth616
  | .thunderbolts => .earth616
  | .visionQuest => .earth616
  | .brandNewDay => .earth616
  | .doomsday => .earth616
  | .lokiS1 => .tvA
  | .lokiS2 => .tvA
  | .whatIfS1 => .branch
  | .deadpoolWolverine => .earth10005
  | .fantasticFourFirstSteps => .earth828
  | .yourFriendlyNeighborhoodSpiderMan => .earth86445
  | .marvelZombies => .zombiesBranch
  | .werewolfByNight => .undated616
  | .steveStays1948 => .earth616
  | .oldSteveBench => .earth616
  | .loki2012Escape => .branch
  | .loki2012BranchPruned => .branch

inductive Branch where
  | earth616
  | steveBranch
  | loki2012Branch
  | tvA
  | void
deriving DecidableEq, Repr

def branchCode : Branch → Int
  | .earth616 => 0
  | .steveBranch => 1
  | .loki2012Branch => 2
  | .tvA => 3
  | .void => 4

def Event.pruned : Event → Bool
  | .eyesOfWakanda1 => false
  | .eyesOfWakanda2 => false
  | .eyesOfWakanda3 => false
  | .eyesOfWakanda4 => false
  | .firstAvenger => false
  | .buckyFall => false
  | .agentCarter => false
  | .howardMariaDeath => false
  | .captainMarvel => false
  | .ironMan => false
  | .ironMan2 => false
  | .incredibleHulk => false
  | .thor => false
  | .funnyThing => false
  | .consultant => false
  | .avengers => false
  | .item47 => false
  | .darkWorld => false
  | .ironMan3 => false
  | .allHailTheKing => false
  | .winterSoldier => false
  | .gotg => false
  | .gotg2 => false
  | .daredevilS1 => false
  | .jessicaJonesS1 => false
  | .ageOfUltron => false
  | .antMan => false
  | .daredevilS2 => false
  | .daredevilS3 => false
  | .lukeCageS1 => false
  | .ironFistS1 => false
  | .defenders => false
  | .civilWar => false
  | .blackWidow => false
  | .blackPanther => false
  | .homecoming => false
  | .punisherS1 => false
  | .doctorStrange => false
  | .ragnarok => false
  | .antManWasp => false
  | .infinityWar => false
  | .snap => false
  | .endgame => false
  | .unSnap => false
  | .wandaVision => false
  | .shangChi => false
  | .fatws => false
  | .farFromHome => false
  | .eternals => false
  | .noWayHome => false
  | .multiverseOfMadness => false
  | .hawkeye => false
  | .moonKnight => false
  | .wakandaForever => false
  | .echo => false
  | .sheHulk => false
  | .msMarvel => false
  | .loveAndThunder => false
  | .ironheart => false
  | .holidaySpecial => false
  | .quantumania => false
  | .gotg3 => false
  | .secretInvasion => false
  | .agathaAllAlong => false
  | .theMarvels => false
  | .wonderMan => false
  | .bornAgainS1Prologue => false
  | .bornAgainS1 => false
  | .braveNewWorld => false
  | .sternsCapture => false
  | .bornAgainS2 => false
  | .punisherOneLastKill => false
  | .thunderbolts => false
  | .visionQuest => false
  | .brandNewDay => false
  | .doomsday => false
  | .lokiS1 => false
  | .lokiS2 => false
  | .whatIfS1 => false
  | .deadpoolWolverine => false
  | .fantasticFourFirstSteps => false
  | .yourFriendlyNeighborhoodSpiderMan => false
  | .marvelZombies => false
  | .werewolfByNight => false
  | .steveStays1948 => false
  | .oldSteveBench => false
  | .loki2012Escape => false
  | .loki2012BranchPruned => true

def canonicalMonth : Event → Month
  | .eyesOfWakanda1 => -15119
  | .eyesOfWakanda2 => -14399
  | .eyesOfWakanda3 => 16801
  | .eyesOfWakanda4 => 22753
  | .firstAvenger => 23334
  | .buckyFall => 23334
  | .agentCarter => 23358
  | .howardMariaDeath => 23904
  | .captainMarvel => 23947
  | .ironMan => 24100
  | .ironMan2 => 24124
  | .incredibleHulk => 24124
  | .thor => 24124
  | .funnyThing => 24124
  | .consultant => 24127
  | .avengers => 24149
  | .item47 => 24150
  | .darkWorld => 24166
  | .ironMan3 => 24168
  | .allHailTheKing => 24170
  | .winterSoldier => 24172
  | .gotg => 24175
  | .gotg2 => 24178
  | .daredevilS1 => 24182
  | .jessicaJonesS1 => 24183
  | .ageOfUltron => 24184
  | .antMan => 24187
  | .daredevilS2 => 24191
  | .daredevilS3 => 24226
  | .lukeCageS1 => 24193
  | .ironFistS1 => 24195
  | .defenders => 24197
  | .civilWar => 24196
  | .blackWidow => 24197
  | .blackPanther => 24198
  | .homecoming => 24202
  | .punisherS1 => 24203
  | .doctorStrange => 24205
  | .ragnarok => 24214
  | .antManWasp => 24220
  | .infinityWar => 24221
  | .snap => 24221
  | .endgame => 24286
  | .unSnap => 24286
  | .wandaVision => 24287
  | .shangChi => 24292
  | .fatws => 24293
  | .farFromHome => 24295
  | .eternals => 24298
  | .noWayHome => 24299
  | .multiverseOfMadness => 24299
  | .hawkeye => 24300
  | .moonKnight => 24303
  | .wakandaForever => 24304
  | .echo => 24305
  | .sheHulk => 24307
  | .msMarvel => 24310
  | .loveAndThunder => 24310
  | .ironheart => 24310
  | .holidaySpecial => 24312
  | .quantumania => 24315
  | .gotg3 => 24317
  | .secretInvasion => 24318
  | .agathaAllAlong => 24322
  | .theMarvels => 24323
  | .wonderMan => 24318
  | .bornAgainS1Prologue => 24312
  | .bornAgainS1 => 24325
  | .braveNewWorld => 24326
  | .sternsCapture => 24124
  | .bornAgainS2 => 24331
  | .punisherOneLastKill => 24331
  | .thunderbolts => 24332
  | .visionQuest => 24341
  | .brandNewDay => 24347
  | .doomsday => 24348
  | .lokiS1 => 24150
  | .lokiS2 => 24294
  | .whatIfS1 => 24289
  | .deadpoolWolverine => 24294
  | .fantasticFourFirstSteps => 23575
  | .yourFriendlyNeighborhoodSpiderMan => 24196
  | .marvelZombies => 24282
  | .werewolfByNight => 24310
  | .steveStays1948 => 23377
  | .oldSteveBench => 24286
  | .loki2012Escape => 24149
  | .loki2012BranchPruned => 24150

inductive Person where
  | tony
  | peter
  | wanda
  | monica
  | aaronDavis
  | thor1500
  | thor595
  | billyKaplan
  | billyHex
  | steve
  | loki
  | gamora
deriving DecidableEq, Repr

inductive Claim where
  | antonDefection
  | decathlon
  | kingpinSuit
  | blipTerm
deriving DecidableEq, Repr

structure Model where
  t_eyesOfWakanda1 : Int
  t_eyesOfWakanda2 : Int
  t_eyesOfWakanda3 : Int
  t_eyesOfWakanda4 : Int
  t_firstAvenger : Int
  t_buckyFall : Int
  t_agentCarter : Int
  t_howardMariaDeath : Int
  t_captainMarvel : Int
  t_ironMan : Int
  t_ironMan2 : Int
  t_incredibleHulk : Int
  t_thor : Int
  t_funnyThing : Int
  t_consultant : Int
  t_avengers : Int
  t_item47 : Int
  t_darkWorld : Int
  t_ironMan3 : Int
  t_allHailTheKing : Int
  t_winterSoldier : Int
  t_gotg : Int
  t_gotg2 : Int
  t_daredevilS1 : Int
  t_jessicaJonesS1 : Int
  t_ageOfUltron : Int
  t_antMan : Int
  t_daredevilS2 : Int
  t_daredevilS3 : Int
  t_lukeCageS1 : Int
  t_ironFistS1 : Int
  t_defenders : Int
  t_civilWar : Int
  t_blackWidow : Int
  t_blackPanther : Int
  t_homecoming : Int
  t_punisherS1 : Int
  t_doctorStrange : Int
  t_ragnarok : Int
  t_antManWasp : Int
  t_infinityWar : Int
  t_snap : Int
  t_endgame : Int
  t_unSnap : Int
  t_wandaVision : Int
  t_shangChi : Int
  t_fatws : Int
  t_farFromHome : Int
  t_eternals : Int
  t_noWayHome : Int
  t_multiverseOfMadness : Int
  t_hawkeye : Int
  t_moonKnight : Int
  t_wakandaForever : Int
  t_echo : Int
  t_sheHulk : Int
  t_msMarvel : Int
  t_loveAndThunder : Int
  t_ironheart : Int
  t_holidaySpecial : Int
  t_quantumania : Int
  t_gotg3 : Int
  t_secretInvasion : Int
  t_agathaAllAlong : Int
  t_theMarvels : Int
  t_wonderMan : Int
  t_bornAgainS1Prologue : Int
  t_bornAgainS1 : Int
  t_braveNewWorld : Int
  t_sternsCapture : Int
  t_bornAgainS2 : Int
  t_punisherOneLastKill : Int
  t_thunderbolts : Int
  t_visionQuest : Int
  t_brandNewDay : Int
  t_doomsday : Int
  t_lokiS1 : Int
  t_lokiS2 : Int
  t_whatIfS1 : Int
  t_deadpoolWolverine : Int
  t_fantasticFourFirstSteps : Int
  t_yourFriendlyNeighborhoodSpiderMan : Int
  t_marvelZombies : Int
  t_werewolfByNight : Int
  t_steveStays1948 : Int
  t_oldSteveBench : Int
  t_loki2012Escape : Int
  t_loki2012BranchPruned : Int
  b_tony : Int
  b_peter : Int
  b_wanda : Int
  b_monica : Int
  b_aaronDavis : Int
  b_thor1500 : Int
  b_thor595 : Int
  b_billyKaplan : Int
  b_billyHex : Int
  b_steve : Int
  b_loki : Int
  b_gamora : Int
  d_tony : Int
  d_peter : Int
  d_wanda : Int
  d_monica : Int
  d_aaronDavis : Int
  d_thor1500 : Int
  d_thor595 : Int
  d_billyKaplan : Int
  d_billyHex : Int
  d_steve : Int
  d_loki : Int
  d_gamora : Int
  c_antonDefection : Int
  c_decathlon : Int
  c_kingpinSuit : Int
  c_blipTerm : Int
  blip : Int
  branch : Event → Int

def Model.time (m : Model) : Event → Int
  | .eyesOfWakanda1 => m.t_eyesOfWakanda1
  | .eyesOfWakanda2 => m.t_eyesOfWakanda2
  | .eyesOfWakanda3 => m.t_eyesOfWakanda3
  | .eyesOfWakanda4 => m.t_eyesOfWakanda4
  | .firstAvenger => m.t_firstAvenger
  | .buckyFall => m.t_buckyFall
  | .agentCarter => m.t_agentCarter
  | .howardMariaDeath => m.t_howardMariaDeath
  | .captainMarvel => m.t_captainMarvel
  | .ironMan => m.t_ironMan
  | .ironMan2 => m.t_ironMan2
  | .incredibleHulk => m.t_incredibleHulk
  | .thor => m.t_thor
  | .funnyThing => m.t_funnyThing
  | .consultant => m.t_consultant
  | .avengers => m.t_avengers
  | .item47 => m.t_item47
  | .darkWorld => m.t_darkWorld
  | .ironMan3 => m.t_ironMan3
  | .allHailTheKing => m.t_allHailTheKing
  | .winterSoldier => m.t_winterSoldier
  | .gotg => m.t_gotg
  | .gotg2 => m.t_gotg2
  | .daredevilS1 => m.t_daredevilS1
  | .jessicaJonesS1 => m.t_jessicaJonesS1
  | .ageOfUltron => m.t_ageOfUltron
  | .antMan => m.t_antMan
  | .daredevilS2 => m.t_daredevilS2
  | .daredevilS3 => m.t_daredevilS3
  | .lukeCageS1 => m.t_lukeCageS1
  | .ironFistS1 => m.t_ironFistS1
  | .defenders => m.t_defenders
  | .civilWar => m.t_civilWar
  | .blackWidow => m.t_blackWidow
  | .blackPanther => m.t_blackPanther
  | .homecoming => m.t_homecoming
  | .punisherS1 => m.t_punisherS1
  | .doctorStrange => m.t_doctorStrange
  | .ragnarok => m.t_ragnarok
  | .antManWasp => m.t_antManWasp
  | .infinityWar => m.t_infinityWar
  | .snap => m.t_snap
  | .endgame => m.t_endgame
  | .unSnap => m.t_unSnap
  | .wandaVision => m.t_wandaVision
  | .shangChi => m.t_shangChi
  | .fatws => m.t_fatws
  | .farFromHome => m.t_farFromHome
  | .eternals => m.t_eternals
  | .noWayHome => m.t_noWayHome
  | .multiverseOfMadness => m.t_multiverseOfMadness
  | .hawkeye => m.t_hawkeye
  | .moonKnight => m.t_moonKnight
  | .wakandaForever => m.t_wakandaForever
  | .echo => m.t_echo
  | .sheHulk => m.t_sheHulk
  | .msMarvel => m.t_msMarvel
  | .loveAndThunder => m.t_loveAndThunder
  | .ironheart => m.t_ironheart
  | .holidaySpecial => m.t_holidaySpecial
  | .quantumania => m.t_quantumania
  | .gotg3 => m.t_gotg3
  | .secretInvasion => m.t_secretInvasion
  | .agathaAllAlong => m.t_agathaAllAlong
  | .theMarvels => m.t_theMarvels
  | .wonderMan => m.t_wonderMan
  | .bornAgainS1Prologue => m.t_bornAgainS1Prologue
  | .bornAgainS1 => m.t_bornAgainS1
  | .braveNewWorld => m.t_braveNewWorld
  | .sternsCapture => m.t_sternsCapture
  | .bornAgainS2 => m.t_bornAgainS2
  | .punisherOneLastKill => m.t_punisherOneLastKill
  | .thunderbolts => m.t_thunderbolts
  | .visionQuest => m.t_visionQuest
  | .brandNewDay => m.t_brandNewDay
  | .doomsday => m.t_doomsday
  | .lokiS1 => m.t_lokiS1
  | .lokiS2 => m.t_lokiS2
  | .whatIfS1 => m.t_whatIfS1
  | .deadpoolWolverine => m.t_deadpoolWolverine
  | .fantasticFourFirstSteps => m.t_fantasticFourFirstSteps
  | .yourFriendlyNeighborhoodSpiderMan => m.t_yourFriendlyNeighborhoodSpiderMan
  | .marvelZombies => m.t_marvelZombies
  | .werewolfByNight => m.t_werewolfByNight
  | .steveStays1948 => m.t_steveStays1948
  | .oldSteveBench => m.t_oldSteveBench
  | .loki2012Escape => m.t_loki2012Escape
  | .loki2012BranchPruned => m.t_loki2012BranchPruned

def Model.birth (m : Model) : Person → Int
  | .tony => m.b_tony
  | .peter => m.b_peter
  | .wanda => m.b_wanda
  | .monica => m.b_monica
  | .aaronDavis => m.b_aaronDavis
  | .thor1500 => m.b_thor1500
  | .thor595 => m.b_thor595
  | .billyKaplan => m.b_billyKaplan
  | .billyHex => m.b_billyHex
  | .steve => m.b_steve
  | .loki => m.b_loki
  | .gamora => m.b_gamora

def Model.death (m : Model) : Person → Int
  | .tony => m.d_tony
  | .peter => m.d_peter
  | .wanda => m.d_wanda
  | .monica => m.d_monica
  | .aaronDavis => m.d_aaronDavis
  | .thor1500 => m.d_thor1500
  | .thor595 => m.d_thor595
  | .billyKaplan => m.d_billyKaplan
  | .billyHex => m.d_billyHex
  | .steve => m.d_steve
  | .loki => m.d_loki
  | .gamora => m.d_gamora

def Model.claim (m : Model) : Claim → Int
  | .antonDefection => m.c_antonDefection
  | .decathlon => m.c_decathlon
  | .kingpinSuit => m.c_kingpinSuit
  | .blipTerm => m.c_blipTerm

inductive Fact where
  | At (e : Event) (t : Int)
  | Year (e : Event) (y : Int)
  | Range (e : Event) (lo hi : Int)
  | Claim (c : Claim) (lo hi : Int)
  | Offset (a b : Event) (k : Int)
  | Within (a b : Event) (lo hi : Int)
  | OffsetConst (a : Event) (c : Int) (k : Int)
  | Before (a b : Event)
  | Born (p : Person) (t : Int)
  | Blip (k : Int)
  | Same (a b : Person)
  | Age (p : Person) (e : Event) (n : Int) (blipped : Bool)
  | SplitAt (parent child : Branch) (e : Event)
  | OnBranch (e : Event) (b : Branch)
  | SameBranch (a b : Event)
  | Pruned (e : Event)
  | Dies (p : Person) (e : Event)
  | Alive (p : Person) (e : Event)
  | UniqueActive (p : Person) (anchor other : Event)
  | AllowDuplicate (p : Person) (e : Event)
  | Frozen (p : Person) (e : Event)
  | Causes (a b : Event)
deriving DecidableEq, Repr

def Fact.holds (m : Model) : Fact → Prop
  | .At e t => m.time e = t
  | .Year e y => 12 * y < m.time e ∧ m.time e ≤ 12 * y + 12
  | .Range e lo hi => lo ≤ m.time e ∧ m.time e ≤ hi
  | .Claim c lo hi => lo ≤ m.claim c ∧ m.claim c ≤ hi
  | .Offset a b k => m.time a - m.time b = k
  | .Within a b lo hi => lo ≤ m.time a - m.time b ∧ m.time a - m.time b ≤ hi
  | .OffsetConst a c k => m.time a = c + k
  | .Before a b => m.time a < m.time b
  | .Born p t => m.birth p = t
  | .Blip k => m.blip = k
  | .Same a b => m.birth a = m.birth b
  | .Age p e n blipped => let d := m.time e - m.birth p - (if blipped then m.blip else 0); 12 * n ≤ d ∧ d ≤ 12 * n + 11
  | .SplitAt parent child e => parent ≠ child ∧ m.branch e = branchCode parent
  | .OnBranch e b => m.branch e = branchCode b
  | .SameBranch a b => m.branch a = m.branch b
  | .Pruned e => decide (Event.pruned e = true)
  | .Dies p e => m.death p = m.time e
  | .Alive p e => m.birth p ≤ m.time e ∧ m.time e < m.death p
  | .UniqueActive p anchor other =>
      m.branch anchor = m.branch other ∧
      m.birth p ≤ m.time anchor ∧ m.time anchor < m.death p ∧
      m.birth p ≤ m.time other ∧ m.time other < m.death p
  | .AllowDuplicate _ _ => True
  | .Frozen p e => m.birth p ≤ m.time e ∧ m.time e < m.death p
  | .Causes a b => m.time a < m.time b

def Consistent (fs : List Fact) : Prop :=
  ∃ m : Model, m.blip = 60 ∧ ∀ f ∈ fs, f.holds m

end Mcu
