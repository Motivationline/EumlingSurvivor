class_name InputMethodShifter extends Control

@export var controller_nodes: Control
@export var mouse_keyboard_nodes: Control
@export var mobile_nodes: Control


func _ready() -> void:
	add_to_group("InputMethodSensitive")
	shift(InputMethodDetector.current_input_method)


func shift(_method: InputMethodDetector.INPUT_METHOD) -> void:
	if controller_nodes: controller_nodes.hide()
	if mouse_keyboard_nodes: mouse_keyboard_nodes.hide()
	if mobile_nodes: mobile_nodes.hide()

	match _method:
		InputMethodDetector.INPUT_METHOD.CONTROLLER:
			if controller_nodes: controller_nodes.show()
		InputMethodDetector.INPUT_METHOD.KEYBOARD:
			if mouse_keyboard_nodes: mouse_keyboard_nodes.show()
		InputMethodDetector.INPUT_METHOD.MOBILE:
			if mobile_nodes: mobile_nodes.show()
