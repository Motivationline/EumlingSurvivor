extends Control

signal close

@export var stickers: Array[TextureRect]

func setup() -> void:
	show()
	%MenuButton.grab_focus()
	get_tree().paused = true
	for i in Data.game_data.unlocked_mini_eumlings.size():
		var eumling: Eumling = Data.game_data.unlocked_mini_eumlings[i]
		var sticker = stickers[i]
		if not sticker: break
		if(!eumling):
			sticker.hide()
		else:
			sticker.show()
			sticker.texture = eumling.image

func _on_menue_button_pressed() -> void:
	hide()
	get_tree().paused = false
	close.emit()
