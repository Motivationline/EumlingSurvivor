extends Resource
class_name Upgrade

@export var type: Enum.UPGRADE
@export var method: Enum.UPGRADE_METHOD
@export var value: float
@export var text: String
@export var path: Enum.EUMLING_TYPE
@export var display_factor: float
@export var milestone: bool

func _init(
	_type: Enum.UPGRADE = Enum.UPGRADE.MOVEMENT_SPEED,
	_method: Enum.UPGRADE_METHOD = Enum.UPGRADE_METHOD.ABSOLUTE,
	_value: float = 0,
	_text: String = "%s",
	_display_factor: float = 1,
	_milestone: bool = false) -> void:
	type = _type
	method = _method
	value = _value
	text = _text
	display_factor = _display_factor
	milestone = _milestone

func apply(_value: float) -> float:
	match method:
		Enum.UPGRADE_METHOD.ABSOLUTE:
			return _value + value
		Enum.UPGRADE_METHOD.MULTIPLIER:
			return _value * value
	
	return _value


func _to_string() -> String:
	
	var display_value := value
	if type == Enum.UPGRADE.ATTACK_COOLDOWN:
		display_value = 1 - value

	var stringified:String
	if step_decimals(display_value * display_factor) == 0:
		stringified = "%d" % (display_value * display_factor)
	else:
		stringified = str(display_value * display_factor)
	print("value: ", value, " display_value: " , display_value, " factor: ", display_factor," result: " , stringified)
	return text % stringified

# TODO: remove this? or sort first?
static func apply_all(_value: float, all: Array[Upgrade]) -> float:
	for upgrade in all:
		_value = upgrade.apply(_value)
	
	return _value
