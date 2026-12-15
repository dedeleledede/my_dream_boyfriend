extends CanvasLayer
@onready var scroll_container: ScrollContainer = $Anchor/ScrollContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scroll_container.grab_focus()
	pass # Replace with function body.
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
