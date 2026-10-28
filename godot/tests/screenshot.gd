extends Node
## Needs a display: godot4 --path godot res://tests/screenshot.tscn -- <outdir>
## Plays a case through the real UI and saves PNGs of each stage.

func _ready() -> void:
	var out := "/tmp"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.remove_absolute(Game.SAVE_PATH)
	var main: Control = load("res://main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	await get_tree().process_frame
	await _shot(out, "1-start")
	main.game.rng.seed = 3
	main._on_new_case()
	await _shot(out, "2-case")
	var pet = main.game.state.activeCase
	main._on_investigate(pet.path[0])
	main._on_investigate("vet" if not pet.path.has("vet") else "beach")
	main.tab_container.current_tab = 1
	await _shot(out, "3-notebook")
	main.tab_container.current_tab = 0
	for i in 3:
		main._on_next_day()
	main._on_investigate(main.game.current_pet_location())
	await _shot(out, "4-celebration")
	main._close_overlay()
	main.tab_container.current_tab = 3
	await _shot(out, "5-hq")
	main.tab_container.current_tab = 4
	await _shot(out, "6-agency")
	DirAccess.remove_absolute(Game.SAVE_PATH)
	get_tree().quit()

func _shot(out: String, name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
