extends SceneTree
## Headless logic test: godot4 --headless --path godot --script tests/smoke.gd
## Exits non-zero on any failed check.

var failures := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		print("ok   ", msg)
	else:
		failures += 1
		printerr("FAIL ", msg)

func dead_end_for(c: Dictionary) -> String:
	for l in GameData.LOCATIONS:
		if not c.path.has(l.id):
			return l.id
	return ""

func _init() -> void:
	var g := Game.new(42)
	check(g.active_case() == null, "starts with no case")

	# Full case: wait out the trail, then check the pet's real location.
	g.new_case()
	check(g.active_case() != null and g.state.caseNumber == 1, "new case accepted")
	var pet: Dictionary = g.active_case()
	g.investigate(dead_end_for(pet))
	check(g.last_event == "miss" and pet.clues.size() == 1, "dead-end adds a clue")
	g.add_clue(pet, pet.clues[0].text, "dead-end")
	check(pet.clues.size() == 1, "duplicate clue not added twice")
	g.next_day()
	check(pet.day == 2 and g.safety_rating() == 4, "next day lowers bonus")
	var where := g.current_pet_location()
	check(where == pet.path[1], "pet moved along its path")
	var money_before: int = g.state.money
	g.investigate(where)
	check(g.last_event == "solved" and g.active_case() == null, "case solved at right place")
	check(g.state.money == money_before + int(pet.reward) + 4 * 20, "reward includes safety bonus")
	check(g.state.rescued.size() == 1 and g.state.headlines.size() == 1, "records and headline added")
	check(g.celebration.has("thankYou"), "celebration prepared")

	# Personality-driven paths, every personality, many runs.
	var bad := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for bp in GameData.PET_BLUEPRINTS:
		var fav: Array = GameData.PERSONALITY_AFFINITY[bp.personality]
		for i in 300:
			var p := GameData.generate_path(bp.personality, rng)
			var on := 0
			for stop in p:
				if fav.has(stop):
					on += 1
			var ids := GameData.LOCATIONS.map(func(l): return l.id)
			if p.size() != 4 or on < 2 or p.any(func(x): return not ids.has(x)):
				bad += 1
			var seen := {}
			for stop in p:
				seen[stop] = true
			if seen.size() != 4:
				bad += 1
	check(bad == 0, "paths: 4 distinct valid stops, >=2 on-personality (10 personalities x 300)")

	# Search limit + running costs.
	var g6 := Game.new(5)
	g6.new_case()
	check(g6.searches_left() == 3, "3 searches at level 0")
	for i in 3:
		g6.investigate(dead_end_for(g6.active_case()))
	check(g6.searches_left() == 0, "searches used up")
	var clues_before: int = g6.active_case().clues.size()
	g6.investigate(g6.active_case().path[0])
	check(g6.active_case() != null and g6.active_case().clues.size() == clues_before, "blocked when out of searches")
	g6.state.money = 5
	g6.state.agencyLevel = 1
	g6.next_day()
	check(g6.searches_left() == 4, "next day refreshes searches (4 at level 1)")
	check(g6.state.money == 0, "upkeep capped at available money")
	g6.state.money = 100
	g6.next_day()
	check(g6.state.money == 90, "upkeep charged")

	# Multiple cases.
	var g7 := Game.new(9)
	g7.new_case()
	g7.new_case()
	check(g7.state.cases.size() == 1, "second case refused at capacity 1")
	g7.state.agencyLevel = 1
	g7.new_case()
	check(g7.state.cases.size() == 2 and g7.state.cases[0].name != g7.state.cases[1].name, "second case at level 1, different pet")
	check(g7.state.selectedCase == 1, "new case selected")
	g7.state.money = 100
	g7.next_day()
	check(g7.state.cases.all(func(c): return c.day == 2), "next day advances every case")
	check(g7.state.money == 90, "upkeep charged once, not per case")
	g7.select_case(0)
	var c0: Dictionary = g7.active_case()
	g7.investigate(g7.current_pet_location(c0))
	check(g7.last_event == "solved" and g7.state.cases.size() == 1 and not g7.state.cases.has(c0), "solving removes only that case")
	check(g7.state.selectedCase == 0 and g7.active_case() != null, "selection stays valid")
	g7.drop_case()
	check(g7.state.cases.is_empty() and g7.active_case() == null, "drop case")
	g7.new_case()
	g7.new_case()
	g7.state.searchesUsed = 0
	for c in g7.state.cases:
		g7.select_case(g7.state.cases.find(c))
		g7.investigate(dead_end_for(c))
	check(g7.state.searchesUsed == 2, "search budget shared between cases")

	# v1 save migration (also covers importing a v1 web save code).
	var legacy := {"money": 500, "day": 3, "agencyLevel": 1, "caseNumber": 4,
		"activeCase": {"id": "x", "name": "Buddy", "species": "Labrador", "icon": "🐕", "rarity": "Common",
			"personality": "Water Chaser", "path": ["park", "river", "beach", "river"],
			"owner": {"name": "A", "blurb": "b"}, "reward": 120, "visited": []},
		"clues": [{"text": "old clue", "type": "stale"}]}
	var g8 := Game.new(1)
	check(g8.import_code(Marshalls.utf8_to_base64(JSON.stringify(legacy))), "v1 code imports")
	check(g8.state.cases.size() == 1 and int(g8.state.cases[0].day) == 3, "v1 migrated: case keeps its day")
	check(g8.state.cases[0].clues.size() == 1 and not g8.state.has("activeCase") and not g8.state.has("day"), "v1 migrated: clues moved, old fields gone")

	# Reset must not share arrays with the previous state.
	g.reset()
	check(g.state.rescued.is_empty() and g.state.headlines.is_empty(), "reset clears collections")
	var a := Game.create_default_state()
	var b := Game.create_default_state()
	a.rescued.append(1)
	check(b.rescued.is_empty(), "default states do not share arrays")

	# Agency upgrade.
	g.upgrade_agency()
	check(g.state.agencyLevel == 0, "cannot upgrade without money")
	g.state.money = 400
	g.upgrade_agency()
	check(g.state.agencyLevel == 1 and g.state.money == 50, "upgrade spends money")

	# Pet unlocks by reputation.
	check(g.unlocked_pets().size() == 5, "5 pets at 0 rep")
	g.state.reputation = 300
	check(g.unlocked_pets().size() == 8, "8 pets at 300 rep")
	g.state.reputation = 900
	check(g.unlocked_pets().size() == 10, "all pets at 900 rep")
	check(g.tier_name() == "Master Detective", "tier name")

	# Every blueprint can be solved.
	for bp in GameData.PET_BLUEPRINTS:
		var g2 := Game.new(1)
		var cd: Dictionary = bp.duplicate(true)
		cd.merge({"id": "x", "path": GameData.generate_path(bp.personality, g2.rng), "owner": GameData.OWNERS[0],
			"reward": GameData.RARITY_REWARD[bp.rarity], "day": 1, "clues": [], "visited": [], "theory": ""})
		g2.state.cases = [cd]
		for d in 3:
			g2.next_day()
		g2.investigate(g2.current_pet_location())
		check(g2.last_event == "solved", "%s solvable" % bp.name)
		check(g2.state.companions.has(bp.name) == (bp.rarity in ["Epic", "Legendary"]), "%s companion rule" % bp.name)

	# Save round trip + export code.
	var g3 := Game.new(7)
	g3.new_case()
	g3.state.money = 777
	g3.save()
	var g4 := Game.new(7)
	g4.load_save()
	check(g4.state.money == 777 and g4.active_case() != null, "save/load round trip")
	var code := g3.export_code()
	var g5 := Game.new(7)
	check(g5.import_code(code) and g5.state.money == 777 and g5.state.cases.size() == 1, "export/import code")
	check(not g5.import_code("not a save"), "bad code rejected")
	g3.reset()

	print("\n", "ALL PASSED" if failures == 0 else "%d FAILED" % failures)
	quit(0 if failures == 0 else 1)
