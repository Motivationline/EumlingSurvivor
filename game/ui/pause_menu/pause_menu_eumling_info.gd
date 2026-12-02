extends Control

@onready var ripped_out_page: Control = $ripped_out_page
@onready var info_page: Control = $ripped_out_page/EumlexInfoPage

@export var unlocked_eumling_stickers: Array[TextureButton]

func _ready() -> void:
	for i in unlocked_eumling_stickers.size():
		var button = unlocked_eumling_stickers[i]
		button.pressed.connect(eumling_clicked.bind(i))
	ripped_out_page.hide()

func update_visuals():
	for i in unlocked_eumling_stickers.size():
		var sticker: TextureButton = unlocked_eumling_stickers.get(i)
		var eumling: Eumling = Data.game_data.unlocked_mini_eumlings.get(i)
		if not eumling:
			sticker.hide()
			continue
		
		var texture_rect = sticker.get_node("Mask/EumlingIcon")
		if (texture_rect):
			texture_rect.texture = eumling.image
		sticker.show()

func eumling_clicked(index: int):
	var eumling = Data.game_data.unlocked_mini_eumlings[index]
	if not eumling:
		ripped_out_page.hide()
		return
	
	info_page.set_info(eumling)
	ripped_out_page.show()
	
