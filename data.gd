extends Node

var game_data: GameData
var is_on_mobile: bool = false

## What upgrade bonuses does the player get for each collected mini eumling
var eumling_boni: Dictionary[Enum.EUMLING_TYPE, Upgrade] = {
	Enum.EUMLING_TYPE.ARTISTIC: Upgrade.new(Enum.UPGRADE.MOVEMENT_SPEED, Enum.UPGRADE_METHOD.ABSOLUTE, 0.03, "%+.1f Geschwindigkeit", 10),
	Enum.EUMLING_TYPE.CONVENTIONAL: Upgrade.new(Enum.UPGRADE.ATTACKS_PER_SECOND, Enum.UPGRADE_METHOD.MULTIPLIER, 0.1, "%+.1f Angriffe pro Sekunde"),
	Enum.EUMLING_TYPE.ENTERPRISING: Upgrade.new(Enum.UPGRADE.RANGE, Enum.UPGRADE_METHOD.ABSOLUTE, 0.03, "%+.1f Reichweite", 10),
	Enum.EUMLING_TYPE.INVESTIGATIVE: Upgrade.new(Enum.UPGRADE.CRIT_CHANCE, Enum.UPGRADE_METHOD.ABSOLUTE, 0.01, "%+d%% Kritische Trefferchance", 100),
	Enum.EUMLING_TYPE.REALISTIC: Upgrade.new(Enum.UPGRADE.DAMAGE, Enum.UPGRADE_METHOD.ABSOLUTE, 2, "%+d Schaden"),
	Enum.EUMLING_TYPE.SOCIAL: Upgrade.new(Enum.UPGRADE.HEALTH, Enum.UPGRADE_METHOD.ABSOLUTE, 5, "%+d Leben"),
}

func _ready() -> void:
	is_on_mobile = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	_setup_eumlings()
	game_data = GameData.new() # has to happen here and not at var definition for order reasons

func add_upgrade_to_path(type: Enum.EUMLING_TYPE):
	game_data.total_upgrades += 1
	if not type in Enum.EUMLING_TYPE.values():
		return
	var amount: int = game_data.upgrade_path_progress.get(type, 0)
	game_data.upgrade_path_progress.set(type, amount + 1)

func end_game():
	game_data.reset()
	game_data.save()
	active_eumlings_changed.emit(game_data.active_mini_eumlings)

func reset():
	game_data.reset()
	_locked_eumlings.clear()
	_unlocked_eumlings.clear()
	_seen_eumlings.clear()
	eumlings.clear()

	_setup_eumlings()


#region Eumlings

signal active_eumlings_changed(active_mini_eumlings: Array[Enum.EUMLING_TYPE])
signal eumling_unlocked(eumling: Eumling)
	
const EUMLING_PATH = "res://game/eumlings/"

var eumlings: Dictionary = {}
var _locked_eumlings: Dictionary = {}
var _unlocked_eumlings: Array = [] # Array[String] but it's set through SaveData = No Type Info
var _seen_eumlings: Array = [] # Array[String] but it's set through SaveData = No Type Info


func _setup_eumlings():
	for type in Enum.EUMLING_TYPE.values():
		eumlings.set(type, [])
		_locked_eumlings.set(type, [])

	_unlocked_eumlings = SaveData.get_data("unlocked_eumlings", [])
	_seen_eumlings = SaveData.get_data("seen_eumlings", [])
	_load_eumlings()

func _load_eumlings(current_path: String = ""):
	var path = EUMLING_PATH + current_path
	var files = DirAccess.get_files_at(path);
	for file in files:
		if (file.get_extension() == "remap"):
			file = file.replace(".remap", "")
		if (file.get_extension() == "tres"):
			var eumling = ResourceLoader.load(path + file) as Eumling
			eumlings.get(eumling.type).append(eumling)
			if _unlocked_eumlings.has(eumling.id):
				eumling.progress = Enum.EUMLING_UNLOCK_PROGRESS.UNLOCKED
			elif _seen_eumlings.has(eumling.id):
				eumling.progress = Enum.EUMLING_UNLOCK_PROGRESS.SEEN
			else:
				_locked_eumlings[eumling.type].append(eumling)
				eumling.progress = Enum.EUMLING_UNLOCK_PROGRESS.LOCKED
	var folders := DirAccess.get_directories_at(path)
	for folder in folders:
		_load_eumlings(current_path + folder + "/")


