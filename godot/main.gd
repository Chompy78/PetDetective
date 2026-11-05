extends Control
## UI for Pawsitive Detectives. Everything is built in code and rebuilt by render(),
## mirroring the web version's "state changes -> render()" model.

const TABS := ["🗺️ Map", "📓 Notebook", "📚 Collection", "🏆 HQ", "🏢 Agency", "✅ Task List"]
const BG := Color("fff7e6")
const CARD := Color("ffffff")
const INK := Color("2b2d42")

var game := Game.new()
var sfx := Sfx.new()

var header_box: HBoxContainer
var log_label: RichTextLabel
var tab_container: TabContainer
var tab_boxes: Array[VBoxContainer] = []
var overlay: Control
var margin: MarginContainer
var action_bar: HBoxContainer
const BASE_MARGIN := 12

func _ready() -> void:
	game.load_save()
	sfx.enabled = bool(game.state.soundOn)
	add_child(sfx)
	_build_shell()
	render()

func _build_shell() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	apply_safe_area(DisplayServer.get_display_safe_area(), DisplayServer.screen_get_size())
	get_viewport().size_changed.connect(func():
		apply_safe_area(DisplayServer.get_display_safe_area(), DisplayServer.screen_get_size()))

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	header_box = HBoxContainer.new()
	header_box.add_theme_constant_override("separation", 14)
	root.add_child(header_box)

	var log_panel := _card()
	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.fit_content = true
	log_label.custom_minimum_size = Vector2(0, 44)
	log_label.add_theme_color_override("default_color", INK)
	log_panel.get_child(0).add_child(log_label)
	root.add_child(log_panel)

	action_bar = HBoxContainer.new()
	action_bar.add_theme_constant_override("separation", 8)
	root.add_child(action_bar)

	tab_container = TabContainer.new()
	tab_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab_container.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	for pair in [["tab_selected", Color("ffffff")], ["tab_unselected", Color("f0e2bd")], ["tab_hovered", Color("f7ecce")]]:
		var tsb := StyleBoxFlat.new()
		tsb.bg_color = pair[1]
		tsb.set_corner_radius_all(8)
		tsb.corner_radius_bottom_left = 0
		tsb.corner_radius_bottom_right = 0
		tsb.set_content_margin_all(8)
		tab_container.add_theme_stylebox_override(pair[0], tsb)
	tab_container.add_theme_font_size_override("font_size", 16)
	tab_container.add_theme_color_override("font_selected_color", INK)
	tab_container.add_theme_color_override("font_unselected_color", Color("6b7280"))
	tab_container.add_theme_color_override("font_hovered_color", INK)
	root.add_child(tab_container)
	for t in TABS:
		var sc := ScrollContainer.new()
		sc.name = t
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 8)
		sc.add_child(box)
		tab_container.add_child(sc)
		tab_boxes.append(box)

## Keeps content out of camera cutouts / rounded corners. `safe` and `screen` are in screen pixels.
func apply_safe_area(safe: Rect2i, screen: Vector2i) -> void:
	var left := 0.0
	var right := 0.0
	var top := 0.0
	var bottom := 0.0
	var win := Vector2(DisplayServer.window_get_size())
	var view := get_viewport().get_visible_rect().size
	if safe.size.x > 0 and screen.x > 0 and win.x > 0:
		var k := view.x / win.x   # screen pixels -> viewport units (the window fills the screen on phones)
		left = maxf(0.0, safe.position.x) * k
		right = maxf(0.0, screen.x - safe.end.x) * k
		top = maxf(0.0, safe.position.y) * k
		bottom = maxf(0.0, screen.y - safe.end.y) * k
	margin.add_theme_constant_override("margin_left", BASE_MARGIN + int(left))
	margin.add_theme_constant_override("margin_right", BASE_MARGIN + int(right))
	margin.add_theme_constant_override("margin_top", BASE_MARGIN + int(top))
	margin.add_theme_constant_override("margin_bottom", BASE_MARGIN + int(bottom))

# ---------- small builders ----------

func _card() -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = CARD
	sb.set_corner_radius_all(14)
	sb.set_border_width_all(2)
	sb.border_color = Color("e8d9b5")
	sb.set_content_margin_all(12)
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	p.add_child(inner)
	return p

func _label(text: String, size := 16, color := INK, bold := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _button(text: String, color: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.6))
	for s in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = color.lightened(0.12) if s == "hover" else (color.darkened(0.15) if s == "pressed" else color)
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(10)
		b.add_theme_stylebox_override(s, sb)
	b.pressed.connect(cb)
	return b

