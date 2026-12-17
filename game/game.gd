extends Node3D
class_name Game

const AFTER_GAME: PackedScene = preload("uid://bo5kay8o1r3cy")
var player_scene: PackedScene = preload("res://game/player/player.tscn")
const REVEAL_SEED = preload("uid://dk321b3pqkfei")
const EUMLING_CELEBRATION = preload("uid://b1frhjc1hws4k")
const EUMLING_INFO = preload("uid://cp1ha3k058w81")
var player: Player
@onready var level_wrapper: Node3D = $Level
@onready var upgrade_view: CanvasLayer = $UpgradeView
@onready var touch_joystick_overlay: CanvasLayer = $TouchJoystickOverlay

@onready var debug_view: CanvasLayer = $DebugView

#signal requestMusic
signal level_loaded

var debug_run: bool = false

func _ready() -> void:
	# connect to home signal
	$GameUI/PauseMenu.return_home.connect(return_to_main_menu)
	
	# remove mobile overlay if not on mobile
	if not Data.is_on_mobile:
		touch_joystick_overlay.queue_free()
	Data.eumling_unlocked.connect(eumling_unlocked)

var currently_loaded_level: Level
var currently_loaded_level_info: Dictionary

func continue_run():
	Data.game_data.reload()
	_setup_player()
	player._current_values = Data.game_data.player_upgrades.duplicate()
	player.health = Data.game_data.player_health
	GlobalMusicManager.fade_out(4.0,true)
	await _load_level()

func start_new_run():
	Data.game_data.reset()
	_setup_player()
	GlobalMusicManager.fade_out(4.0,true)
	Data.game_data.run_started = true
	await _load_level()

func play_select_levels(levels):
	Data.game_data.levels_to_load = levels
	_setup_player()
	debug_run = true
	GlobalMusicManager.fade_out(4.0,true)
	await _load_level()

func _setup_player():
	if (player):
		player.queue_free()
	player = player_scene.instantiate()
	add_child(player)
	player.died.connect(end_run)
	player.hurt.connect(%DamageVignette.on_damage)

	for type in Data.eumling_boni.keys():
		var total: int = Data.eumlings.get(type).size()
		var locked_amount: int = Data.get_eumling_amount(type, Enum.EUMLING_UNLOCK_PROGRESS.LOCKED)
		var amount: int = total - locked_amount
		if amount <= 0:
			continue
		var upgrade: Upgrade = Data.eumling_boni.get(type)
		upgrade.milestone = true # we're doing this so it doesn't count as an upgrade. I know it's stupid and hacky, but there is no time for a proper solution atm.
		for i in amount:
			player.add_upgrade(upgrade)
	player.health = INF # this makes it so all the health upgrades are properly represented, because otherwise it'd wait for the next heal / dmg to trigger

func _load_level():
	if player.dead:
		return
	
	if Data.game_data.levels_to_load.is_empty():
		if debug_run:
			end_run()
			return
		if Data.game_data.run_completed:
			%WinScreen.setup()
			await %WinScreen.close
			end_run()
			return
		Data.game_data.levels_to_load = [ {id = "res://game/levels/start_level.tscn", difficulty = 0}]
		# area_choice_overlay.setup()
		# GlobalMusicManager.request_music(SongList.TRACK.MENU, MusicTransition.fade_and_start(2,0))
		# Data.game_data.levels_to_load = await area_choice_overlay.area_chosen

	var stage_progress = Data.game_data.difficulty + 4
	%BaseBattleOverlay.update_visuals(stage_progress, Data.game_data.levels_to_load.size())
	$GameUI/PauseMenu/ProgressDisplay.update_visuals(stage_progress, Data.game_data.levels_to_load.size())

	get_tree().paused = true
	var level_info = Data.game_data.levels_to_load.pop_front()
	var level_location: String = level_info.id
	var difficulty: int = level_info.difficulty
	prints("loading level %s (%s)" % [level_location, difficulty])
	$DebugView.set_lvl(level_location, difficulty)
	# add new stuff
	SceneLoader.load_scene(level_location)
	await SceneLoader.ready_to_load
	remove_loaded_level()
	var level_to_load: PackedScene = await SceneLoader.load_finished
	if (level_to_load && level_to_load.can_instantiate()):
		currently_loaded_level_info = level_info
		var new_level = level_to_load.instantiate() as Level
		new_level.difficulty = difficulty
		level_wrapper.add_child(new_level)
		new_level.spawn_player(player)
		new_level.level_finished.connect(level_finished)
		new_level.level_ended.connect(level_ended)
		

		currently_loaded_level = new_level
		level_loaded.emit()

	get_tree().paused = false

