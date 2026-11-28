class_name SettingsMenu extends Control

var tabContainer: TabContainer
enum TABS {GRAPHICS = 0, SOUND = 1}

var graphics_settings_controls: Array[Control]

func _ready() -> void:
	tabContainer = %SettingsTabContainer
	tabContainer.tab_changed.connect(on_tab_changed)
	
	%CloseButton.focus_neighbor_left = %GraphicsSettings.quality_preset_option.get_path()
	%CloseButton.focus_neighbor_bottom = %GraphicsSettings.quality_preset_option.get_path()
	
	
	
	graphics_settings_controls = [
		%GraphicsSettings.quality_preset_option,
		%GraphicsSettings.render_scale_slider,
		%GraphicsSettings.render_scale_output,
		%GraphicsSettings.dynamic_render_scale_option,
		%GraphicsSettings.target_frame_rate_option,
		%GraphicsSettings.global_illumination_option,
		%GraphicsSettings.shadow_option,
		%GraphicsSettings.depth_of_field_option
	]
	for control in graphics_settings_controls:
		control.focus_neighbor_right = %CloseButton.get_path()
	
	%GraphicsSettings.quality_preset_option.focus_neighbor_top = %CloseButton.get_path()

func get_focus() -> void:
	%CloseButton.grab_focus()



func _unhandled_input(event):
	if visible:
		if event.is_action_pressed("cycle_ui_left") or event.is_action_pressed("cycle_ui_right"):
			if tabContainer.current_tab == TABS.GRAPHICS:
				tabContainer.current_tab = TABS.SOUND
			else:
				tabContainer.current_tab = TABS.GRAPHICS
		if event.is_action_pressed("close_menu"):
			get_viewport().set_input_as_handled()
			hide()

func on_tab_changed(_tab: int) -> void:
	if _tab == TABS.SOUND:
		%CloseButton.focus_neighbor_left = %MusicSlider.get_path()
		%CloseButton.focus_neighbor_bottom = %MusicSlider.get_path()
		%MusicSlider.grab_focus()
		#print("Sound")
	else:
		%CloseButton.focus_neighbor_left = %GraphicsSettings.quality_preset_option.get_path()
		%CloseButton.focus_neighbor_bottom = %GraphicsSettings.quality_preset_option.get_path()
		%GraphicsSettings.quality_preset_option.grab_focus()
		#print("GRAPHICS")
