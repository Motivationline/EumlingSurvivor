class_name SettingsMenu extends Control

var tabContainer: TabContainer
enum TABS {GRAPHICS = 0, SOUND = 1}

var graphics_settings_controls: Array[Control]

@export var full_background_blur: CanvasItem

@export var gui_background_blur: CanvasItem

func _ready() -> void:
	tabContainer = %SettingsTabContainer
	tabContainer.tab_changed.connect(on_tab_changed)
	
	%CloseButton.focus_neighbor_left = %Graphics.quality_preset_option.get_path()
	%CloseButton.focus_neighbor_bottom = %Graphics.quality_preset_option.get_path()
	
	
	graphics_settings_controls = [
		%Graphics.quality_preset_option,
		%Graphics.render_scale_slider,
		%Graphics.render_scale_output,
		%Graphics.dynamic_render_scale_option,
		%Graphics.target_frame_rate_option,
		%Graphics.global_illumination_option,
		%Graphics.shadow_option,
		%Graphics.depth_of_field_option
	]
	for control in graphics_settings_controls:
		control.focus_neighbor_right = %CloseButton.get_path()
	
	%Graphics.quality_preset_option.focus_neighbor_top = %CloseButton.get_path()

func get_focus() -> void:
	%CloseButton.grab_focus()

func _on_close_button_pressed() -> void:
	if GraphicsSettings.has_unsaved_changes():
			GraphicsSettings.save_settings()

func _on_settings_tab_container_tab_changed(tab: int) -> void:
	gui_background_blur.visible = tab == 0
	full_background_blur.visible = tab == 1


func _unhandled_input(event):
	if visible:
		if Input.is_action_just_pressed_by_event("cycle_ui_left", event) or Input.is_action_just_pressed_by_event("cycle_ui_right", event):
			if tabContainer.current_tab == TABS.GRAPHICS:
				tabContainer.current_tab = TABS.SOUND
			else:
				tabContainer.current_tab = TABS.GRAPHICS
		if event.is_action_pressed("close_menu"):
			get_viewport().set_input_as_handled()
			%CloseButton.press()

func on_tab_changed(_tab: int) -> void:
	if _tab == TABS.SOUND:
		%CloseButton.focus_neighbor_left = %MusicSlider.get_path()
		%CloseButton.focus_neighbor_bottom = %MusicSlider.get_path()
		%MusicSlider.grab_focus()
		#print("Sound")
	else:
		%CloseButton.focus_neighbor_left = %Graphics.quality_preset_option.get_path()
		%CloseButton.focus_neighbor_bottom = %Graphics.quality_preset_option.get_path()
		%Graphics.quality_preset_option.grab_focus()
		#print("GRAPHICS")
