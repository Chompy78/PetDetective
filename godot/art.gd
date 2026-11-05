class_name Art
extends Control
## Procedural cartoon art: flat-colour pet portraits and location badges drawn with canvas calls.
## No assets. Use Art.pet("Mochi", 72) / Art.loc("park", 30); unknown keys draw nothing (see has_*).
## All drawing happens in a 100x100 design space scaled to the control's size.

# name -> body, accent (inner ear/belly/markings), bg, ears, tail, extra
const PETS := {
	"Pickles": {"body": "e8a050", "accent": "fff1d6", "bg": "fde7c4", "ears": "pointy", "tail": "stub", "extra": "tongue"},
	"Mochi": {"body": "f4f0ee", "accent": "f9b8c8", "bg": "e3f2fd", "ears": "long", "tail": "puff", "extra": ""},
	"Sparkles": {"body": "3fbf6a", "accent": "f5d130", "bg": "d6f5e0", "ears": "crest", "tail": "feather", "extra": "beak"},
	"Socks": {"body": "4a4a55", "accent": "ffffff", "bg": "e6e0f5", "ears": "pointy", "tail": "curl", "extra": "whiskers"},
	"Buddy": {"body": "7a5230", "accent": "c79a6b", "bg": "d8ecf7", "ears": "floppy", "tail": "wag", "extra": "tongue"},
	"Noodle": {"body": "b48a5a", "accent": "efe0c8", "bg": "f6e2e8", "ears": "round", "tail": "long", "extra": "mask"},
	"Kiwi": {"body": "e0392f", "accent": "2f6fe0", "bg": "fff0c9", "ears": "crest", "tail": "feather", "extra": "beak"},
	"Pepper": {"body": "8cc63f", "accent": "f2e96b", "bg": "fbe8c8", "ears": "none", "tail": "long", "extra": "spots"},
	"Goldie": {"body": "f0c040", "accent": "fff3b0", "bg": "efe3ff", "ears": "floppy", "tail": "wag", "extra": "ribbon"},
	"Whiskerbell": {"body": "f7f1e6", "accent": "d9a066", "bg": "f5e1ff", "ears": "pointy", "tail": "curl", "extra": "crown"},
}

const LOC_COLORS := {
	"park": "7ccf7a", "bakery": "f2b36b", "school": "ef6b5b", "beach": "f6d98a", "forest": "3f8f5a", "vet": "ff8fa3",
	"petshop": "b99af0", "library": "8a6a4a", "market": "f56a6a", "homes": "6bb6e8", "river": "4aa8e8", "plaza": "9aa7c7",
}

var kind := "pet"
var key := ""

static func has_pet(pet_name: String) -> bool:
	return PETS.has(pet_name)

static func has_loc(id: String) -> bool:
	return LOC_COLORS.has(id)

static func pet(pet_name: String, px := 72) -> Art:
	return _make("pet", pet_name, px)

static func loc(id: String, px := 30) -> Art:
	return _make("loc", id, px)

static func _make(k: String, name_: String, px: int) -> Art:
	var a := Art.new()
	a.kind = k
	a.key = name_
	a.custom_minimum_size = Vector2(px, px)
	a.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	a.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return a

func _draw() -> void:
	var s: float = minf(size.x, size.y) / 100.0
	if s <= 0.0:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	if kind == "pet":
		_draw_pet()
	else:
		_draw_loc()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---------- helpers ----------

func _oval(c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, col)

func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, c]), col)

func _eyes(y: float, gap: float, r: float) -> void:
	for sx in [-1.0, 1.0]:
		draw_circle(Vector2(50 + sx * gap, y), r, Color.WHITE)
		draw_circle(Vector2(50 + sx * gap + 0.8, y + 0.5), r * 0.6, Color("2b2b33"))
		draw_circle(Vector2(50 + sx * gap + 2.0, y - 1.2), r * 0.22, Color.WHITE)

# ---------- pets ----------

