class_name MicroFacts
extends RefCounted

## 20 dedicated pathogen Lab Notes mapped 1:1 to Strains.ROSTER[0..19] (100% ASCII).
## Each note pairs with its exact strain index (featured_idx) and silhouette shape.
const NOTES: Array[Dictionary] = [
	{"title": "SARS-COV-2",    "fact": "Wears club-shaped spike proteins to latch onto host cells, earning its crown-like coronavirus name.",             "strain": 0,  "shape": 0, "color": 0},
	{"title": "INFLUENZA A",   "fact": "Uses H spikes to enter cells and N stalks to escape, inspiring names like H1N1 and H3N2.",                       "strain": 1,  "shape": 1, "color": 1},
	{"title": "ADENOVIRUS",    "fact": "Packs its DNA inside a sturdy 20-sided icosahedron tipped with knobbed docking fibers.",                         "strain": 2,  "shape": 2, "color": 2},
	{"title": "RHINOVIRUS",    "fact": "The leading cause of the common cold; it thrives in the slightly cooler air of your nasal passages.",            "strain": 3,  "shape": 4, "color": 0},
	{"title": "NOROVIRUS",     "fact": "Extremely contagious and hardy on surfaces; just a handful of viral particles can spark an outbreak.",           "strain": 4,  "shape": 4, "color": 1},
	{"title": "ROTAVIRUS",     "fact": "Named after the Latin word for wheel because its double-layered capsid looks like a spoked tire.",               "strain": 5,  "shape": 5, "color": 2},
	{"title": "MEASLES",       "fact": "One of the most contagious human viruses known, with an R0 estimated between 12 and 18.",                        "strain": 6,  "shape": 0, "color": 0},
	{"title": "MUMPS",         "fact": "Targets salivary glands and spreads through respiratory droplets; sharply reduced by the MMR vaccine.",          "strain": 7,  "shape": 0, "color": 1},
	{"title": "RUBELLA",       "fact": "Also called German measles; usually mild in kids, it is kept in check worldwide through vaccination.",           "strain": 8,  "shape": 6, "color": 2},
	{"title": "RABIES",        "fact": "Has an unmistakable bullet-shaped rhabdovirus profile and travels silently along nerve pathways.",               "strain": 9,  "shape": 3, "color": 0},
	{"title": "DENGUE",        "fact": "A mosquito-borne flavivirus with four serotypes, thriving in warm tropical climates worldwide.",                 "strain": 10, "shape": 6, "color": 1},
	{"title": "ZIKA",          "fact": "First identified in Uganda's Zika Forest in 1947; spread primarily by daytime-biting Aedes mosquitoes.",         "strain": 11, "shape": 6, "color": 2},
	{"title": "POLIOVIRUS",    "fact": "A tiny non-enveloped enterovirus brought to the brink of global eradication by vaccination campaigns.",            "strain": 12, "shape": 4, "color": 0},
	{"title": "RSV",           "fact": "Stands for Respiratory Syncytial Virus because it causes infected airway cells to fuse together.",              "strain": 13, "shape": 1, "color": 1},
	{"title": "PARAINFLUENZA", "fact": "A common respiratory virus unrelated to true flu, known for causing croup in young children.",                 "strain": 14, "shape": 1, "color": 2},
	{"title": "WEST NILE",     "fact": "Cycles naturally between birds and mosquitoes; most human infections pass with mild or no symptoms.",            "strain": 15, "shape": 6, "color": 0},
	{"title": "YELLOW FEVER",  "fact": "One of the earliest human viruses discovered; a single vaccine dose can protect for decades.",                   "strain": 16, "shape": 6, "color": 1},
	{"title": "CHIKUNGUNYA",   "fact": "Its name comes from a Kimakonde word meaning to become contorted, describing its aching joint symptoms.",        "strain": 17, "shape": 6, "color": 2},
	{"title": "HEPATITIS A",   "fact": "A hardy liver-targeting virus spread through contaminated food or water and prevented by a vaccine.",            "strain": 18, "shape": 4, "color": 0},
	{"title": "EPSTEIN-BARR",  "fact": "A herpesvirus carried quietly by most adults worldwide; best known for causing mononucleosis.",                "strain": 19, "shape": 2, "color": 1},
]

