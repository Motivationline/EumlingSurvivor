class_name RIASECResult extends Control 

@export var icons: Dictionary[Enum.EUMLING_TYPE, Texture]
@export var sounds: Dictionary[Enum.EUMLING_TYPE, AudioStream]
@export var fillup_duration: float = 0.3

var original_modulate: Color
var progress_value: float

func _ready() -> void:
	original_modulate = modulate
	modulate = Color.TRANSPARENT

func setup(type: Enum.EUMLING_TYPE, amount: float, max_value: float):
	%Icon.texture = icons.get(type)
	%Hit.stream = sounds.get(type)
	%ProgressBar.max_value = max_value
	progress_value = amount
	
func appear() -> void:
	modulate = original_modulate
	scale = Vector2(0.1, 0.1)
	var tween := create_tween()
	tween.tween_property(self, ^"scale", Vector2.ONE, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(%ProgressBar, "value", progress_value, fillup_duration)
	%SoundEffectManager.play_sound("Hit")
	%SoundEffectManager.play_sound("Bar")
	await tween.finished
	idle()

func idle() -> void:
	
	var circlebackdrop_position = %circle_backdrop.position
	var progressbar_position = %ProgressBar.position

	# Circle
	var icon_tween := create_tween().set_loops()
	icon_tween.set_trans(Tween.TRANS_SINE)
	icon_tween.set_ease(Tween.EASE_IN_OUT)

	icon_tween.tween_property(%circle_backdrop, "position", circlebackdrop_position + Vector2(0, 8), 1.2)
	icon_tween.tween_property(%circle_backdrop, "position", circlebackdrop_position, 1.2)

	# Verzögerung
	await get_tree().create_timer(0.6).timeout

	# ProgressBar
	var bar_tween := create_tween().set_loops()
	bar_tween.set_trans(Tween.TRANS_SINE)
	bar_tween.set_ease(Tween.EASE_IN_OUT)

	bar_tween.tween_property(%ProgressBar, "position", progressbar_position + Vector2(0, 8), 1.2)
	bar_tween.tween_property(%ProgressBar, "position", progressbar_position, 1.2)
	
	bar_tween.finished.connect(%SoundEffectManager.stop_sound.bind("Hit"))
	
	
	
	
#	var original_position = position
#	var tween := create_tween().set_loops()
#	
#	tween.set_trans(Tween.TRANS_SINE)
#	tween.set_ease(Tween.EASE_IN_OUT)
#	
#	tween.tween_property(self, "position", original_position + Vector2(0, -8), 1.2)
#	tween.tween_property(self, "position", original_position, 1.2)
