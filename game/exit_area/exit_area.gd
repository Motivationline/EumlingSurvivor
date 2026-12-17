extends Node3D

@onready var animationPlayer = $AnimationPlayer
@onready var off_screen_indicator: OffScreenIndicator = $OffScreenIndicator

@export var parent:Node3D

func _ready():
	parent.connect("level_cleared", on_level_cleared)
	
func on_level_cleared():
	animationPlayer.play("exit_open")
	if off_screen_indicator and visible:
		off_screen_indicator.active = true
