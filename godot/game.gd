class_name Game
extends RefCounted
## Pure game logic (no UI). Mirrors the web version's app.js so saves are interchangeable.
## Every mutating method returns nothing; callers re-render from `state` afterwards.

const SAVE_PATH := "user://pawsitive-detectives-save-v1.json"

var state: Dictionary
var rng := RandomNumberGenerator.new()
## Set by investigate() when a case is solved; the UI shows it, then clears it.
var celebration: Dictionary = {}
## Last investigate() outcome: "solved" | "clue" | "miss" | "" (for sound effects).
var last_event := ""

func _init(seed_value: int = -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	state = create_default_state()

# A fresh dictionary on every call, so reset/import can never share arrays with an old state.
static func create_default_state() -> Dictionary:
	return {
		"money": 120, "reputation": 0, "day": 1, "agencyLevel": 0, "caseNumber": 0,
		"activeCase": null, "clues": [],
		"log": "Welcome to Pawsitive Detectives. Accept your first case, then use the clickable town map to investigate.",
		"rescued": [], "records": [], "photos": [], "headlines": [], "companions": [],
		"lastPetName": null, "tutorialDismissed": false, "soundOn": true, "totalEarned": 0,
		"searchesUsed": 0,
	}

# ---- derived values (computed, never stored) ----

func current_pet_location() -> String:
	if state.activeCase == null:
		return ""
	var path: Array = state.activeCase.path
	return path[mini(int(state.day) - 1, path.size() - 1)]

func searches_per_day() -> int:
	return GameData.BASE_SEARCHES_PER_DAY + int(state.agencyLevel)

func searches_left() -> int:
	return maxi(0, searches_per_day() - int(state.searchesUsed))

func upkeep() -> int:
	return int(GameData.AGENCY_LEVELS[int(state.agencyLevel)].upkeep)

func safety_rating() -> int:
	return maxi(1, 6 - int(state.day))

func location_name(id: String) -> String:
	for l in GameData.LOCATIONS:
		if l.id == id:
			return l.name
	return id

func tier_index() -> int:
	var idx := 0
	for i in GameData.REPUTATION_TIERS.size():
		if int(state.reputation) >= GameData.REPUTATION_TIERS[i].min:
			idx = i
	return idx

func tier_name() -> String:
	return GameData.REPUTATION_TIERS[tier_index()].name

## Returns {pct:int, label:String}
func reputation_progress() -> Dictionary:
	var idx := tier_index()
	var cur: Dictionary = GameData.REPUTATION_TIERS[idx]
	if idx + 1 >= GameData.REPUTATION_TIERS.size():
		return {"pct": 100, "label": "%s — top rank reached!" % cur.name}
	var nxt: Dictionary = GameData.REPUTATION_TIERS[idx + 1]
	var span: int = nxt.min - cur.min
	var got: int = int(state.reputation) - cur.min
	return {"pct": mini(100, roundi(100.0 * got / span)), "label": "%d/%d Rep to %s" % [got, span, nxt.name]}

func agency_progress() -> Dictionary:
	var lvl := int(state.agencyLevel)
	if lvl + 1 >= GameData.AGENCY_LEVELS.size():
		return {"pct": 100, "label": "Agency fully upgraded!"}
	var nxt: Dictionary = GameData.AGENCY_LEVELS[lvl + 1]
	return {"pct": mini(100, roundi(100.0 * int(state.money) / nxt.cost)),
		"label": "$%d / $%d for %s" % [state.money, nxt.cost, nxt.name]}

func unlocked_pets() -> Array:
	var rep := int(state.reputation)
	var limit := 5 if rep < 200 else (8 if rep < 650 else GameData.PET_BLUEPRINTS.size())
	return GameData.PET_BLUEPRINTS.slice(0, limit)

# ---- actions ----

func choose_pet() -> Dictionary:
	var pool := unlocked_pets()
	if pool.size() > 1:
		pool = pool.filter(func(p): return p.name != state.lastPetName)
	return pool[rng.randi() % pool.size()]

func new_case() -> void:
	var pet := choose_pet()
	state.lastPetName = pet.name
	state.caseNumber = int(state.caseNumber) + 1
	state.day = 1
	state.searchesUsed = 0
	state.clues = []
	var case_dict: Dictionary = pet.duplicate(true)
	case_dict["id"] = "%s-%d" % [pet.name, Time.get_ticks_usec()]
	case_dict["owner"] = GameData.OWNERS[int(state.caseNumber) % GameData.OWNERS.size()].duplicate()
	case_dict["reward"] = GameData.RARITY_REWARD[pet.rarity]
	case_dict["visited"] = []
	case_dict["theory"] = ""
	state.activeCase = case_dict
	state.log = "[b]New case:[/b] %s needs help finding %s %s the %s. Personality: %s." % [
		case_dict.owner.name, pet.icon, pet.name, pet.species, pet.personality]
	state.tutorialDismissed = true

func add_clue(text: String, type: String) -> void:
	for c in state.clues:
		if c.text == text:
			return
	state.clues.push_front({"text": text, "type": type})

func next_day() -> void:
	if state.activeCase == null:
		return
	state.day = int(state.day) + 1
	state.searchesUsed = 0
	var current := current_pet_location()
	# Running costs: pay what the agency owes, but never go below $0.
	var owed := upkeep()
	var paid := mini(owed, int(state.money))
	state.money = int(state.money) - paid
	var note := ""
	if owed > 0:
		note = " Running costs: -$%d." % paid if paid == owed else " Running costs: you could only pay $%d of $%d." % [paid, owed]
	state.log = "[b]New day.[/b] The trail has moved. Newer clues matter more. Current reward bonus: %s.%s" % [stars(safety_rating()), note]
	if rng.randf() < 0.35:
		add_clue("Fresh rumour: a %s pet may be near %s." % [String(state.activeCase.personality).to_lower(), location_name(current)], "rumour")

func investigate(id: String) -> void:
	last_event = ""
	if state.activeCase == null:
		return
	if searches_left() == 0:
		state.log = "[b]Out of searches for today.[/b] Press Next day to keep looking — the trail will move."
		last_event = "miss"
		return
	state.searchesUsed = int(state.searchesUsed) + 1
	var pet: Dictionary = state.activeCase
	var loc := location_name(id)
	if not pet.visited.has(id):
		pet.visited.append(id)
	if id == current_pet_location():
		_solve(pet, loc)
	elif pet.path.has(id):
		var seen_day: int = pet.path.find(id) + 1
		var age: int = int(state.day) - seen_day
		var clue: String
		if age <= 0:
			clue = "%s has a possible fresh trail near %s." % [pet.name, loc]
		else:
			clue = "%s was seen at %s around day %d. That clue is %d day%s old." % [
				pet.name, loc, seen_day, age, "" if age == 1 else "s"]
		add_clue(clue, "fresh" if age <= 0 else "stale")
		state.log = "[b]Useful clue:[/b] %s" % clue
		last_event = "clue"
	else:
		var info := {}
		for l in GameData.LOCATIONS:
			if l.id == id:
				info = l
		var clue := GameData.no_sign(pet, loc, info, rng)
		add_clue(clue, "dead-end")
		state.log = "[b]Search result:[/b] %s" % clue
		last_event = "miss"

func _solve(pet: Dictionary, loc: String) -> void:
	var safety := safety_rating()
	var reward: int = int(pet.reward) + safety * 20
	var rep: int = 30 + safety * 8
	var new_companion: bool = (pet.rarity == "Epic" or pet.rarity == "Legendary") and not state.companions.has(pet.name)
	var record := {
		"id": pet.id, "name": pet.name, "species": pet.species, "icon": pet.icon,
		"rarity": pet.rarity, "personality": pet.personality, "foundAt": loc,
		"day": state.day, "photo": "%s %s at %s" % [pet.icon, pet.name, loc],
	}
	state.money = int(state.money) + reward
	state.totalEarned = int(state.totalEarned) + reward
	state.reputation = int(state.reputation) + rep
	state.rescued.append(record)
	state.records.append("Case %d: %s the %s was found at %s on day %d. Personality clue: %s." % [
		state.caseNumber, pet.name, pet.species, loc, state.day, pet.personality])
	state.photos.append(record.photo)
	state.headlines.push_front(GameData.headline(pet, loc, rng))
	if state.headlines.size() > 20:
		state.headlines.resize(20)
	if new_companion:
		state.companions.append(pet.name)
	state.log = "[b]Case solved![/b] You found %s %s at %s. Reward: [b]$%d[/b]. Reputation: [b]+%d[/b]. Card, photo and rescue record unlocked." % [
		pet.icon, pet.name, loc, reward, rep]
	celebration = {
		"icon": pet.icon, "name": pet.name, "species": pet.species, "rarity": pet.rarity,
		"foundAt": loc, "reward": reward, "rep": rep, "newCompanion": new_companion,
		"thankYou": GameData.thank_you(pet.owner, pet, rng),
	}
	last_event = "solved"
	state.activeCase = null
	state.clues = []

func upgrade_agency() -> void:
	var lvl := int(state.agencyLevel)
	if lvl + 1 >= GameData.AGENCY_LEVELS.size():
		state.log = "Your agency is already at the highest level."
		return
	var nxt: Dictionary = GameData.AGENCY_LEVELS[lvl + 1]
	if int(state.money) < nxt.cost:
		state.log = "You need $%d to upgrade to %s." % [nxt.cost, nxt.name]
		return
	state.money = int(state.money) - nxt.cost
	state.agencyLevel = lvl + 1
	state.log = "[b]Agency upgraded![/b] Welcome to %s. %s" % [nxt.name, nxt.desc]

func reset() -> void:
	state = create_default_state()
	celebration = {}
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

# ---- persistence ----

func save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))

func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if parsed is Dictionary:
		state = _merge_over_defaults(parsed)

func _merge_over_defaults(saved: Dictionary) -> Dictionary:
	var s := create_default_state()
	for k in saved:
		s[k] = saved[k]
	return s

## Same format as the web version (base64 of UTF-8 JSON), so saves move between the two.
func export_code() -> String:
	return Marshalls.utf8_to_base64(JSON.stringify(state))

func import_code(code: String) -> bool:
	code = code.strip_edges()
	var b64 := RegEx.create_from_string("^[A-Za-z0-9+/=]+$")
	if b64.search(code) == null:
		return false
	var parsed = JSON.parse_string(Marshalls.base64_to_utf8(code))
	if not (parsed is Dictionary) or not parsed.has("money"):
		return false
	state = _merge_over_defaults(parsed)
	return true

# ---- small helpers ----

static func stars(n: int) -> String:
	return "★".repeat(n) + "☆".repeat(maxi(0, 5 - n))
