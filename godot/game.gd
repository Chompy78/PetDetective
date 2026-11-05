class_name Game
extends RefCounted
## Pure game logic (no UI). Mirrors the web version's app.js so saves are interchangeable.
## Every mutating method returns nothing; callers re-render from `state` afterwards.

const SAVE_PATH := "user://pawsitive-detectives-save-v2.json"
const LEGACY_SAVE_PATH := "user://pawsitive-detectives-save-v1.json"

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
		"money": 120, "reputation": 0, "agencyLevel": 0, "caseNumber": 0,
		"cases": [], "selectedCase": 0,
		"log": "Welcome to Pawsitive Detectives. Accept your first case, then use the clickable town map to investigate.",
		"rescued": [], "records": [], "photos": [], "headlines": [], "companions": [],
		"lastPetName": null, "tutorialDismissed": false, "soundOn": true, "totalEarned": 0,
		"searchesUsed": 0,
	}

# ---- derived values (computed, never stored) ----

## The currently selected case, or null.
func active_case() -> Variant:
	var i := int(state.selectedCase)
	if i >= 0 and i < state.cases.size():
		return state.cases[i]
	return null

func case_capacity() -> int:
	return int(GameData.AGENCY_LEVELS[int(state.agencyLevel)].activeCases)

func current_pet_location(c: Variant = null) -> String:
	if c == null:
		c = active_case()
	if c == null:
		return ""
	var path: Array = c.path
	return path[mini(int(c.day) - 1, path.size() - 1)]

func searches_per_day() -> int:
	return GameData.BASE_SEARCHES_PER_DAY + int(state.agencyLevel)

func searches_left() -> int:
	return maxi(0, searches_per_day() - int(state.searchesUsed))

func upkeep() -> int:
	return int(GameData.AGENCY_LEVELS[int(state.agencyLevel)].upkeep)

func safety_rating(c: Variant = null) -> int:
	if c == null:
		c = active_case()
	return maxi(1, 6 - (1 if c == null else int(c.day)))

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
	var busy: Array = state.cases.map(func(c): return c.name)
	var pool: Array = unlocked_pets().filter(func(p): return not busy.has(p.name))
	if pool.size() > 1:
		pool = pool.filter(func(p): return p.name != state.lastPetName)
	return pool[rng.randi() % pool.size()]

func new_case() -> void:
	if state.cases.size() >= case_capacity():
		state.log = "Your %s can only run %d case%s at once. Solve one, drop one, or upgrade the agency." % [
			GameData.AGENCY_LEVELS[int(state.agencyLevel)].name, case_capacity(), "" if case_capacity() == 1 else "s"]
		return
	var pet := choose_pet()
	state.lastPetName = pet.name
	state.caseNumber = int(state.caseNumber) + 1
	var case_dict: Dictionary = pet.duplicate(true)
	case_dict["id"] = "%s-%d" % [pet.name, Time.get_ticks_usec()]
	case_dict["path"] = GameData.generate_path(pet.personality, rng)
	case_dict["owner"] = GameData.OWNERS[int(state.caseNumber) % GameData.OWNERS.size()].duplicate()
	case_dict["reward"] = GameData.RARITY_REWARD[pet.rarity]
	case_dict["day"] = 1
	case_dict["clues"] = []
	case_dict["visited"] = []
	case_dict["theory"] = ""
	state.cases.append(case_dict)
	state.selectedCase = state.cases.size() - 1
	state.log = "[b]New case:[/b] %s needs help finding %s %s the %s. Personality: %s." % [
		case_dict.owner.name, pet.icon, pet.name, pet.species, pet.personality]
	state.tutorialDismissed = true

func select_case(i: int) -> void:
	if i >= 0 and i < state.cases.size():
		state.selectedCase = i

func drop_case() -> void:
	var c = active_case()
	if c == null:
		return
	state.cases.remove_at(int(state.selectedCase))
	state.selectedCase = clampi(int(state.selectedCase), 0, maxi(0, state.cases.size() - 1))
	state.log = "You dropped the case for %s." % c.name

func add_clue(c: Dictionary, text: String, type: String) -> void:
	for x in c.clues:
		if x.text == text:
			return
	c.clues.push_front({"text": text, "type": type})

