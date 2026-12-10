extends MinigameBase

## GRAVI RUNNER — Runner vertical de inversión de gravedad con Modo Niveles (7) y Modo Infinito.

const BG_DARK := Color(0.0500, 0.0800, 0.1300, 1.0)       # #0D1421
const COL_OCEAN := Color(0.1686, 0.0980, 0.2392, 1.0)     # #2B193D
const COL_SKY := Color(0.3608, 0.8824, 0.9020, 1.0)       # #5CE1E6
const COL_PISTACHIO := Color(0.4941, 0.8510, 0.3412, 1.0) # #7ED957
const COL_APRICOT := Color(1.0000, 0.7216, 0.2980, 1.0)   # #FFB84C
const COL_STRAWBERRY := Color(1.0000, 0.3020, 0.4275, 1.0)# #FF4D6D
const COL_VANILLA := Color(1.0000, 0.9608, 0.8392, 1.0)   # #FFF5D6

const LEFT_WALL_X: float = 34.0
const RIGHT_WALL_X: float = 326.0
const PLAYER_Y: float = 500.0
const PLAYER_HALF: float = 10.0
const GRAVITY_ACCEL: float = 2900.0
const MAX_X_SPEED: float = 680.0
const MAX_LEVELS: int = 7

const SECTOR_COLORS: Array[Color] = [
	COL_SKY, COL_PISTACHIO, COL_APRICOT, COL_STRAWBERRY, COL_SKY, COL_PISTACHIO, COL_APRICOT
]
const LEVEL_GOALS: Array[float] = [350.0, 450.0, 550.0, 650.0, 750.0, 850.0, 950.0]

enum ObsKind { SPIKE_LEFT, SPIKE_RIGHT, DRONE, LASER }

class ObstacleData extends RefCounted:
	var kind: ObsKind
	var pos: Vector2
	var size: Vector2
	var phase: float = 0.0
	var move_amp: float = 0.0
	var grazed: bool = false
	var laser_timer: float = 0.0
	func _init(p_kind: ObsKind, p_pos: Vector2, p_size: Vector2) -> void:
		kind = p_kind
		pos = p_pos
		size = p_size

class CrystalData extends RefCounted:
	var pos: Vector2
	var age: float = 0.0
	func _init(p_pos: Vector2) -> void:
		pos = p_pos

class GhostData extends RefCounted:
	var pos: Vector2
	var alpha: float
	var scale_v: Vector2
	func _init(p_pos: Vector2, p_alpha: float, p_scale: Vector2) -> void:
		pos = p_pos
		alpha = p_alpha
		scale_v = p_scale

class ParticleData extends RefCounted:
	var pos: Vector2
	var vel: Vector2
	var life: float
	var max_life: float
	var color: Color
	func _init(p_pos: Vector2, p_vel: Vector2, p_life: float, p_col: Color) -> void:
		pos = p_pos
		vel = p_vel
		life = p_life
		max_life = p_life
		color = p_col

class FloatingTextData extends RefCounted:
	var pos: Vector2
	var text: String
	var life: float
	var max_life: float
	var color: Color
	func _init(p_pos: Vector2, p_text: String, p_col: Color) -> void:
		pos = p_pos
		text = p_text
		life = 0.65
		max_life = 0.65
		color = p_col

class BoostPadData extends RefCounted:
	var pos: Vector2
	var size: Vector2
	func _init(p_pos: Vector2, p_size: Vector2) -> void:
		pos = p_pos
		size = p_size

@onready var playfield: Control = $Playfield
@onready var score_label: Label = $HUDLayer/HUD/TopBar/HBox/ScoreLabel
@onready var dist_label: Label = $HUDLayer/HUD/TopBar/HBox/DistLabel
@onready var combo_label: Label = $HUDLayer/HUD/TopBar/HBox/ComboLabel
@onready var banner_label: Label = $HUDLayer/HUD/BannerLabel

