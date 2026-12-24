extends "item.gd"

const Health := preload("health.gd")
const Player := preload("player.gd")

@export var heal := 35
@export var boost := 1.5
@export var boost_time := 10.0

func use(user: Node) -> bool:
	(user.get_node("Health") as Health).heal(heal)
	(user as Player).boost(boost, boost_time)
	return true
