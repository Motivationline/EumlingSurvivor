extends CanvasLayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func close() -> void:
	queue_free()