@onready var mode_select_dimmer: ColorRect = $HUDLayer/HUD/ModeSelectDimmer
@onready var campaign_icon: TextureRect = $HUDLayer/HUD/ModeSelectDimmer/Center/Panel/VBox/CampaignRow/CampaignIcon
@onready var endless_icon: TextureRect = $HUDLayer/HUD/ModeSelectDimmer/Center/Panel/VBox/EndlessRow/EndlessIcon
@onready var pause_dimmer: ColorRect = $HUDLayer/HUD/PauseDimmer
@onready var level_clear_dimmer: ColorRect = $HUDLayer/HUD/LevelClearDimmer
@onready var level_clear_stats: Label = $HUDLayer/HUD/LevelClearDimmer/Center/Panel/VBox/StatsLabel
@onready var gameover_dimmer: ColorRect = $HUDLayer/HUD/GameOverDimmer
@onready var gameover_score: Label = $HUDLayer/HUD/GameOverDimmer/Center/Panel/VBox/ScoreLabel
@onready var gameover_best: Label = $HUDLayer/HUD/GameOverDimmer/Center/Panel/VBox/BestLabel
@onready var gameover_title: Label = $HUDLayer/HUD/GameOverDimmer/Center/Panel/VBox/Title

var is_playing: bool = false
var is_paused: bool = false
var is_endless: bool = false
var current_level: int = 1
var distance_m: float = 0.0
var scroll_speed: float = 220.0
var elapsed_time: float = 0.0
var combo: int = 1
var combo_timer: float = 0.0
var banner_timer: float = 0.0
var shake_amount: float = 0.0

var player_x: float = LEFT_WALL_X + PLAYER_HALF
var player_vx: float = 0.0
var grav_dir: int = -1 # -1 = pared izquierda, +1 = pared derecha
var on_wall: bool = true
var has_bounced: bool = false
var player_scale: Vector2 = Vector2.ONE
var ghost_cd: float = 0.0
var spawn_cd: float = 0.6
var last_tap_time: float = -10.0
var jump_timer: float = 0.0
var boost_timer: float = 0.0

var obstacles: Array[ObstacleData] = []
var crystals: Array[CrystalData] = []
var boost_pads: Array[BoostPadData] = []
var ghosts: Array[GhostData] = []
var particles: Array[ParticleData] = []
var floating_texts: Array[FloatingTextData] = []
var stars: Array[Vector2] = []

func _ready() -> void:
	super._ready()
	_init_stars()
	_init_mode_icons()
	if playfield:
		playfield.draw.connect(_on_playfield_draw)
	mode_select_dimmer.visible = true
	pause_dimmer.visible = false
	level_clear_dimmer.visible = false
	gameover_dimmer.visible = false
	banner_label.visible = false

func _init_mode_icons() -> void:
	if campaign_icon:
		campaign_icon.texture = _build_mode_icon(false)
	if endless_icon:
		endless_icon.texture = _build_mode_icon(true)

func _build_mode_icon(endless: bool) -> ImageTexture:
	var rows: Array = [
		"................",
		"....YYYYYYYY....",
		"...YCCCCCCCCY...",
		"..YC........CY..",
		"..YC..RRRR..CY..",
		"..YC..RRRR..CY..",
		"..YC..GGGG..CY..",
		"..YC..GGGG..CY..",
		"..YC..AAAA..CY..",
		"..YC..AAAA..CY..",
		"..YC........CY..",
		"...YCCCCCCCCY...",
		"....YYYYYYYY....",
		"................",
		"................",
		"................"
	] if not endless else [
		"................",
		"................",
		"....CCCCCCCC....",
		"..CC........CC..",
		".C...YYYYYY...C.",
		".C..Y......Y..C.",
		".C..Y.AAAA.Y..C.",
		".C..Y.AAAA.Y..C.",
		".C..Y......Y..C.",
		".C...YYYYYY...C.",
		"..CC........CC..",
		"....CCCCCCCC....",
		"................",
		"................",
		"................",
		"................"
	]
	var img: Image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in range(16):
		var row: String = rows[y]
		for x in range(16):
			var ch: String = row[x]
			var col := Color(0, 0, 0, 0)
			match ch:
				"Y": col = COL_VANILLA
				"C": col = COL_SKY
				"R": col = COL_STRAWBERRY
				"G": col = COL_PISTACHIO
				"A": col = COL_APRICOT
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _init_stars() -> void:
	stars.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1984
	for i in range(45):
		stars.append(Vector2(rng.randf_range(LEFT_WALL_X + 6.0, RIGHT_WALL_X - 6.0), rng.randf_range(0.0, 640.0)))

