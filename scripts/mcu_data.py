"""Single source of truth for the MCU formalisation.

All dates are represented as integer months: month(y, m) = 12*y + m, m in 1..12.
Facts are translated into difference constraints of the form

    x_i - x_j <= c

over variables for every event time, every person's birth month, the Blip
aging-suspension constant, and a few "claim" variables representing competing
on-screen statements.  A negative cycle in the constraint graph is exactly an
inconsistency; Bellman-Ford yields an exact integer witness when satisfiable.
"""

from __future__ import annotations

from collections import defaultdict


def month(y: int, m: int = 1) -> int:
    assert 1 <= m <= 12
    return 12 * y + m


def ym(t: int) -> str:
    y, m = divmod(t, 12)
    return f"{y}-{m:02d}"


# name -> (canonical month, universe, description, source)
EVENTS = {
    "eyesOfWakanda1": (month(-1260), "earth616", "Eyes of Wakanda ep. 1, Bronze Age Crete", "Wikipedia MCU timeline"),
    "eyesOfWakanda2": (month(-1200), "earth616", "Eyes of Wakanda ep. 2, Trojan War", "Wikipedia MCU timeline"),
    "eyesOfWakanda3": (month(1400), "earth616", "Eyes of Wakanda ep. 3, Ming China", "Wikipedia MCU timeline"),
    "eyesOfWakanda4": (month(1896), "earth616", "Eyes of Wakanda ep. 4, Ethiopia", "Wikipedia MCU timeline"),
    "firstAvenger": (month(1944, 6), "earth616", "Captain America: The First Avenger", "Official Timeline (2023): June 1943 - March 1945"),
    "buckyFall": (month(1944, 6), "earth616", "Bucky Barnes falls from the train in the Alps", "Smithsonian exhibit vs Arnim Zola"),
    "agentCarter": (month(1946, 6), "earth616", "Agent Carter one-shot / series", "Official Timeline (2023): 1946"),
    "howardMariaDeath": (month(1991, 12), "earth616", "Assassination of Howard and Maria Stark", "Civil War (2016); Dec 16, 1991"),
    "captainMarvel": (month(1995, 7), "earth616", "Captain Marvel", "Official Timeline (2023): Summer 1995"),
    "ironMan": (month(2008, 4), "earth616", "Iron Man / 'I am Iron Man'", "Official Timeline (2023): Early-Spring 2008"),
    "ironMan2": (month(2010, 4), "earth616", "Iron Man 2", "Official Timeline (2023): Spring 2010"),
    "incredibleHulk": (month(2010, 4), "earth616", "The Incredible Hulk", "Official Timeline (2023): Spring 2010"),
    "thor": (month(2010, 4), "earth616", "Thor", "Official Timeline (2023): Spring 2010"),
    "funnyThing": (month(2010, 4), "earth616", "One-Shot: A Funny Thing Happened on the Way to Thor's Hammer", "Official Timeline (2023): 2010"),
    "consultant": (month(2010, 7), "earth616", "One-Shot: The Consultant", "Official Timeline (2023): Summer 2010"),
    "avengers": (month(2012, 5), "earth616", "The Avengers / Battle of New York", "Official Timeline (2023): Spring 2012; Endgame"),
    "item47": (month(2012, 6), "earth616", "One-Shot: Item 47", "Official Timeline (2023): Spring 2012"),
    "darkWorld": (month(2013, 10), "earth616", "Thor: The Dark World", "Official Timeline (2023): Fall 2013; Endgame"),
    "ironMan3": (month(2013, 12), "earth616", "Iron Man 3", "Official Timeline (2023): Dec 22-25, 2013 - Early 2014"),
    "allHailTheKing": (month(2014, 2), "earth616", "One-Shot: All Hail the King", "Official Timeline (2023): Early 2014"),
    "winterSoldier": (month(2014, 4), "earth616", "Captain America: The Winter Soldier", "Official Timeline (2023): Spring 2014"),
    "gotg": (month(2014, 7), "earth616", "Guardians of the Galaxy", "Official Timeline (2023): Summer 2014; title card"),
    "gotg2": (month(2014, 10), "earth616", "Guardians of the Galaxy Vol. 2", "Official Timeline (2023): Fall 2014; title card"),
    "daredevilS1": (month(2015, 2), "earth616", "Daredevil S1", "Disney+ timeline (2024)"),
    "jessicaJonesS1": (month(2015, 3), "earth616", "Jessica Jones S1", "Disney+ timeline (2024)"),
    "ageOfUltron": (month(2015, 4), "earth616", "Avengers: Age of Ultron", "Official Timeline (2023): Spring 2015"),
    "antMan": (month(2015, 7), "earth616", "Ant-Man", "Official Timeline (2023): Summer 2015"),
    "daredevilS2": (month(2015, 11), "earth616", "Daredevil S2", "Disney+ timeline (2024)"),
    "daredevilS3": (month(2018, 10), "earth616", "Daredevil S3", "Disney+ timeline (2024); ScreenRant"),
    "lukeCageS1": (month(2016, 1), "earth616", "Luke Cage S1", "Disney+ timeline (2024)"),
    "ironFistS1": (month(2016, 3), "earth616", "Iron Fist S1", "Disney+ timeline (2024)"),
    "defenders": (month(2016, 5), "earth616", "The Defenders", "Disney+ timeline (2024)"),
    "civilWar": (month(2016, 4), "earth616", "Captain America: Civil War", "Official Timeline (2023): Spring 2016"),
    "blackWidow": (month(2016, 5), "earth616", "Black Widow", "Official Timeline (2023): Spring-Summer 2016"),
    "blackPanther": (month(2016, 6), "earth616", "Black Panther", "Official Timeline (2023): Summer 2016"),
    "homecoming": (month(2016, 10), "earth616", "Spider-Man: Homecoming", "Official Timeline (2023): Fall 2016"),
    "punisherS1": (month(2016, 11), "earth616", "The Punisher S1", "Disney+ timeline (2024)"),
    "doctorStrange": (month(2017, 1), "earth616", "Doctor Strange", "Official Timeline (2023): Fall 2016 - 2017"),
    "ragnarok": (month(2017, 10), "earth616", "Thor: Ragnarok", "Official Timeline (2023): Fall 2017"),
    "antManWasp": (month(2018, 4), "earth616", "Ant-Man and the Wasp", "Official Timeline (2023): Spring 2018"),
    "infinityWar": (month(2018, 5), "earth616", "Avengers: Infinity War", "Official Timeline (2023): Spring 2018"),
    "snap": (month(2018, 5), "earth616", "Thanos' Snap / the Blip begins", "Avengers: Infinity War"),
    "endgame": (month(2023, 10), "earth616", "Avengers: Endgame (final battle)", "Official Timeline (2023): Fall 2023"),
    "unSnap": (month(2023, 10), "earth616", "Hulk reverses the Snap / the Blip ends", "Avengers: Endgame"),
    "wandaVision": (month(2023, 11), "earth616", "WandaVision", "Official Timeline (2023): Fall 2023, 3 weeks after Endgame"),
    "shangChi": (month(2024, 4), "earth616", "Shang-Chi and the Legend of the Ten Rings", "Official Timeline (2023): Spring 2024"),
    "fatws": (month(2024, 5), "earth616", "The Falcon and the Winter Soldier", "Official Timeline (2023): Spring-Summer 2024"),
    "farFromHome": (month(2024, 7), "earth616", "Spider-Man: Far From Home", "Official Timeline (2023): Summer 2024"),
    "eternals": (month(2024, 10), "earth616", "Eternals", "Official Timeline (2023): Fall 2024"),
    "noWayHome": (month(2024, 11), "earth616", "Spider-Man: No Way Home", "Official Timeline (2023): Fall 2024"),
    "multiverseOfMadness": (month(2024, 11), "earth616", "Doctor Strange in the Multiverse of Madness", "Official Timeline (2023): Fall 2024"),
    "hawkeye": (month(2024, 12), "earth616", "Hawkeye", "Official Timeline (2023): December 2024"),
    "moonKnight": (month(2025, 3), "earth616", "Moon Knight", "Official Timeline (2023): Spring 2025"),
    "wakandaForever": (month(2025, 4), "earth616", "Black Panther: Wakanda Forever", "Disney+ timeline; Wikipedia 2025"),
    "echo": (month(2025, 5), "earth616", "Echo", "Wikipedia: May 2025, 5 months after Hawkeye"),
    "sheHulk": (month(2025, 7), "earth616", "She-Hulk: Attorney at Law", "Official Timeline (2023): Summer-Fall 2025"),
    "msMarvel": (month(2025, 10), "earth616", "Ms. Marvel", "Official Timeline (2023): Fall 2025"),
    "loveAndThunder": (month(2025, 10), "earth616", "Thor: Love and Thunder", "Official Timeline (2023): Fall 2025 (October)"),
    "ironheart": (month(2025, 10), "earth616", "Ironheart", "Wikipedia: late 2025, 6 months after Wakanda Forever"),
    "holidaySpecial": (month(2025, 12), "earth616", "The Guardians of the Galaxy Holiday Special", "Official Timeline (2023): December 2025"),
    "quantumania": (month(2026, 3), "earth616", "Ant-Man and the Wasp: Quantumania", "Wikipedia: 2026"),
    "gotg3": (month(2026, 5), "earth616", "Guardians of the Galaxy Vol. 3", "Wikipedia: 2026, after Holiday Special"),
    "secretInvasion": (month(2026, 6), "earth616", "Secret Invasion", "Wikipedia timeline diagram: 2026"),
    "agathaAllAlong": (month(2026, 10), "earth616", "Agatha All Along", "Wikipedia: 2026, 3 years after WandaVision"),
    "theMarvels": (month(2026, 11), "earth616", "The Marvels", "Wikipedia: 2026, after Secret Invasion"),
    "wonderMan": (month(2026, 6), "earth616", "Wonder Man", "Wikipedia: late 2025 - mid 2027"),
    "bornAgainS1Prologue": (month(2025, 12), "earth616", "Daredevil: Born Again S1 ep. 1 prologue", "Wikipedia: late 2025"),
    "bornAgainS1": (month(2027, 1), "earth616", "Daredevil: Born Again S1 eps. 2-9", "Wikipedia: late 2026 - early 2027"),
    "braveNewWorld": (month(2027, 2), "earth616", "Captain America: Brave New World", "Wikipedia: begins Nov 2026, mainly early 2027"),
    "sternsCapture": (month(2010, 4), "earth616", "Samuel Sterns taken into custody after the Harlem Abomination battle", "The Incredible Hulk; CBR"),
    "bornAgainS2": (month(2027, 7), "earth616", "Daredevil: Born Again S2", "Wikipedia: 6 months after S1"),
    "punisherOneLastKill": (month(2027, 7), "earth616", "The Punisher: One Last Kill", "Wikipedia: concurrent with Born Again S2"),
    "thunderbolts": (month(2027, 8), "earth616", "Thunderbolts*", "Wikipedia: later in 2027"),
    "visionQuest": (month(2028, 5), "earth616", "VisionQuest", "Wikipedia: ~18 months after Agatha All Along"),
    "brandNewDay": (month(2028, 11), "earth616", "Spider-Man: Brand New Day", "Wikipedia: 2028, 4 years after No Way Home"),
    "doomsday": (month(2028, 12), "earth616", "Avengers: Doomsday", "Wikipedia: 2028, 14 months after Thunderbolts*"),
    # Outside the Sacred Timeline
    "lokiS1": (month(2012, 6), "tvA", "Loki S1 (branches off from 2012 Endgame)", "Wikipedia: outside time, branches from 2012"),
    "lokiS2": (month(2024, 6), "tvA", "Loki S2", "Wikipedia: immediately after Loki S1"),
    "whatIfS1": (month(2024, 1), "branch", "What If...? S1", "Wikipedia: after Loki S1 finale"),
    "deadpoolWolverine": (month(2024, 6), "earth10005", "Deadpool & Wolverine", "Wikipedia: 2024, Earth-10005 and the Void"),
    "fantasticFourFirstSteps": (month(1964, 7), "earth828", "The Fantastic Four: First Steps", "Wikipedia: Earth-828, 1964"),
    "yourFriendlyNeighborhoodSpiderMan": (month(2016, 4), "earth86445", "Your Friendly Neighborhood Spider-Man S1", "Wikipedia: Earth-86445, around Civil War"),
    "marvelZombies": (month(2023, 6), "zombiesBranch", "Marvel Zombies S1", "Wikipedia: 2023, alternate reality"),
    "werewolfByNight": (month(2025, 10), "undated616", "Werewolf by Night", "No explicit date; Official Timeline: Fall 2025"),
    # Branch-identity / time-heist events (P0-B)
    "steveStays1948": (month(1948, 1), "earth616", "Steve Rogers stays in the past with Peggy Carter (directors' branch ruling)", "Avengers: Endgame; Russo brothers (EW / THR / Collider)"),
    "oldSteveBench": (month(2023, 10), "earth616", "Old Steve Rogers hands the shield to Sam Wilson on a bench in 2023", "Avengers: Endgame"),
    "loki2012Escape": (month(2012, 5), "branch", "2012 Loki escapes with the Tesseract, creating a divergent branch", "Avengers: Endgame; Loki S1E1; Marvel Event Report"),
    "loki2012BranchPruned": (month(2012, 6), "branch", "TVA prunes the 2012 Loki branch with a Reset Charge", "Loki S1E1; Marvel Event Report"),
}

