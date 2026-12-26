extends VBoxContainer
## Selector en tres pasos: 1) dificultad  2) nave  3) jugar.

# Paleta del proyecto (mismos valores que las constantes COL_* del juego)
const GOLD := Color("#ffb84c")
const CREAM := Color("#fff5d6")
const CYAN := Color("#5ce1e6")
const BG := Color("#2b193d")
const IDLE := Color("#442861") # púrpura base aclarado
const GO := Color("#7ed957")
const DIFF_COL := [Color("#7ed957"), Color("#ffb84c"), Color("#ff4d6d")]
# [nombre, name, disparo/hyper, weapon/hyper]
const SHIPS := [
	["NOVA", "NOVA", "Disparo de orbes\nHyper radial", "Orb shots\nRadial hyper"],
	["LÁSER", "LASER", "Disparo láser\nSúper láser", "Laser shots\nSuper laser"],
	["SÓNICA", "SONIC", "Ondas sónicas\nHyper maremoto", "Sonic waves\nTidal hyper"]]

var game: Node
var diffs: Array[Button] = []
var ships: Array[Button] = []
var card_names: Array[Label] = []
var diff_box: VBoxContainer
var diff_info: Label
var ship_box: VBoxContainer
var ship_info: Label
var go: Button
var back: Button
var pick := 1

func _ready() -> void:
	# Ancho fijo: no cambia con el texto ni con el idioma
	get_parent().get_parent().custom_minimum_size.x = 336
	add_theme_constant_override("separation", 18)
	var es: bool = game._is_es()
	_label(self, "PREPARA TU MISIÓN" if es else "GET READY", CREAM, 14)

	diff_box = _section("1. DIFICULTAD" if es else "1. DIFFICULTY")
	var row := HBoxContainer.new()
	diff_box.add_child(row)
	var names: Array = ["FÁCIL", "NORMAL", "DIFÍCIL"] if es else ["EASY", "NORMAL", "HARD"]
	for i in 3:
		diffs.append(_button(row, names[i], _choose_diff.bind(i), 44))
		diffs[i].add_theme_font_size_override("font_size", 10)
	diff_info = _label(diff_box, "", CREAM)

	ship_box = _section("")
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 6)
	ship_box.add_child(cards)
	for k in 3:
		var b := _button(cards, "", _choose_ship.bind(k + 1), 96)
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 10)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(col)
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var icon := Control.new()
		icon.set_script(preload("res://minigames/astro_burst/ship_preview_icon.gd"))
		icon.ship_id = k + 1
		icon.custom_minimum_size = Vector2(52, 56)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(icon)
		card_names.append(_label(col, SHIPS[k][0 if es else 1], CREAM, 10))
		ships.append(b)
	ship_info = _label(ship_box, "", CREAM, 10)

	go = _button(self, "", _confirm, 60)
	go.add_theme_font_size_override("font_size", 16)
	back = _button(self, "CANCELAR" if es else "CANCEL", game._on_ship_select_cancel_pressed, 44)
	back.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0), Color(CYAN, 0.6), 1))

## Bloque enmarcado con su título; el número marca el orden de los pasos.
func _section(title: String) -> VBoxContainer:
	var frame := PanelContainer.new()
	var st := _box(Color(0, 0, 0, 0.3), Color(CYAN, 0.45), 1)
	st.set_content_margin_all(8)
	frame.add_theme_stylebox_override("panel", st)
	add_child(frame)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	frame.add_child(box)
	_label(box, title, CYAN, 11).name = "Title"
	return box

func refresh() -> void:
	pick = game.selected_ship
	var cont: bool = game._ship_select_for_continue
	diff_box.get_parent().visible = not cont
	# Al continuar no hay dificultad: la nave pasa a ser el paso 1
	var es: bool = game._is_es()
	ship_box.get_node("Title").text = ("%d. ELIGE NAVE" if es else "%d. CHOOSE SHIP") % (1 if cont else 2)
	_paint()
	go.grab_focus.call_deferred()

func _choose_diff(i: int) -> void:
	game.difficulty_level = i
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	_paint()

func _choose_ship(id: int) -> void:
	pick = id
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	_paint()

func _confirm() -> void:
	game.confirm_ship_selection(pick)

func _paint() -> void:
	var es: bool = game._is_es()
	var d: int = game.difficulty_level
	for i in 3:
		_select(diffs[i], i == d)
		_select(ships[i], i + 1 == pick)
		card_names[i].add_theme_color_override("font_color", BG if i + 1 == pick else CREAM)
	var hits := ceili(100.0 / game._get_diff_damage())
	diff_info.text = ("Resistes %d impactos" if es else "You survive %d hits") % hits
	diff_info.add_theme_color_override("font_color", DIFF_COL[d])
	ship_info.text = SHIPS[pick - 1][2 if es else 3]
	if game._ship_select_for_continue:
		go.text = "CONTINUAR" if es else "CONTINUE"
	else:
		go.text = "JUGAR" if es else "PLAY"
	for st in ["normal", "hover", "pressed"]:
		go.add_theme_stylebox_override(st, _raised(Color("#FF4D6D") if st != "pressed" else Color("#FF4D6D").darkened(0.2), CREAM))
	_ink(go, CREAM)

func _select(b: Button, on: bool) -> void:
	var normal := _raised(GOLD if on else IDLE, CREAM if on else CYAN)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("pressed", normal)
	b.add_theme_stylebox_override("hover", _raised(GOLD if on else IDLE.lightened(0.15), CREAM))
	_ink(b, BG if on else CREAM)

func _ink(b: Button, col: Color) -> void:
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, col)

func _raised(bg: Color, border: Color) -> StyleBoxFlat:
	var st := _box(bg, border, 1)
	st.border_width_bottom = 4
	return st

func _box(bg: Color, border: Color, w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(w)
	s.set_corner_radius_all(6)
	return s

func _label(parent: Node, txt: String, col: Color, sz := 8) -> Label:
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", sz)
	parent.add_child(l)
	return l

func _button(parent: Node, txt: String, action: Callable, h: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size.y = h
	b.add_theme_font_size_override("font_size", 12)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	parent.add_child(b)
	return b
