class_name Detection
extends Area2D

@export var id: String = ""
@export var enabled: bool = true
@export var destroy_after_use: bool = false

var player_in_range := false
var player: Player = null


func _ready() -> void:
	monitoring = enabled
	
	if destroy_after_use and Game.is_consumed(id):
		queue_free()
		return
	if Game.is_enabled(id):
		enable()
	if not enabled:
		disable()

func _physics_process(_delta: float) -> void:
	if player == null or not enabled or player_in_range or not Game.can_player_move():
		return
	
	player_in_range = true
	Game.interacted.emit(id)
	
	if destroy_after_use:
		disable()
		Game.mark_consumed(id)
		queue_free()



func disable() -> void:
	enabled = false
	player = null
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	hide()

func enable() -> void:
	enabled = true
	player_in_range = false
	Game.mark_enabled(id)
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
	show()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body
		player_in_range = false


func _on_body_exited(body: Node2D) -> void:
	if player == body:
		player = null
		player_in_range = false
	