func on_game_start() -> void:
	_reset_run(true)

func on_game_reset() -> void:
	_reset_run(true)

func _reset_run(show_menu: bool) -> void:
	is_playing = not show_menu
	is_paused = false
	current_score = 0
	distance_m = 0.0
	combo = 1
	combo_timer = 0.0
	banner_timer = 0.0
	shake_amount = 0.0
	grav_dir = -1
	player_x = LEFT_WALL_X + PLAYER_HALF
	player_vx = 0.0
	on_wall = true
	has_bounced = false
	jump_timer = 0.0
	boost_timer = 0.0
	player_scale = Vector2.ONE
	spawn_cd = 0.55
	obstacles.clear()
	crystals.clear()
	boost_pads.clear()
	ghosts.clear()
	particles.clear()
	floating_texts.clear()

	mode_select_dimmer.visible = show_menu
	pause_dimmer.visible = false
	level_clear_dimmer.visible = false
	gameover_dimmer.visible = false
	banner_label.visible = false
	_update_hud()
	if playfield:
		playfield.queue_redraw()

func _on_mode_selected(endless: bool) -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_endless = endless
	current_level = 1
	_reset_run(false)
	_start_sector_banner()

func _start_sector_banner() -> void:
	var txt: String = "MODO INFINITO" if is_endless else "SECTOR %d · META %dm" % [current_level, int(LEVEL_GOALS[current_level - 1])]
	banner_label.text = txt
	banner_label.visible = true
	banner_timer = 1.6

func _input(event: InputEvent) -> void:
	if not is_playing or is_paused:
		return
	var flip: bool = false
	if event is InputEventScreenTouch and event.pressed:
		if event.position.y > 46.0:
			flip = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.position.y > 46.0:
			flip = true
	elif event.is_action_pressed("ui_accept"):
		flip = true

	if flip:
		if elapsed_time - last_tap_time <= 0.26 and jump_timer <= 0.0:
			jump_timer = 0.45
			player_scale = Vector2(1.38, 1.38)
			Haptics.pulse_medium()
			_spawn_sparks(Vector2(player_x, PLAYER_Y), COL_SKY, 10)
			floating_texts.append(FloatingTextData.new(Vector2(player_x, PLAYER_Y - 18.0), "SALTO!", COL_SKY))
		last_tap_time = elapsed_time
		_flip_gravity()

func _flip_gravity() -> void:
	grav_dir *= -1
	on_wall = false
	has_bounced = false
	player_vx = float(grav_dir) * 260.0
	player_scale = Vector2(1.45, 0.72)
	Haptics.pulse_light()
	RetroAudio.play_ui_click()

