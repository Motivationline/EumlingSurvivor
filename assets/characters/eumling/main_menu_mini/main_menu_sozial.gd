extends Node3D

@export var meshes:Array[Mesh]


func _ready() -> void:
	$AnimationPlayer.seek(randf_range(0,2),true)
	remesh()

func remesh():
	$Aramture_sozial/Skeleton3D/mini_eumling_sozial.mesh = meshes[randi()%meshes.size()]

#debug
func _input(event: InputEvent) -> void:
	if event is InputEventKey and Input.is_key_pressed(KEY_R) and not event.is_echo():
		remesh()
