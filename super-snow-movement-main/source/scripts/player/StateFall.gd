extends StateMain

const COYOTE_TIME_DURATION = 0.1
const JUMP_BUFFER_DURATION = 0.1

var coyote_time_remaining: float = 0.0
var jump_buffer_remaining: float = 0.0

var was_just_on_floor: bool = false


func enter() -> void:
	coyote_time_remaining = 0.0
	jump_buffer_remaining = 0.0
	was_just_on_floor = entity.is_on_floor()


func unhandled_input(_event: InputEvent) -> int:
	pass
	return State.NULL


func physics_process(delta: float) -> int:
	var is_on_floor = entity.is_on_floor()

	if is_on_floor:
		coyote_time_remaining = COYOTE_TIME_DURATION
	elif was_just_on_floor and !is_on_floor:
		coyote_time_remaining = COYOTE_TIME_DURATION
	else:
		coyote_time_remaining = max(0.0, coyote_time_remaining - delta)

	if Input.is_action_just_pressed("action"):
		jump_buffer_remaining = JUMP_BUFFER_DURATION
	else:
		jump_buffer_remaining = max(0.0, jump_buffer_remaining - delta)

	var can_jump = is_on_floor or coyote_time_remaining > 0.0

	if jump_buffer_remaining > 0.0 and can_jump:
		entity.velocity += entity.surface_normal_direction * entity.JUMP
		coyote_time_remaining = 0.0
		jump_buffer_remaining = 0.0

	if !is_on_floor:
		var target_velocity = entity.input_movement_direction * entity.SPEED * 1.1 # Reduced air control
		var current_surface_velocity = entity.velocity - entity.velocity.project(entity.surface_normal_direction)
		var interpolated_surface_velocity = current_surface_velocity.lerp(target_velocity, 0.08) # Slower air interpolation
		var normal_velocity_component = entity.velocity.project(entity.surface_normal_direction)
		var gravity_velocity_component = normal_velocity_component.dot(entity.surface_normal_direction)
		var gravity_multiplier = 1.0

		if gravity_velocity_component < 0:
			gravity_multiplier = 0.8 # Slower gravity going up
		else:
			gravity_multiplier = 1.1 # Faster gravity falling down

		var gravity_adjustment = entity.surface_normal_direction * entity.GRAVITY * gravity_multiplier * delta
		normal_velocity_component -= gravity_adjustment
		entity.velocity = interpolated_surface_velocity + normal_velocity_component

	if is_on_floor:
		var target_velocity = entity.input_movement_direction * entity.SPEED
		var current_surface_velocity = entity.velocity - entity.velocity.project(entity.surface_normal_direction)
		var interpolated_surface_velocity = current_surface_velocity.lerp(target_velocity, 0.3)
		var normal_velocity_component = entity.velocity.project(entity.surface_normal_direction)
		entity.velocity = interpolated_surface_velocity + normal_velocity_component

	entity.rotate_player(delta)
	entity.move_and_slide()

	was_just_on_floor = is_on_floor
	return State.NULL


func exit() -> void:
	pass
