extends CanvasLayer

@onready var volume_ambience: HSlider = $Anchor/Content/Column/Row/Slider/VolumeAmbience
@onready var volume_music: HSlider = $Anchor/Content/Column/Row2/Slider/VolumeMusic
@onready var volume_sfx: HSlider = $Anchor/Content/Column/Row3/Slider/VolumeSFX

var mute_focus_sound := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	volume_ambience.grab_focus()
	
	volume_ambience.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience")))
	volume_music.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")))
	volume_sfx.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")))
	mute_focus_sound = false
	pass # Replace with function body.

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()
		

func _on_check_box_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _on_volume_sfx_value_changed(value: float) -> void:
	if not mute_focus_sound:
		AudioManager.UI_accept.play()
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"),linear_to_db(value))


func _on_volume_music_value_changed(value: float) -> void:
	if not mute_focus_sound:
		AudioManager.UI_accept.play()
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"),linear_to_db(value))


func _on_volume_ambience_value_changed(value: float) -> void:
	if not mute_focus_sound:
		AudioManager.UI_accept.play()
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambience"),linear_to_db(value))