BRANCHES = ["earth616", "steveBranch", "loki2012Branch", "tvA", "void"]

EVENT_BRANCH = {
    "steveStays1948": "steveBranch",
    "loki2012Escape": "loki2012Branch",
    "loki2012BranchPruned": "loki2012Branch",
    "lokiS1": "tvA",
    "lokiS2": "tvA",
}

PRUNED_EVENTS = {"loki2012BranchPruned"}

PERSONS = {
    "tony": (month(1970, 5), "Tony Stark (May 29, 1970)", "Wikipedia / MCU Wiki"),
    "peter": (month(2001, 8), "Peter Parker (August 10, 2001)", "Far From Home passport; Wikipedia"),
    "wanda": (month(1988, 6), "Wanda Maximoff (1988 or 1989)", "WandaVision: Jimmy Woo 1989 vs SWORD file 1988"),
    "monica": (month(1984, 6), "Monica Rambeau (11 in Summer 1995)", "Captain Marvel credits: 'Monica Rambeau (11 Years Old)'"),
    "aaronDavis": (month(1984, 4), "Aaron Davis (April 19, 1984)", "Homecoming Karen AI file"),
    "thor1500": (month(525, 1), "Thor, if 1500 years old in 2025", "Thor: Love and Thunder"),
    "thor595": (month(595, 1), "Thor, if an infant c. 595 CE", "Official Timeline redline (Miss Minutes)"),
    "billyKaplan": (month(2010, 6), "William 'Billy' Kaplan (13 at WandaVision, 16 in Agatha)", "Agatha All Along ep. 6"),
    "billyHex": (month(2013, 6), "Billy Maximoff (hex construct, age 10 in WandaVision)", "WandaVision: aged to 10 by the Hex"),
    "steve": (month(1918, 7), "Steve Rogers (July 4, 1918)", "Captain America: The First Avenger; MCU Wiki"),
    "loki": (month(-965, 1), "Loki Laufeyson (main-timeline identity, c. 965 BCE)", "Thor; MCU Wiki"),
    "gamora": (month(1978, 1), "Gamora (main-timeline identity)", "MCU Wiki; Infinity War / Guardians"),
}

