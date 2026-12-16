extends Node3D

@export var minis: Array[Node3D]

func _enter_tree() -> void:
	var amount = Data._seen_eumlings.size() + Data._unlocked_eumlings.size()
	for i in minis.size():
		var mini_eumling = minis[i]
		mini_eumling.visible = i < amount
	
