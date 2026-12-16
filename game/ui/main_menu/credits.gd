extends CanvasLayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal closed

func _ready() -> void:
	InputMethodDetector.refresh_sensitive_nodes()
	GlobalMusicManager.request_music(SongList.TRACK.CREDITS,MusicTransition.fade_and_start(1.0, 0.5))
	%CreditsCloseButton.grab_focus()

func close() -> void:
	GlobalMusicManager.request_music(SongList.TRACK.MENU,MusicTransition.fade_and_start(1.0, 0.5))
	queue_free()
	closed.emit()
