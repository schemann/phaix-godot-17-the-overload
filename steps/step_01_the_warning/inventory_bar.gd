extends HBoxContainer

const Level := preload("level.gd")
const SlotScene := preload("slot.tscn")

@export var level: Level

func _ready() -> void:
	for i in level.inventory.size:
		var slot := SlotScene.instantiate()
		add_child(slot)
		(slot.get_node("Rows/Number") as Label).text = str(i + 1)
	level.inventory.changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	for i in level.inventory.slots.size():
		var item := level.inventory.slots[i]
		var slot := get_child(i)
		(slot.get_node("Rows/Icon") as TextureRect).texture = item.icon if item != null else null
		(slot.get_node("Rows/Title") as Label).text = item.title if item != null else ""
