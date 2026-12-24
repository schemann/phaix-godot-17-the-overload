extends Node

const CameraFeel := preload("camera_feel.gd")
const Inventory := preload("inventory.gd")
const Player := preload("player.gd")
const Searchable := preload("searchable.gd")

signal changed
signal refused

var near: Array[Searchable]

@onready var player: Player = get_parent()
@onready var eyes: CameraFeel = player.get_node("Head/Camera3D")
@onready var inventory: Inventory = player.get_node("Inventory")

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("search") or player.frozen or player.hiding:
		return
	var faced := _faced()
	if faced == null:
		return
	if not faced.is_open:
		faced.open()
		faced.opened.connect(_take.bind(faced), CONNECT_ONE_SHOT)
		changed.emit()
	elif faced.shown and faced.item != null:
		_take(faced)

func came_near(spot: Searchable) -> void:
	if not near.has(spot):
		near.append(spot)
		changed.emit()

func went_away(spot: Searchable) -> void:
	if near.has(spot):
		near.erase(spot)
		changed.emit()

func _faced() -> Searchable:
	var faced: Searchable
	var best := -2.0
	var forward := -eyes.global_basis.z
	for spot in near:
		var dot := forward.dot(eyes.global_position.direction_to(spot.view.global_position))
		if dot > best:
			best = dot
			faced = spot
	return faced

func _take(spot: Searchable) -> void:
	if spot.has_spider:
		spot.skitter.jump(player)
		return
	if spot.take(inventory):
		(player.get_node("KeyPickup") as AudioStreamPlayer).play()
	if spot.item != null:
		refused.emit()
	changed.emit()

func reset() -> void:
	near.clear()
	changed.emit()