func _process(delta: float) -> void:
	elapsed_time += delta
	if banner_timer > 0.0:
		banner_timer -= delta
		if banner_timer <= 0.0:
			banner_label.visible = false

	if not is_playing or is_paused:
		return

	var base_spd: float = 215.0 + float(current_level - 1) * 26.0
	if is_endless:
		base_spd = minf(440.0, 220.0 + distance_m * 0.14)
		var new_sec: int = 1 + int(distance_m / 400.0)
		if new_sec > current_level:
			current_level = new_sec
			_start_sector_banner()
	if boost_timer > 0.0:
		boost_timer = maxf(0.0, boost_timer - delta)
		base_spd *= 1.45
	scroll_speed = base_spd

	var dy: float = scroll_speed * delta
	distance_m += dy * 0.08
	add_score(int(round(dy * 0.15)) * combo)

	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo = 1

	# Física horizontal de inversión de gravedad
	if not on_wall:
		player_vx += float(grav_dir) * GRAVITY_ACCEL * delta
		player_vx = clampf(player_vx, -MAX_X_SPEED, MAX_X_SPEED)
		player_x += player_vx * delta

		ghost_cd -= delta
		if ghost_cd <= 0.0:
			ghost_cd = 0.025
			ghosts.append(GhostData.new(Vector2(player_x, PLAYER_Y), 0.75, player_scale))

		var min_x: float = LEFT_WALL_X + PLAYER_HALF
		var max_x: float = RIGHT_WALL_X - PLAYER_HALF
		if player_x <= min_x and grav_dir < 0:
			player_x = min_x
			_land_on_wall()
		elif player_x >= max_x and grav_dir > 0:
			player_x = max_x
			_land_on_wall()

	player_scale = player_scale.lerp(Vector2.ONE, clampf(delta * 14.0, 0.0, 1.0))
	if jump_timer > 0.0:
		jump_timer = maxf(0.0, jump_timer - delta)
	shake_amount = maxf(0.0, shake_amount - delta * 2.5)

	# Fondo y estela
	for i in range(stars.size()):
		stars[i].y += dy * 0.45
		if stars[i].y > 644.0:
			stars[i].y = -4.0
			stars[i].x = randf_range(LEFT_WALL_X + 6.0, RIGHT_WALL_X - 6.0)

	for i in range(ghosts.size() - 1, -1, -1):
		ghosts[i].pos.y += dy * 0.35
		ghosts[i].alpha -= delta * 3.2
		if ghosts[i].alpha <= 0.0:
			ghosts.remove_at(i)

	for i in range(particles.size() - 1, -1, -1):
		var p: ParticleData = particles[i]
		p.pos += p.vel * delta
		p.life -= delta
		if p.life <= 0.0:
			particles.remove_at(i)

	for i in range(floating_texts.size() - 1, -1, -1):
		var ft: FloatingTextData = floating_texts[i]
		ft.pos.y -= 48.0 * delta
		ft.life -= delta
		if ft.life <= 0.0:
			floating_texts.remove_at(i)

	# Spawning de obstáculos y cristales
	spawn_cd -= delta
	if spawn_cd <= 0.0:
		_spawn_pattern()
		spawn_cd = maxf(0.36, 0.85 - float(current_level - 1) * 0.06)

	_update_obstacles_and_crystals(dy, delta)

	# Meta de nivel en modo campaña
	if not is_endless and distance_m >= LEVEL_GOALS[current_level - 1]:
		_on_sector_cleared()
		return

	_update_hud()
	if playfield:
		playfield.queue_redraw()

func _land_on_wall() -> void:
	if not has_bounced:
		has_bounced = true
		player_vx = -float(grav_dir) * 115.0
		player_scale = Vector2(0.68, 1.38)
		Haptics.pulse_light()
		_spawn_sparks(Vector2(player_x, PLAYER_Y), COL_SKY, 6)
	else:
		on_wall = true
		player_vx = 0.0
		player_scale = Vector2(0.84, 1.18)

func _spawn_pattern() -> void:
	var roll: int = randi() % 100
	var y_top: float = -30.0
	if roll < 42:
		var left_side: bool = randi() % 2 == 0
		var kind: ObsKind = ObsKind.SPIKE_LEFT if left_side else ObsKind.SPIKE_RIGHT
		var x_pos: float = (LEFT_WALL_X + 12.0) if left_side else (RIGHT_WALL_X - 12.0)
		obstacles.append(ObstacleData.new(kind, Vector2(x_pos, y_top), Vector2(24.0, 28.0)))
		if randf() < 0.65:
			var cx: float = (RIGHT_WALL_X - 24.0) if left_side else (LEFT_WALL_X + 24.0)
			crystals.append(CrystalData.new(Vector2(cx, y_top)))
	elif roll < 76:
		var obs := ObstacleData.new(ObsKind.DRONE, Vector2(180.0, y_top), Vector2(28.0, 22.0))
		obs.phase = randf() * TAU
		obs.move_amp = 48.0 if current_level >= 2 else 0.0
		obstacles.append(obs)
		crystals.append(CrystalData.new(Vector2(180.0, y_top - 42.0)))
	else:
		var laser := ObstacleData.new(ObsKind.LASER, Vector2(180.0, y_top), Vector2(RIGHT_WALL_X - LEFT_WALL_X - 12.0, 10.0))
		laser.laser_timer = 1.1
		obstacles.append(laser)

	if randf() < 0.25:
		var bp_left: bool = randi() % 2 == 0
		var bp_x: float = (LEFT_WALL_X + 4.0) if bp_left else (RIGHT_WALL_X - 4.0)
		boost_pads.append(BoostPadData.new(Vector2(bp_x, y_top - 55.0), Vector2(10.0, 44.0)))