func _draw_pet() -> void:
	var d: Dictionary = PETS.get(key, {})
	if d.is_empty():
		return
	var body := Color(d.body)
	var acc := Color(d.accent)
	var dark := body.darkened(0.3)
	draw_circle(Vector2(50, 50), 49, Color(d.bg))
	# tail (behind body)
	match d.tail:
		"wag":
			_oval(Vector2(82, 74), Vector2(5, 12), body)
		"stub":
			draw_circle(Vector2(78, 82), 5, body)
		"puff":
			draw_circle(Vector2(80, 82), 8, Color.WHITE)
		"curl":
			draw_arc(Vector2(78, 76), 11, -PI * 0.6, PI * 0.9, 16, body, 6.0)
		"feather":
			_tri(Vector2(62, 82), Vector2(92, 98), Vector2(70, 96), acc)
			_tri(Vector2(60, 80), Vector2(88, 90), Vector2(68, 92), body)
		"long":
			draw_arc(Vector2(80, 82), 12, -PI * 0.2, PI * 0.9, 16, body, 5.0)
	# body
	_oval(Vector2(50, 84), Vector2(26, 20), body)
	_oval(Vector2(50, 88), Vector2(14, 12), acc)
	# ears behind the head
	match d.ears:
		"pointy":
			_tri(Vector2(24, 40), Vector2(28, 8), Vector2(46, 30), body)
			_tri(Vector2(76, 40), Vector2(72, 8), Vector2(54, 30), body)
			_tri(Vector2(30, 32), Vector2(31, 17), Vector2(40, 29), Color("f4a6b5"))
			_tri(Vector2(70, 32), Vector2(69, 17), Vector2(60, 29), Color("f4a6b5"))
		"long":
			_oval(Vector2(36, 16), Vector2(8, 20), body)
			_oval(Vector2(64, 16), Vector2(8, 20), body)
			_oval(Vector2(36, 17), Vector2(4, 14), acc)
			_oval(Vector2(64, 17), Vector2(4, 14), acc)
		"floppy":
			_oval(Vector2(23, 46), Vector2(9, 18), dark)
			_oval(Vector2(77, 46), Vector2(9, 18), dark)
		"round":
			draw_circle(Vector2(28, 26), 8, body)
			draw_circle(Vector2(72, 26), 8, body)
			draw_circle(Vector2(28, 26), 4, acc)
			draw_circle(Vector2(72, 26), 4, acc)
		"crest":
			_tri(Vector2(42, 20), Vector2(50, 0), Vector2(46, 22), acc)
			_tri(Vector2(50, 20), Vector2(58, 2), Vector2(56, 22), acc)
			_tri(Vector2(46, 20), Vector2(36, 4), Vector2(52, 22), body)
	# head
	_oval(Vector2(50, 50), Vector2(30, 27) if d.ears != "none" else Vector2(28, 22), body)
	# muzzle / face patch
	match d.extra:
		"mask":
			_oval(Vector2(50, 48), Vector2(26, 9), dark)
		"spots":
			for p in [Vector2(30, 42), Vector2(68, 38), Vector2(60, 28), Vector2(38, 30)]:
				draw_circle(p, 3.2, dark)
		_:
			if d.extra != "beak":
				_oval(Vector2(50, 60), Vector2(14, 10), acc)
	if d.ears == "crest":
		_oval(Vector2(31, 56), Vector2(6, 5), acc.lightened(0.2))
		_oval(Vector2(69, 56), Vector2(6, 5), acc.lightened(0.2))
	_eyes(46, 12, 5.0)
	# nose / beak
	if d.extra == "beak":
		_tri(Vector2(42, 56), Vector2(58, 56), Vector2(50, 72), Color("f59e0b"))
	else:
		_oval(Vector2(50, 56), Vector2(4.5, 3.2), Color("2b2b33"))
		draw_arc(Vector2(45, 58), 5, 0.1, PI * 0.9, 8, Color("2b2b33"), 1.4)
		draw_arc(Vector2(55, 58), 5, PI * 0.1, PI * 0.9, 8, Color("2b2b33"), 1.4)
	if d.extra == "tongue":
		_oval(Vector2(50, 69), Vector2(4, 5), Color("f06b84"))
	if d.extra == "whiskers":
		for sy in [-2.0, 3.0]:
			draw_line(Vector2(24, 60 + sy), Vector2(38, 59 + sy * 0.5), Color("e8e8f0"), 1.2)
			draw_line(Vector2(76, 60 + sy), Vector2(62, 59 + sy * 0.5), Color("e8e8f0"), 1.2)
	if d.extra == "ribbon":
		_tri(Vector2(50, 78), Vector2(36, 70), Vector2(36, 86), Color("e0392f"))
		_tri(Vector2(50, 78), Vector2(64, 70), Vector2(64, 86), Color("e0392f"))
		draw_circle(Vector2(50, 78), 4, Color("b91c1c"))
	if d.extra == "crown":
		draw_colored_polygon(PackedVector2Array([Vector2(36, 28), Vector2(38, 12), Vector2(44, 22), Vector2(50, 8), Vector2(56, 22), Vector2(62, 12), Vector2(64, 28)]), Color("f5c518"))
		draw_circle(Vector2(50, 20), 2.2, Color("e0392f"))

