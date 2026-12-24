extends Node

const CameraFeel := preload("camera_feel.gd")
const Hook := preload("hook.gd")
const Painting := preload("painting.gd")
const Player := preload("player.gd")

var held: Painting
var near: Array[Hook]

@onready var player: Player = get_parent()
@onready var eyes: CameraFeel = player.get_node("Head/Camera3D")
@onready var grip: Marker3D = eyes.get_node("Grip")

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("search") or player.frozen or player.hiding:
		return
	var hook := _faced()
	if hook == null or hook.fixed:
		return
	var from_wall := hook.painting
	hook.hang(held)
	held = from_wall
	if held != null:
		held.move_to(grip)

func _process(_delta: float) -> void:
	grip.visible = not player.hiding

func came_near(hook: Hook) -> void:
	if not near.has(hook):
		near.append(hook)

func went_away(hook: Hook) -> void:
	near.erase(hook)

func _faced() -> Hook:
	var faced: Hook
	var best := -2.0
	var forward := -eyes.global_basis.z
	for hook in near:
		var dot := forward.dot(eyes.global_position.direction_to(hook.view.global_position))
		if dot > best:
			best = dot
			faced = hook
	return faced

func reset() -> void:
	if held != null:
		held.queue_free()
		held = null
	near.clear()