func next_day() -> void:
	if state.cases.is_empty():
		return
	state.searchesUsed = 0
	for c in state.cases:
		c.day = int(c.day) + 1
		if rng.randf() < 0.35:
			add_clue(c, "Fresh rumour: a %s pet may be near %s." % [String(c.personality).to_lower(), location_name(current_pet_location(c))], "rumour")
	# Running costs: pay what the agency owes once per day, but never go below $0.
	var owed := upkeep()
	var paid := mini(owed, int(state.money))
	state.money = int(state.money) - paid
	var note := ""
	if owed > 0:
		note = " Running costs: -$%d." % paid if paid == owed else " Running costs: you could only pay $%d of $%d." % [paid, owed]
	state.log = "[b]New day.[/b] Every trail has moved. Newer clues matter more. Current reward bonus: %s.%s" % [stars(safety_rating()), note]

func investigate(id: String) -> void:
	last_event = ""
	var pet = active_case()
	if pet == null:
		return
	if searches_left() == 0:
		state.log = "[b]Out of searches for today.[/b] Press Next day to keep looking — the trail will move."
		last_event = "miss"
		return
	state.searchesUsed = int(state.searchesUsed) + 1
	var loc := location_name(id)
	if not pet.visited.has(id):
		pet.visited.append(id)
	if id == current_pet_location(pet):
		_solve(pet, loc)
	elif pet.path.has(id):
		var seen_day: int = pet.path.find(id) + 1
		var age: int = int(pet.day) - seen_day
		var clue: String
		if age <= 0:
			clue = "%s has a possible fresh trail near %s." % [pet.name, loc]
		else:
			clue = "%s was seen at %s around day %d. That clue is %d day%s old." % [
				pet.name, loc, seen_day, age, "" if age == 1 else "s"]
		add_clue(pet, clue, "fresh" if age <= 0 else "stale")
		state.log = "[b]Useful clue:[/b] %s" % clue
		last_event = "clue"
	else:
		var info := {}
		for l in GameData.LOCATIONS:
			if l.id == id:
				info = l
		var clue := GameData.no_sign(pet, loc, info, rng)
		add_clue(pet, clue, "dead-end")
		state.log = "[b]Search result:[/b] %s" % clue
		last_event = "miss"

func _solve(pet: Dictionary, loc: String) -> void:
	var safety := safety_rating(pet)
	var reward: int = int(pet.reward) + safety * 20
	var rep: int = 30 + safety * 8
	var new_companion: bool = (pet.rarity == "Epic" or pet.rarity == "Legendary") and not state.companions.has(pet.name)
	var record := {
		"id": pet.id, "name": pet.name, "species": pet.species, "icon": pet.icon,
		"rarity": pet.rarity, "personality": pet.personality, "foundAt": loc,
		"day": pet.day, "photo": "%s %s at %s" % [pet.icon, pet.name, loc],
	}
	state.money = int(state.money) + reward
	state.totalEarned = int(state.totalEarned) + reward
	state.reputation = int(state.reputation) + rep
	state.rescued.append(record)
	state.records.append("Case %d: %s the %s was found at %s on day %d. Personality clue: %s." % [
		state.caseNumber, pet.name, pet.species, loc, pet.day, pet.personality])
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
	state.cases.remove_at(int(state.selectedCase))
	state.selectedCase = clampi(int(state.selectedCase), 0, maxi(0, state.cases.size() - 1))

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
	for p in [SAVE_PATH, LEGACY_SAVE_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

# ---- persistence ----

func save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))

func load_save() -> void:
	var path := SAVE_PATH if FileAccess.file_exists(SAVE_PATH) else LEGACY_SAVE_PATH
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		state = _merge_over_defaults(parsed)

func _merge_over_defaults(saved: Dictionary) -> Dictionary:
	var s := create_default_state()
	for k in saved:
		s[k] = saved[k]
	# v1 saves (and web v1 codes) had one `activeCase` with `day`/`clues` on the top level.
	if saved.get("activeCase") is Dictionary and not saved.has("cases"):
		var c: Dictionary = saved.activeCase.duplicate(true)
		c["day"] = int(saved.get("day", 1))
		c["clues"] = saved.get("clues", [])
		s.cases = [c]
	if not (s.cases is Array):
		s.cases = []
	s.agencyLevel = clampi(int(s.agencyLevel), 0, GameData.AGENCY_LEVELS.size() - 1)
	s.money = maxi(0, int(s.money))
	var fixed: Array = []
	for c in s.cases:
		# drop entries that are not real cases (no pet path) instead of crashing later
		if not (c is Dictionary) or not (c.get("path") is Array) or c.path.is_empty() or not c.has("name"):
			continue
		var cc := {"day": 1, "clues": [], "visited": [], "theory": ""}
		cc.merge(c, true)
		fixed.append(cc)
	s.cases = fixed
	for k in ["activeCase", "day", "clues"]:
		s.erase(k)
	s.selectedCase = clampi(int(s.selectedCase), 0, maxi(0, s.cases.size() - 1))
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