CLAIM_VARS = ["antonDefection", "decathlon", "kingpinSuit", "blipTerm"]


def F(fid, kind, args, claim, source, known=None, tier="canonical", branch=False, scope="global", rule="data", source_kind="unspecified"):
    return {
        "id": fid,
        "kind": kind,
        "args": args,
        "claim": claim,
        "source": source,
        "known": known,
        "tier": tier,
        "branch": branch,
        "scope": scope,
        "rule": rule,
        "source_kind": source_kind,
    }


DERIVED_ISSUES = {
    "D01": ("Known (formally derived), cf. K06/press: Peter Parker's stated ages (16 in Far From Home, 17 in No Way Home) contradict his August 2001 birth and the 5-year Blip; in late 2024 he is biologically 18, not 16-17.",
            "https://screenrant.com/spiderman-far-home-plot-hole-marvel-timeline-problem/ ; https://comicbook.com/marvel/news/spider-man-far-from-home-ruins-mcu-timeline-again/"),
    "D02": ("Known (formally derived), cf. K20: Secret Invasion's own '30 years after Captain Marvel (1995)' clock lands in 2025, but Wikipedia's timeline chart and Disney+ order place it in 2026.",
            "https://www.radiotimes.com/tv/sci-fi/secret-invasion-captain-marvel-connection/ ; https://time.com/6289141/secret-invasion-captain-marvel-refresher/"),
    "D03": ("Known (formally derived), cf. K24: FATWS '+6mo', Far From Home '+8mo', and Brave New World '+2yr' pin Brave New World to ~April-July 2026, ~6 months before its official Nov 2026 opening.",
            "https://www.gamesradar.com/entertainment/marvel-movies/captain-america-brave-new-world-timeline-mcu/"),
    "D04": ("Known (formally derived), cf. K15: Iron Man 2's 'six months after Iron Man' cannot be reconciled simultaneously with Iron Man in 2008/2010 and Iron Man 2 in 2010/2011 across Wikipedia and the Official Timeline.",
            "https://screenrant.com/iron-man-2-mcu-retcon-captain-america-brave-new-world-factoid/ ; https://davidmdaut.com/2018/12/23/marvel-timeline-iron-man-2/"),
    "D05": ("Known (formally derived), cf. K24: Brave New World '2 years after Falcon and Winter Soldier' (2024-04..07 -> 2026-04..07) is incompatible with its canonical Nov 2026 - Apr 2027 window.",
            "https://www.gamesradar.com/entertainment/marvel-movies/captain-america-brave-new-world-timeline-mcu/ ; https://www.slashfilm.com/1441049/mcu-timeline-mistakes-that-marvel-studios-has-officially-acknowledged/"),
    "D06": ("Known (formally derived), cf. K17: Under the Russo branch ruling, Steve's 1948 life with Peggy lies on steveBranch while the 2023 shield hand-off lies on Earth-616; identifying the old Steve on the bench with the 1948 Steve forces steveBranch = Earth-616, contradicting the Ancient One / TVA rule that divergent branches are distinct. Writers Markus & McFeely instead reject the branch, positing two Steve Rogers in the main timeline.",
            "https://www.gamespot.com/articles/avengers-endgames-creators-dont-seem-to-agree-abou/1100-6466690/ ; https://collider.com/avengers-endgame-cap-timeline-explained-russo-brothers-answer/ ; https://comicbook.com/marvel/news/avengers-endgame-writers-always-two-captain-americas-steve-rogers-in-mcu-time-travel/"),
}

KNOWN_ISSUES = {
    "K01": "Bucky fell from the train: Smithsonian 1944 vs Zola 1945 (Official Timeline Redline Alert)",
    "K02": "Tony took over Stark Industries at 21 vs already 21 when parents died in 1991 (Redline Alert)",
    "K03": "Anton Vanko defected in 1963 (JARVIS) vs Oct 16, 1966 (newspaper) (Redline Alert)",
    "K04": "The Incredible Hulk: email 2008-06-12, Blonsky orders 2007, canonical 2010 (Redline Alert)",
    "K05": "Thor 'first came to Earth recently' vs Kingo/Selvig centuries (Redline Alert)",
    "K06": "Homecoming '8 years later' vs 4 years since Battle of New York (Redline Alert)",
    "K07": "Homecoming Academic Decathlon poster September vs October (Redline Alert)",
    "K08": "Homecoming Mark XLII on cargo plane after Iron Man 3 destroyed all suits (Redline Alert)",
    "K09": "Aaron Davis 'age 33' vs DOB 1984-04-19 (age 32 in Fall 2016) (Redline Alert)",
    "K10": "Thor tells Surtur Odin killed him 'half a million years ago' (Redline Alert)",
    "K11": "Thor is 1500 years old in Love and Thunder vs infant c. 595 CE (Redline Alert)",
    "K12": "Wanda/Pietro born 1989 (Jimmy Woo) vs 1988 (SWORD file) (Redline Alert)",
    "K13": "Mysterio knows designation Earth-616 before multiverse is public (Redline Alert)",
    "K14": "Iron Man 3 '13 years since NYE 1999' vs December 2013 placement (press/fan)",
    "K15": "Iron Man 2 'six months after Iron Man' vs Official Timeline 2023 (2008 -> 2010) (press/fan)",
    "K16": "Gamora 'last of her species' vs half her species survived (press/fan)",
    "K17": "Endgame time-travel branching rule vs old Steve Rogers appearing in the present (press/fan)",
    "K18": "Pym particles: atom-space compression vs Quantum Realm subatomic travel / mass (press/fan)",
    "K19": "Celestials' motives in Eternals vs Guardians / Ego (press/fan)",
    "K20": "Secret Invasion vs The Marvels Skrull-colony continuity snarl (press/fan)",
    "K21": "Kingpin white suit in Echo 2008 flashback vs Daredevil 2017 arc (press/fan)",
    "K22": "The Blip terminology anachronism in The Marvels (press/fan)",
    "K23": "Quantum Realm empty hellscape vs populated civilizations in Quantumania (press/fan)",
    "K24": "Canonical timeline placements (Official Timeline 2023 / Disney+ / Wikipedia)",
    "K25": "Brave New World: Samuel Sterns imprisoned '16 years' vs Incredible Hulk 2007/2008/2010 and Fury's Big Week 2012",
    "K26": "Daredevil: Born Again: prologue 7 years after Daredevil S3 (2018) -> late 2025; main story 2026-2027",
    "K27": "She-Hulk meta season finale crossed out in red ink / erased from Marvel's Official Timeline",
    "K28": "Thor's inconsistent age revisited in Infinity War / Official Timeline TVA deflection",
}