func _bar(pct: int, caption: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	var pb := ProgressBar.new()
	pb.value = pct
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(0, 14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("f59e0b")
	fill.set_corner_radius_all(7)
	var track := StyleBoxFlat.new()
	track.bg_color = Color("efe6cf")
	track.set_corner_radius_all(7)
	pb.add_theme_stylebox_override("fill", fill)
	pb.add_theme_stylebox_override("background", track)
	v.add_child(pb)
	v.add_child(_label(caption, 13, Color("6b7280")))
	return v

func _badge(rarity: String) -> Label:
	var l := _label(rarity, 13, GameData.RARITY_COLOR.get(rarity, INK), true)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return l

func _clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()

func _inner(card: PanelContainer) -> VBoxContainer:
	return card.get_child(0)

# ---------- actions (each saves, then re-renders) ----------

func _commit() -> void:
	game.save()
	if game.last_event != "":
		sfx.play(game.last_event)
		game.last_event = ""
	render()

func _on_new_case() -> void:
	game.new_case()
	tab_container.current_tab = 0
	_commit()

func _on_investigate(id: String) -> void:
	game.investigate(id)
	_commit()
	if not game.celebration.is_empty():
		_show_celebration()

func _on_select_case(i: int) -> void:
	game.select_case(i)
	_commit()

func _on_drop() -> void:
	game.drop_case()
	_commit()

func _on_next_day() -> void:
	game.next_day()
	_commit()

func _on_upgrade() -> void:
	game.upgrade_agency()
	_commit()

func _on_reset() -> void:
	_confirm("Reset the agency and start again?", func():
		game.reset()
		render())

func _on_toggle_sound() -> void:
	game.state.soundOn = not game.state.soundOn
	sfx.enabled = game.state.soundOn
	_commit()

# ---------- overlays ----------

func _open_overlay(content: Control) -> void:
	_close_overlay()
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	content.custom_minimum_size = Vector2(440, 0)
	center.add_child(content)
	add_child(overlay)

func _close_overlay() -> void:
	if overlay:
		overlay.queue_free()
		overlay = null

func _confirm(msg: String, on_yes: Callable) -> void:
	var card := _card()
	_inner(card).add_child(_label(msg, 18))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_button("Yes", Color("ef4444"), func():
		_close_overlay()
		on_yes.call()))
	row.add_child(_button("Cancel", Color("6b7280"), _close_overlay))
	_inner(card).add_child(row)
	_open_overlay(card)

func _show_celebration() -> void:
	var c := game.celebration
	game.celebration = {}
	var card := _card()
	var v := _inner(card)
	v.add_child(_label("🎉 Case Solved!", 26, INK, true))
	v.add_child(_label("%s %s the %s" % [c.icon, c.name, c.species], 22, INK, true))
	v.add_child(_badge(c.rarity))
	v.add_child(_label("Found at %s" % c.foundAt, 16))
	v.add_child(_label("Reward: $%d   •   Reputation: +%d" % [c.reward, c.rep], 16, Color("15803d"), true))
	var letter := _label("✉️ " + c.thankYou, 15, Color("7c4a03"))
	v.add_child(letter)
	if c.newCompanion:
		v.add_child(_label("🐾 %s joins your agency as a companion!" % c.name, 16, Color("a855f7"), true))
	v.add_child(_button("Awesome!", Color("22c55e"), _close_overlay))
	_open_overlay(card)

func _show_photo(text: String) -> void:
	var card := _card()
	_inner(card).add_child(_label(text, 28, INK, true))
	_inner(card).add_child(_button("Close", Color("6b7280"), _close_overlay))
	_open_overlay(card)

func _show_import() -> void:
	var card := _card()
	var v := _inner(card)
	v.add_child(_label("Paste your save code (works with the web version too):", 16))
	var edit := TextEdit.new()
	edit.custom_minimum_size = Vector2(0, 100)
	edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	v.add_child(edit)
	var msg := _label("", 14, Color("ef4444"))
	v.add_child(msg)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_button("Load", Color("3b82f6"), func():
		if game.import_code(edit.text):
			_close_overlay()
			_commit()
		else:
			msg.text = "That save code could not be read."))
	row.add_child(_button("Cancel", Color("6b7280"), _close_overlay))
	v.add_child(row)
	_open_overlay(card)

