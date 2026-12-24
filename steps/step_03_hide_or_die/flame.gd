extends OmniLight3D
## The lighter in the hand: a small warm light all around you. It needs no battery, but it reaches only a few metres.

const Player := preload("player.gd")

var on := false

@onready var player: Player = owner

func toggle() -> void:
	on = not on

func reset() -> void:
	on = false

func _physics_process(_delta: float) -> void:
	visible = on and not player.hiding