FACTS = [
    # --- Canonical anchor placements ---
    F("A_avengers", "Year", ["avengers", 2012], "The Avengers / Battle of New York in Spring 2012", "Official Timeline (2023); Endgame", "K24"),
    F("A_winterSoldier", "Offset", ["winterSoldier", "avengers", 24], "The Winter Soldier is two years after The Avengers", "Wikipedia: Phase Two /Film interview", "K24"),
    F("A_ironMan_2008", "Year", ["ironMan", 2008], "Iron Man in Early-Spring 2008", "Official Timeline (2023)", "K24"),
    F("A_ironMan_2010", "Year", ["ironMan", 2010], "Iron Man in 2010 (Wikipedia timeline diagram / First 10 Years)", "Wikipedia MCU timeline diagram", "K24"),
    F("A_ironMan2_2010", "Year", ["ironMan2", 2010], "Iron Man 2 in Spring 2010", "Official Timeline (2023)", "K24"),
    F("A_ironMan2_2011", "Year", ["ironMan2", 2011], "Iron Man 2 in 2011", "Wikipedia MCU timeline diagram", "K24"),
    F("A_hulk_2010", "Year", ["incredibleHulk", 2010], "The Incredible Hulk in Spring 2010", "Official Timeline (2023)", "K24"),
    F("A_captainMarvel", "Year", ["captainMarvel", 1995], "Captain Marvel in Summer 1995", "Official Timeline (2023)", "K24"),
    F("A_homecoming", "Range", ["homecoming", month(2016, 9), month(2016, 12)], "Homecoming in Fall 2016", "Official Timeline (2023)", "K24"),
    F("A_civilWar", "Year", ["civilWar", 2016], "Civil War in Spring 2016", "Official Timeline (2023)", "K24"),
    F("A_ragnarok", "Year", ["ragnarok", 2017], "Thor: Ragnarok in Fall 2017", "Official Timeline (2023)", "K24"),
    F("A_darkWorld", "Year", ["darkWorld", 2013], "Thor: The Dark World in Fall 2013", "Official Timeline (2023); Endgame", "K24"),
    F("A_ironMan3", "Range", ["ironMan3", month(2013, 12), month(2014, 1)], "Iron Man 3: Christmas 2013 into early 2014", "Official Timeline (2023)", "K24"),
    F("A_infinityWar", "Year", ["infinityWar", 2018], "Infinity War in Spring 2018", "Official Timeline (2023)", "K24"),
    F("A_endgame", "Year", ["endgame", 2023], "Endgame in Fall 2023", "Official Timeline (2023)", "K24"),
    F("A_wandaVision", "Year", ["wandaVision", 2023], "WandaVision in Fall 2023", "Official Timeline (2023)", "K24"),
    F("A_hawkeye", "Range", ["hawkeye", month(2024, 12), month(2024, 12)], "Hawkeye in December 2024", "Official Timeline (2023)", "K24"),
    F("A_echo", "Range", ["echo", month(2025, 5), month(2025, 5)], "Echo in May 2025", "Wikipedia: five months after Hawkeye", "K24"),
    F("A_ironheart", "Year", ["ironheart", 2025], "Ironheart in late 2025", "Wikipedia", "K24"),
    F("A_wakandaForever", "Year", ["wakandaForever", 2025], "Wakanda Forever in 2025", "Wikipedia / Disney+", "K24"),
    F("A_agatha", "Year", ["agathaAllAlong", 2026], "Agatha All Along in 2026", "Wikipedia", "K24"),
    F("A_secretInvasion_2026", "Year", ["secretInvasion", 2026], "Secret Invasion in 2026", "Wikipedia timeline diagram (2026)", "K24"),
    F("A_secretInvasion_2025", "Year", ["secretInvasion", 2025], "Secret Invasion in 2025 (press / 30-year clock)", "TIME / Radio Times / ScreenRant", "K20"),
    F("A_brandNewDay", "Year", ["brandNewDay", 2028], "Brand New Day in 2028", "Wikipedia", "K24"),
    F("A_doomsday", "Year", ["doomsday", 2028], "Avengers: Doomsday in 2028", "Wikipedia", "K24"),
    F("A_thunderbolts", "Year", ["thunderbolts", 2027], "Thunderbolts* in later 2027", "Wikipedia", "K24"),
    F("A_fatws", "Range", ["fatws", month(2024, 4), month(2024, 7)], "Falcon and Winter Soldier in Spring-Summer 2024", "Official Timeline (2023)", "K24"),
    F("A_farFromHome", "Range", ["farFromHome", month(2024, 6), month(2024, 9)], "Far From Home in Summer 2024", "Official Timeline (2023)", "K24"),
    F("A_noWayHome", "Range", ["noWayHome", month(2024, 10), month(2024, 12)], "No Way Home in late 2024", "Official Timeline (2023)", "K24"),
    F("A_braveNewWorld", "Range", ["braveNewWorld", month(2026, 11), month(2027, 4)], "Brave New World: begins Nov 2026, mainly early 2027", "Wikipedia", "K24"),
    F("A_bornAgainS1", "Range", ["bornAgainS1", month(2026, 10), month(2027, 3)], "Born Again S1 main story: late 2026 - early 2027", "Wikipedia", "K24"),
    F("A_quantumania", "Year", ["quantumania", 2026], "Quantumania in 2026", "Wikipedia", "K24"),

    # --- On-screen / official relative claims ---
    F("C_homecoming8", "Offset", ["homecoming", "avengers", 96], "Homecoming title card / Adrian Toomes: 8 years after Battle of New York", "Spider-Man: Homecoming; Official Timeline Redline Alert", "K06", "dialogue"),
    F("C_ironMan2_6mo", "Offset", ["ironMan2", "ironMan", 6], "Iron Man 2 is set six months after Iron Man", "Iron Man 2 title card & dialogue; Wikipedia Phase One", "K15", "dialogue"),
    F("C_ironMan3_6mo", "Offset", ["ironMan3", "avengers", 6], "Iron Man 3 is about six months after The Avengers", "Kevin Feige / /Film; Wikipedia Phase Two", "K14", "dialogue"),
    F("C_ironMan3_13yr", "OffsetConst", ["ironMan3", month(1999, 12), 156], "Iron Man 3: '13 years' since New Year's Eve 1999", "Iron Man 3 dialogue", "K14", "dialogue"),
    F("C_civilWar8IronMan", "Offset", ["civilWar", "ironMan", 96], "Civil War dialogue: eight years since Iron Man / Stark's beginnings", "Wikipedia: MCU timeline Overview; Age of Ultron", "K15", "dialogue"),
    F("C_infinityWar6NY", "Offset", ["infinityWar", "avengers", 72], "Tony in Infinity War: Thanos has been in his head for six years since New York", "Avengers: Infinity War; Wikipedia", "K24", "dialogue"),
    F("C_infinityWar2CW", "Offset", ["infinityWar", "civilWar", 24], "Infinity War is two years after Civil War", "Wikipedia (Russo brothers)", "K24", "dialogue"),
    F("C_civilWar1AoU", "Offset", ["civilWar", "ageOfUltron", 12], "Civil War begins a year after Age of Ultron", "Wikipedia (Russo brothers)", "K24", "dialogue"),
    F("C_ragnarok4DW", "Offset", ["ragnarok", "darkWorld", 48], "Ragnarok begins four years after The Dark World", "Wikipedia", "K24", "dialogue"),
    F("C_ragnarok2AoU", "Offset", ["ragnarok", "ageOfUltron", 24], "Ragnarok begins two years after Age of Ultron", "Wikipedia", "K24", "dialogue"),
    F("C_antManWasp2CW", "Offset", ["antManWasp", "civilWar", 24], "Ant-Man and the Wasp is two years after Civil War", "Wikipedia", "K24", "dialogue"),
    F("C_blip5years", "Within", ["unSnap", "snap", 54, 72], "The Blip lasts roughly five years", "Avengers: Endgame", "K24", "dialogue"),
    F("A_snapInfinityWar", "Offset", ["snap", "infinityWar", 0], "Thanos' Snap occurs in Avengers: Infinity War", "Avengers: Infinity War", "K24"),
    F("A_blipEndEndgame", "Offset", ["unSnap", "endgame", 0], "Hulk reverses the Snap in the Endgame final battle", "Avengers: Endgame", "K24"),
    F("C_wandaVision3weeks", "Range", ["wandaVision", month(2023, 10), month(2023, 12)], "WandaVision is three weeks after Endgame", "Wikipedia", "K24", "dialogue"),
    F("C_fatws6mo", "Offset", ["fatws", "endgame", 6], "Falcon and Winter Soldier is six months after Endgame", "Wikipedia", "K24", "dialogue"),
    F("C_farFromHome8mo", "Offset", ["farFromHome", "endgame", 8], "Far From Home begins eight months after Endgame", "Wikipedia", "K24", "dialogue"),
    F("C_hawkeye1yr", "Offset", ["hawkeye", "endgame", 12], "Hawkeye is one year after Endgame (during 2024 Christmas)", "Wikipedia", "K24", "dialogue"),
    F("C_echo5mo", "Offset", ["echo", "hawkeye", 5], "Echo is five months after Hawkeye, in May 2025", "Wikipedia", "K24", "dialogue"),
    F("C_ironheart6mo", "Offset", ["ironheart", "wakandaForever", 6], "Ironheart is six months after Wakanda Forever", "Wikipedia", "K24", "dialogue"),
    F("C_agatha3yr", "Offset", ["agathaAllAlong", "wandaVision", 36], "Agatha All Along is three years after WandaVision", "Wikipedia; Agatha All Along ep. 1 (Herb)", "K24", "dialogue"),
    F("C_secretInvasion30yr", "Offset", ["secretInvasion", "captainMarvel", 360], "Secret Invasion: 'It started 30 years ago' (Prescod, Gravik)", "Secret Invasion ep. 1; ScreenRant; TIME", "K20", "dialogue"),
    F("C_marvelsAfterSI", "Before", ["secretInvasion", "theMarvels"], "The Marvels is set after Secret Invasion", "Wikipedia", "K20", "dialogue"),
    F("C_bornAgain2_6mo", "Offset", ["bornAgainS2", "bornAgainS1", 6], "Born Again S2 is six months after S1", "Wikipedia", "K24", "dialogue"),
    F("C_braveNewWorld2yr", "Offset", ["braveNewWorld", "fatws", 24], "Brave New World begins two years after Falcon and Winter Soldier", "Wikipedia", "K24", "dialogue"),
    F("C_brandNewDay4yr", "Offset", ["brandNewDay", "noWayHome", 48], "Brand New Day is four years after No Way Home", "Wikipedia", "K24", "dialogue"),
    F("C_visionQuest18mo", "Offset", ["visionQuest", "agathaAllAlong", 18], "VisionQuest is ~18 months after Agatha All Along", "Wikipedia", "K24", "dialogue"),
    F("C_doomsday14mo", "Offset", ["doomsday", "thunderbolts", 14], "Doomsday is 14 months after the end of Thunderbolts*", "Wikipedia", "K24", "dialogue"),
    F("C_doomsdayAfterBND", "Before", ["brandNewDay", "doomsday"], "Doomsday is set after Spider-Man: Brand New Day", "Wikipedia", "K24", "dialogue"),

    # --- Officially acknowledged Redline Alerts / classic errors ---
    F("R_bucky1944", "Year", ["buckyFall", 1944], "Smithsonian exhibit: Bucky fell from the train in 1944", "Captain America: The Winter Soldier; Official Timeline Redline", "K01", "dialogue"),
    F("R_bucky1945", "Year", ["buckyFall", 1945], "Arnim Zola: Bucky was captured in 1945", "Captain America: The Winter Soldier; Official Timeline Redline", "K01", "dialogue"),
    F("R_tonyBirth", "Born", ["tony", month(1970, 5)], "Tony Stark born May 29, 1970", "Wikipedia / MCU Wiki", "K02"),
    F("R_starkDeath", "At", ["howardMariaDeath", month(1991, 12)], "Howard and Maria Stark assassinated Dec 16, 1991", "Civil War; Wikipedia", "K02", "dialogue"),
    F("R_tony21AtDeath", "Age", ["tony", "howardMariaDeath", 21, 0], "Tony Stark was 21 when his parents died (Iron Man 2 / Civil War)", "Iron Man 2; Civil War; Official Timeline Redline", "K02", "dialogue"),
    F("R_tony21Takeover", "Age", ["tony", "ironMan", 21, 0], "Iron Man sizzle reel: Tony took over Stark Industries at age 21", "Iron Man opening awards ceremony; Official Timeline Redline", "K02", "dialogue"),
    F("R_anton1963", "Claim", ["antonDefection", month(1963, 1), month(1963, 12)], "JARVIS: Anton Vanko defected in 1963", "Iron Man 2; Official Timeline Redline", "K03", "dialogue"),
    F("R_anton1966", "Claim", ["antonDefection", month(1966, 10), month(1966, 10)], "Newspaper: Anton Vanko defected Oct 16, 1966", "Iron Man 2; Official Timeline Redline", "K03", "prop"),
    F("R_decathlonSept", "Claim", ["decathlon", month(2016, 9), month(2016, 9)], "Academic Decathlon poster in Peter's bedroom: September", "Homecoming; Official Timeline Redline", "K07", "prop"),
    F("R_decathlonOct", "Claim", ["decathlon", month(2016, 10), month(2016, 10)], "Academic Decathlon poster at Midtown High: October", "Homecoming; Official Timeline Redline", "K07", "prop"),
    F("R_hulkEmail2008", "Year", ["incredibleHulk", 2008], "Banner's email to Dr. Sterns is dated June 12, 2008", "The Incredible Hulk; Official Timeline Redline", "K04", "prop"),
    F("R_hulkOrders2007", "Year", ["incredibleHulk", 2007], "Blonsky's military orders are dated 2007", "The Incredible Hulk; Official Timeline Redline", "K04", "prop"),
    F("R_aaronDOB", "Born", ["aaronDavis", month(1984, 4)], "Aaron Davis DOB April 19, 1984", "Homecoming Karen AI file; Official Timeline Redline", "K09", "prop"),
    F("R_aaronAge33", "Age", ["aaronDavis", "homecoming", 33, 0], "Karen AI: Aaron Davis, age 33", "Spider-Man: Homecoming; Official Timeline Redline", "K09", "dialogue"),
    F("R_wanda1989", "Born", ["wanda", month(1989, 6)], "Jimmy Woo briefing: Wanda and Pietro born in 1989", "WandaVision; Official Timeline Redline", "K12", "dialogue"),
    F("R_wanda1988", "Born", ["wanda", month(1988, 6)], "S.W.O.R.D. file: Wanda born in 1988", "WandaVision; Official Timeline Redline", "K12", "prop"),
    F("R_thor1500", "Born", ["thor1500", month(525, 1)], "Thor says he is 1500 years old in 2025", "Thor: Love and Thunder; Official Timeline Redline", "K11", "dialogue"),
    F("R_thor595", "Born", ["thor595", month(595, 1)], "Miss Minutes: Thor was a baby around 595 CE", "Official Timeline (2023) Redline Alert", "K11", "dialogue"),
    F("R_thor1500eq", "Same", ["thor1500", "thor595"], "The two Thor birth-year claims refer to the same Thor", "identity of referent", "K11"),

    # --- Peter Parker / Blip biological vs chronological age (structural) ---
    F("P_peterBirth", "Born", ["peter", month(2001, 8)], "Peter Parker born August 10, 2001", "Far From Home passport", "K24"),
    F("P_age14CW", "Age", ["peter", "civilWar", 14, 0], "Tony: recruited 'a 14-year-old kid' in Civil War", "Spider-Man: Homecoming", "K24", "dialogue"),
    F("P_age15HC", "Age", ["peter", "homecoming", 15, 0], "Peter: 'I'm 15' in Homecoming", "Spider-Man: Homecoming", "K24", "dialogue"),
    F("P_age16FFH", "Age", ["peter", "farFromHome", 16, 1], "Peter is stated as 16 in Far From Home (Wikipedia)", "Wikipedia: Peter Parker (MCU) age table", "D01", "dialogue"),
    F("P_age17NWH", "Age", ["peter", "noWayHome", 17, 1], "Peter is stated as 17 in No Way Home (Wikipedia)", "Wikipedia: Peter Parker (MCU) age table", "D01", "dialogue"),

    # --- Billy Maximoff / Billy Kaplan soul transfer (apparent age paradox) ---
    F("B_billyHexAge10", "Age", ["billyHex", "wandaVision", 10, 0], "Hex Billy is 10 at the end of WandaVision", "WandaVision ep. 5", "K24", "dialogue"),
    F("B_billyKaplanAge13", "Age", ["billyKaplan", "wandaVision", 13, 0], "William Kaplan is 13 on the day of the Westview Hex collapse", "Agatha All Along ep. 6", "K24", "dialogue"),
    F("B_billyKaplanAge16", "Age", ["billyKaplan", "agathaAllAlong", 16, 0], "Billy Kaplan is 16 in Agatha All Along (three years later)", "Agatha All Along ep. 1", "K24", "dialogue"),

    # --- Monica Rambeau (age consistency check) ---
    F("M_monicaAge11", "Age", ["monica", "captainMarvel", 11, 0], "Monica Rambeau is 11 in Captain Marvel (1995)", "Captain Marvel credits", "K24", "dialogue"),

    # --- Minor-character biographical details across shows ---
    F("K25_sterns16yr", "Offset", ["braveNewWorld", "sternsCapture", 192], "Samuel Sterns: Ross kept him locked up for 16 years", "Captain America: Brave New World; SlashFilm 1790956; CBR", "K25", "dialogue"),
    F("K25_captureAtHulk", "Offset", ["sternsCapture", "incredibleHulk", 0], "Sterns is captured immediately after the Abomination's Harlem rampage", "The Incredible Hulk; CBR", "K25"),
    F("K25_furyBigWeek2012", "Year", ["sternsCapture", 2012], "Fury's Big Week: Sterns in S.H.I.E.L.D. custody in 2012", "Fury's Big Week; CBR", "K25"),
    F("K25_rossElectionNov2026", "Range", ["braveNewWorld", month(2026, 11), month(2026, 11)], "Ross's presidential election / inauguration in November 2026", "MovieWeb; ScreenRant", "K25"),
    F("K26_daredevilS3_2018", "Year", ["daredevilS3", 2018], "Daredevil S3 takes place in 2018", "Disney+ timeline; ScreenRant", "K26"),
    F("K26_bornAgainPrologue7yr", "Offset", ["bornAgainS1Prologue", "daredevilS3", 84], "Born Again prologue is seven years after Daredevil S3", "MovieWeb; ScreenRant", "K26"),
    F("K26_bornAgainPrologue1yr", "Offset", ["bornAgainS1", "bornAgainS1Prologue", 12], "Born Again main story begins one year after its prologue", "MovieWeb; ScreenRant", "K26"),

    # --- P0-B: first-class branch identity / pruning (K17) ---
    F("B_lokiSplit", "SplitAt", ["earth616", "loki2012Branch", "avengers"], "2012 Loki stealing the Tesseract splits a new branch from Earth-616", "Avengers: Endgame; Loki S1E1; Marvel Event Report", "K17", "canonical", True),
    F("B_lokiEscape", "OnBranch", ["loki2012Escape", "loki2012Branch"], "2012 Loki's escape occurs on the divergent loki2012Branch", "Loki S1E1; Marvel Event Report", "K17", "canonical", True),
    F("B_lokiPruneEvent", "Pruned", ["loki2012BranchPruned"], "The TVA prunes the 2012 Loki branch with a Reset Charge", "Loki S1E1; Marvel Event Report", "K17", "canonical", True),
    F("B_lokiPruneBranch", "OnBranch", ["loki2012BranchPruned", "loki2012Branch"], "The Reset Charge occurs on the loki2012Branch", "Loki S1E1; Marvel Event Report", "K17", "canonical", True),
    F("B_steveSplit", "SplitAt", ["earth616", "steveBranch", "avengers"], "Russo ruling: Steve staying in the past creates steveBranch, distinct from Earth-616", "Russo brothers (EW / THR / Collider); GameSpot", "K17", "dialogue", True),
    F("B_steveOnBranch", "OnBranch", ["steveStays1948", "steveBranch"], "Steve's 1948 life with Peggy occurs on steveBranch", "Russo brothers (EW / THR / Collider)", "K17", "dialogue", True),
    F("B_oldSteveOn616", "OnBranch", ["oldSteveBench", "earth616"], "Old Steve hands the shield to Sam in the 2023 Earth-616 present", "Avengers: Endgame", "K17", "canonical", True),
    F("B_sameSteve", "SameBranch", ["steveStays1948", "oldSteveBench"], "The old Steve on the bench is the same Steve who stayed with Peggy", "Avengers: Endgame; Russo brothers (Collider)", "K17", "dialogue", True),

    # --- P1-A: existence / absence / dual-instance (K17) ---
    F("E_steveBorn", "Born", ["steve", month(1918, 7)], "Steve Rogers born July 4, 1918", "Captain America: The First Avenger; MCU Wiki", "K24"),
    F("E_lokiBorn", "Born", ["loki", month(-965, 1)], "Loki born c. 965 BCE (main-timeline identity)", "Thor; MCU Wiki", "K24"),
    F("E_steveOnBench2023", "Alive", ["steve", "oldSteveBench"], "Steve Rogers is alive on the 2023 bench (old Steve)", "Avengers: Endgame", "K17", True),
    F("E_steveStayed1948", "Alive", ["steve", "steveStays1948"], "Steve Rogers is alive living with Peggy in 1948 (branch timeline)", "Avengers: Endgame; Russo brothers", "K17", True),
    F("E_steveOnly616Bench", "UniqueActive", ["steve", "oldSteveBench", "steveStays1948"], "Only one active Steve Rogers instance: the 1948 Steve must be on the same branch as the 2023 bench Steve", "Endgame; MCU identity ruling", "K17", True),
    F("E_lokiEscapes2012", "Alive", ["loki", "loki2012Escape"], "Loki is alive escaping New York in 2012 (variant line)", "Avengers: Endgame; Loki S1", "K17", True),
    F("E_lokiOnly616Avengers", "UniqueActive", ["loki", "avengers", "loki2012Escape"], "Only one active Loki instance: the escaping 2012 Loki must be on the same branch as the Avengers anchor", "The Avengers; identity ruling", "K17", True),
]


