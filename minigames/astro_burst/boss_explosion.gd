extends Node2D
## Muerte del jefe en cámara lenta: convulsión, desmembramiento en sus propias
## piezas, derrumbe con explosiones internas y estallido en píxeles.
## Cada pieza es un bloque 3D de vóxeles hecho con sus píxeles: gira en X e Y
## sin deformarse (se ven sus cantos) y nunca en el plano de la pantalla (Z).
## Lo avanza el juego con update(), así respeta la pausa.

const DURATION: float = 5.6
const BREAK_AT: float = 1.1 # fin de la convulsión
const CORE_AT: float = 4.3 # estalla el núcleo
const HALF_DEPTH: int = 6 # medio grosor máximo de una pieza, en píxeles
const MAX_TILT: float = 0.75 # inclinación máxima en X e Y (radianes)
const PIXEL_STEP: int = 4 # tamaño de los bloques en que estalla una pieza
const MAX_BITS: int = 1100
const MAX_SPARKS: int = 260

var game: Node
var _rig: Node2D
var _level: int = 1
var _origin: Vector2
var _colors: Array[Color] = []
var _t: float = 0.0
var _pop_cd: float = 0.0
var _broken: bool = false
var _second_blast: bool = false
var _pieces: Array[Dictionary] = [] # en el orden de dibujo del rig
var _bits: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _flashes: Array[Dictionary] = []
var _glow: Node2D
var _view: SubViewport
var _size: Vector2
var _inner_cd: float = 0.0
var _sound_cd: float = 0.0
var _material: StandardMaterial3D
var _hot: StandardMaterial3D


func setup(p_game: Node, p_rig: Node2D, p_level: int, p_pos: Vector2, palette: Dictionary) -> void:
	game = p_game
	_rig = p_rig
	_level = p_level
	_origin = p_pos
	_colors = [palette["primary"], palette["secondary"], palette["complement"]]
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_setup_3d()
	_collect(_rig)
	_glow = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = mat
	_glow.draw.connect(_draw_glow)
	add_child(_glow)


func update(delta: float) -> void:
	_t += delta
	_sound_cd -= delta
	if not _broken:
		_build_next()
		_convulse(delta)
		if _t >= BREAK_AT:
			_break_apart()
	else:
		_update_pieces(delta)
	_inner_blasts(delta)
	if _level >= 7 and not _second_blast and _t >= CORE_AT + 0.4:
		_second_blast = true # el jefe final revienta dos veces
		_big_blast()
	_update_particles(_bits, delta, 0.42, 34.0)
	_update_particles(_sparks, delta, 0.3, 20.0)
	for list in [_rings, _flashes]:
		for i in range(list.size() - 1, -1, -1):
			list[i]["age"] += delta
			if list[i]["age"] >= list[i]["life"]:
				list.remove_at(i)
	queue_redraw()
	_glow.queue_redraw()


# ------------------------------------------------------------ fase 1: convulsión

func _convulse(delta: float) -> void:
	var k: float = clampf(_t / BREAK_AT, 0.0, 1.0)
	if is_instance_valid(_rig):
		_rig.position = _origin + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (0.5 + 3.0 * k)
		var on: bool = int(_t * (7.0 + 10.0 * k)) % 2 == 0
		_rig.modulate = Color(2.4, 2.4, 2.4) if on else Color.WHITE.lerp(_colors[0], 0.4)
	_pop_cd -= delta
	if _pop_cd <= 0.0:
		_pop_cd = lerpf(0.3, 0.13, k)
		_pop(_origin + Vector2(randf_range(-44, 44), randf_range(-30, 30)), 15.0)
		game._add_shake(0.15 + 0.15 * k)


# ------------------------------------------------------------ fase 2: desmembramiento

