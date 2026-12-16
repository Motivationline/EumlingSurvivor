extends Node


var active_tween: Tween
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
func play_haptics(_pattern_type: PatternList.PATTERNS) -> void:
	
	var pattern: HapticsPattern = PatternList.get_pattern(_pattern_type)
	
	var input_method = InputMethodDetector.get_input_method()
	match input_method:
		InputMethodDetector.INPUT_METHOD.MOBILE:
			Input.vibrate_handheld(int(pattern.duration * 1000), pattern.mobile_strength)
		InputMethodDetector.INPUT_METHOD.CONTROLLER:
			var tween = create_tween()
			tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			if active_tween:
				active_tween.kill()
			tween.tween_method(vibrate_controller.bind(pattern), 0.0, 1.0, pattern.duration)
			active_tween = tween


func vibrate_controller(_step: float, _pattern: HapticsPattern) -> void:
	var strength: float = _pattern.sample(_step)
	Input.start_joy_vibration(0, 0, strength, get_physics_process_delta_time())