func level_finished():
	if not currently_loaded_level.is_boss_level:
		upgrade_view.show_upgrades()
		var chosen_upgrade: Upgrade = await upgrade_view.upgrade_chosen
		player.add_upgrade(chosen_upgrade)
		Data.add_riasec_progress(chosen_upgrade.path, 0)
		var chosen_upgrades: Array = await display_big_update(chosen_upgrade)
		for upgrade in chosen_upgrades:
			player.add_upgrade(upgrade)


	player.level_completed(currently_loaded_level)
	save_game_data()

func display_big_update(upgrade: Upgrade) -> Array:
	var progress = Data.game_data.upgrade_path_progress.get(upgrade.path, 0)
	var progress_steps: Array[int] = [3, 6, 9]
	if not progress_steps.has(progress): return []
	%MilestoneUpgrade.setup(upgrade.path, progress_steps.find(progress))
	return await %MilestoneUpgrade.upgrade_chosen


func save_game_data():
	Data.game_data.player_upgrades = player._current_values
	Data.game_data.player_health = player.health
	Data.game_data.save()

func level_ended():
	_load_level()

func end_run():
	get_tree().paused = true
	await run_end_riasec()
	Data.end_game()
	debug_run = false
	return_to_main_menu()

func return_to_main_menu():
	GlobalMusicManager.request_music(SongList.TRACK.MENU, MusicTransition.fade_and_start(3, 1))
	Main.controller.load_scene(Main.controller.main_menu, false)
	get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build(): return
	if event.is_action_pressed("debug_menu"):
		if not debug_view.visible:
			debug_view.show_upgrades()
		else:
			debug_view.close()
	if event.is_action_pressed("debug_main_menu"):
		player.health = 0
	if event.is_action_pressed("debug_reload"):
		Data.game_data.levels_to_load.push_front(currently_loaded_level_info)
		_load_level()
	if event.is_action_pressed("debug_kill_all"):
		var enemies := get_tree().get_nodes_in_group("Enemy")
		for enemy in enemies:
			enemy.health = 0
	if event.is_action_pressed("debug_get_upgrade"):
		upgrade_view.show_upgrades()
		var chosen_upgrade = await upgrade_view.upgrade_chosen
		player.add_upgrade(chosen_upgrade)
		var chosen_upgrades: Array = await display_big_update(chosen_upgrade)
		for upgrade in chosen_upgrades:
			player.add_upgrade(upgrade)

func remove_loaded_level():
	Utils.remove_all_children(level_wrapper)

func run_end_riasec():
	var riasec_progress = Data.game_data.get_riasec_progress_as_sorted_array()
	
	var riasec_types: Array[Enum.EUMLING_TYPE] = [];
	for rp in riasec_progress:
		riasec_types.append(rp.type)

	var riasec_eumling = Data.find_eumling_based_on_riasec(riasec_types)
	if not riasec_eumling: return
	Data.unlock_specific_eumling(riasec_eumling)
	var end_game_screen = AFTER_GAME.instantiate()
	add_child(end_game_screen)
	end_game_screen.setup(riasec_eumling)
	await end_game_screen.closed

func eumling_unlocked(eumling: Eumling):
	get_tree().paused = true


	GlobalMusicManager.fade_out(1.0,true)
	var reveal = REVEAL_SEED.instantiate()
	$UI.add_child(reveal)
	reveal.setup(eumling)
	await reveal.completed
	reveal.queue_free()
	get_tree().paused = false
	
	var popup_eumling = EUMLING_CELEBRATION.instantiate()
	GlobalMusicManager.request_music(SongList.TRACK.VICTORY_THEME,MusicTransition.instant(), true)
	%UI.add_child(popup_eumling)
	popup_eumling.setup(eumling)
	await popup_eumling.done

	var popup_info = EUMLING_INFO.instantiate()
	%UI.add_child(popup_info)
	popup_info.setup_eumling(eumling.type)
	await popup_info.done
