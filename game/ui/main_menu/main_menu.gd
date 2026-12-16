extends Node3D

const GAME = preload("uid://bck4sy6x58mj2")
var game: Game = GAME.instantiate()
const EUMLINGCLOPEDIA = preload("uid://ba2ayes40wtdh")
var eumlingclopedia = EUMLINGCLOPEDIA.instantiate()
@onready var end_game_button: TextureButton = %EndGameButton
@onready var settings_menu: SettingsMenu = %Settings

# func _ready() -> void:
# 	eumlingclopedia.unlocked_eumling.connect(update_eumlex_number)

func _ready():
	if not Data.is_on_mobile:
		end_game_button.show()
	get_focus()
	eumlingclopedia.closed.connect(get_focus)
	settings_menu.hidden.connect(get_focus)
	InputMethodDetector.refresh_sensitive_nodes()
	if OS.is_debug_build():
		%AreaPicker.show()

func _enter_tree() -> void:
	update_eumlex_number()
	update_continue_button()

func update_eumlex_number():
	if Data._unlocked_eumlings.size() > 0:
		%NumberCircleLabel3D.text = str(Data._unlocked_eumlings.size())
		%NumberCircleLabel3D.get_parent().show()
	else:
		%NumberCircleLabel3D.get_parent().hide()

func _on_play_button_pressed() -> void:
	Main.controller.load_game(game, false)
	game.start_new_run()

func _on_continue_button_pressed() -> void:
	Main.controller.load_game(game, false)
	# TODO someone should really clean up the whole "save run and continue" logic.
	await game.continue_run()

func _on_settings_button_pressed() -> void:
	settings_menu.show()
	settings_menu.get_focus()

func _on_eumlex_button_pressed() -> void:
	if eumlingclopedia.get_parent() != self:
		add_child(eumlingclopedia)
	eumlingclopedia.show()
	eumlingclopedia.update_visuals()
	await eumlingclopedia.visibility_changed
	update_eumlex_number()
	# eumlingclopedia.unlock_new_eumlings(Data._unlocked_mini_eumlings)
	# SaveData.set_data("unlocked_mini_eumlings", Data._unlocked_mini_eumlings)

func update_continue_button():
	if Data.game_data and not Data.game_data.run_completed and Data.game_data.run_started:
		%ContinueButton.show()
	else:
		%ContinueButton.hide()

func _on_credits_button_pressed() -> void:
	var credits = load("uid://bwomdf7aq64dd")
	if credits:
		var credits_instance = credits.instantiate()
		add_child(credits_instance)
		await credits_instance.closed
		%PlayButton.grab_focus()


func _on_end_game_button_pressed() -> void:
	get_tree().quit()

func _on_debug_level_chosen(levels) -> void:
	Main.controller.load_game(game, false)
	game.play_select_levels(levels)

func get_focus():
	%PlayButton.grab_focus()
