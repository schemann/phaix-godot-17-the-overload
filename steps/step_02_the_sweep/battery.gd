extends "item.gd"

const Beam := preload("beam.gd")
const Inventory := preload("inventory.gd")

func use(user: Node) -> bool:
	var beam := user.get_node("Head/Camera3D/Beam") as Beam
	var inventory := user.get_node("Inventory") as Inventory
	if not inventory.holds(&"flashlight") or beam.charge >= beam.capacity:
		return false
	beam.refill()
	return true