# ---------- render ----------

func render() -> void:
	var s := game.state
	_clear(header_box)
	var title := _label("🐾 Pawsitive Detectives", 24, INK, true)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	header_box.add_child(title)
	header_box.add_child(_label("💰 $%d" % s.money, 18, Color("15803d"), true))
	header_box.add_child(_label("⭐ %d Rep — %s" % [s.reputation, game.tier_name()], 16))
	var cur = game.active_case()
	if cur != null:
		header_box.add_child(_label("📅 Day %d" % cur.day, 16))
	header_box.add_child(_label("📂 %d/%d cases" % [s.cases.size(), game.case_capacity()], 16))
	if cur != null:
		header_box.add_child(_label("🔎 %d/%d searches" % [game.searches_left(), game.searches_per_day()], 16, Color("0369a1") if game.searches_left() > 0 else Color("dc2626"), true))
	header_box.add_child(_button("🔊 On" if s.soundOn else "🔇 Off", Color("6b7280"), _on_toggle_sound))
	for hl in header_box.get_children():
		if hl is Label:
			hl.autowrap_mode = TextServer.AUTOWRAP_OFF
	log_label.text = s.log
	_render_actions()

	_render_map(tab_boxes[0])
	_render_notebook(tab_boxes[1])
	_render_collection(tab_boxes[2])
	_render_hq(tab_boxes[3])
	_render_agency(tab_boxes[4])
	_render_tasks(tab_boxes[5])

func _render_actions() -> void:
	_clear(action_bar)
	var big := Vector2(0, 52)
	var buttons: Array[Button] = []
	if game.state.cases.is_empty():
		buttons.append(_button("🔍 Accept new case", Color("22c55e"), _on_new_case))
	else:
		buttons.append(_button("📅 Next day", Color("3b82f6"), _on_next_day))
		if game.state.cases.size() < game.case_capacity():
			buttons.append(_button("➕ Take another case", Color("22c55e"), _on_new_case))
		buttons.append(_button("✖ Drop case", Color("6b7280"), func():
			_confirm("Drop the case for %s? Its clues will be lost." % game.active_case().name, _on_drop)))
	for b in buttons:
		b.custom_minimum_size = big
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 20)
		action_bar.add_child(b)

func _render_map(box: VBoxContainer) -> void:
	_clear(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)

	# Case panel
	var case_card := _card()
	case_card.custom_minimum_size = Vector2(320, 0)
	case_card.size_flags_horizontal = Control.SIZE_FILL
	var cv := _inner(case_card)
	var pet = game.active_case()
	if pet == null:
		cv.add_child(_label("📋 Case Board", 20, INK, true))
		cv.add_child(_label("No active case. Start a new case to help a lost pet."))
		cv.add_child(_button("Upgrade agency", Color("8b5cf6"), _on_upgrade))
		var p := game.agency_progress()
		var nxt_i: int = int(game.state.agencyLevel) + 1
		if nxt_i < GameData.AGENCY_LEVELS.size():
			var n: Dictionary = GameData.AGENCY_LEVELS[nxt_i]
			cv.add_child(_label("Next upgrade: %s — $%d" % [n.name, n.cost]))
			cv.add_child(_bar(p.pct, p.label))
		cv.add_child(_button("⚠️ Reset save", Color("ef4444"), _on_reset))
	else:
		var safety := game.safety_rating()
		cv.add_child(_label("🔎 Active Case %d/%d" % [game.state.cases.size(), game.case_capacity()], 20, INK, true))
		if game.state.cases.size() > 1:
			var sw := HFlowContainer.new()
			for i in game.state.cases.size():
				var cc: Dictionary = game.state.cases[i]
				sw.add_child(_button("%s %s · day %d" % [cc.icon, cc.name, cc.day], Color("3b82f6") if i == int(game.state.selectedCase) else Color("94a3b8"), _on_select_case.bind(i)))
			cv.add_child(sw)
		cv.add_child(_label("%s %s" % [pet.icon, pet.name], 22, INK, true))
		cv.add_child(_label("%s •" % pet.species))
		cv.add_child(_badge(pet.rarity))
		cv.add_child(_label("Personality: %s" % pet.personality, 15, INK, true))
		cv.add_child(_label("💡 " + GameData.PERSONALITY_TIPS.get(pet.personality, "Follow the clues to learn its habits."), 14, Color("7c4a03")))
		cv.add_child(_label("Owner: %s %s." % [pet.owner.name, pet.owner.blurb], 14))
		cv.add_child(_label("Base reward: $%d" % pet.reward, 15))
		cv.add_child(_label("Reward bonus: %s" % Game.stars(safety), 16, Color("d97706"), true))
		cv.add_child(_label(GameData.TRAIL_CAPTIONS.get(safety, GameData.TRAIL_CAPTIONS[1]), 13, Color("6b7280")))
	row.add_child(case_card)

	# Map grid
	var map_card := _card()
	map_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mv := _inner(map_card)
	mv.add_child(_label("🗺️ Town Map", 20, INK, true))
	mv.add_child(_label("Tap a place to investigate it. %d searches a day — press Next day when you run out." % game.searches_per_day() if pet else "Accept a case to start investigating.", 14, Color("6b7280")))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for l in GameData.LOCATIONS:
		var visited: bool = pet != null and pet.visited.has(l.id)
		var has_art := Art.has_loc(l.id)
		var b := _button("%s\n%s" % ["" if has_art else l.icon, l.name], Color("0ea5e9") if not visited else Color("94a3b8"), _on_investigate.bind(l.id))
		if has_art:
			var badge := Art.loc(l.id, 28)
			badge.anchor_left = 0.5
			badge.anchor_right = 0.5
			badge.offset_left = -14
			badge.offset_right = 14
			badge.offset_top = 5
			badge.offset_bottom = 33
			b.add_child(badge)
		b.disabled = pet == null
		b.custom_minimum_size = Vector2(110, 72)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)
	mv.add_child(grid)
	row.add_child(map_card)

