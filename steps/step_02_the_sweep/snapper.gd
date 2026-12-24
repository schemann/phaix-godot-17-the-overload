extends Node3D
## The Snapper lives in the dark rooms. Every few seconds in a dark room it may come, behind you at eye level.
## Look at it in time and it backs off into the dark. Look too late and it bites.

const Beam := preload("beam.gd")
const CameraFeel := preload("camera_feel.gd")
const Flame := preload("flame.gd")
const Health := preload("health.gd")
const Player := preload("player.gd")
const Seeds := preload("seeds.gd")

const DAMAGE := 35
const CAUSE := "The Snapper"
const CHECK_TIME := 3.0 ## Seconds in a dark room between two chances to come.
const CHANCE := 0.3 ## The chance to come at each check, in the dark.
const LIGHT_CHANCE := 0.1 ## The same with the lighter or the flashlight on: a light keeps it away, mostly.
const DISTANCE := 1.6 ## Metres from your eyes, behind you.
const LOOK_TIME := 1.5 ## Seconds you have to find it.
const LOOK_ANGLE := 20.0 ## Degrees from the middle of the view that count as looking at it.
const SHAKE := 0.05 ## How far the view shakes when it comes, in metres.
const WALLS := 1 ## The collision layer of the walls.

var player: Player
var eyes: CameraFeel
var health: Health
var beam: Beam ## The flashlight's light.
var flame: Flame ## The lighter's light.
var dark := false ## The room the player is in is dark.
var waiting := false ## It is out and waits to be seen.
var time_left := 0.0 ## Seconds left to look at it.
var until_check := CHECK_TIME
var offset := Vector3.ZERO ## Where it floats, from the player's eyes. Fixed when it comes, so turning finds it.
var rng := RandomNumberGenerator.new()

func setup(new_player: Player) -> void:
	player = new_player
	eyes = player.get_node("Head/Camera3D") as CameraFeel
	health = player.get_node("Health") as Health
	beam = eyes.get_node("Beam") as Beam
	flame = eyes.get_node("Flame") as Flame
	hide()

## A new room: its own random numbers from the seed, so the same seed brings it at the same checks.
func enter_room(chain_seed: int, index: int, is_dark: bool) -> void:
	dark = is_dark
	rng.seed = Seeds.child(chain_seed, "snapper", index)
	until_check = CHECK_TIME
	go_away()

func go_away() -> void:
	waiting = false
	hide()

func _physics_process(delta: float) -> void:
	if waiting:
		_wait(delta)
	elif dark and not player.frozen and not player.hiding:
		until_check -= delta
		if until_check <= 0.0:
			until_check = CHECK_TIME
			var chance := LIGHT_CHANCE if beam.on or flame.on else CHANCE
			if rng.randf() < chance:
				_come()

## Behind the player, a little to the left or right, at eye level. Never inside a wall: you could not see it there.
func _come() -> void:
	var back := eyes.global_basis.z
	back.y = 0.0
	var side := rng.randf_range(-0.6, 0.6)
	offset = (back.normalized() + back.cross(Vector3.UP) * side).normalized() * DISTANCE
	if not _clear(eyes.global_position + offset):
		return
	waiting = true
	time_left = LOOK_TIME
	_place()
	show()
	_shake()

func _wait(delta: float) -> void:
	if player.hiding:
		go_away()
		return
	_place()
	if _seen():
		_back_off()
		return
	time_left -= delta
	if time_left <= 0.0:
		_bite()

func _place() -> void:
	global_position = eyes.global_position + offset
	look_at(eyes.global_position)

## Seen means near the middle of the view, with nothing in between. Being somewhere on the screen is not enough.
func _seen() -> bool:
	var forward := -eyes.global_basis.z
	var to_it := eyes.global_position.direction_to(global_position)
	return forward.dot(to_it) > cos(deg_to_rad(LOOK_ANGLE)) and _clear(global_position)

## Nothing of the walls between the eyes and this point.
func _clear(point: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(eyes.global_position, point, WALLS)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func _back_off() -> void:
	waiting = false
	var tween := create_tween()
	tween.tween_property(self, "global_position", global_position + offset.normalized() * 2.0, 1.0)
	tween.tween_callback(hide)

func _bite() -> void:
	go_away()
	health.hurt(DAMAGE, CAUSE)
	eyes.kick()

## The view shakes for a moment, left and right, up and down: the camera's own offsets, which the head bob never touches.
func _shake() -> void:
	var tween := create_tween()
	for i in 6:
		var way := 1.0 if i % 2 == 0 else -1.0
		tween.tween_property(eyes, "h_offset", SHAKE * way, 0.04)
		tween.parallel().tween_property(eyes, "v_offset", SHAKE * -way * 0.5, 0.04)
	tween.tween_property(eyes, "h_offset", 0.0, 0.05)
	tween.parallel().tween_property(eyes, "v_offset", 0.0, 0.05)
