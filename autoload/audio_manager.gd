extends Node

#@onready var accept := _sound(preload("res://sounds/accept.wav"), "SFX")
#@onready var cancel := _sound(preload("res://sounds/cancel.wav"), "SFX")
#@onready var new_game := _sound(preload("res://sounds/new_game.wav"), "SFX")
#@onready var select := _sound(preload("res://sounds/select.wav"), "SFX")

@onready var UI_accept := _sound(preload("res://audio/sfx/accept.ogg"), "SFX")
@onready var UI_cancel := _sound(preload("res://audio/sfx/cancel.ogg"), "SFX")
@onready var UI_new_game := _sound(preload("res://audio/sfx/new_game.ogg"), "SFX")
@onready var UI_select := _sound(preload("res://audio/sfx/select.ogg"), "SFX")

@onready var SFX_phone_ring := _sound(preload("res://audio/sfx/phonering.ogg"), "SFX")
@onready var SFX_door_open := _sound(preload("res://audio/sfx/DoorOpen.wav"), "SFX")

@onready var Ambience_train := _sound(preload("res://audio/ambience/ambienceTrainInterior.ogg"), "SFX")

@onready var Music_Moments = _sound(preload("res://audio/music/WAV_Moments.wav"), "Music")
@onready var Music_Moments_Distorted = _sound(preload("res://audio/music/WAV_Moments_Distorted.ogg"), "Music")
@onready var Music_By_your_side = _sound(preload("res://audio/music/WAV_By_your_side.wav"), "Music")
@onready var Music_Stay_With_Me = _sound(preload("res://audio/music/WAV_Stay_With_Me.wav"), "Music")
@onready var Music_Who_Are_You = _sound(preload("res://audio/music/WAV_Who_Are_You.wav"), "Music")
@onready var Music_You_Are_Perfect = _sound(preload("res://audio/music/WAV_You_Are_Perfect.wav"), "Music")
@onready var Music_Long_Ago = _sound(preload("res://audio/music/WAV_Long_Ago.wav"), "Music")
@onready var Music_Dissociation = _sound(preload("res://audio/music/WAV_Dissociation.wav"), "Music")
@onready var Music_HappyBDay = _sound(preload("res://audio/music/happybirthday.ogg"), "Music")
@onready var Music_Go_Down = _sound(preload("res://audio/music/Go Down.ogg"), "Music")
@onready var Music_Cthonic_Cathedral = _sound(preload("res://audio/music/Cthonic Cathedral.ogg"), "Music")

#for simplicity, stingers are in sfx
#and ui in sfx
#example:
#@onready var music := _sound(preload("res://audio/music/music.ogg"), "Music")
#@onready var SFX := _sound(preload("res://audio/sfx/sfx.ogg"), "SFX")
#@onready var ambience := _sound(preload("res://audio/ambience/ambience.ogg"), "Ambience")
#audio track types: Ambience, SFX, Music.
#how to use:
#AudioManager.fade_out(AudioManager.music, 2.0) #time for fade (default is 1
#AudioManager.fade_in(AudioManager.music)

var _fades := {}

func _sound(stream: AudioStream, track_types: StringName) -> AudioStreamPlayer:
	var audio_player := AudioStreamPlayer.new()
	audio_player.stream = stream
	audio_player.bus = track_types
	audio_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(audio_player)
	return audio_player

func set_volume(track_type: StringName, value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(track_type), linear_to_db(value))

func stop_audio() -> void:
	for audio in get_children():
		fade_out(audio)

func fade_in(audio_player: AudioStreamPlayer, time := 1.0) -> void:
	audio_player.volume_db = -60.0
	audio_player.play()
	_fade(audio_player, 0.0, time)

func fade_out(audio_player: AudioStreamPlayer, time := 1.0) -> void:
	_fade(audio_player, -60.0, time).tween_callback(audio_player.stop)

func _fade(audio_player: AudioStreamPlayer, db: float, time: float) -> Tween:
	if _fades.has(audio_player):
		_fades[audio_player].kill()
	_fades[audio_player] = audio_player.create_tween()
	_fades[audio_player].tween_property(audio_player, "volume_db", db, time)
	return _fades[audio_player]
