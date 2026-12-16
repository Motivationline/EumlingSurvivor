extends Node3D

@export var meshes:Dictionary[String,Mesh]


func _ready() -> void:
	$AnimationPlayer.seek(randf_range(0,2),true)
	remesh()

func remesh():
	var random_mesh_key = meshes.keys().pick_random()
	$Aramture_sozial/Skeleton3D/mini_eumling_sozial.mesh = meshes[random_mesh_key]
	if random_mesh_key == "C":
		%FlameAnchor.show()
	else:
		%FlameAnchor.hide()

#debug
func _input(event: InputEvent) -> void:
	if event is InputEventKey and Input.is_key_pressed(KEY_R) and not event.is_echo():
		remesh()