func _break_apart() -> void:
	_broken = true
	while _build_next():
		pass
	if is_instance_valid(_rig):
		_rig.visible = false
	for p in _pieces:
		p["node"].visible = true
	if _pieces.is_empty():
		_big_blast()
		return
	# El núcleo (la pieza más grande) aguanta hasta el final;
	# el resto se suelta de fuera hacia dentro
	var core: Dictionary = _pieces[0]
	for p in _pieces:
		if p["area"] > core["area"]:
			core = p
	var others: Array = _pieces.filter(func(p): return not is_same(p, core))
	others.sort_custom(func(a, b): return a["pos"].distance_squared_to(_origin) > b["pos"].distance_squared_to(_origin))
	for i in others.size():
		var k: float = float(i) / maxf(1.0, others.size() - 1.0)
		var p: Dictionary = others[i]
		p["release"] = BREAK_AT + 1.5 * k + randf_range(0.0, 0.12)
		p["burst"] = minf(p["release"] + randf_range(1.2, 1.7), CORE_AT - 0.15)
	core["core"] = true
	core["release"] = BREAK_AT + 1.7
	core["burst"] = CORE_AT
	RetroAudio.play_explosion_big()
	Haptics.pulse_heavy()


## Cada sprite del rig se convierte en una pieza suelta.
func _collect(node: Node) -> void:
	for child in node.get_children():
		if child is CanvasItem and (child as CanvasItem).show_behind_parent:
			_collect(child)
	if node is Sprite2D and (node as Sprite2D).texture != null and (node as Sprite2D).is_visible_in_tree():
		_add_piece(node as Sprite2D)
	for child in node.get_children():
		if not (child is CanvasItem and (child as CanvasItem).show_behind_parent):
			_collect(child)


func _add_piece(s: Sprite2D) -> void:
	var tex: Texture2D = s.texture
	if tex.resource_path.get_file().begins_with("flame"):
		return # las llamas se apagan, no son chatarra
	var img: Image = tex.get_image()
	if img == null:
		return
	if img.is_compressed():
		img.decompress()
	var used: Rect2i = img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return
	var size: Vector2 = tex.get_size()
	var mid: Vector2 = Vector2(used.position) + Vector2(used.size) * 0.5
	if s.flip_h:
		mid.x = size.x - mid.x
	var local: Vector2 = s.offset - (size * 0.5 if s.centered else Vector2.ZERO) + mid
	var xf: Transform2D = global_transform.affine_inverse() * s.global_transform
	var pos: Vector2 = xf * local
	var away: Vector2 = pos - _origin
	var dir: Vector2 = away.normalized() if away.length() > 3.0 else Vector2.from_angle(randf() * TAU)
	var side: float = signf(away.x) if absf(away.x) > 3.0 else (1.0 if randf() < 0.5 else -1.0)
	_pieces.append({
		"img": img, "used": used, "flip": s.flip_h, "pos": pos, "rot": xf.get_rotation(),
		"scale": xf.get_scale(), "area": used.size.x * used.size.y, "dir": dir,
		"vel": Vector2.ZERO, "tilt": Vector2.ZERO, "node": null,
		# Vaivén propio en cada eje: x = cabeceo, y = guiñada
		"amp": Vector2(randf_range(0.45, 1.0) * (1.0 if randf() < 0.5 else -1.0), side * randf_range(0.6, 1.0)) * MAX_TILT,
		"freq": Vector2(randf_range(1.3, 2.4), randf_range(1.1, 2.0)),
		"release": 0.0, "burst": 0.0, "free": false, "core": false,
	})


# ------------------------------------------------------------ volumen 3D

func _setup_3d() -> void:
	_size = (game.play_max - game.play_min).ceil()
	_view = SubViewport.new()
	_view.size = Vector2i(_size)
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = _size.y
	cam.far = 4000.0
	cam.position = Vector3(_size.x * 0.5, -_size.y * 0.5, 2000.0)
	_view.add_child(cam)
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_hot = StandardMaterial3D.new() # destello previo al estallido
	_hot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hot.cull_mode = BaseMaterial3D.CULL_DISABLED
	_hot.albedo_color = Color(1.0, 0.6, 0.2, 0.45)


## Construye una pieza por fotograma para no dar un tirón. Devuelve false al acabar.
func _build_next() -> bool:
	for i in _pieces.size():
		var p: Dictionary = _pieces[i]
		if p["node"] != null:
			continue
		var node := MeshInstance3D.new()
		node.mesh = _voxel_mesh(p["img"], p["used"])
		node.material_override = _material
		node.visible = false
		_view.add_child(node)
		p["node"] = node
		p["layer"] = float(i) * 16.0 # respeta qué pieza va delante
		_place(p)
		return true
	return false


