extends RefCounted

## Láseres enemigos en pixel art. SOLO dibujo: no toca daño, tiempos ni hitboxes.
## `hw` es el medio ancho real de la zona de daño: el resplandor y la electricidad
## llegan hasta ahí, así el jugador ve exactamente qué zona mata.
## El ruido usa un hash propio para no alterar el azar de la partida (randf).

const PX: float = 2.0            # tamaño del "píxel gordo"
const FPS: float = 24.0          # animación a saltos, estilo arcade
const HOT := Color(1.0, 1.0, 1.0, 1.0)
const CORE := Color(1.0, 0.9608, 0.8392, 1.0)

static func _h(a: int, b: int) -> float:
	var n: int = (a * 374761393 + b * 668265263) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	return float(n % 1000) / 999.0

static func _a(c: Color, alpha: float) -> Color:
	return Color(c.r, c.g, c.b, alpha)

static func _snap(v: float) -> float:
	return roundf(v / PX) * PX

static func _px(ci: CanvasItem, x: float, y: float, w: float, h: float, c: Color) -> void:
	ci.draw_rect(Rect2(_snap(x), _snap(y), maxf(PX, _snap(w)), maxf(PX, _snap(h))), c)

## Banda centrada en el eje local +X (el rayo se dibuja "acostado" y se rota).
static func _band(ci: CanvasItem, from: float, length: float, half: float, c: Color) -> void:
	ci.draw_rect(Rect2(from, -half, length, half * 2.0), c)

## Destello en cruz de 8 puntas hecho de bloques.
static func _star(ci: CanvasItem, p: Vector2, r: float, glow: Color, frame: int) -> void:
	var k: float = r * (1.0 if frame % 2 == 0 else 0.72)
	_px(ci, p.x - k * 0.6, p.y - k * 0.6, k * 1.2, k * 1.2, _a(glow, 0.45))
	_px(ci, p.x - k * 1.5, p.y - 1.0, k * 3.0, PX, glow)
	_px(ci, p.x - 1.0, p.y - k * 1.5, PX, k * 3.0, glow)
	for i in range(1, int(k / PX) + 1):
		var d: float = float(i) * PX
		for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			_px(ci, p.x + s.x * d, p.y + s.y * d, PX, PX, _a(CORE, 1.0 - d / (k + PX)))
	_px(ci, p.x - k * 0.35, p.y - k * 0.35, k * 0.7, k * 0.7, HOT)

## Filamento eléctrico: zigzag quebrado, con ramas cortas.
static func _arc(ci: CanvasItem, length: float, amp: float, seed_id: int, frame: int, c: Color) -> void:
	var prev := Vector2.ZERO
	var i: int = 0
	# El avance se lleva en un float aparte: Vector2 usa menos precisión y
	# comparar prev.x con `length` puede no terminar nunca.
	var x: float = 0.0
	while x < length:
		i += 1
		x = minf(length, x + 6.0 + _h(seed_id + i, frame + 13) * 10.0)
		var side: float = 1.0 if i % 2 == 0 else -1.0
		var next := Vector2(x, _snap(side * amp * (0.15 + 0.85 * _h(seed_id + i, frame))))
		ci.draw_line(prev, next, c, PX)
		if _h(seed_id - i, frame + 7) > 0.86: # rama que se escapa del rayo
			var tip: Vector2 = next + Vector2(6.0, side * 6.0)
			ci.draw_line(next, tip, _a(c, c.a * 0.8), 1.0)
			ci.draw_line(tip, tip + Vector2(7.0, side * 2.0), _a(c, c.a * 0.6), 1.0)
		prev = next

## Preaviso: guía punteada en marcha, rieles que se cierran sobre la zona letal
## y orbe que absorbe chispas. `progress` va de 0 a 1.
static func warning(ci: CanvasItem, origin: Vector2, dir: Vector2, length: float,
		hw: float, col: Color, progress: float, t: float) -> void:
	var p: float = clampf(progress, 0.0, 1.0)
	var frame: int = int(t * FPS)
	var blink: bool = int(t * lerpf(8.0, 24.0, p)) % 2 == 0
	ci.draw_set_transform(origin, dir.angle(), Vector2.ONE)
	_band(ci, 0.0, length, hw, _a(col, 0.05 + 0.13 * p))
	var x: float = fmod(t * 160.0, 16.0)
	while x < length:
		ci.draw_rect(Rect2(x, -1.0, 8.0, PX), _a(CORE if blink else col, 0.55 + 0.4 * p))
		x += 16.0
	var rail: float = _snap(lerpf(hw * 2.4, hw, p))
	x = 6.0
	while x < length:
		for s: float in [-1.0, 1.0]:
			ci.draw_rect(Rect2(x, s * rail - 1.0, 5.0, PX), _a(col, 0.35 + 0.55 * p))
		x += 22.0
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Carga en la boca: chispas cayendo hacia el centro
	for i in range(10):
		var phase: float = fmod(t * 2.6 + _h(i, 3), 1.0)
		var ang: float = _h(i, 11) * TAU
		var dist: float = (1.0 - phase) * (hw + 18.0)
		var q: Vector2 = origin + Vector2(cos(ang), sin(ang)) * dist
		_px(ci, q.x, q.y, PX, PX, _a(CORE if i % 3 == 0 else col, 0.4 + 0.6 * phase))
	_star(ci, origin, 2.0 + 6.0 * p, col, frame)

