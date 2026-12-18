extends CanvasLayer

@onready var slots = %Slots.get_children()
@onready var description = %Description

func _ready() -> void:
	Game.set_world(Game.World.AWAKE)
	%Inspection.hide()
	%Reminder.hide()

	for slot in slots:
		slot.focus_entered.connect(_on_slot_focused.bind(slot))
		slot.pressed.connect(_on_slot_pressed.bind(slot))

	Inventory.inventory_changed.connect(refresh)
	visibility_changed.connect(_on_visibility_changed)

	# test items ----------------------
	#Inventory.add_item("cake")
	#Inventory.add_item("candles")
	#Inventory.add_item("key")
	#Inventory.add_item("map") #to progress stages, just do add map again
	#Inventory.add_item("map")
	#Inventory.add_item("map")
	#Inventory.add_item("note_fields")
	#Inventory.add_item("note_office")
	_on_visibility_changed()

func refresh() -> void:
	var ids = Inventory.items.keys()
	for i in slots.size():
		var item: Item = null
		if i < ids.size():
			item = load("res://items/%s.tres" % ids[i])
		slots[i].set_item(item)
		if slots[i].has_focus():
			_on_slot_focused(slots[i])

func _on_slot_focused(slot) -> void:
	%Inspection.hide()
	#this is so it wont crash if theres no items
	if slot.item == null:
		description.text = ""
		%Reminder.hide()
		return

	#---------------
	description.text = slot.item.description
	%Reminder.visible = slot.item.can_inspect

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		if %Inspection.visible:
			AudioManager.UI_cancel.play()
			%Inspection.hide()
		else:
			get_viewport().set_input_as_handled()
			queue_free()

func _on_slot_pressed(slot) -> void:
	AudioManager.UI_accept.play()
	
	if %Inspection.visible or slot.item == null or not slot.item.can_inspect:
		%Inspection.hide()
		return

	#this is a fix to show the map stages
	var image = slot.item.inspection_image
	#if it has stages, it shows the amount translated to the stages
	#so add more maps to progress the stages
	if not slot.item.stages.is_empty():
		var amount = Inventory.get_amount(slot.item.id)
		image = slot.item.stages[mini(amount, slot.item.stages.size()) - 1]

	%ItemInspect.texture = image
	%InspectText.text = slot.item.inspection_text
	%TextPanel.visible = slot.item.inspection_text != ""
	%Inspection.show()

func _on_visibility_changed() -> void:
	if visible:
		refresh()
		slots[0].grab_focus.call_deferred()