## Middle paragraph (FIELD NOTE): 20 strain-matched immunology & epidemiology notes,
## aligned 1:1 with NOTES[0..19] (100% ASCII).
const SCIENCE_NOTES: Array[String] = [
	"Soap molecules wedge into its fatty envelope and break it apart in ~20 seconds.",     # 0 SARS-COV-2
	"Small copying typos gradually reshape its H/N spikes - called antigenic drift.",       # 1 INFLUENZA A
	"Non-enveloped capsids resist drying and alcohol, lasting longer on dry surfaces.",     # 2 ADENOVIRUS
	"Over 160 rhinovirus types circulate, which is why colds keep coming back.",          # 3 RHINOVIRUS
	"Alcohol hand gel struggles against its tough shell; soap and water work best.",      # 4 NOROVIRUS
	"Young kids gain broader protection after repeated mild encounters early in life.",   # 5 ROTAVIRUS
	"Herd immunity needs ~95% coverage to break measles' ultra-fast transmission.",       # 6 MEASLES
	"Infected cells release interferons to warn nearby glands to lock down early.",       # 7 MUMPS
	"Memory B and T cells stay on patrol for decades after childhood immunization.",      # 8 RUBELLA
	"Traveling inside nerves lets rabies dodge bloodborne antibodies until late stages.", # 9 RABIES
	"Mosquito-borne viruses expand when warm wet weather boosts breeding pools.",         # 10 DENGUE
	"Vector control focuses on removing standing water where Aedes larvae hatch.",        # 11 ZIKA
	"Inactivated and oral vaccines cut global polio cases by over 99.9% since 1988.",     # 12 POLIOVIRUS
	"Tiny infant airways swell quickly when fused cells shed into mucus linings.",        # 13 RSV
	"Cool, damp night air can calm swollen upper airways during a croup cough.",          # 14 PARAINFLUENZA
	"Wild birds amplify the virus silently before mosquitoes bridge it to people.",       # 15 WEST NILE
	"A single live-attenuated shot trains strong immunity against severe liver flares.",  # 16 YELLOW FEVER
	"Fever itself speeds up immune cells and helps slow viral copying inside hosts.",     # 17 CHIKUNGUNYA
	"Because it lacks a fatty coat, heat and chlorination are key to safe water.",        # 18 HEPATITIS A
	"Latent herpesviruses tuck DNA away quietly, waking up when immunity dips.",          # 19 EPSTEIN-BARR
]

## Bottom margin note (handwritten blue ink): crisp gameplay tips (100% ASCII).
const TIPS: Array[String] = [
	"Match 4 antiviral doses of the same color to neutralize a strain.",
	"Only virus clears, chains, and multi-line combos heat the Fever Meter.",
	"Hit 50% fever for 2x score! Drop speed ramps up as heat climbs.",
	"At 100% fever, earn a 1x1 Antibody Orb to wipe one whole strain.",
	"Antibody priority: down, up, left, right. Miss all four = WHIFF!",
	"Rotate or slide a grounded pill to stall lock delay for tight tucks.",
	"Chains count even on pill-only follow-up clears, heating the meter!",
	"Antibody wipes never refill fever - earn the next one with skill.",
	"Watch the viruses: only ones that would actually clear freak out!",
	"Hard drop with Space (or D-Pad Up / Y) for instant placement.",
	"Watch the Petri dish: each strain pops out once fully eradicated!",
	"You can spin vertical into the neck - just clear a match or lose!",
]

const MODE_TIPS: Dictionary = {
	1: [ # CLUSTER_PURGE
		"Stage groups of 3 first, then bridge them together in one big clear!",
		"Bent L and T shapes count too - weave around blocked viruses.",
	],
	2: [ # RISING_CULTURE
		"Play near the top in late levels - don't let the side columns overflow!",
		"Watch the Tide counter so a bottom surge doesn't push you into the neck.",
	],
	3: [ # TRI_CAPSULES
		"Think in columns and clear underneath to let awkward L-pieces drop!",
		"Stay patient with messy stacks - horizontal clears set up surprise chains.",
	],
	4: [ # ANTIBODY_OVERDOSE
		"Each Antibody wipe erases an entire color - the bottle gets cleaner fast!",
		"Even pill-only 4-matches charge Fever here, so keep clearing to survive.",
	],
	5: [ # STRAIN_SWAP
		"Play what you're dealt when it fits; save rotation rerolls for dead drops!",
		"Horizontal placements are faster to read under pressure than vertical ones.",
	],
	6: [ # ANTIBODY_RESISTANCE
		"Eradicate DIVIDING strains first before mitosis floods the bottle!",
		"ARMORED viruses take two hits; IMMUNE strains ignore Antibody Orbs.",
	],
}


static func get_note_for_level(level: int) -> Dictionary:
	var idx: int = maxi(0, level - 1) % NOTES.size()
	var n: Dictionary = NOTES[idx].duplicate()
	n["title"] = Loc.t("lab.%d.title" % idx)
	n["fact"] = Loc.t("lab.%d.fact" % idx)
	return n


static func get_science_for_level(level: int) -> String:
	var idx: int = maxi(0, level - 1) % SCIENCE_NOTES.size()
	return Loc.t("lab.%d.sci" % idx)


static func get_tip_for_level(level: int, run_mode: int = 0) -> String:
	if run_mode >= 1 and run_mode <= 6:
		if level <= 2:
			return Loc.t("mtip.%d.%d" % [run_mode, level - 1])
		if level % 2 == 1:
			return Loc.t("mtip.%d.%d" % [run_mode, int((level - 1) / 2) % 2])
	var idx: int = maxi(0, level - 1) % TIPS.size()
	return Loc.t("tip.%d" % idx)


## Rotating thematic victory headlines for Stage Clear (100% ASCII).
const CLEAR_TITLES: Array[String] = [
	"FEVER BROKEN!",
	"BOTTLE CLEAR!",
	"STERILIZED!",
	"OUTBREAK CONTAINED!",
	"CLEAN BILL!",
	"ALL CLEAR, DOC!",
	"NEGATIVE TEST!",
	"PATHOGENS PURGED!",
	"FULL RECOVERY!",
	"SAMPLE CLEARED!",
	"CURED!",
	"IMMUNITY BUILT!",
]


static func get_clear_title(level: int) -> String:
	var idx: int = maxi(0, level - 1) % CLEAR_TITLES.size()
	return Loc.t("clear.%d" % idx)
