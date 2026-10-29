class_name GameData
extends RefCounted
## Static game tables, ported 1:1 from the web version's app.js.

const LOCATIONS := [
	{"id": "park", "name": "Park", "icon": "🌳", "clue": "grass, ponds and playgrounds"},
	{"id": "bakery", "name": "Bakery", "icon": "🥐", "clue": "warm bread and tasty smells"},
	{"id": "school", "name": "School", "icon": "🏫", "clue": "children, bags and lunchboxes"},
	{"id": "beach", "name": "Beach", "icon": "🏖️", "clue": "sand, gulls and waves"},
	{"id": "forest", "name": "Forest", "icon": "🌲", "clue": "trees, shade and quiet paths"},
	{"id": "vet", "name": "Vet", "icon": "🏥", "clue": "animal experts and pet records"},
	{"id": "petshop", "name": "Pet Shop", "icon": "🦴", "clue": "treats, toys and food bags"},
	{"id": "library", "name": "Library", "icon": "📚", "clue": "quiet corners and notice boards"},
	{"id": "market", "name": "Market", "icon": "🍎", "clue": "food stalls and busy crowds"},
	{"id": "homes", "name": "Houses", "icon": "🏘️", "clue": "gardens, fences and neighbours"},
	{"id": "river", "name": "River", "icon": "💧", "clue": "water, reeds and muddy tracks"},
	{"id": "plaza", "name": "Town Plaza", "icon": "⛲", "clue": "people, music and pigeons"},
]

const PET_BLUEPRINTS := [
	{"name": "Pickles", "species": "Corgi", "icon": "🐶", "rarity": "Common", "personality": "Food Lover"},
	{"name": "Mochi", "species": "Rabbit", "icon": "🐰", "rarity": "Common", "personality": "Shy"},
	{"name": "Sparkles", "species": "Parrot", "icon": "🦜", "rarity": "Rare", "personality": "Social Butterfly"},
	{"name": "Socks", "species": "Cat", "icon": "🐱", "rarity": "Common", "personality": "Hide-and-Seek Champion"},
	{"name": "Buddy", "species": "Labrador", "icon": "🐕", "rarity": "Common", "personality": "Water Chaser"},
	{"name": "Noodle", "species": "Ferret", "icon": "🦦", "rarity": "Rare", "personality": "Collector"},
	{"name": "Kiwi", "species": "Macaw", "icon": "🦜", "rarity": "Epic", "personality": "Attention Seeker"},
	{"name": "Pepper", "species": "Gecko", "icon": "🦎", "rarity": "Epic", "personality": "Warmth Seeker"},
	{"name": "Goldie", "species": "Show Retriever", "icon": "🐕", "rarity": "Legendary", "personality": "Champion"},
	{"name": "Whiskerbell", "species": "Show Cat", "icon": "🐈", "rarity": "Legendary", "personality": "Royal"},
]

## Places each personality really favours (these match the advice in PERSONALITY_TIPS).
const PERSONALITY_AFFINITY := {
	"Food Lover": ["bakery", "market", "homes"],
	"Shy": ["library", "forest", "homes"],
	"Social Butterfly": ["plaza", "school", "market"],
	"Hide-and-Seek Champion": ["homes", "library", "forest"],
	"Water Chaser": ["river", "beach", "park"],
	"Collector": ["petshop", "market", "library"],
	"Attention Seeker": ["plaza", "school"],
	"Warmth Seeker": ["bakery", "vet"],
	"Champion": ["homes", "plaza", "vet"],
	"Royal": ["library", "plaza", "homes"],
}
const PATH_LENGTH := 4
const PATH_ON_PERSONALITY_STOPS := 2

## A 4-stop trail with no repeated place and at least PATH_ON_PERSONALITY_STOPS places the personality favours.
static func generate_path(personality: String, rng: RandomNumberGenerator) -> Array:
	var favoured: Array = GameData.PERSONALITY_AFFINITY.get(personality, []).duplicate()
	_shuffle(favoured, rng)
	var picked: Array = favoured.slice(0, PATH_ON_PERSONALITY_STOPS)
	var others: Array = []
	for l in LOCATIONS:
		if not picked.has(l.id):
			others.append(l.id)
	_shuffle(others, rng)
	while picked.size() < PATH_LENGTH:
		picked.append(others.pop_back())
	_shuffle(picked, rng)
	return picked

static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

const AGENCY_LEVELS := [
	{"name": "Garage Office", "cost": 0, "upkeep": 0, "activeCases": 1, "desc": "A desk, a notebook and big detective dreams."},
	{"name": "Small Office", "cost": 350, "upkeep": 10, "activeCases": 2, "desc": "Unlocks a better case board and more agency space."},
	{"name": "Rescue Centre", "cost": 900, "upkeep": 25, "activeCases": 3, "desc": "Unlocks room for companion pets and rare cases."},
	{"name": "Regional HQ", "cost": 1800, "upkeep": 50, "activeCases": 4, "desc": "Unlocks bigger case chains across the region."},
	{"name": "National Agency", "cost": 4000, "upkeep": 90, "activeCases": 5, "desc": "Legendary mysteries can appear on the case board."},
]

