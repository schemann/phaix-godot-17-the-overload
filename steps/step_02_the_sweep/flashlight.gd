extends "item.gd"

const Beam := preload("beam.gd")

func use(user: Node) -> bool:
	(user.get_node("Head/Camera3D/Beam") as Beam).toggle()
	return false
