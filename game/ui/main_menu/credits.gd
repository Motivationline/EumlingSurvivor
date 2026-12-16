extends CanvasLayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal closed

func _ready() -> void:
	%CloseButton.call_deferred("grab_focus")

func close() -> void:
	queue_free()
	closed.emit()
