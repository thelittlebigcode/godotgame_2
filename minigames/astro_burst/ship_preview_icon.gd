extends Control

## Vista previa pixel art de cada modalidad de nave en el selector de ASTRO BURST '84.

@export var ship_id: int = 1

const COL_APRICOT := Color(0.7176, 0.8471, 0.7569, 1.0)
const COL_PISTACHIO := Color(0.7176, 0.8471, 0.7569, 1.0)
const COL_SKY := Color(0.4980, 0.6863, 0.7686, 1.0)
const COL_OCEAN := Color(0.2392, 0.4353, 0.5569, 1.0)
const COL_VANILLA := Color(0.9686, 0.9451, 0.8902, 1.0)
const COL_STRAWBERRY := Color(0.9137, 0.5294, 0.5529, 1.0)

var _t: float = 0.0
var _ship_tex: ImageTexture = null

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_ship_tex()

func _build_ship_tex() -> void:
	var pal: Dictionary = {
		"D": COL_OCEAN,
		"B": COL_SKY,
		"G": COL_PISTACHIO,
		"A": COL_APRICOT,
		"W": COL_VANILLA,
		"R": COL_STRAWBERRY
	}
	var rows: Array = []
	match ship_id:
		1:
			rows = [
				".......DD.......",
				"......DWWD......",
				"......DWWWD.....",
				".....DWBBWD.....",
				".....DWDDWD.....",
				"....DBWWWWBD....",
				"...DBBWWWWBBD...",
				"..DBBWWDDWWBBD..",
				".DBBWWDRRDWWBBD.",
				"DRBBWWDRRDWWBBRD",
				"DRBWWWWWWWWWWBRD",
				"DDBBWWWWWWWWBBDD",
				"..DDBBWWWWBBDD..",
				"....DDWWWWDD....",
				".....DD..DD.....",
				"................"
			]
		2:
			rows = [
				".......DD.......",
				"......DWWD......",
				"..DD..DWWD..DD..",
				".DGGD.DWWD.DGGD.",
				".DGGDDWDDWDDGGD.",
				".DGGDWGGGGWDGGD.",
				".DGGDWGWWGWDGGD.",
				"DDGGDWGWWGWDGGDD",
				"DGGGDWDRRDWDGGGD",
				"DGGGDWDRRDWDGGGD",
				"DGGGGWWWWWWGGGGD",
				".DDGGWWWWWWGGDD.",
				"...DDWWWWWWDD...",
				"....DDWWWWDD....",
				".....DD..DD.....",
				"................"
			]
		_:
			rows = [
				"......DDDD......",
				".....DWWWWD.....",
				"....DWWBBWWD....",
				"...DWWDDDDWWD...",
				"..DAAWWBBWWAAD..",
				".DAAWWDRRDWWAAD.",
				"DAAAWWDRRDWWAAAD",
				"DAAWWWWWWWWWWAAA",
				"DAAWWDDDDDDWWAAD",
				"DDAAWDDDDDDWAADD",
				".DDAA......AADD.",
				"..DDD......DDD..",
				"..DRD......DRD..",
				"...D........D...",
				"................",
				"................"
			]
	var h: int = rows.size()
	var w: int = rows[0].length()
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var line: String = rows[y]
		for x in range(w):
			img.set_pixel(x, y, pal.get(line[x], Color(0, 0, 0, 0)))
	_ship_tex = ImageTexture.create_from_image(img)

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += delta
		queue_redraw()

func _draw() -> void:
	var c: Vector2 = size * 0.5 + Vector2(0, 4.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.9))
	draw_rect(Rect2(Vector2.ZERO, size), COL_SKY, false, 1.5)

	var flame_h: float = 3.5 + float(int(_t * 20.0) % 3)
	match ship_id:
		1:
			draw_circle(c + Vector2(-7, -15), 2.0, COL_SKY)
			draw_circle(c + Vector2(0, -18), 2.3, COL_VANILLA)
			draw_circle(c + Vector2(7, -15), 2.0, COL_SKY)
		2:
			draw_rect(Rect2(c + Vector2(-6, -20), Vector2(2.5, 8)), COL_PISTACHIO)
			draw_rect(Rect2(c + Vector2(3.5, -20), Vector2(2.5, 8)), COL_PISTACHIO)
		_:
			draw_arc(c + Vector2(0, -10), 9.0, -PI * 0.85, -PI * 0.15, 14, COL_APRICOT, 2.2)
			draw_arc(c + Vector2(0, -10), 9.0, -PI * 0.85, -PI * 0.15, 14, COL_VANILLA, 1.0)

	if _ship_tex != null:
		draw_texture_rect(_ship_tex, Rect2(c - Vector2(14, 14), Vector2(28, 28)), false)

	if ship_id == 3:
		draw_rect(Rect2(c + Vector2(-5, 9), Vector2(2.5, flame_h)), COL_STRAWBERRY)
		draw_rect(Rect2(c + Vector2(2.5, 9), Vector2(2.5, flame_h)), COL_STRAWBERRY)
	else:
		draw_rect(Rect2(c + Vector2(-2, 10), Vector2(4, flame_h)), COL_STRAWBERRY)
