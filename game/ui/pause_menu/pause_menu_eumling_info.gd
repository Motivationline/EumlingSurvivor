extends Control

@onready var ripped_out_page: Control = $ripped_out_page
@onready var info_page: Control = $ripped_out_page/EumlexInfoPage

@export var unlocked_eumling_stickers: Array[TextureButton]

const SELECTION_OVERLAY = preload("uid://kny1jc4mmgwc")
var selection_overlay: Control

func _ready() -> void:
	selection_overlay = SELECTION_OVERLAY.instantiate()
	for i in unlocked_eumling_stickers.size():
		var button = unlocked_eumling_stickers[i]
		button.focus_entered.connect(eumling_focused.bind(i))
		button.focus_exited.connect(button.remove_child.bind(selection_overlay))
	ripped_out_page.hide()

func update_visuals():
	for i in unlocked_eumling_stickers.size():
		var sticker: TextureButton = unlocked_eumling_stickers.get(i)
		if i >= Data.game_data.unlocked_mini_eumlings.size():
			sticker.hide()
			continue
		var eumling: Eumling = Data.game_data.unlocked_mini_eumlings.get(i)
		if not eumling:
			sticker.hide()
			continue
		
		var texture_rect = sticker.get_node("Mask/EumlingIcon")
		if (texture_rect):
			texture_rect.texture = eumling.image
		sticker.show()

func eumling_focused(index: int):
	var btn: TextureButton = unlocked_eumling_stickers[index]
	
	btn.add_child(selection_overlay)

	var eumling = Data.game_data.unlocked_mini_eumlings[index]
	if not eumling:
		ripped_out_page.hide()
		return
	
	info_page.set_info(eumling)
	ripped_out_page.show()
	info_page.activation_target = btn
