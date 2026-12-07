extends Node3D

@export var meshes:Array[Mesh]


func _ready() -> void:
	$AnimationPlayer.seek(randf_range(0,2),true)
	$Aramture_sozial/Skeleton3D/mini_eumling_sozial.mesh = meshes[randi()%meshes.size()]
