extends Control

## Vista previa visual de cada modalidad de nave en el selector de ASTRO BURST '84.

@export var ship_id: int = 1

const COL_APRICOT := Color(0.9490, 0.8431, 0.7137, 1.0)
const COL_PISTACHIO := Color(0.7176, 0.8471, 0.7569, 1.0)
const COL_SKY := Color(0.4980, 0.6863, 0.7686, 1.0)
const COL_OCEAN := Color(0.2392, 0.4353, 0.5569, 1.0)
const COL_VANILLA := Color(0.9686, 0.9451, 0.8902, 1.0)
const COL_STRAWBERRY := Color(0.9137, 0.5294, 0.5529, 1.0)

var _t: float = 0.0

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += delta
		queue_redraw()

func _draw() -> void:
	var c: Vector2 = size * 0.5 + Vector2(0, 6.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.9))
	draw_rect(Rect2(Vector2.ZERO, size), COL_SKY, false, 1.5)

	var flame_h: float = 3.5 + float(int(_t * 20.0) % 3)
	match ship_id:
		1:
			# Nave 1: Nova Spread + bolitas
			draw_circle(c + Vector2(-8, -14), 2.2, COL_SKY)
			draw_circle(c + Vector2(0, -18), 2.5, COL_VANILLA)
			draw_circle(c + Vector2(8, -14), 2.2, COL_SKY)
			draw_rect(Rect2(c - Vector2(10, -1), Vector2(20, 5)), COL_SKY)
			draw_rect(Rect2(c - Vector2(3, 9), Vector2(6, 14)), COL_VANILLA)
			draw_rect(Rect2(c + Vector2(-2, 5), Vector2(4, flame_h)), COL_STRAWBERRY)
		2:
			# Nave 2: Rayo Láser + haces verticales
			draw_rect(Rect2(c + Vector2(-6, -20), Vector2(2.5, 9)), COL_PISTACHIO)
			draw_rect(Rect2(c + Vector2(3.5, -20), Vector2(2.5, 9)), COL_PISTACHIO)
			draw_rect(Rect2(c - Vector2(2.5, 11), Vector2(5, 18)), COL_VANILLA)
			draw_rect(Rect2(c - Vector2(9, 1), Vector2(18, 4)), COL_PISTACHIO)
			draw_rect(Rect2(c + Vector2(-7, -8), Vector2(2.5, 10)), COL_PISTACHIO)
			draw_rect(Rect2(c + Vector2(4.5, -8), Vector2(2.5, 10)), COL_PISTACHIO)
			draw_rect(Rect2(c + Vector2(-2, 7), Vector2(4, flame_h)), COL_STRAWBERRY)
		_:
			# Nave 3: Onda Sónica + ondas semicirculares
			draw_arc(c + Vector2(0, -10), 11.0, -PI * 0.85, -PI * 0.15, 14, COL_APRICOT, 2.5)
			draw_arc(c + Vector2(0, -10), 11.0, -PI * 0.85, -PI * 0.15, 14, COL_VANILLA, 1.2)
			draw_arc(c + Vector2(0, 5), 11.0, -PI * 0.88, -PI * 0.12, 14, COL_APRICOT, 4.0)
			draw_rect(Rect2(c - Vector2(3.5, 8), Vector2(7, 13)), COL_VANILLA)
			draw_rect(Rect2(c + Vector2(-4.5, 5), Vector2(2.5, flame_h)), COL_STRAWBERRY)
			draw_rect(Rect2(c + Vector2(2.0, 5), Vector2(2.5, flame_h)), COL_STRAWBERRY)
