class_name MicroFacts
extends RefCounted

## Bite-sized epidemiology & microbiology field notes (100% ASCII), one per level.
const NOTES: Array[Dictionary] = [
	{
		"title": "SPIKE PROTEINS",
		"fact": "Coronaviruses wear club-shaped spike proteins to latch onto host cells, earning their crown-like name.",
		"strain": 0,
	},
	{
		"title": "H & N SPIKES (FLU)",
		"fact": "Influenza wears two proteins: H helps it enter cells, and N helps new viruses escape. That is where names like H1N1 come from!",
		"strain": 1,
	},
	{
		"title": "GEOMETRIC CAPSIDS",
		"fact": "Adenoviruses pack their DNA inside a 20-sided icosahedron tipped with knobbed docking fibers.",
		"strain": 2,
	},
	{
		"title": "WHY A FEVER?",
		"fact": "Raising your body temperature helps immune cells move faster and slows down many heat-sensitive viruses.",
		"strain": 0,
	},
	{
		"title": "PHAGE THERAPY",
		"fact": "Doctors sometimes use harmless bacteriophages to wipe out antibiotic-resistant bacterial infections.",
		"strain": 1,
	},
	{
		"title": "SOAP VS ENVELOPES",
		"fact": "Soap molecules wedge into a virus's fatty outer lipid layer and pop it apart within about 20 seconds.",
		"strain": 0,
	},
	{
		"title": "WHAT IS R0?",
		"fact": "R0 (R-naught) estimates how many people one infected person passes a virus to in a fresh population.",
		"strain": 2,
	},
	{
		"title": "TINY HIJACKERS",
		"fact": "Viruses cannot copy themselves alone; they borrow a host cell's own ribosomes like a rented factory.",
		"strain": 0,
	},
	{
		"title": "MOST ABUNDANT",
		"fact": "There are roughly 10^31 bacteriophages on Earth, outnumbering almost every other biological entity.",
		"strain": 1,
	},
	{
		"title": "STURDY SHELLS",
		"fact": "Non-enveloped viruses like adenoviruses lack a fatty coat, so they survive longer on dry surfaces.",
		"strain": 2,
	},
	{
		"title": "ANTIBODY TAGS",
		"fact": "Y-shaped antibodies lock onto viral spikes to block cell entry and flag invaders for cleanup.",
		"strain": 0,
	},
	{
		"title": "HERD IMMUNITY",
		"fact": "When enough people are immune, transmission chains hit dead ends and protect vulnerable neighbors.",
		"strain": 2,
	},
	{
		"title": "FLU'S 8 SEGMENTS",
		"fact": "Influenza stores its genome in 8 separate RNA segments, so two strains can swap pieces like a deck of cards.",
		"strain": 1,
	},
	{
		"title": "ANTIGENIC DRIFT",
		"fact": "Small copying typos gradually reshape surface proteins, letting some RNA viruses evade old memory.",
		"strain": 0,
	},
	{
		"title": "COLD & STURDY",
		"fact": "Cool, dry winter air keeps respiratory droplets suspended longer and slows mucosal clearance.",
		"strain": 2,
	},
	{
		"title": "OCEAN CLEANUP",
		"fact": "Marine phages recycle huge amounts of carbon every day by turning over ocean bacteria.",
		"strain": 1,
	},
	{
		"title": "INTERFERON ALARM",
		"fact": "Infected cells release interferons to warn nearby cells to lock down before the virus arrives.",
		"strain": 0,
	},
	{
		"title": "VECTOR BIOLOGY",
		"fact": "Many viruses ride between hosts inside vectors like mosquitoes, ticks, or contaminated water.",
		"strain": 2,
	},
	{
		"title": "HOST SPECIFICITY",
		"fact": "Most bacteriophages are picky specialists that only recognize a single species of bacteria.",
		"strain": 1,
	},
	{
		"title": "MEMORY CELLS",
		"fact": "After clearing a bug, B and T memory cells stand guard so future encounters end much faster.",
		"strain": 0,
	},
]


static func get_note_for_level(level: int) -> Dictionary:
	var idx: int = maxi(0, level - 1) % NOTES.size()
	return NOTES[idx]


## Second paragraph: concise gameplay tips & general immunology factoids (100% ASCII).
const TIPS: Array[String] = [
	"Match 4 antiviral doses of the same color to neutralize a strain.",
	"Only virus clears, chains, and multi-line combos heat up the Fever Meter.",
	"Hit 50% fever for 2x score! Fall speed ramps up smoothly as heat climbs.",
	"At 100% fever, earn a 1x1 Antibody Orb to wipe every cell of one strain.",
	"Antibody priority is down, up, left, then right. Miss all four and you whiff!",
	"Rotate or slide a grounded capsule to stall its lock delay for tight tucks.",
	"Real fever helps immune cells move faster while slowing viral replication.",
	"Fun fact: bacteriophages mostly hunt bacteria, not us - no phages in this bottle!",
	"Chains count even on pill-only follow-up clears, boosting your Fever Meter.",
	"Antibody wipes never refill fever - you always earn the next one with skill.",
	"Notice the Petri dish: each strain pops out with a fanfare once eradicated!",
	"Targeted antivirals need a full therapeutic dose (4 in a row) to pop a bug.",
]


static func get_tip_for_level(level: int) -> String:
	var idx: int = maxi(0, level - 1) % TIPS.size()
	return TIPS[idx]
