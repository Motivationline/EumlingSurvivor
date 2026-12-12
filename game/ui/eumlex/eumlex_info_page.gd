extends Control

@export var backdrops: Dictionary[Enum.EUMLING_TYPE, Texture]
@export var tags: Dictionary[Enum.EUMLING_TYPE, Texture]

@export var activation_target : TextureButton:
	set(btn):
		if activation_target:
			activation_target.pressed.disconnect(controller_open_link)
		btn.pressed.connect(controller_open_link)
		activation_target = btn


func set_info(eumling: Eumling) -> void:
	$ColorBackground.texture = backdrops.get(eumling.type)
	%Name.text = eumling.name
	$Beruf.text = eumling.education
	$BeschreibungText.text = eumling.info
	$EumlingPageMask/EumlingPreview.texture = eumling.image
	%ExternalLink.uri = eumling.url

	%Taglines/Tagline1.texture = tags.get(eumling.type)
	%Taglines/Tagline2.texture = tags.get(eumling.type_secondary)
	%Taglines/Tagline3.texture = tags.get(eumling.type_tertiary)
	
	%StampApprenticeship.visible = eumling.education == "Ausbildung"
	%StampUniversity.visible = eumling.education == "Studium"


func controller_open_link() -> void:
	if InputMethodDetector.current_input_method == InputMethodDetector.INPUT_METHOD.CONTROLLER:
		%ExternalLink.press()
