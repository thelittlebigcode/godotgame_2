class_name HapticsManager
extends Node

## Gestor de respuesta háptica y vibración física para sensación táctil "Premium" en móviles.
## Soporta vibraciones leves de interfaz, medianas en impactos y pesadas en explosiones.

static var instance: HapticsManager

var haptics_enabled: bool = true

func _enter_tree() -> void:
	instance = self

## Vibración muy corta y sutil para toques de UI, clicks de botones y grazes (10-15ms)
func light_tap() -> void:
	if not haptics_enabled:
		return
	Input.vibrate_handheld(12)

## Vibración media para golpes, rebotes de bola y cambios de gravedad (25-35ms)
func medium_impact() -> void:
	if not haptics_enabled:
		return
	Input.vibrate_handheld(30)

## Vibración fuerte para explosiones, game over o destrucción de jefes (60-90ms)
func heavy_explosion() -> void:
	if not haptics_enabled:
		return
	Input.vibrate_handheld(75)

func toggle_haptics(enabled: bool) -> void:
	haptics_enabled = enabled
