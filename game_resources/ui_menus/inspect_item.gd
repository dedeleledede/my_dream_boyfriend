extends CanvasLayer
@onready var inspection: CanvasLayer = $"."

signal inspection_closed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.
	
#"res://items/%s.tres"
func inspect(item_id: String):
	if not Inventory.has_item(item_id):
		return
	var item = load("res://items/%s.tres" % item_id)
	AudioManager.UI_accept.play()
	#this is a fix to show the map stages
	var image = item.inspection_image
	#if it has stages, it shows the amount translated to the stages
	#so add more maps to progress the stages
	var amount = Inventory.get_amount(item.id)
	if amount > 1:
		image = item.stages[mini(amount, item.stages.size()) - 1]
		
	%ItemInspect.texture = image
	%InspectText.text = item.inspection_text
	%TextPanel.visible = item.inspection_text != ""
	inspection.show()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		if inspection.visible:
			AudioManager.UI_cancel.play()
			inspection.hide()
			inspection_closed.emit()
			get_viewport().set_input_as_handled()
			queue_free()
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