const OWNERS := [
	{"name": "Mrs Brown", "blurb": "runs the corner bakery and knows every regular by name"},
	{"name": "Mr Singh", "blurb": "walks the park every morning, rain or shine"},
	{"name": "Dr Murphy", "blurb": "the town vet who treats every animal like family"},
	{"name": "Aunty Jo", "blurb": "grows prize tomatoes and gossips over the garden fence"},
	{"name": "Ranger Bob", "blurb": "keeps an eye on the forest trails and river paths"},
	{"name": "Miss Nguyen", "blurb": "teaches at the school and always has treats in her bag"},
	{"name": "Old Man Rossi", "blurb": "has lived by the plaza fountain for forty years"},
	{"name": "Captain Reyes", "blurb": "runs beach patrol and knows every tide pool"},
	{"name": "Ms Okafor", "blurb": "owns the pet shop and spoils every customer's pet"},
	{"name": "The Whitfields", "blurb": "a big family from the houses near the market"},
]

const PERSONALITY_TIPS := {
	"Food Lover": "Follows its stomach — check bakeries, markets and kitchens first.",
	"Shy": "Prefers quiet spots like the library, forest or a cosy garden.",
	"Social Butterfly": "Loves a crowd — try the plaza, school or market.",
	"Hide-and-Seek Champion": "Tricky to track — quiet corners and homes are worth checking twice.",
	"Water Chaser": "Follows the water — river, beach and ponds are good bets.",
	"Collector": "Gathers things — pet shops, markets and libraries attract it.",
	"Attention Seeker": "Loves a stage — try the plaza and school.",
	"Warmth Seeker": "Seeks cosy warm spots — bakeries and vets are common hideouts.",
	"Champion": "Show-trained — expect it near homes, the plaza or the vet.",
	"Royal": "Elegant and particular — check the library, plaza or a grand house.",
}

const BASE_SEARCHES_PER_DAY := 3

const RARITY_RANK := {"Legendary": 4, "Epic": 3, "Rare": 2, "Common": 1}
const RARITY_REWARD := {"Legendary": 420, "Epic": 280, "Rare": 190, "Common": 120}
const RARITY_COLOR := {
	"Legendary": Color("f5b800"), "Epic": Color("a855f7"),
	"Rare": Color("3b82f6"), "Common": Color("6b7280"),
}

const REPUTATION_TIERS := [
	{"name": "Junior Detective", "min": 0},
	{"name": "Local Detective", "min": 100},
	{"name": "Town Detective", "min": 240},
	{"name": "Senior Detective", "min": 480},
	{"name": "Master Detective", "min": 850},
	{"name": "Elite Detective", "min": 1300},
]

const TRAIL_CAPTIONS := {
	5: "Fresh trail — the reward bonus is at its best right now!",
	4: "Still a strong trail. Good time to keep searching.",
	3: "The trail's getting older. The bonus is shrinking.",
	2: "Trail is going cold. Move fast for what bonus is left.",
	1: "Trail is very cold — reward bonus is down to the minimum.",
}

const DESIGN_TASKS := [
	"Pet personalities that matter: movement and clues should reflect the pet personality.",
	"Missing item cases: add stolen toys, buried trophies and lost pet accessories.",
	"Detective notebook: allow players to record theories and predictions.",
	"Rescue celebrations: create thank-you letters, happy owner moments and pet photos.",
	"Seasonal events: add summer, winter, Halloween and holiday pet cases.",
	"Pet HQ display room: show cards, photos, trophies and legendary rescue displays.",
	"Newspaper reports: publish cute headlines after major rescues.",
	"Pet show competitions: bring rescued pets back as community event characters.",
	"Witness relationship system: recurring NPCs give better clues over time.",
	"Legendary case board: long multi-part mysteries such as Phantom Pawprints.",
]

# Text templates are Callables taking (pet, loc, ...) so they read like the JS originals.
static func headline(pet: Dictionary, loc: String, rng: RandomNumberGenerator) -> String:
	var n: String = pet.name
	var s: String = pet.species
	var options: Array
	match pet.rarity:
		"Rare":
			options = [
				"Rare %s %s Rescued in Dramatic Search at %s!" % [s, n, loc],
				"Town Cheers as %s Returns From %s Adventure" % [n, loc]]
		"Epic":
			options = [
				"EPIC RESCUE: %s the %s Found at %s!" % [n, s, loc],
				"Detective Agency Pulls Off Stunning Save of %s!" % n]
		"Legendary":
			options = [
				"LEGENDARY! %s the %s Returns Home — Town Celebrates!" % [n, s],
				"HISTORIC RESCUE: %s Found at %s, Detective Agency Makes Headlines!" % [n, loc]]
		_:
			options = [
				"Local Hero Finds %s Near %s" % [n, loc],
				"%s the %s Back Home Safe" % [n, s]]
	return options[rng.randi() % options.size()]

static func thank_you(owner: Dictionary, pet: Dictionary, rng: RandomNumberGenerator) -> String:
	var options := [
		"\"Thank you for finding %s!\" says %s, who %s." % [pet.name, owner.name, owner.blurb],
		"%s wipes away a happy tear: \"I can't thank you enough for bringing %s home.\"" % [owner.name, pet.name],
		"\"You're a real detective!\" %s beams, hugging %s tight." % [owner.name, pet.name],
	]
	return options[rng.randi() % options.size()]

static func no_sign(pet: Dictionary, loc: String, loc_info: Dictionary, rng: RandomNumberGenerator) -> String:
	var p: String = String(pet.personality).to_lower()
	var c: String = loc_info.clue
	var options := [
		"No sign of %s at %s, but this place has %s. Think about whether that fits a %s pet." % [pet.name, loc, c, p],
		"Nothing here at %s except %s. Does that suit a %s pet like %s?" % [loc, c, p, pet.name],
		"%s is quiet today — just %s. Doesn't seem like the kind of place a %s pet would choose... or does it?" % [loc, c, p],
	]
	return options[rng.randi() % options.size()]