# ---------- location badges ----------

func _draw_loc() -> void:
	if not LOC_COLORS.has(key):
		return
	var col := Color(LOC_COLORS[key])
	draw_circle(Vector2(50, 50), 49, Color.WHITE)
	draw_circle(Vector2(50, 50), 44, col)
	var w := Color.WHITE
	match key:
		"park":
			draw_rect(Rect2(46, 52, 8, 26), Color("7a4a24"))
			draw_circle(Vector2(50, 40), 20, Color("2f8f46"))
		"bakery":
			_oval(Vector2(50, 54), Vector2(28, 17), Color("c47a2c"))
			for x in [36.0, 50.0, 64.0]:
				draw_line(Vector2(x - 4, 44), Vector2(x + 4, 62), Color("f7d9a0"), 3.0)
		"school":
			draw_rect(Rect2(24, 44, 52, 32), w)
			_tri(Vector2(20, 46), Vector2(80, 46), Vector2(50, 22), Color("b91c1c"))
			draw_rect(Rect2(44, 58, 12, 18), Color("7a4a24"))
		"beach":
			draw_circle(Vector2(66, 32), 12, Color("f59e0b"))
			draw_rect(Rect2(18, 62, 64, 22), Color("4aa8e8"))
			draw_arc(Vector2(30, 62), 10, PI, TAU, 8, w, 3.0)
			draw_arc(Vector2(56, 62), 10, PI, TAU, 8, w, 3.0)
		"forest":
			for x in [34.0, 66.0, 50.0]:
				var top := 24.0 if x == 50.0 else 36.0
				_tri(Vector2(x, top), Vector2(x - 15, top + 34), Vector2(x + 15, top + 34), Color("1f6b3a"))
		"vet":
			draw_rect(Rect2(40, 24, 20, 52), w)
			draw_rect(Rect2(24, 40, 52, 20), w)
		"petshop":
			draw_line(Vector2(32, 68), Vector2(68, 32), w, 9.0)
			for p in [Vector2(28, 62), Vector2(38, 74), Vector2(62, 26), Vector2(72, 38)]:
				draw_circle(p, 7, w)
		"library":
			var cols := [Color("e0392f"), Color("f5c518"), Color("2f6fe0"), Color("2f9f5a")]
			for i in 4:
				draw_rect(Rect2(24 + i * 13, 28 + (i % 2) * 6, 11, 46 - (i % 2) * 6), cols[i])
		"market":
			draw_circle(Vector2(50, 56), 22, Color("d92d2d"))
			draw_line(Vector2(50, 36), Vector2(54, 24), Color("5a3a1a"), 3.0)
			_oval(Vector2(60, 28), Vector2(8, 4), Color("3fae4a"))
		"homes":
			draw_rect(Rect2(28, 48, 44, 28), w)
			_tri(Vector2(22, 50), Vector2(78, 50), Vector2(50, 24), Color("c2410c"))
			draw_rect(Rect2(45, 60, 10, 16), Color("7a4a24"))
		"river":
			for y in [38.0, 54.0, 70.0]:
				draw_arc(Vector2(34, y), 10, PI, TAU, 8, w, 4.0)
				draw_arc(Vector2(56, y), 10, 0.0, PI, 8, w, 4.0)
		"plaza":
			draw_rect(Rect2(30, 64, 40, 10), w)
			draw_rect(Rect2(46, 38, 8, 28), w)
			draw_arc(Vector2(50, 38), 16, PI, TAU, 12, w, 4.0)
			draw_circle(Vector2(50, 28), 4, w)