BACKGROUND = [
    F("P_blipLength", "Blip", [60], "Blip suspends biological aging for 60 months", "Avengers: Endgame", "K24"),
]

FUZZY_OFFSETS = {
    "C_ironMan2_6mo": (4, 8),
    "C_ironMan3_6mo": (4, 8),
    "C_homecoming8": (92, 100),
    "C_civilWar8IronMan": (92, 100),
    "C_infinityWar6NY": (70, 74),
    "C_infinityWar2CW": (22, 26),
    "C_civilWar1AoU": (10, 14),
    "C_ragnarok4DW": (46, 50),
    "C_ragnarok2AoU": (22, 26),
    "C_fatws6mo": (4, 8),
    "C_farFromHome8mo": (6, 10),
    "C_secretInvasion30yr": (354, 366),
    "C_braveNewWorld2yr": (22, 26),
    "K25_sterns16yr": (190, 194),
    "K26_bornAgainPrologue7yr": (82, 86),
    "K26_bornAgainPrologue1yr": (11, 13),
}


def check_existence_facts(facts) -> bool:
    return check_branch_facts(facts)


def check_branch_facts(facts) -> bool:
    uf = {e: e for e in EVENTS}

    def find(x):
        while uf[x] != x:
            uf[x] = uf[uf[x]]
            x = uf[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            uf[rb] = ra

    allowed = {(f["args"][0], f["args"][1]) for f in facts if f["kind"] == "AllowDuplicate"}
    frozen = {(f["args"][0], f["args"][1]) for f in facts if f["kind"] == "Frozen"}
    for f in facts:
        kind, args = f["kind"], f["args"]
        if kind == "SameBranch":
            union(args[0], args[1])
        elif kind == "UniqueActive":
            p, anchor, other = args
            if (p, other) in allowed or (p, anchor) in allowed:
                continue
            if (p, anchor) in frozen or (p, other) in frozen:
                continue
            union(anchor, other)
    fixed = {}
    for f in facts:
        kind, args = f["kind"], f["args"]
        if kind == "OnBranch":
            root = find(args[0])
            if root in fixed and fixed[root] != args[1]:
                return False
            fixed[root] = args[1]
        elif kind == "SplitAt":
            if args[0] == args[1]:
                return False
            root = find(args[2])
            if root in fixed and fixed[root] != args[0]:
                return False
            fixed[root] = args[0]
        elif kind == "Pruned":
            if args[0] not in PRUNED_EVENTS:
                return False
    # Prune cuts SameBranch only forward in time: a SameBranch fact is allowed to
    # coexist with pruning if the linked events are not after the prune point.
    prune_at = {}
    for f in facts:
        if f["kind"] == "Pruned":
            prune_at[f["args"][0]] = EVENTS[f["args"][0]][0]
    for f in facts:
        if f["kind"] != "SameBranch":
            continue
        a,b = f["args"]
        for pe, pt in prune_at.items():
            if pe == a and EVENTS[b][0] > pt:
                return False
            if pe == b and EVENTS[a][0] > pt:
                return False
    # Frozen persons are alive but excluded from UniqueActive conflicts.
    frozen = {(f["args"][0], f["args"][1]) for f in facts if f["kind"] == "Frozen"}
    # Re-check UniqueActive with frozen exclusion (union already applied above; detect conflict).
    # If a UniqueActive pair was unioned but either endpoint is frozen for that person, that's allowed
    # only by not unioning; easiest is to detect direct conflict when frozen excluded above isn't possible.
    # Conservative: if frozen applies, ignore uniqueness by construction (handled in union pass by callers
    # that know frozen set) — keep this as sanity no-op.
    _ = frozen
    return True


def branch_assignment(facts) -> dict:
    uf = {e: e for e in EVENTS}

    def find(x):
        while uf[x] != x:
            uf[x] = uf[uf[x]]
            x = uf[x]
        return x

    allowed = {(f["args"][0], f["args"][1]) for f in facts if f["kind"] == "AllowDuplicate"}
    frozen = {(f["args"][0], f["args"][1]) for f in facts if f["kind"] == "Frozen"}
    for f in facts:
        kind, args = f["kind"], f["args"]
        if kind == "SameBranch":
            ra, rb = find(args[0]), find(args[1])
            if ra != rb:
                uf[rb] = ra
        elif kind == "UniqueActive":
            p, anchor, other = args
            if (p, other) in allowed or (p, anchor) in allowed:
                continue
            if (p, anchor) in frozen or (p, other) in frozen:
                continue
            ra, rb = find(anchor), find(other)
            if ra != rb:
                uf[rb] = ra
    fixed = {}
    for f in facts:
        kind, args = f["kind"], f["args"]
        if kind == "OnBranch":
            fixed.setdefault(find(args[0]), args[1])
        elif kind == "SplitAt":
            fixed.setdefault(find(args[2]), args[0])
    for e in EVENTS:
        fixed.setdefault(find(e), "earth616")
    return {e: fixed[find(e)] for e in EVENTS}


def variables():
    return (
        [("event", e) for e in EVENTS]
        + [("birth", p, b) for p in PERSONS for b in BRANCHES]
        + [("death", p, b) for p in PERSONS for b in BRANCHES]
        + [("claim", c) for c in CLAIM_VARS]
        + [("blip",)]
    )


def translate_fact(f, soft=False):
    """Return difference constraints (i, j, c) meaning x_i - x_j <= c."""
    kind, args = f["kind"], f["args"]
    ev = lambda a: ("event", a)
    if kind == "At":
        e, t = args
        return [(ev(e), ("origin",), t), (("origin",), ev(e), -t)]
    if kind == "Year":
        e, y = args
        lo, hi = 12 * y + 1, 12 * y + 12
        return [(ev(e), ("origin",), hi), (("origin",), ev(e), -lo)]
    if kind == "Range":
        e, lo, hi = args
        return [(ev(e), ("origin",), hi), (("origin",), ev(e), -lo)]
    if kind == "Claim":
        v, lo, hi = args
        return [(("claim", v), ("origin",), hi), (("origin",), ("claim", v), -lo)]
    if kind == "Within":
        a, b, lo, hi = args
        return [(ev(a), ev(b), hi), (ev(b), ev(a), -lo)]
    if kind == "Offset":
        a, b, k = args
        tol = f.get("tolerance")
        if soft:
            if tol is not None:
                lo, hi = k - tol, k + tol
            else:
                lo, hi = FUZZY_OFFSETS.get(f["id"], (k, k))
        else:
            lo, hi = (k, k)
        return [(ev(a), ev(b), hi), (ev(b), ev(a), -lo)]
    if kind == "OffsetConst":
        a, c, k = args
        rhs = c + k
        return [(ev(a), ("origin",), rhs), (("origin",), ev(a), -rhs)]
    if kind == "Before":
        a, b = args
        return [(ev(a), ev(b), -1)]
    if kind == "Born":
        p, t = args
        return [(("birth", p, "earth616"), ("origin",), t), (("origin",), ("birth", p, "earth616"), -t)]
    if kind == "Blip":
        (k,) = args
        return [(("blip",), ("origin",), k), (("origin",), ("blip",), -k)]
    if kind == "Same":
        a, b = args
        return [(("birth", a, "earth616"), ("birth", b, "earth616"), 0),
                (("birth", b, "earth616"), ("birth", a, "earth616"), 0)]
    if kind == "Age":
        return []
    if kind == "Dies":
        p, e = args
        b = EVENT_BRANCH.get(e, "earth616")
        return [(("death", p, b), ev(e), 0), (ev(e), ("death", p, b), 0)]
    if kind == "Alive":
        p, e = args
        b = EVENT_BRANCH.get(e, "earth616")
        return [(("birth", p, b), ev(e), 0), (ev(e), ("death", p, b), -1)]
    if kind == "Frozen":
        p, e = args
        b = EVENT_BRANCH.get(e, "earth616")
        return [(("birth", p, b), ev(e), 0), (ev(e), ("death", p, b), -1)]
    if kind == "Causes":
        a, b = args
        return [(ev(a), ev(b), -1)]
    if kind == "UniqueActive":
        p, anchor, other = args
        ba = EVENT_BRANCH.get(anchor, "earth616")
        bb = EVENT_BRANCH.get(other, "earth616")
        return [
            (("birth", p, ba), ev(anchor), 0),
            (ev(anchor), ("death", p, ba), -1),
            (("birth", p, bb), ev(other), 0),
            (ev(other), ("death", p, bb), -1),
        ]
    if kind in ("SplitAt", "OnBranch", "SameBranch", "Pruned", "AllowDuplicate"):
        return []
    raise ValueError(kind)


def translate_facts(facts, soft=False):
    cons = [(("origin",), ("origin",), 0)]
    for f in facts:
        cons.extend(translate_fact(f, soft))
    return cons


def age_intervals(facts):
    out = []
    for f in facts:
        if f["kind"] != "Age":
            continue
        p, e, n, blipped = f["args"]
        b = EVENT_BRANCH.get(e, "earth616")
        out.append((f["id"], ("event", e), ("birth", p, b), 12 * n, 12 * n + 11, bool(blipped)))
    return out


def age_interval_cons(facts, blip_val):
    cons = []
    for fid, ev, bv, lo, hi, blipped in age_intervals(facts):
        shift = blip_val if blipped else 0
        cons.append((ev, bv, hi + shift))
        cons.append((bv, ev, -lo - shift))
    return cons


def _bellman_ford(cons):
    nodes = {("origin",)}
    for i, j, c in cons:
        nodes.add(i)
        nodes.add(j)
    nodes = list(nodes)
    edges = [(j, i, c) for (i, j, c) in cons]
    dist = {v: 0 for v in nodes}
    for _ in range(len(nodes)):
        updated = False
        for u, v, w in edges:
            if dist[v] > dist[u] + w:
                dist[v] = dist[u] + w
                updated = True
        if not updated:
            return True, dist
    return False, None


def with_background(facts):
    ids = {f["id"] for f in facts}
    return list(facts) + [f for f in BACKGROUND if f["id"] not in ids]


def solve(facts, soft=False):
    """Exact integer solver for difference constraints + Blip-age equalities."""
    if not check_branch_facts(facts):
        return False, None
    all_facts = with_background(facts)
    cons = translate_facts(all_facts, soft)
    blip_val = next(f["args"][0] for f in all_facts if f["kind"] == "Blip")
    cons.append((("blip",), ("origin",), blip_val))
    cons.append((("origin",), ("blip",), -blip_val))
    cons.extend(age_interval_cons(all_facts, blip_val))
    # Death defaults: keep birth <= death per branch.
    for p in PERSONS:
        for b in BRANCHES:
            cons.append((("birth", p, b), ("death", p, b), 0))
    ok, model = _bellman_ford(cons)
    if ok and check_model(all_facts, model, soft):
        return True, model
    return False, None


def entailed_event_bounds(facts, soft=False):
    ok, _ = solve(facts, soft)
    if not ok:
        return None
    all_facts = with_background(facts)
    cons = translate_facts(all_facts, soft)
    blip_val = next(f["args"][0] for f in all_facts if f["kind"] == "Blip")
    cons.append((("blip",), ("origin",), blip_val))
    cons.append((("origin",), ("blip",), -blip_val))
    cons.extend(age_interval_cons(all_facts, blip_val))
    nodes = {("origin",)} | {("event", e) for e in EVENTS}
    for i, j, c in cons:
        nodes.add(i)
        nodes.add(j)
    inf = 10 ** 9

    def shortest(edges):
        d = {v: inf for v in nodes}
        d[("origin",)] = 0
        for _ in range(len(nodes)):
            updated = False
            for a, b, w in edges:
                if d[a] < inf and d[b] > d[a] + w:
                    d[b] = d[a] + w
                    updated = True
            if not updated:
                return d
        return None

    up = shortest([(j, i, c) for i, j, c in cons])
    lo = shortest([(i, j, c) for i, j, c in cons])
    return {
        e: (-lo[("event", e)], up[("event", e)])
        for e in EVENTS
        if lo[("event", e)] < inf and up[("event", e)] < inf
    }


def check_model(facts, model, soft=False):
    def val(v):
        return model.get(v, 0)

    if not check_branch_facts(facts):
        return False
    for i, j, c in translate_facts(facts, soft):
        if val(i) - val(j) > c:
            return False
    blip_val = next(f["args"][0] for f in with_background(facts) if f["kind"] == "Blip")
    for fid, ev, bv, lo, hi, blipped in age_intervals(with_background(facts)):
        diff = val(ev) - val(bv) - (blip_val if blipped else 0)
        if not (lo <= diff <= hi):
            return False
    return True


def find_mus(facts):
    ok, _ = solve(facts)
    if ok:
        return []
    core = list(facts)
    changed = True
    while changed:
        changed = False
        i = 0
        while i < len(core):
            trial = core[:i] + core[i + 1:]
            ok, _ = solve(trial)
            if not ok:
                core = trial
                changed = True
            else:
                i += 1
    return core


def enumerate_mus(facts, limit=200):
    todo = [list(facts)]
    seen, muses = set(), []
    while todo and len(muses) < limit:
        candidate = todo.pop()
        ok, _ = solve(candidate)
        if ok:
            continue
        core = find_mus(candidate)
        key = tuple(sorted(f["id"] for f in core))
        if key in seen:
            continue
        seen.add(key)
        muses.append(core)
        for f in core:
            todo.append([g for g in candidate if g["id"] != f["id"]])
    return muses


if __name__ == "__main__":
    print(f"Events: {len(EVENTS)}, Persons: {len(PERSONS)}, Facts: {len(FACTS)}")
    ok, model = solve(FACTS)
    print("Full fact set consistent:", ok)
    cores = enumerate_mus(FACTS)
    print(f"Distinct MUSes: {len(cores)}")
    for c in cores:
        known = sorted({f["known"] for f in c if f["known"] and f["known"] != "K24"})
        print("  CORE", [f["id"] for f in c], "known=", known)
