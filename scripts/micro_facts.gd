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

## Middle paragraph: general immunology & epidemiology science notes (100% ASCII).
const SCIENCE_NOTES: Array[String] = [
	"Why a fever? Raising body heat speeds immune cells up and slows many viruses.",
	"Soap molecules wedge into fatty viral envelopes and pop them in ~20 seconds.",
	"Phages are friends! Bacteriophages hunt bacteria, not human cells.",
	"R0 (R-naught) estimates how many people one case infects in a fresh group.",
	"Herd immunity breaks transmission chains to protect vulnerable neighbors.",
	"Y-shaped antibodies lock onto viral spikes to block entry and flag cleanup.",
	"Non-enveloped viruses lack a fatty coat, lasting longer on dry surfaces.",
	"Phage therapy uses harmless phages against antibiotic-resistant bacteria.",
	"Infected cells release interferons to warn neighbors to lock down early.",
	"After clearing a bug, B and T memory cells stand guard for next time.",
	"Viruses can't copy alone - they hijack host ribosomes like a rented shop.",
	"There are roughly 10^31 bacteriophages on Earth, mostly in the oceans.",
	"Targeted antivirals block replication rather than killing host cells directly.",
	"Cool, dry winter air keeps droplets suspended longer and slows clearance.",
	"Small copying typos gradually reshape surface proteins (antigenic drift).",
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


static func get_note_for_level(level: int) -> Dictionary:
	var idx: int = maxi(0, level - 1) % NOTES.size()
	return NOTES[idx]


static func get_science_for_level(level: int) -> String:
	var idx: int = maxi(0, level - 1) % SCIENCE_NOTES.size()
	return SCIENCE_NOTES[idx]


static func get_tip_for_level(level: int) -> String:
	var idx: int = maxi(0, level - 1) % TIPS.size()
	return TIPS[idx]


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
	return CLEAR_TITLES[idx]
