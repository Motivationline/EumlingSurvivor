class_name RIASECResult extends Control 

@export var icons: Dictionary[Enum.EUMLING_TYPE, Texture]
@export var fillup_duration: float = 0.3

var original_modulate: Color
var progress_value: float

func _ready() -> void:
	original_modulate = modulate
	modulate = Color.TRANSPARENT

func setup(type: Enum.EUMLING_TYPE, amount: float, max_value: float):
	%Icon.texture = icons.get(type)
	%ProgressBar.max_value = max_value
	progress_value = amount
	
func appear() -> void:
	modulate = original_modulate
	scale = Vector2(0.1, 0.1)
	var tween := create_tween()
	tween.tween_property(self, ^"scale", Vector2.ONE, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(%ProgressBar, "value", progress_value, fillup_duration)
	await tween.finished
	#idle()

#func idle() -> void:
#	var original_position = position
#	var tween := create_tween().set_loops()
#	tween.set_trans(Tween.TRANS_SINE)
#	tween.set_ease(Tween.EASE_IN_OUT)
#	tween.tween_property(self, "position", original_position + Vector2(0, -8), 1.2)
#	tween.tween_property(self, "position", original_position, 1.2)
