extends "item.gd"

const Flame := preload("flame.gd")

func use(user: Node) -> bool:
	(user.get_node("Head/Camera3D/Flame") as Flame).toggle()
	return false
