extends Control

const PROGRESS_EMPTY = preload("uid://cjaigtkg6fgd8")
const PROGRESS_ACTIVE = preload("uid://chlu42bsc22aa")
const PROGRESS_COMPLETE = preload("uid://bbwwbsr1l4lty")
const PROGRESS_BOSS = preload("uid://dg4xb1ktpoadp")

var tween: Tween

@export var animate: bool = true

var stored_total: int
var stored_remaining: int

func update_visuals(total: int = stored_total, remaining: int = stored_remaining):
	prints("update visuals", total, remaining)
	stored_total = total
	stored_remaining = remaining
	if remaining <= 1:
		%ProgressDisplay.hide()
		return
	
	var stage_marker = %StageMarker
	Utils.remove_all_children(stage_marker)
	
	for i in total:
		var rect = TextureRect.new()
		rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		
		if i == total - 1:
			rect.texture = PROGRESS_BOSS
		elif i < total - remaining:
			rect.texture = PROGRESS_COMPLETE
		else:
			rect.texture = PROGRESS_EMPTY
		stage_marker.add_child(rect)
	
	var currentMarker = stage_marker.get_child(total - remaining)
	
	%ProgressDisplay.modulate.a = 0.0
	%ProgressDisplay.show()

	await get_tree().process_frame

	if total == remaining:
		# set position to just outside the screen so it can fly in
		%CurrentMarker.global_position = Vector2(-%CurrentMarker.size.x, currentMarker.global_position.y)
	
	var target_position = currentMarker.global_position + (currentMarker.size - %CurrentMarker.size) / 2.0
	if animate:
		run_animation(target_position)
	else:
		%CurrentMarker.global_position = target_position
		%ProgressDisplay.modulate.a = 1.0

func run_animation(target_position: Vector2):
	if tween:
		tween.stop()
	tween = create_tween()
	tween.tween_interval(1.0)
	# Fade in
	tween.tween_property(%ProgressDisplay, "modulate:a", 1.0, 0.5)
	# Move marker
	tween.tween_property(%CurrentMarker, "global_position", target_position, 1.0)
	# Stay visible
	tween.tween_interval(2.0)
	# Fade out
	tween.tween_property(%ProgressDisplay, "modulate:a", 0.0, 0.5)
	tween.tween_callback(%ProgressDisplay.hide)