func _update_obstacles_and_crystals(dy: float, delta: float) -> void:
	var p_rect := Rect2(player_x - PLAYER_HALF + 2.0, PLAYER_Y - PLAYER_HALF + 2.0, (PLAYER_HALF - 2.0) * 2.0, (PLAYER_HALF - 2.0) * 2.0)

	for i in range(obstacles.size() - 1, -1, -1):
		var o: ObstacleData = obstacles[i]
		o.pos.y += dy
		if o.kind == ObsKind.DRONE and o.move_amp > 0.0:
			o.pos.x = 180.0 + sin(elapsed_time * 3.0 + o.phase) * o.move_amp
		elif o.kind == ObsKind.LASER:
			o.laser_timer -= delta
			if o.laser_timer < -0.55:
				o.laser_timer = 0.85

		var o_rect := Rect2(o.pos - o.size * 0.5, o.size)
		var lethal: bool = (o.kind != ObsKind.LASER or o.laser_timer <= 0.0) and jump_timer <= 0.0 and boost_timer <= 0.0
		if lethal and p_rect.intersects(o_rect):
			_trigger_game_over()
			return

		if not o.grazed and absf(o.pos.y - PLAYER_Y) < 18.0 and o.pos.distance_to(Vector2(player_x, PLAYER_Y)) < 36.0:
			o.grazed = true
			combo = mini(8, combo + 1)
			combo_timer = 3.0
			add_score(25 * combo)
			_spawn_sparks(Vector2(player_x, PLAYER_Y), COL_APRICOT, 5)

		if o.pos.y > 680.0:
			obstacles.remove_at(i)

	for i in range(crystals.size() - 1, -1, -1):
		var c: CrystalData = crystals[i]
		c.pos.y += dy
		c.age += delta
		if c.pos.distance_squared_to(Vector2(player_x, PLAYER_Y)) <= 484.0:
			var pts: int = 50 * combo
			add_score(pts)
			floating_texts.append(FloatingTextData.new(c.pos + Vector2(0, -10.0), "+%d" % pts, COL_APRICOT))
			Haptics.pulse_light()
			RetroAudio.play_powerup()
			_spawn_sparks(c.pos, COL_APRICOT, 8)
			crystals.remove_at(i)
		elif c.pos.y > 670.0:
			crystals.remove_at(i)

	for i in range(boost_pads.size() - 1, -1, -1):
		var bp: BoostPadData = boost_pads[i]
		bp.pos.y += dy
		if p_rect.intersects(Rect2(bp.pos - bp.size * 0.5, bp.size)):
			boost_timer = 2.2
			var b_pts: int = 100 * combo
			add_score(b_pts)
			floating_texts.append(FloatingTextData.new(bp.pos + Vector2(0, -14.0), "TURBO! +%d" % b_pts, COL_PISTACHIO))
			Haptics.pulse_medium()
			RetroAudio.play_powerup()
			_spawn_sparks(bp.pos, COL_PISTACHIO, 12)
			boost_pads.remove_at(i)
		elif bp.pos.y > 680.0:
			boost_pads.remove_at(i)

func _spawn_sparks(pos: Vector2, col: Color, count: int) -> void:
	for i in range(count):
		var ang: float = randf() * TAU
		var spd: float = randf_range(40.0, 150.0)
		particles.append(ParticleData.new(pos, Vector2(cos(ang), sin(ang)) * spd, randf_range(0.2, 0.4), col))

func _on_sector_cleared() -> void:
	is_playing = false
	Haptics.pulse_heavy()
	RetroAudio.play_powerup()
	if current_level >= MAX_LEVELS:
		_save_score()
		gameover_title.text = "¡CAMPAÑA COMPLETADA!"
		gameover_title.add_theme_color_override("font_color", COL_PISTACHIO)
		gameover_score.text = "SCORE: %06d" % current_score
		gameover_best.text = "RÉCORD: %06d" % SaveManager.get_high_score("gravi_runner")
		gameover_dimmer.visible = true
	else:
		level_clear_stats.text = "SECTOR %d COMPLETADO\nSCORE: %06d" % [current_level, current_score]
		level_clear_dimmer.visible = true

