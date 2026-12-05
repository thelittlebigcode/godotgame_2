class_name RetroPlayerController2D
extends CharacterBody2D

## Controlador 2D retro responsivo con 'Modern Game Feel' para Godot 4.
## Incorpora Coyote Time, Jump Buffering, Salto Variable y Squash & Stretch.

@export_group("Velocidades y Aceleración")
@export var move_speed: float = 120.0
@export var acceleration: float = 900.0
@export var friction: float = 1200.0

@export_group("Salto y Tolerancias Modernas")
@export var jump_velocity: float = -260.0
@export var gravity: float = 750.0
@export var fall_gravity_multiplier: float = 1.3
@export var coyote_duration: float = 0.1
@export var jump_buffer_duration: float = 0.12

# Temporizadores de perdón
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var was_on_floor: bool = false

@onready var visual_sprite: Sprite2D = $Sprite2D

func _physics_process(delta: float) -> void:
	var on_floor: bool = is_on_floor()

	# 1. Gestión de Coyote Time
	if on_floor:
		coyote_timer = coyote_duration
		if not was_on_floor:
			_on_land()
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)

	# 2. Gestión de Jump Buffering
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_duration
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	# 3. Ejecutar Salto si hay buffer y coyote disponible
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		_execute_jump()

	# 4. Gravedad asimétrica y salto variable
	if not on_floor:
		if velocity.y > 0:
			# Caída más rápida (más peso y control)
			velocity.y += gravity * fall_gravity_multiplier * delta
		else:
			velocity.y += gravity * delta

		# Salto variable: soltar el botón corta el salto
		if Input.is_action_just_released("jump") and velocity.y < 0.0:
			velocity.y *= 0.5

	# 5. Movimiento Horizontal
	var direction: float = Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * move_speed, acceleration * delta)
		if visual_sprite:
			visual_sprite.flip_h = direction < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	was_on_floor = on_floor
	move_and_slide()

func _execute_jump() -> void:
	velocity.y = jump_velocity
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	if JuiceManager.instance and visual_sprite:
		JuiceManager.instance.squash_and_stretch(visual_sprite, Vector2(0.7, 1.3), 0.12)

func _on_land() -> void:
	if JuiceManager.instance and visual_sprite:
		JuiceManager.instance.squash_and_stretch(visual_sprite, Vector2(1.3, 0.7), 0.1)
