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
deriving DecidableEq, Repr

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
  b_tony : Int
  b_peter : Int
  b_wanda : Int
  b_monica : Int
  b_aaronDavis : Int
  b_thor1500 : Int
  b_thor595 : Int
  b_billyKaplan : Int
  b_billyHex : Int
  c_antonDefection : Int
  c_decathlon : Int
  c_kingpinSuit : Int
  c_blipTerm : Int
  blip : Int
deriving DecidableEq, Repr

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
  | OffsetConst (a : Event) (c : Int) (k : Int)
  | Before (a b : Event)
  | Born (p : Person) (t : Int)
  | Blip (k : Int)
  | Same (a b : Person)
  | Age (p : Person) (e : Event) (n : Int) (blipped : Bool)
deriving DecidableEq, Repr

def Fact.holds (m : Model) : Fact → Prop
  | .At e t => m.time e = t
  | .Year e y => 12 * y < m.time e ∧ m.time e ≤ 12 * y + 12
  | .Range e lo hi => lo ≤ m.time e ∧ m.time e ≤ hi
  | .Claim c lo hi => lo ≤ m.claim c ∧ m.claim c ≤ hi
  | .Offset a b k => m.time a - m.time b = k
  | .OffsetConst a c k => m.time a = c + k
  | .Before a b => m.time a < m.time b
  | .Born p t => m.birth p = t
  | .Blip k => m.blip = k
  | .Same a b => m.birth a = m.birth b
  | .Age p e n blipped => let d := m.time e - m.birth p - (if blipped then m.blip else 0); 12 * n ≤ d ∧ d ≤ 12 * n + 11

def Consistent (fs : List Fact) : Prop :=
  ∃ m : Model, m.blip = 60 ∧ ∀ f ∈ fs, f.holds m

end Mcu
