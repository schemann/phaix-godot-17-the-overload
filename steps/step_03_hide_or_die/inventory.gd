extends Node

const Item := preload("item.gd")
const Player := preload("player.gd")

signal changed

@export var size := 5

var coins := 0
var slots: Array[Item] = []

@onready var player: Player = get_parent()

func _ready() -> void:
	slots.resize(size)

func _unhandled_input(event: InputEvent) -> void:
	if player.frozen:
		return
	for i in slots.size():
		if event.is_action_pressed("slot_%d" % (i + 1)):
			use(i)

func add_coins(amount: int) -> void:
	coins += amount
	changed.emit()

func holds(id: StringName) -> bool:
	for held in slots:
		if held != null and held.id == id:
			return true
	return false

func add(item: Item) -> bool:
	if item.unique and holds(item.id):
		return false
	var free := slots.find(null)
	if free < 0:
		return false
	slots[free] = item
	changed.emit()
	return true

func use(index: int) -> void:
	var item := slots[index]
	if item != null and item.use(player):
		slots[index] = null
		changed.emit()

func take(id: StringName) -> bool:
	for i in slots.size():
		if slots[i] != null and slots[i].id == id:
			slots[i] = null
			changed.emit()
			return true
	return false

func reset() -> void:
	coins = 0
	slots.fill(null)
	changed.emit()
