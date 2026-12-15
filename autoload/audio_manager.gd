extends Node

#@onready var accept := _sound(preload("res://sounds/accept.wav"), "SFX")
#@onready var cancel := _sound(preload("res://sounds/cancel.wav"), "SFX")
#@onready var new_game := _sound(preload("res://sounds/new_game.wav"), "SFX")
#@onready var select := _sound(preload("res://sounds/select.wav"), "SFX")

@onready var UI_accept := _sound(preload("res://audio/sfx/accept.ogg"), "SFX")
@onready var UI_cancel := _sound(preload("res://audio/sfx/cancel.ogg"), "SFX")
@onready var UI_new_game := _sound(preload("res://audio/sfx/new_game.ogg"), "SFX")
@onready var UI_select := _sound(preload("res://audio/sfx/select.ogg"), "SFX")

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
