class_name CartridgePreview
extends Control

## Renderizador en vivo ("Attract Mode" / Demo animada) para la pantalla de cada cartucho.
## Usa exclusivamente la paleta de 6 colores (Apricot, Pistachio, Sky, Ocean, Vanilla, Strawberry).

const COL_APRICOT := Color(0.9490, 0.8431, 0.7137, 1.0)    # #F2D7B6
const COL_PISTACHIO := Color(0.7176, 0.8471, 0.7569, 1.0)  # #B7D8C1
const COL_SKY := Color(0.4980, 0.6863, 0.7686, 1.0)        # #7FAFC4
const COL_OCEAN := Color(0.2392, 0.4353, 0.5569, 1.0)      # #3D6F8E (60%)
const COL_VANILLA := Color(0.9686, 0.9451, 0.8902, 1.0)    # #F7F1E3
const COL_STRAWBERRY := Color(0.9137, 0.5294, 0.5529, 1.0) # #E9878D (10%)

var game_id: String = "astro_burst"
var _time: float = 0.0

var _stars: Array[Vector3] = []
var _ball_pos: Vector2 = Vector2(120, 70)
var _ball_vel: Vector2 = Vector2(145, -165)
var _bricks: Array[bool] = []

func _ready() -> void:
	clip_contents = true
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1984
	for i in range(36):
		_stars.append(Vector3(rng.randf(), rng.randf(), rng.randf_range(0.25, 0.9)))
	_reset_bricks()

func set_game(id: String) -> void:
	game_id = id
	_time = 0.0
	if id == "neon_rebound":
		_ball_pos = size * Vector2(0.5, 0.65)
		_ball_vel = Vector2(130.0, -155.0)
		_reset_bricks()
	queue_redraw()

func _reset_bricks() -> void:
	_bricks.clear()
	for i in range(24):
		_bricks.append(true)

func _process(delta: float) -> void:
	_time += delta
	if game_id == "neon_rebound" and size.x > 10.0 and size.y > 10.0:
		_step_neon_rebound(delta)
	queue_redraw()

func _step_neon_rebound(delta: float) -> void:
	_ball_pos += _ball_vel * delta
	if _ball_pos.x < 8.0:
		_ball_pos.x = 8.0
		_ball_vel.x = absf(_ball_vel.x)
	elif _ball_pos.x > size.x - 8.0:
		_ball_pos.x = size.x - 8.0
		_ball_vel.x = -absf(_ball_vel.x)

	if _ball_pos.y < 14.0:
		_ball_pos.y = 14.0
		_ball_vel.y = absf(_ball_vel.y)
	elif _ball_pos.y > size.y - 20.0:
		_ball_pos.y = size.y - 20.0
		_ball_vel.y = -absf(_ball_vel.y)

	var cols: int = 6
	var rows: int = 4
	var bw: float = (size.x - 24.0) / float(cols)
	var bh: float = 11.0
	var any_left: bool = false
	for r in range(rows):
		for c in range(cols):
			var idx: int = r * cols + c
			if not _bricks[idx]:
				continue
			any_left = true
			var rect: Rect2 = Rect2(12.0 + float(c) * bw + 2.0, 18.0 + float(r) * (bh + 3.0), bw - 4.0, bh)
			if rect.has_point(_ball_pos):
				_bricks[idx] = false
				_ball_vel.y = -_ball_vel.y
				break
	if not any_left:
		_reset_bricks()

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 0.0 or h <= 0.0:
		return

	match game_id:
		"astro_burst":
			_draw_astro_burst(w, h)
		"neon_rebound":
			_draw_neon_rebound(w, h)
		"gravi_runner":
			_draw_gravi_runner(w, h)

	if int(_time * 2.0) % 2 == 0:
		draw_rect(Rect2(6, 6, 40, 10), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.85))
		draw_rect(Rect2(9, 8, 5, 5), COL_STRAWBERRY)

