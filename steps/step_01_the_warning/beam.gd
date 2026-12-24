extends SpotLight3D

const Player := preload("player.gd")

@export var capacity := 60.0

var charge := capacity
var on := false

@onready var player: Player = owner

func toggle() -> void:
	on = not on and charge > 0.0

func refill() -> void:
	charge = capacity

func reset() -> void:
	on = false
	refill()

func _physics_process(delta: float) -> void:
	if on and not player.hiding and not player.frozen:
		charge = maxf(charge - delta, 0.0)
		if charge == 0.0:
			on = false
	visible = on and not player.hiding
