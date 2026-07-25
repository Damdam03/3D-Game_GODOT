extends SpringArm3D

@onready var cam: Camera3D = $Camera3D

var velocity: Vector3 = Vector3.ZERO

func _physics_process(delta: float) -> void:
	var direction: Vector2 = Vector2.ZERO

	direction.y = Input.get_action_strength("cam_left") - Input.get_action_strength("cam_right")
	direction.x = Input.get_action_strength("cam_up") - Input.get_action_strength("cam_down")

	velocity = velocity.lerp(Vector3(direction.x, direction.y, 0) * 2, 20 * delta)

	global_rotation.y += deg_to_rad(-velocity.y)
	global_rotation.x = clamp(global_rotation.x + deg_to_rad(-velocity.x), deg_to_rad(-90), deg_to_rad(20))
	
	if is_instance_valid(get_parent().player):
		global_transform.origin = lerp(global_transform.origin, get_parent().player.global_transform.origin + Vector3(0, 1, 0), 10 * delta)