func _render_notebook(box: VBoxContainer) -> void:
	_clear(box)
	var card := _card()
	var v := _inner(card)
	v.add_child(_label("📓 Detective Notebook", 20, INK, true))
	var s := game.state
	var cur = game.active_case()
	if cur == null:
		v.add_child(_label("Accept a case to start taking notes."))
	else:
		if Art.has_pet(cur.name):
			v.add_child(Art.pet(cur.name, 88))
		v.add_child(_label("Clues for %s %s (newest first):" % [cur.icon, cur.name], 15))
		if cur.clues.is_empty():
			v.add_child(_label("No clues yet — investigate a place on the map."))
		const META := {"fresh": "🟢", "stale": "🟡", "dead-end": "⚪", "rumour": "💬"}
		for c in cur.clues:
			var text: String = c if c is String else c.text
			var type: String = "" if c is String else c.type
			v.add_child(_label("%s %s" % [META.get(type, "🔎"), text], 15))
		v.add_child(_label("✍️ My theory", 16, INK, true))
		var theory := TextEdit.new()
		theory.custom_minimum_size = Vector2(0, 90)
		theory.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		theory.text = str(cur.get("theory", ""))
		theory.placeholder_text = "Where do you think the pet is heading?"
		v.add_child(theory)
		v.add_child(_button("Save theory", Color("3b82f6"), func():
			cur.theory = theory.text
			s.log = "Theory saved to your notebook."
			game.save()
			log_label.text = s.log))
	box.add_child(card)

func _render_collection(box: VBoxContainer) -> void:
	_clear(box)
	var s := game.state
	var card := _card()
	var v := _inner(card)
	v.add_child(_label("📚 Pet Collection (%d)" % s.rescued.size(), 20, INK, true))
	if s.rescued.is_empty():
		v.add_child(_label("No pets rescued yet. Solve a case to add a card."))
	var grid := GridContainer.new()
	grid.columns = 4
	for p in s.rescued:
		var c := _card()
		_inner(c).add_child(Art.pet(p.name, 72) if Art.has_pet(p.name) else _label(p.icon, 34))
		_inner(c).add_child(_label(p.name, 16, INK, true))
		_inner(c).add_child(_badge(p.rarity))
		_inner(c).add_child(_label("Found at %s" % p.foundAt, 13, Color("6b7280")))
		grid.add_child(c)
	v.add_child(grid)
	box.add_child(card)

	var news := _card()
	var nv := _inner(news)
	nv.add_child(_label("📰 Town Gazette", 20, INK, true))
	if s.headlines.is_empty():
		nv.add_child(_label("No headlines yet."))
	for h in s.headlines:
		nv.add_child(_label("• " + h, 15))
	box.add_child(news)