func unlocked_eumling(type: Enum.EUMLING_TYPE):
	game_data.active_mini_eumlings.push_back(type)
	active_eumlings_changed.emit(game_data.active_mini_eumlings)

	var eumling = _unlock_eumling(type)
	game_data.unlocked_mini_eumlings.append(eumling)
	game_data.save()
	eumling_unlocked.emit(eumling)

func _unlock_eumling(type: Enum.EUMLING_TYPE) -> Eumling:
	# there are still eumlings to unlock
	if _locked_eumlings[type].size() > 0:
		_locked_eumlings[type].shuffle()
		_locked_eumlings[type].sort_custom(_sort_eumlings_to_unlock) # TODO: remove this before shipping, this is only for demo purposes
		var eumling = _locked_eumlings[type].pop_front()
		eumling.progress = Enum.EUMLING_UNLOCK_PROGRESS.UNLOCKED
		_unlocked_eumlings.push_back(eumling.id)
		SaveData.set_data("unlocked_eumlings", _unlocked_eumlings)
		return eumling
	
	# we've already unlocked all eumlings of this category
	return Data.eumlings.get(type).pick_random()

func unlock_specific_eumling(eumling: Eumling):
	var candidates = _locked_eumlings.get(eumling.type) as Array
	if not candidates.has(eumling): return
	candidates.erase(eumling)
	_unlocked_eumlings.push_back(eumling.id)
	SaveData.set_data("unlocked_eumlings", _unlocked_eumlings)
	eumling.progress = Enum.EUMLING_UNLOCK_PROGRESS.UNLOCKED

func reveal_eumling(eumling: Eumling):
	var uIndex = _unlocked_eumlings.find(eumling.id)
	if uIndex >= 0: _unlocked_eumlings.remove_at(uIndex)
	_seen_eumlings.append(eumling.id)
	SaveData.set_data("seen_eumlings", _seen_eumlings)
	SaveData.set_data("unlocked_eumlings", _unlocked_eumlings)

func sort_eumlings():
	for category: Array in eumlings.values():
		category.sort_custom(_sort_eumlings)

func _sort_eumlings(a: Eumling, b: Eumling) -> bool:
	var progress = a.progress - b.progress
	if progress > 0:
		return true
	elif progress < 0:
		return false
		
	return a.name.naturalnocasecmp_to(b.name) < 0

# TODO: remove this before shipping, this is only for demo purposes
func _sort_eumlings_to_unlock(a: Eumling, b: Eumling) -> bool:
	if a.unlock_priority and not b.unlock_priority:
		return true
	return false

func get_eumling_amount(type: Enum.EUMLING_TYPE, progress: Enum.EUMLING_UNLOCK_PROGRESS) -> int:
	var eumlings_with_type = eumlings.get(type)
	return eumlings_with_type.reduce(func(accum, eumling):
		if eumling.progress == progress:
			accum += 1
		return accum
	, 0)

#endregion

#region RIASEC
func add_riasec_progress(type: Enum.EUMLING_TYPE, level: int):
	const riasec_values: Array[float] = [1, 2, 4]
	if not Enum.EUMLING_TYPE.values().has(type): return
	var progress = game_data.riasec_progress.get(type, 0)
	progress += riasec_values[level]
	game_data.riasec_progress.set(type, progress)
	prints("riasec progress", game_data.riasec_progress)

func find_eumling_based_on_riasec(types: Array[Enum.EUMLING_TYPE]) -> Eumling:
	if types.size() == 0: return null
	var candidates = eumlings.get(types[0])
	if not candidates: return null
	var fallbacks: Array[Eumling] = []
	for candidate in candidates as Array[Eumling]:
		if not candidate.type == types[0]: continue # should probably never happen anyways
		if types.size() == 1:
			fallbacks.append(candidate)
		elif candidate.type_secondary == types[1]:
			fallbacks.append(candidate) # this one has at least the first two correct
			if types.size() > 2 and candidate.type_tertiary == types[2]:
				return candidate # a perfect match, we can return it
	return fallbacks.pick_random()

#endregion
