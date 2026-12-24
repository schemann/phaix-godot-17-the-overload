extends Node3D

enum Shape { WIDE, TALL, SQUARE, ROUND }

@export var shape: Shape

func move_to(holder: Node3D) -> void:
	if get_parent() == null:
		holder.add_child(self)
	else:
		reparent(holder, false)
	transform = Transform3D.IDENTITY
