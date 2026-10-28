extends SceneTree
## Headless smoke test: godot4 --headless --path godot --script tests/smoke.gd
## Exits non-zero on any failed check.

var failures := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		print("ok   ", msg)
	else:
		failures += 1
		printerr("FAIL ", msg)

func _init() -> void:
	var g := Game.new(42)
	check(g.state.activeCase == null, "starts with no case")

	# Full case: wait out the trail, then check the pet's real location.
	g.new_case()
	check(g.state.activeCase != null and g.state.caseNumber == 1, "new case accepted")
	var pet: Dictionary = g.state.activeCase
	var dead_end := ""
	for l in GameData.LOCATIONS:
		if not pet.path.has(l.id):
			dead_end = l.id
			break
	g.investigate(dead_end)
	check(g.last_event == "miss" and g.state.clues.size() == 1, "dead-end adds a clue")
	g.add_clue(g.state.clues[0].text, "dead-end")
	check(g.state.clues.size() == 1, "duplicate clue not added twice")
	g.next_day()
	check(g.state.day == 2 and g.safety_rating() == 4, "next day lowers bonus")
	var where := g.current_pet_location()
	check(where == pet.path[1], "pet moved along its path")
	var money_before: int = g.state.money
	g.investigate(where)
	check(g.last_event == "solved" and g.state.activeCase == null, "case solved at right place")
	check(g.state.money == money_before + int(pet.reward) + 4 * 20, "reward includes safety bonus")
	check(g.state.rescued.size() == 1 and g.state.headlines.size() == 1, "records and headline added")
	check(g.celebration.has("thankYou"), "celebration prepared")

	# Search limit + running costs.
	var g6 := Game.new(5)
	g6.new_case()
	check(g6.searches_left() == 3, "3 searches at level 0")
	var d6 := ""
	for l in GameData.LOCATIONS:
		if not g6.state.activeCase.path.has(l.id):
			d6 = l.id
			break
	for i in 3:
		g6.investigate(d6)
	check(g6.searches_left() == 0, "searches used up")
	var clues_before: int = g6.state.clues.size()
	g6.investigate(g6.state.activeCase.path[0])
	check(g6.state.activeCase != null and g6.state.clues.size() == clues_before, "blocked when out of searches")
	g6.state.money = 5
	g6.state.agencyLevel = 1
	g6.next_day()
	check(g6.searches_left() == 4, "next day refreshes searches (4 at level 1)")
	check(g6.state.money == 0, "upkeep capped at available money")
	g6.state.money = 100
	g6.next_day()
	check(g6.state.money == 90, "upkeep charged")

	# Reset must not share arrays with the previous state (the bug fixed in the JS version).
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

	# Every blueprint can be solved and path ends make sense.
	for bp in GameData.PET_BLUEPRINTS:
		var g2 := Game.new(1)
		g2.state.reputation = 9999
		g2.state.activeCase = bp.duplicate(true)
		g2.state.activeCase.merge({"id": "x", "owner": GameData.OWNERS[0], "reward": GameData.RARITY_REWARD[bp.rarity], "visited": [], "theory": ""})
		for d in 3:
			g2.next_day()
		g2.investigate(g2.current_pet_location())
		check(g2.last_event == "solved", "%s solvable" % bp.name)
		check(g2.state.companions.has(bp.name) == (bp.rarity in ["Epic", "Legendary"]), "%s companion rule" % bp.name)

	# Save round trip + web-compatible export code.
	var g3 := Game.new(7)
	g3.new_case()
	g3.state.money = 777
	g3.save()
	var g4 := Game.new(7)
	g4.load_save()
	check(g4.state.money == 777 and g4.state.activeCase != null, "save/load round trip")
	var code := g3.export_code()
	var g5 := Game.new(7)
	check(g5.import_code(code) and g5.state.money == 777, "export/import code")
	check(not g5.import_code("not a save"), "bad code rejected")
	g3.reset()

	print("\n", "ALL PASSED" if failures == 0 else "%d FAILED" % failures)
	quit(0 if failures == 0 else 1)
