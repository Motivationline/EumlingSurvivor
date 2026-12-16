extends CanvasLayer
const RIASEC_RESULT = preload("uid://bg45qiq2skasq")

var results: Array[RIASECResult] = []
var progress: int = 0

signal closed

func _ready() -> void:
	InputMethodDetector.refresh_sensitive_nodes()
	var riasec_progress = Data.game_data.get_riasec_progress_as_sorted_array()
	var max_value = riasec_progress.reduce(func(accum, obj): return max(accum, obj.value), 0)
	for obj in riasec_progress:
		var result = RIASEC_RESULT.instantiate() as RIASECResult
		%RIASECResultContainer.add_child(result)
		result.setup(obj.type, obj.value, max_value)
		results.append(result)
	%NewEumlingInfo.hide()
	%ContinueButton.hide()
	%Stats/Arrow.hide()
	GlobalMusicManager.request_music(SongList.TRACK.RESULTS_SCREEN,MusicTransition.instant())

func _click() -> void:
	if progress < results.size():
		# show next result
		results[progress].appear()
	elif progress == results.size():
		# show eumling page result
		%SoundEffectManager.play_sound(["PageTurn", "Fanfare"])
		%NewEumlingInfo.show()
		%ContinueButton.show()
		%Stats.hide()
		%Stats/Arrow.show()
		#reveal animation
		reveal_page()
		await get_tree().create_timer(1).timeout
		%ContinueButton.grab_focus()
	progress += 1

var active_press: bool = false
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_click()
	elif event is InputEventScreenTouch:
		if event.is_pressed() and not active_press:
			active_press = true
			_click()
		if not event.is_pressed() and active_press:
			active_press = false


func setup(eumling: Eumling):
	%EumlexInfoPage.set_info(eumling)


func _on_continue_button_pressed() -> void:
	queue_free()
	closed.emit()

func _on_forward_arrow_pressed() -> void:
	%SoundEffectManager.play_sound("PageTurn")
	%NewEumlingInfo.show()
	%Stats.hide()
	%NewEumlingInfo/Arrow.grab_focus()

func _on_back_arrow_pressed() -> void:
	%SoundEffectManager.play_sound("PageTurn")
	%NewEumlingInfo.hide()
	%Stats.show()
	%Stats/Arrow.grab_focus()
	
func reveal_page() -> void:
	var page = %EumlexInfoPage
	var flash = %RevealFlash
	# Manual pivot point
	page.pivot_offset = Vector2(400, 300)
	page.scale = Vector2(0.7, 0.7)
	flash.modulate.a = 0.9
	var tween := create_tween().set_parallel(true)
	# Pop in
	tween.tween_property(page, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# White flash
	tween.tween_property(flash, "modulate:a", 0.0, 0.5)
	
	# Particles
	await get_tree().create_timer(0.0).timeout
	%RevealParticles.restart()
	%RevealParticles.emitting = true
