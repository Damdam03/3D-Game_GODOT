extends CharacterBody3D

const SPEED = 6.5
const JUMP = 22
const GRAVITY = 72

var surface_normal_direction: Vector3 = Vector3.UP
var input_movement_direction: Vector3 = Vector3.ZERO

@onready var model: Node3D = $MeshInstance3D
@onready var collision: CollisionShape3D = $CollisionShape3D
@onready var shape_cast: ShapeCast3D = $ShapeCast3D
@onready var states: Node = $States


func _ready() -> void:
	states.proxy_ready(self)

func _unhandled_input(event: InputEvent) -> void:
	states.unhandled_input(event)

func _process(delta: float) -> void:
	states.process(delta)

func _physics_process(delta: float) -> void:
	states.physics_process(delta)
	input_movement_direction = _reoriented_input(Input.get_vector("joy_left", "joy_right", "joy_up", "joy_down"))
	surface_normal_direction = _calculate_surface_normal()
	set_up_direction(surface_normal_direction)

func rotate_player(delta) -> void:
	if !surface_normal_direction.length() < 0.1:
		var target_transform = Transform3D()
		target_transform.origin = global_position
		var left_axis = surface_normal_direction.cross(transform.basis.z).normalized()
		var forward_direction = transform.basis.z
		var surface_movement = velocity - velocity.project(surface_normal_direction)

		if surface_movement.length() > 0.1:
			forward_direction = -surface_movement.normalized()
			forward_direction = forward_direction - forward_direction.project(surface_normal_direction)
			forward_direction = forward_direction.normalized()

		left_axis = surface_normal_direction.cross(forward_direction).normalized()
		target_transform.basis = Basis(left_axis, surface_normal_direction, forward_direction).orthonormalized()

		var current_rotation = global_transform.basis.get_rotation_quaternion()
		var target_rotation = target_transform.basis.get_rotation_quaternion()
		var interpolated_rotation = current_rotation.slerp(target_rotation, delta * 15.0)

		global_transform.basis = Basis(interpolated_rotation)


func _reoriented_input(raw_input: Vector2) -> Vector3:
	var camera_basis = get_parent().camera.global_basis
	var ground_normal = surface_normal_direction.normalized()
	var surface_right = (camera_basis.x - camera_basis.x.project(ground_normal)).normalized()
	var surface_up = surface_right.cross(ground_normal).normalized()

	if camera_basis.y.dot(surface_up) < 0:
		surface_up = -surface_up

	var vertical_multiplier = -1.0
	var horizontal_multiplier = 1.0

	if -camera_basis.z.dot(transform.basis.y) > 0:
		vertical_multiplier = 1.0
		horizontal_multiplier = -1.0

	var direction = (surface_right * horizontal_multiplier * raw_input.x + surface_up * vertical_multiplier * raw_input.y).normalized()
	return direction

func _calculate_surface_normal() -> Vector3:
	var norm_avg: Vector3 = Vector3.ZERO
	var sticky_rays_colliding: int = 0

	for r in shape_cast.get_collision_count():
		var collider = shape_cast.get_collision_normal(r)

		if collider:
			sticky_rays_colliding += 1
			norm_avg += collider

	if sticky_rays_colliding > 0 and norm_avg:
		var result = norm_avg / sticky_rays_colliding
		return result
	else:
		return Vector3.UP