func _draw_astro_burst(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), COL_OCEAN)

	for s in _stars:
		var sx: float = s.x * w
		var sy: float = fmod(s.y * h + _time * s.z * 95.0, h)
		draw_rect(Rect2(floorf(sx), floorf(sy), 2, 2), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, s.z))

	var ship_x: float = w * 0.5 + sin(_time * 2.4) * (w * 0.30)
	var ship_y: float = h - 24.0
	draw_rect(Rect2(ship_x - 3, ship_y - 8, 6, 14), COL_VANILLA)
	draw_rect(Rect2(ship_x - 10, ship_y, 20, 6), COL_SKY)
	draw_rect(Rect2(ship_x - 2, ship_y + 7, 4, 4 + int(_time * 20.0) % 3), COL_APRICOT)

	for b in range(3):
		var by: float = fmod(ship_y - _time * 180.0 - float(b) * 42.0, h)
		if by < 0.0:
			by += h
		draw_circle(Vector2(ship_x - 6, by), 2.5, COL_VANILLA)
		draw_circle(Vector2(ship_x + 6, by), 2.5, COL_VANILLA)

	for e in range(4):
		var ex: float = w * (0.2 + float(e) * 0.2) + cos(_time * 1.8 + float(e)) * 12.0
		var ey: float = fmod(_time * 40.0 + float(e) * 32.0, h * 0.65)
		draw_rect(Rect2(ex - 7, ey - 5, 14, 10), COL_STRAWBERRY)
		draw_rect(Rect2(ex - 3, ey - 2, 6, 4), COL_VANILLA)
		var bullet_y: float = fmod(ey + _time * 110.0, h)
		draw_circle(Vector2(ex, bullet_y), 2.5, COL_APRICOT)

func _draw_neon_rebound(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), COL_OCEAN)
	for gx in range(0, int(w), 24):
		draw_line(Vector2(gx, 0), Vector2(gx, h), Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.25), 1.0)
	for gy in range(0, int(h), 24):
		draw_line(Vector2(0, gy), Vector2(w, gy), Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.25), 1.0)

	var cols: int = 6
	var rows: int = 4
	var bw: float = (w - 24.0) / float(cols)
	var bh: float = 11.0
	var row_colors: Array[Color] = [COL_STRAWBERRY, COL_APRICOT, COL_PISTACHIO, COL_SKY]
	for r in range(rows):
		for c in range(cols):
			if _bricks[r * cols + c]:
				var rect: Rect2 = Rect2(12.0 + float(c) * bw + 2.0, 18.0 + float(r) * (bh + 3.0), bw - 4.0, bh)
				draw_rect(rect, row_colors[r])

	var paddle_w: float = 44.0
	var paddle_x: float = clampf(_ball_pos.x - paddle_w * 0.5, 8.0, w - paddle_w - 8.0)
	draw_rect(Rect2(paddle_x, h - 18.0, paddle_w, 7.0), COL_VANILLA)
	draw_circle(_ball_pos, 4.5, COL_STRAWBERRY)
	draw_circle(_ball_pos, 2.2, COL_VANILLA)

func _draw_gravi_runner(w: float, h: float) -> void:
	draw_rect(Rect2(0, 0, w, h), COL_OCEAN)

	var scroll: float = fmod(_time * 130.0, 24.0)
	draw_rect(Rect2(0, 0, w, 16), COL_SKY)
	draw_rect(Rect2(0, h - 16, w, 16), COL_SKY)
	for i in range(-1, int(w / 24.0) + 2):
		var tx: float = float(i) * 24.0 - scroll
		draw_rect(Rect2(tx, 12, 12, 4), COL_PISTACHIO)
		draw_rect(Rect2(tx, h - 16, 12, 4), COL_PISTACHIO)

	var cycle: float = fmod(_time, 2.2)
	var on_ceiling: bool = cycle > 1.1
	var target_y: float = 24.0 if on_ceiling else (h - 36.0)
	var player_x: float = w * 0.28

	var transition_t: float = clampf(fmod(cycle, 1.1) * 5.0, 0.0, 1.0)
	var prev_y: float = (h - 36.0) if on_ceiling else 24.0
	var cur_y: float = lerpf(prev_y, target_y, transition_t)

	for g in range(4):
		var gx: float = player_x - float(g + 1) * 10.0
		var gy: float = lerpf(cur_y, prev_y, float(g) * 0.15)
		draw_rect(Rect2(gx, gy, 10, 12), Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.35 - float(g) * 0.08))

	draw_rect(Rect2(player_x, cur_y, 12, 12), COL_VANILLA)
	draw_rect(Rect2(player_x + 7, cur_y + 3, 4, 3), COL_STRAWBERRY)

	for o in range(3):
		var ox: float = fmod(w - _time * 130.0 + float(o) * (w * 0.45), w + 30.0) - 15.0
		var is_top: bool = (o % 2 == 0)
		var oy: float = 16.0 if is_top else (h - 46.0)
		draw_rect(Rect2(ox, oy, 10, 30), COL_STRAWBERRY)
		draw_rect(Rect2(ox + 3, oy + 2, 4, 26), COL_APRICOT)
