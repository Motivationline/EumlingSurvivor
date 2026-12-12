extends Control
var is_open = false
@export var sound_effect_manager:SoundEffectManager
signal return_home

@onready var settings_menu:SettingsMenu = %Settings

func _ready():
	close ()
	settings_menu.hidden.connect(get_focus)
	settings_menu.hidden.connect(%BackpackScreen.show)
	
func _unhandled_input(event):
	if event.is_action_pressed("scribbleOverlayUpgrade"):
		if is_open:
			close()
		else:
			open()
	if event.is_action_pressed("close_menu"):
		if is_open:
			close()

func open():
	InputMethodDetector.refresh_sensitive_nodes()
	sound_effect_manager.play_sound("Open")
	get_focus()
	visible = true
	is_open = true
	%ProgressDisplay.update_visuals()
	%EumlingInfo.update_visuals()
	get_tree().paused = true
	
func close():
	get_tree().paused = false
	visible = false
	is_open = false

func _on_resume_button_pressed() -> void:
	if is_open:
		sound_effect_manager.play_sound("Close")
	close()

func get_focus() -> void:
	%PlayButton.grab_focus.call_deferred()


func _on_home_button_pressed() -> void:
	close()
	return_home.emit()

func _on_settings_button_pressed() -> void:
	%BackpackScreen.hide()
	settings_menu.show()
	settings_menu.get_focus()