## Un prisma por píxel. El grosor crece hacia el interior de la silueta,
## así cada pieza tiene relieve y cantos visibles al girar.
func _voxel_mesh(img: Image, used: Rect2i) -> ArrayMesh:
	var w: int = used.size.x
	var h: int = used.size.y
	var depth := PackedInt32Array()
	depth.resize(w * h)
	for y in h:
		for x in w:
			depth[y * w + x] = HALF_DEPTH if img.get_pixel(used.position.x + x, used.position.y + y).a > 0.5 else 0
	# Distancia al borde en dos pasadas: el borde queda fino y el centro grueso
	for pass_dir in [1, -1]:
		for yi in h:
			var y: int = yi if pass_dir == 1 else h - 1 - yi
			for xi in w:
				var x: int = xi if pass_dir == 1 else w - 1 - xi
				var i: int = y * w + x
				if depth[i] == 0:
					continue
				var nx: int = x - pass_dir
				var ny: int = y - pass_dir
				var a: int = depth[y * w + nx] if nx >= 0 and nx < w else 0
				var b: int = depth[ny * w + x] if ny >= 0 and ny < h else 0
				depth[i] = mini(depth[i], mini(a, b) + 1)
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
		verts.append_array(PackedVector3Array([a, b, c, a, c, d]))
		for i in 6:
			cols.append(col)
	# [vecino, sombreado]: derecha, izquierda, abajo, arriba
	var sides: Array = [[Vector2i(1, 0), 0.5], [Vector2i(-1, 0), 0.62], [Vector2i(0, 1), 0.38], [Vector2i(0, -1), 0.8]]
	for y in h:
		for x in w:
			var z: int = depth[y * w + x]
			if z == 0:
				continue
			var col: Color = img.get_pixel(used.position.x + x, used.position.y + y)
			col.a = 1.0
			var x0: float = x - w * 0.5
			var x1: float = x0 + 1.0
			var y0: float = h * 0.5 - y
			var y1: float = y0 - 1.0
			quad.call(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), col)
			quad.call(Vector3(x0, y0, -z), Vector3(x1, y0, -z), Vector3(x1, y1, -z), Vector3(x0, y1, -z), col.darkened(0.6))
			for n in sides:
				var q: Vector2i = Vector2i(x, y) + n[0]
				var nz: int = depth[q.y * w + q.x] if q.x >= 0 and q.x < w and q.y >= 0 and q.y < h else 0
				if nz >= z:
					continue
				var a2 := Vector2(x1 if n[0].x == 1 else x0, y1 if n[0].y == 1 else y0)
				var b2 := Vector2(x0 if n[0].x == -1 else x1, y0 if n[0].y == -1 else y1)
				var shade: float = n[1]
				var side_col := Color(col.r * shade, col.g * shade, col.b * shade)
				# Canto por delante y por detrás del vecino (o entero si no hay vecino)
				var spans: Array = [[-z, z]] if nz == 0 else [[nz, z], [-z, -nz]]
				for sp in spans:
					quad.call(Vector3(a2.x, a2.y, sp[0]), Vector3(b2.x, b2.y, sp[0]),
						Vector3(b2.x, b2.y, sp[1]), Vector3(a2.x, a2.y, sp[1]), side_col)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Coloca el bloque: la pose de partida es fija y solo se inclina en X e Y.
func _place(p: Dictionary) -> void:
	var sc: Vector2 = p["scale"]
	var pose := Basis(Vector3.BACK, -p["rot"]) * Basis.from_scale(Vector3(-sc.x if p["flip"] else sc.x, sc.y, 1.0))
	var tilt := Basis(Vector3.RIGHT, p["tilt"].x) * Basis(Vector3.UP, p["tilt"].y)
	var at: Vector2 = p["pos"] - game.play_min
	p["node"].transform = Transform3D(tilt * pose, Vector3(at.x, -at.y, p["layer"]))


## Punto de la pantalla donde cae un píxel de la cara frontal de la pieza.
func _project(p: Dictionary, x: int, y: int) -> Vector2:
	var used: Rect2i = p["used"]
	var v: Vector3 = p["node"].transform.basis * Vector3(x - used.position.x - used.size.x * 0.5 + 0.5,
		used.size.y * 0.5 - (y - used.position.y) - 0.5, 2.0)
	return p["pos"] + Vector2(v.x, -v.y)


