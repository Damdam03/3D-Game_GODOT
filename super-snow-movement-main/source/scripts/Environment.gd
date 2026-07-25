extends Marker3D

@onready var camera: SpringArm3D = $"../SpringArm3D"

func _physics_process(delta: float):
	set_global_translation(Vector3(camera.get_global_translation().x, camera.get_global_translation().y - 50, camera.get_global_translation().z))