## Rayo activo. `age` = segundos desde el disparo, `left` = segundos restantes.
static func beam(ci: CanvasItem, origin: Vector2, dir: Vector2, length: float, hw: float,
		col: Color, edge: Color, age: float, left: float, t: float, seed_id: int = 0) -> void:
	if length <= 0.0:
		return
	var frame: int = int(t * FPS)
	var kick: float = 1.0 - clampf(age / 0.14, 0.0, 1.0)     # fogonazo de encendido
	var fade: float = clampf(left / 0.18, 0.35, 1.0)         # adelgaza al apagarse
	var jit: float = 1.0 if frame % 2 == 0 else 0.0          # vibración del núcleo
	ci.draw_set_transform(origin, dir.angle(), Vector2.ONE)

	# Halo escalonado (3 niveles, sin degradados suaves)
	_band(ci, 0.0, length, _snap(hw + 7.0 + kick * 8.0), _a(edge, 0.10 * fade))
	_band(ci, 0.0, length, _snap(hw), _a(edge, 0.24 * fade))
	_band(ci, 0.0, length, _snap(hw * 0.55), _a(col, 0.45 * fade))
	# Bordes dentados = límite real del daño
	var x: float = -fmod(t * 240.0, 12.0)
	var k: int = int(t * 240.0 / 12.0)
	while x < length:
		for s: float in [-1.0, 1.0]:
			var out: float = PX if _h(k + int(x / 12.0), int(s) + 5) > 0.5 else 0.0
			ci.draw_rect(Rect2(maxf(0.0, x), s * (hw + out) - 1.0, 7.0, PX), _a(col, 0.85 * fade))
		x += 12.0
	# Núcleo delgado e intenso
	var core: float = maxf(2.0, _snap(hw * 0.22)) * fade + kick * hw * 0.6
	_band(ci, 0.0, length, core + 2.0 + jit, _a(col, 0.95))
	_band(ci, 0.0, length, core + jit * 0.5, CORE)
	_band(ci, 0.0, length, maxf(1.0, core * 0.5), HOT)
	# Pulsos de energía que bajan por el rayo
	x = fmod(t * 520.0, 58.0) - 58.0
	while x < length:
		if x > 0.0:
			ci.draw_rect(Rect2(x, -core - 4.0, 8.0, core * 2.0 + 8.0), _a(CORE, 0.75))
			ci.draw_rect(Rect2(x - 10.0, -core - 2.0, 8.0, core * 2.0 + 4.0), _a(col, 0.55))
		x += 58.0
	# Electricidad enroscada
	_arc(ci, length, hw * 0.95, 101 + seed_id, frame, _a(CORE, 0.95 * fade))
	_arc(ci, length, hw * 1.25, 577 + seed_id, frame, _a(col, 0.80 * fade))
	# Chispas sueltas que saltan hacia fuera
	for i in range(int(length / 34.0)):
		var sx: float = _h(i + seed_id, frame / 2) * length
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var sy: float = side * (hw + 2.0 + _h(i, frame) * 9.0)
		ci.draw_rect(Rect2(_snap(sx), _snap(sy), PX, PX), CORE if i % 3 == 0 else col)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_star(ci, origin, hw * 0.75 + 3.0 + kick * 8.0, col, frame)

## Salpicadura donde el rayo golpea el borde inferior.
static func impact(ci: CanvasItem, p: Vector2, hw: float, col: Color, t: float) -> void:
	var frame: int = int(t * FPS)
	_px(ci, p.x - hw - 6.0, p.y - 4.0, (hw + 6.0) * 2.0, 4.0, _a(col, 0.75))
	_px(ci, p.x - hw * 0.6, p.y - 6.0, hw * 1.2, 6.0, CORE)
	for i in range(12):
		var phase: float = fmod(t * 3.2 + _h(i, 21), 1.0)
		var vx: float = (_h(i, 31) * 2.0 - 1.0) * (hw + 22.0)
		var vy: float = -(8.0 + _h(i, 41) * 22.0)
		_px(ci, p.x + vx * phase, p.y - 3.0 + vy * sin(phase * PI), PX, PX,
			_a(CORE if (i + frame) % 3 == 0 else col, 1.0 - phase * 0.6))

## Dardo de plasma del Sniper: aguja fina y larga, con chisporroteo.
static func bolt(ci: CanvasItem, pos: Vector2, vel: Vector2, col: Color, edge: Color, t: float, seed_id: int) -> void:
	var frame: int = int(t * FPS)
	ci.draw_set_transform(pos, vel.angle(), Vector2.ONE) # +X = hacia delante
	ci.draw_rect(Rect2(-20.0, -5.0, 27.0, 10.0), _a(edge, 0.22))
	ci.draw_rect(Rect2(-18.0, -3.0, 24.0, 6.0), _a(col, 0.80))
	ci.draw_rect(Rect2(-14.0, -1.0, 20.0, 2.0), CORE)
	ci.draw_rect(Rect2(-1.0, -2.0, 6.0, 4.0), HOT)
	ci.draw_rect(Rect2(-26.0, -1.0, 4.0, 2.0), _a(col, 0.55))
	for i in range(4):
		var sx: float = _snap(-18.0 + _h(seed_id + i, frame) * 22.0)
		var sy: float = (-1.0 if i % 2 == 0 else 1.0) * (4.0 + _snap(_h(i, frame + seed_id) * 4.0))
		ci.draw_rect(Rect2(sx, sy, PX, PX), CORE if i < 2 else col)
		ci.draw_rect(Rect2(sx + 2.0, sy * 0.6, PX, PX), _a(col, 0.8))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Boca del Sniper mientras dura la ráfaga.
static func muzzle(ci: CanvasItem, p: Vector2, col: Color, t: float) -> void:
	_star(ci, p, 6.0, col, int(t * FPS))
