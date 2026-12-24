extends Resource

@export var id: StringName
@export var title := ""
@export var icon: Texture2D
@export var model: PackedScene
@export var unique := false

func use(_user: Node) -> bool:
	return false