# ------------------------------------------------------------ explosiones internas

## Pequeños estallidos que salen de dentro de las piezas.
func _inner_blasts(delta: float) -> void:
	_inner_cd -= delta
	if _inner_cd > 0.0 or _pieces.is_empty() or _t > CORE_AT:
		return
	_inner_cd = randf_range(0.05, 0.12)
	var p: Dictionary = _pieces.pick_random()
	if p["node"] == null:
		return
	var used: Rect2i = p["used"]
	for attempt in 8:
		var x: int = randi_range(used.position.x, used.end.x - 1)
		var y: int = randi_range(used.position.y, used.end.y - 1)
		var col: Color = p["img"].get_pixel(x, y)
		if col.a < 0.5:
			continue
		var at: Vector2 = _project(p, x, y)
		_flashes.append({"pos": at, "r": randf_range(5.0, 11.0), "col": Color(1.0, randf_range(0.35, 0.75), 0.1),
			"age": 0.0, "life": randf_range(0.22, 0.4)})
		_spark(at, 4, 14.0, 60.0)
		for i in 3: # trocitos que saltan del boquete
			_bits.append({"pos": at, "vel": Vector2.from_angle(randf() * TAU) * randf_range(15.0, 55.0),
				"col": col, "size": 2.0, "age": 0.0, "life": randf_range(0.4, 0.8)})
		if _sound_cd <= 0.0:
			_sound_cd = 0.22
			RetroAudio.play_explosion()
			game._add_shake(0.08)
		return


func _update_pieces(delta: float) -> void:
	for i in range(_pieces.size() - 1, -1, -1):
		var p: Dictionary = _pieces[i]
		if _t >= p["burst"]:
			_burst_piece(p)
			_pieces.remove_at(i)
			continue
		if _t < p["release"]:
			continue
		if not p["free"]: # se arranca del casco
			p["free"] = true
			p["vel"] = p["dir"] * randf_range(22.0, 48.0) + Vector2(0.0, -14.0)
			if p["core"]:
				p["vel"] = Vector2(0.0, 6.0)
			_pop(p["pos"] - p["dir"] * 8.0, 11.0)
			game._add_shake(0.12)
		# Derrumbe pesado y lento
		p["vel"] = p["vel"] * pow(0.7, delta) + Vector2(0.0, 26.0) * delta
		p["pos"] += p["vel"] * delta
		var age: float = _t - p["release"]
		p["tilt"] = Vector2(sin(age * p["freq"].x) * p["amp"].x, sin(age * p["freq"].y) * p["amp"].y)
		if p["core"]:
			p["tilt"] *= 0.45
		_place(p)
		p["node"].material_overlay = _hot if p["burst"] - _t < 0.3 and int((p["burst"] - _t) * 20.0) % 2 == 0 else null


# ------------------------------------------------------------ estallidos

func _pop(pos: Vector2, r: float) -> void:
	_flashes.append({"pos": pos, "r": r, "col": _colors.pick_random(), "age": 0.0, "life": 0.32})
	_spark(pos, 8, 20.0, 90.0)
	RetroAudio.play_explosion()


## La pieza se deshace en bloques con sus propios colores.
func _burst_piece(p: Dictionary) -> void:
	var used: Rect2i = p["used"]
	var img: Image = p["img"]
	var step: int = PIXEL_STEP if not p["core"] else PIXEL_STEP + 1
	for y in range(used.position.y, used.end.y, step):
		for x in range(used.position.x, used.end.x, step):
			if _bits.size() >= MAX_BITS:
				break
			var px: int = mini(x + step / 2, used.end.x - 1)
			var py: int = mini(y + step / 2, used.end.y - 1)
			var col: Color = img.get_pixel(px, py)
			if col.a < 0.5:
				continue
			var at: Vector2 = _project(p, px, py)
			var dir: Vector2 = (at - p["pos"]).normalized().rotated(randf_range(-0.5, 0.5))
			_bits.append({
				"pos": at, "vel": dir * randf_range(20.0, 115.0) + p["vel"] * 0.4, "col": col,
				"size": float(step), "age": 0.0, "life": randf_range(0.7, 1.25),
			})
	p["node"].queue_free()
	if p["core"]:
		_big_blast()
	else:
		_pop(p["pos"], clampf(sqrt(p["area"]) * 0.75, 12.0, 30.0))
		_rings.append({"pos": p["pos"], "r": 34.0, "w": 2.0, "col": _colors[2], "age": 0.0, "life": 0.5})
		game._add_shake(0.2)


