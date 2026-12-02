extends Control

@export
var full_background_blur: CanvasItem

@export
var gui_background_blur: CanvasItem

func _on_close_button_pressed() -> void:
	if GraphicsSettings.has_unsaved_changes():
			GraphicsSettings.save_settings()

func _on_settings_tab_container_tab_changed(tab: int) -> void:
	gui_background_blur.visible = tab == 0
	full_background_blur.visible = tab == 1
