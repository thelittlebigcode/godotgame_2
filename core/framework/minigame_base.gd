class_name MinigameBase
extends Node2D

## Clase base abstracta para todos los minijuegos de la compilación retro.
## Garantiza que cualquier minijuego pueda ser llamado por el Launcher central
## o probado de forma autónoma presionando F6 en Godot.

signal minigame_completed(won: bool, final_score: int)
signal minigame_started()
signal score_updated(new_score: int)
signal lives_updated(remaining_lives: int)
signal timer_tick(time_remaining: float)
signal exit_requested()

@export_group("Metadatos del Minijuego")
@export var game_title: String = "RETRO MINIGAME"
@export var instruction_text: String = "¡SOBREVIVE!"
@export var time_limit_seconds: float = 0.0 # 0.0 significa sin límite de tiempo (modo arcade)
@export var initial_lives: int = 3

var current_score: int = 0
var current_lives: int = 3
var time_left: float = 0.0
var is_active: bool = false
var is_standalone: bool = false

func _ready() -> void:
	current_lives = initial_lives
	time_left = time_limit_seconds

	# Detectar si fue lanzado de forma independiente (F6) para pruebas rápidas
	if get_parent() == get_tree().root:
		is_standalone = true
		call_deferred("start_minigame")

func _process(delta: float) -> void:
	if not is_active:
		return

	if time_limit_seconds > 0.0:
		time_left = maxf(0.0, time_left - delta)
		timer_tick.emit(time_left)
		if time_left <= 0.0:
			_on_time_expired()

## Inicia el juego y activa los controles
func start_minigame() -> void:
	is_active = true
	time_left = time_limit_seconds
	minigame_started.emit()
	on_game_start()

## Llamado internamente al iniciar. Sobrescribir en cada minijuego hijo.
func on_game_start() -> void:
	pass

## Pausar o reanudar
func pause_minigame(pause: bool) -> void:
	is_active = not pause
	set_process(is_active)
	set_physics_process(is_active)

## Finaliza el minijuego con resultado
func complete_minigame(won: bool) -> void:
	if not is_active and not is_standalone:
		return
	is_active = false
	on_game_end(won)
	minigame_completed.emit(won, current_score)

## Llamado internamente al terminar. Sobrescribir en cada minijuego hijo.
func on_game_end(_won: bool) -> void:
	pass

## Añade puntuación
func add_score(points: int) -> void:
	current_score += points
	score_updated.emit(current_score)

## Reduce una vida
func take_damage() -> void:
	current_lives -= 1
	lives_updated.emit(current_lives)
	if current_lives <= 0:
		complete_minigame(false)

## Acción al expirar el temporizador
func _on_time_expired() -> void:
	complete_minigame(true)

## Reinicia el minijuego a su estado original sin recargar toda la escena
func reset_minigame() -> void:
	current_score = 0
	current_lives = initial_lives
	time_left = time_limit_seconds
	is_active = false
	on_game_reset()

## Llamado al reiniciar. Sobrescribir en cada minijuego hijo.
func on_game_reset() -> void:
	pass

## Solicita volver al Launcher Arcade
func request_exit() -> void:
	is_active = false
	exit_requested.emit()