func _render_hq(box: VBoxContainer) -> void:
	_clear(box)
	var s := game.state
	var card := _card()
	var v := _inner(card)
	v.add_child(_label("🏆 HQ Display Room", 20, INK, true))
	if s.rescued.is_empty():
		v.add_child(_label("Nothing on display yet — solve your first case to start filling the trophy shelf."))
		box.add_child(card)
		return
	v.add_child(_label("🏅 Trophy Shelf", 17, INK, true))
	var sorted: Array = s.rescued.duplicate()
	sorted.sort_custom(func(a, b): return GameData.RARITY_RANK.get(a.rarity, 0) > GameData.RARITY_RANK.get(b.rarity, 0))
	var grid := GridContainer.new()
	grid.columns = 4
	for p in sorted:
		var c := _card()
		_inner(c).add_child(_label(p.icon, 34))
		_inner(c).add_child(_label(p.name, 16, INK, true))
		_inner(c).add_child(_badge(p.rarity))
		grid.add_child(c)
	v.add_child(grid)
	v.add_child(_label("🐾 Companions", 17, INK, true))
	if s.companions.is_empty():
		v.add_child(_label("No companions yet — rescue an Epic or Legendary pet."))
	else:
		v.add_child(_label(", ".join(s.companions), 16))
	v.add_child(_label("📸 Photo Strip (tap to enlarge)", 17, INK, true))
	var flow := HFlowContainer.new()
	var photos: Array = s.photos.duplicate()
	photos.reverse()
	for ph in photos:
		flow.add_child(_button(ph, Color("f59e0b"), _show_photo.bind(ph)))
	v.add_child(flow)
	box.add_child(card)

func _render_agency(box: VBoxContainer) -> void:
	_clear(box)
	var s := game.state
	var lvl: Dictionary = GameData.AGENCY_LEVELS[int(s.agencyLevel)]
	var card := _card()
	var v := _inner(card)
	v.add_child(_label("🏢 Agency", 20, INK, true))
	v.add_child(_label("Current HQ: %s — %s" % [lvl.name, lvl.desc]))
	v.add_child(_label("Active case capacity: %d (%d running)" % [lvl.activeCases, s.cases.size()]))
	v.add_child(_label("Searches per day: %d" % game.searches_per_day()))
	v.add_child(_label("Running costs: %s" % (("$%d per case day" % lvl.upkeep) if lvl.upkeep > 0 else "Free — the garage costs nothing to run")))
	var nxt_i: int = int(s.agencyLevel) + 1
	if nxt_i < GameData.AGENCY_LEVELS.size():
		var n: Dictionary = GameData.AGENCY_LEVELS[nxt_i]
		var p := game.agency_progress()
		v.add_child(_bar(p.pct, p.label))
		v.add_child(_button("Upgrade to %s — $%d" % [n.name, n.cost], Color("8b5cf6"), _on_upgrade))
	else:
		v.add_child(_label("Fully upgraded!", 16, Color("15803d"), true))
	var rp := game.reputation_progress()
	v.add_child(_label("Reputation", 16, INK, true))
	v.add_child(_bar(rp.pct, rp.label))
	v.add_child(_label("📊 Career Stats", 17, INK, true))
	v.add_child(_label("Cases attempted: %d\nPets rescued: %d\nLifetime earnings: $%d" % [s.caseNumber, s.rescued.size(), s.totalEarned]))
	v.add_child(_label("💾 Backup & Restore", 17, INK, true))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_button("📋 Copy save code", Color("3b82f6"), func():
		DisplayServer.clipboard_set(game.export_code())
		s.log = "Save code copied to clipboard! Paste it somewhere safe."
		log_label.text = s.log))
	row.add_child(_button("📥 Load save code", Color("6b7280"), _show_import))
	v.add_child(row)
	v.add_child(_label("📁 Rescue Records", 17, INK, true))
	if s.records.is_empty():
		v.add_child(_label("No rescue records yet."))
	var recs: Array = s.records.duplicate()
	recs.reverse()
	for r in recs:
		v.add_child(_label(r, 14))
	v.add_child(_button("⚠️ Reset save", Color("ef4444"), _on_reset))
	box.add_child(card)

func _render_tasks(box: VBoxContainer) -> void:
	_clear(box)
	var card := _card()
	_inner(card).add_child(_label("✅ Design Task List", 20, INK, true))
	var i := 1
	for t in GameData.DESIGN_TASKS:
		_inner(card).add_child(_label("%d. %s" % [i, t], 15))
		i += 1
	box.add_child(card)
