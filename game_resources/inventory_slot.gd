extends TextureButton

@onready var item_icon: TextureRect = $Item
var item: Item
# Called when the node enters the scene tree for the first time.

func set_item(new_item: Item) -> void:
	item = new_item
	item_icon.texture = item.icon if item else null
	disabled = item == null
