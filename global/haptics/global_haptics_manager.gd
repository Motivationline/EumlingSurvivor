extends Node




func play_haptics(_pattern_type:PatternList.PATTERNS) -> void:
	var pattern:HapticsPattern = PatternList.get_pattern(_pattern_type)
	
	
	var tween = get_tree().create_tween()
	print("try rumbling")
	var vib_method:Callable
	var input_method = InputMethodDetector.get_input_method()
	match input_method:
		InputMethodDetector.INPUT_METHOD.MOBILE:
			vib_method = vibrate_mobile
			print("mobile")
		InputMethodDetector.INPUT_METHOD.CONTROLLER:
			vib_method = vibrate_controller
			print("conch")

	tween.tween_method(vib_method.bind(pattern),0.0 , 1.0, pattern.duration)



func vibrate_mobile( _step:float, _pattern: HapticsPattern) -> void:
	var strength:float = _pattern.sample(_step)
	Input.vibrate_handheld(int(get_physics_process_delta_time()*1000), strength)
	print("rumbling")
func vibrate_controller( _step:float, _pattern: HapticsPattern) -> void:
	var strength:float = _pattern.sample(_step)
	Input.start_joy_vibration(0, 0, strength , get_physics_process_delta_time())