func _big_blast() -> void:
	_flashes.append({"pos": _origin, "r": 105.0, "col": _colors[0], "age": 0.0, "life": 0.9})
	for i in 3:
		_rings.append({"pos": _origin, "r": 170.0 + 80.0 * i, "w": 8.0 - 2.0 * i,
			"col": _colors[i], "age": -0.16 * i, "life": 1.0 + 0.1 * i})
	_spark(_origin, 130, 40.0, 260.0)
	RetroAudio.play_explosion_boss()
	Haptics.pulse_heavy()
	game._add_shake(1.0)


func _spark(pos: Vector2, count: int, min_spd: float, max_spd: float) -> void:
	for i in mini(count, MAX_SPARKS - _sparks.size()):
		_sparks.append({
			"pos": pos, "vel": Vector2.from_angle(randf() * TAU) * randf_range(min_spd, max_spd),
			"col": _colors.pick_random() if randf() > 0.25 else Color.WHITE,
			"size": float(randi_range(2, 4)), "age": 0.0, "life": randf_range(0.5, 1.2),
		})


func _update_particles(list: Array[Dictionary], delta: float, keep: float, gravity: float) -> void:
	var drag: float = pow(keep, delta)
	for i in range(list.size() - 1, -1, -1):
		var p: Dictionary = list[i]
		p["age"] += delta
		p["vel"] = p["vel"] * drag + Vector2(0.0, gravity) * delta
		p["pos"] += p["vel"] * delta
		if p["age"] >= p["life"]:
			list.remove_at(i)


# ------------------------------------------------------------ dibujo

func _draw() -> void:
	if _broken: # las piezas 3D, al mismo tamaño de píxel que el juego
		draw_texture_rect(_view.get_texture(), Rect2(game.play_min, _size), false)
	# Bloques de píxel con canto inferior, como cubitos
	for b in _bits:
		var k: float = b["age"] / b["life"]
		var a: float = clampf((1.0 - k) * 2.5, 0.0, 1.0)
		var sz: float = maxf(2.0, roundf(b["size"] * (1.0 - 0.5 * k)))
		var at: Vector2 = (b["pos"] - Vector2(sz, sz) * 0.5).round()
		var col: Color = b["col"]
		var heat: float = maxf(0.0, 1.0 - b["age"] * 4.0)
		draw_rect(Rect2(at + Vector2(1, 2), Vector2(sz, sz)), Color(col.darkened(0.65), a))
		draw_rect(Rect2(at, Vector2(sz, sz)), Color(col.lerp(Color.WHITE, heat), a))


func _draw_glow() -> void:
	for f in _flashes:
		var a: float = 1.0 - f["age"] / f["life"]
		var r: float = f["r"] * (1.25 - 0.5 * a)
		_glow.draw_circle(f["pos"], r, Color(f["col"], 0.25 * a))
		_glow.draw_circle(f["pos"], r * 0.6, Color(f["col"], 0.45 * a))
		_glow.draw_circle(f["pos"], r * 0.28, Color(1, 1, 1, a))
	for ring in _rings:
		if ring["age"] < 0.0:
			continue
		var k: float = ring["age"] / ring["life"]
		_glow.draw_arc(ring["pos"], 5.0 + ring["r"] * (1.0 - pow(1.0 - k, 3.0)), 0.0, TAU, 48,
			Color(ring["col"], 1.0 - k), ring["w"] * (1.0 - k) + 0.5)
	for p in _sparks:
		var a: float = 1.0 - p["age"] / p["life"]
		var sz: float = p["size"]
		_glow.draw_rect(Rect2((p["pos"] - Vector2(sz, sz) * 0.5).round(), Vector2(sz, sz)), Color(p["col"], a))
	# Fogonazo suave al estallar el núcleo
	var since: float = _t - CORE_AT
	if since >= 0.0 and since < 0.4:
		var lo: Vector2 = game.play_min
		_glow.draw_rect(Rect2(lo, game.play_max - lo), Color(1.0, 0.95, 0.85, 0.5 * (1.0 - since / 0.4)))
