extends CanvasLayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal closed

func _ready() -> void:
	InputMethodDetector.refresh_sensitive_nodes()
	%CreditsCloseButton.grab_focus()

func close() -> void:
	queue_free()
	closed.emit()
