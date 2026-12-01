extends Control

func _on_close_button_pressed() -> void:
	if GraphicsSettings.has_unsaved_changes():
			GraphicsSettings.save_settings()