func _on_next_level_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	current_level += 1
	distance_m = 0.0
	obstacles.clear()
	crystals.clear()
	level_clear_dimmer.visible = false
	is_playing = true
	_start_sector_banner()

func _trigger_game_over() -> void:
	is_playing = false
	shake_amount = 1.0
	Haptics.pulse_heavy()
	RetroAudio.play_explosion()
	_spawn_sparks(Vector2(player_x, PLAYER_Y), COL_STRAWBERRY, 22)
	_save_score()
	gameover_title.text = "GAME OVER"
	gameover_title.add_theme_color_override("font_color", COL_STRAWBERRY)
	gameover_score.text = "SCORE: %06d" % current_score
	gameover_best.text = "RÉCORD: %06d" % SaveManager.get_high_score("gravi_runner")
	gameover_dimmer.visible = true
	if playfield:
		playfield.queue_redraw()

func _save_score() -> void:
	if current_score > SaveManager.get_high_score("gravi_runner"):
		SaveManager.update_high_score("gravi_runner", current_score)

func _update_hud() -> void:
	if score_label:
		score_label.text = "SCORE %06d" % current_score
	if dist_label:
		if is_endless:
			dist_label.text = "INF · %dm" % int(distance_m)
		else:
			dist_label.text = "N%d · %d/%dm" % [current_level, int(distance_m), int(LEVEL_GOALS[current_level - 1])]
	if combo_label:
		combo_label.text = "x%d" % combo

func _on_pause_pressed() -> void:
	if not is_playing:
		return
	is_paused = true
	pause_dimmer.visible = true

func _on_resume_pressed() -> void:
	is_paused = false
	pause_dimmer.visible = false

func _on_retry_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	current_level = 1
	_reset_run(false)
	_start_sector_banner()

func _on_exit_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	request_exit()

