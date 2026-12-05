class_name MobileManager
extends Node

## Autoload para control de hardware móvil en Godot 4.
## Maneja Safe Area (notches/islas), ciclo de vida (llamadas entrantes/pausas),
## bloqueo de orientación vertical y adaptación a tasas de refresco de 60/90/120 Hz.

signal safe_area_updated(top_margin: float, bottom_margin: float)
signal app_paused_by_system()
signal app_resumed_by_system()

static var instance: MobileManager

var is_left_handed: bool = false
var target_fps: int = 60

func _enter_tree() -> void:
	instance = self
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_configure_display_settings()
	_apply_safe_area()

func _configure_display_settings() -> void:
	# 1. Asegurar orientación vertical fija (evita giros no deseados al mover el móvil)
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	
	# 2. Negociar la tasa de refresco nativa de la pantalla (60Hz, 90Hz o 120Hz)
	var screen_rate: float = DisplayServer.screen_get_refresh_rate()
	if screen_rate > 100.0:
		target_fps = 120
	elif screen_rate > 75.0:
		target_fps = 90
	else:
		target_fps = 60
	Engine.max_fps = target_fps

func _apply_safe_area() -> void:
	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var window_size: Vector2i = DisplayServer.window_get_size()
	
	if window_size.y <= 0:
		return
		
	var top_ratio: float = float(safe_area.position.y) / float(window_size.y)
	var bottom_ratio: float = float(window_size.y - safe_area.end.y) / float(window_size.y)
	safe_area_updated.emit(top_ratio, bottom_ratio)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			# El jugador recibió una llamada, minimizó la app o bloqueó la pantalla
			app_paused_by_system.emit()
			AudioServer.set_bus_mute(0, true) # Silenciar audio en segundo plano
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			# El jugador regresa a la app
			AudioServer.set_bus_mute(0, false)
			_apply_safe_area()
			app_resumed_by_system.emit()
		NOTIFICATION_WM_SIZE_CHANGED:
			_apply_safe_area()

func set_left_handed_mode(enabled: bool) -> void:
	is_left_handed = enabled