func _on_playfield_draw() -> void:
	var sec_col: Color = SECTOR_COLORS[(current_level - 1) % SECTOR_COLORS.size()]
	playfield.draw_rect(Rect2(0, 0, 360, 640), BG_DARK)

	for sp in stars:
		playfield.draw_rect(Rect2(sp, Vector2(2, 2)), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.35))

	# Paredes del túnel
	playfield.draw_rect(Rect2(0, 0, LEFT_WALL_X, 640), COL_OCEAN)
	playfield.draw_rect(Rect2(RIGHT_WALL_X, 0, 360.0 - RIGHT_WALL_X, 640), COL_OCEAN)
	playfield.draw_line(Vector2(LEFT_WALL_X, 0), Vector2(LEFT_WALL_X, 640), sec_col, 2.5)
	playfield.draw_line(Vector2(RIGHT_WALL_X, 0), Vector2(RIGHT_WALL_X, 640), sec_col, 2.5)

	# Zonas de Turbo en paredes
	for bp in boost_pads:
		var bp_pulse: float = 0.65 + 0.35 * sin(elapsed_time * 18.0)
		playfield.draw_rect(Rect2(bp.pos - bp.size * 0.5, bp.size), Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, bp_pulse))
		playfield.draw_rect(Rect2(bp.pos - Vector2(2.0, bp.size.y * 0.35), Vector2(4.0, bp.size.y * 0.7)), COL_VANILLA)

	# Monedas doradas ovaladas giratorias
	for c in crystals:
		var spin_x: float = maxf(0.22, absf(cos(c.age * 7.5)))
		playfield.draw_circle(c.pos, 10.5, Color(COL_APRICOT.r, COL_APRICOT.g, COL_APRICOT.b, 0.22))
		playfield.draw_set_transform(c.pos, 0.0, Vector2(spin_x, 1.15))
		playfield.draw_circle(Vector2.ZERO, 8.0, COL_APRICOT)
		if spin_x > 0.42:
			playfield.draw_circle(Vector2.ZERO, 4.5, COL_VANILLA)
		playfield.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Obstáculos
	for o in obstacles:
		if o.kind == ObsKind.SPIKE_LEFT or o.kind == ObsKind.SPIKE_RIGHT:
			playfield.draw_rect(Rect2(o.pos - o.size * 0.5, o.size), COL_STRAWBERRY)
			playfield.draw_rect(Rect2(o.pos - o.size * 0.25, o.size * 0.5), COL_VANILLA)
		elif o.kind == ObsKind.DRONE:
			playfield.draw_rect(Rect2(o.pos - o.size * 0.5, o.size), COL_APRICOT)
			playfield.draw_rect(Rect2(o.pos - o.size * 0.35, o.size * 0.7), COL_OCEAN)
			playfield.draw_circle(o.pos, 4.0, COL_STRAWBERRY)
		elif o.kind == ObsKind.LASER:
			if o.laser_timer > 0.0:
				var wa: float = 0.25 + 0.45 * absf(sin(elapsed_time * 24.0))
				playfield.draw_line(Vector2(LEFT_WALL_X, o.pos.y), Vector2(RIGHT_WALL_X, o.pos.y), Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, wa), 2.0)
			else:
				playfield.draw_rect(Rect2(LEFT_WALL_X, o.pos.y - 5.0, RIGHT_WALL_X - LEFT_WALL_X, 10.0), COL_STRAWBERRY)
				playfield.draw_rect(Rect2(LEFT_WALL_X, o.pos.y - 2.0, RIGHT_WALL_X - LEFT_WALL_X, 4.0), COL_VANILLA)

	# Estela fantasma
	for gh in ghosts:
		var gs: Vector2 = Vector2(PLAYER_HALF * 2.0, PLAYER_HALF * 2.0) * gh.scale_v
		playfield.draw_rect(Rect2(gh.pos - gs * 0.5, gs), Color(sec_col.r, sec_col.g, sec_col.b, gh.alpha * 0.55))

	# Animal saltarín de paredes (ciber-conejo/zorro con orejas, ojos y patas animadas)
	var p_pos := Vector2(player_x, PLAYER_Y)
	var face: float = -float(grav_dir) # Mira hacia el centro del túnel cuando está en pared
	var leg_swing: float = sin(elapsed_time * 24.0) * 3.5 if on_wall else 4.5
	var j_scale: float = 1.25 if jump_timer > 0.0 else 1.0
	if jump_timer > 0.0:
		playfield.draw_arc(p_pos, 16.0, 0.0, TAU, 20, Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.85), 2.0)
	if boost_timer > 0.0:
		playfield.draw_arc(p_pos, 19.0, 0.0, TAU, 20, Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.9), 2.2)
	playfield.draw_set_transform(p_pos, 0.0, player_scale * j_scale)
	# Orejas
	playfield.draw_rect(Rect2(Vector2(-6.0, -14.0), Vector2(4.0, 6.0)), sec_col)
	playfield.draw_rect(Rect2(Vector2(2.0, -14.0), Vector2(4.0, 6.0)), sec_col)
	# Cuerpo y cabeza
	playfield.draw_circle(Vector2(0.0, 1.0), 8.5, sec_col)
	playfield.draw_circle(Vector2(face * 2.0, -5.0), 6.5, sec_col)
	# Patas animadas (corriendo o saltando)
	playfield.draw_rect(Rect2(Vector2(-7.0, 6.0 + leg_swing * 0.5), Vector2(4.0, 5.0)), COL_VANILLA)
	playfield.draw_rect(Rect2(Vector2(3.0, 6.0 - leg_swing * 0.5), Vector2(4.0, 5.0)), COL_VANILLA)
	# Ojos brillantes
	playfield.draw_circle(Vector2(face * 3.5 - 2.0, -6.0), 1.8, COL_VANILLA)
	playfield.draw_circle(Vector2(face * 3.5 + 2.0, -6.0), 1.8, COL_VANILLA)
	playfield.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Partículas
	for p in particles:
		var a: float = clampf(p.life / p.max_life, 0.0, 1.0)
		playfield.draw_rect(Rect2(p.pos - Vector2(2, 2), Vector2(4, 4)), Color(p.color.r, p.color.g, p.color.b, a))

	# Textos flotantes de puntos (+50, +100, etc.)
	var ft_font: Font = ThemeDB.fallback_font
	if ft_font != null:
		for ft in floating_texts:
			var fa: float = clampf(ft.life / ft.max_life, 0.0, 1.0)
			playfield.draw_string(ft_font, ft.pos + Vector2(-12.0, 0.0), ft.text, HORIZONTAL_ALIGNMENT_CENTER, 32, 11, Color(ft.color.r, ft.color.g, ft.color.b, fa))
