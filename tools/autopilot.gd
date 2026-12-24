extends RefCounted
## Walks the real player from door to door through the input actions only (look_*
## and move_forward), like a player with a gamepad. Never teleports and never sets
## a transform. Used by the tests with the levels of the steps.
## In the goal room, which has no door, it walks onto the goal pad.
## Tutorial 04's, unchanged for tutorials 05 to 11: in a room whose door is locked it first walks to the key (a child of the room,
## named Key) and picks it up by walking into it, then goes to the door.
## Tutorial 15: in a gallery whose painting puzzle is not solved yet it first hangs every painting in its own outline, the way a
## player does it: it walks to the hook of a painting that hangs wrong and faces it, presses F (search) to take it down, walks to the
## hook whose outline is that painting's shape, presses F to hang it there (and holds the painting that hung there), and so on.
## Tutorial 16: when the Snapper is out it stands still and turns to face it, the way a player answers it, then goes on.
## Tutorial 17: when the Overload is coming it walks to the nearest closet or bed of the room, presses E (hide), waits inside until the Overload is gone, presses
## E again and goes on. Every walk to a hiding place is straight; a Peek (the closet refuses once) is answered by pressing again.
## Call physics_step() once per physics frame.

const TURN_IN_PLACE := 0.35 ## Radians. Stand still and turn while the target is further off than this.
const PASSED_DEPTH := 1.0 ## Metres behind the door plane before the next door becomes the target.
const THROUGH_DEPTH := 1.2 ## Metres in front of the door plane: from here on walk straight through.
const STICK_GAIN := 1.6 ## Stick strength per radian of error, on top of the 0.2 dead zone.
const PAD_REACHED := 0.3 ## Metres from the middle of the pad: stop walking.
const STAND_OUT := 1.1 ## Metres from the wall to where the player stands to use a hook.
const STAND_REACHED := 0.25 ## Metres from that point: stop walking and face the hook.
const FACE_ERROR := 0.08 ## Radians. Facing the hook this well, press F.
const PRESS_GAP := 12 ## Ticks between two presses of F, so the hands and the hook have their new state.
const SPOT_FRONT := 1.6 ## Metres in front of a closet or a bed: the middle of its Reach box.
const DOORWAY_HALF := 0.4 ## Metres from the middle of the doorway that still fit through with the body's radius.
const CLEAR_OF_DOOR := 2.6 ## Metres past the entrance where the open door no longer stands in the way.
const OVERLOAD_AWAY := 0 ## Overload.State.AWAY
const OVERLOAD_SWEEPING := 2
const OUT := 0 ## Hider.State
const HIDDEN := 2

var fetch_keys := true ## Fetch the key of a locked room before going to its door. Off: walk straight at the door and get refused.
var fetch_every_key := false ## Also fetch a key whose door is not locked (step 1, where the key has no use yet).

var door_index := 0 ## The room whose exit door is the current target.
var presses := 0 ## Presses of F at a hook so far.
var overloads := 0 ## Overloads it hid from so far.
var slowest_hide := 0 ## The most ticks from a first flicker to being hidden.
var _level: Node3D
var _press_wait := 0
var _hide_wait := 0 ## The same for E.
var _hid_in := -1 ## The room it hid in, until it is back in the middle.
var _clear_of := -1 ## The room whose entrance door it has left behind: the spot may stand back beside that door.
var _overload_ticks := 0 ## Ticks since the Overload of now began to warn.

func _init(level: Node3D) -> void:
	_level = level

func physics_step() -> void:
	var player: CharacterBody3D = _level.player
	var room: Node3D = _level.rooms.get(door_index)
	if room == null:
		release()
		return

	var snapper := _level.get("snapper") as Node3D
	if snapper != null and snapper.get("waiting"):
		_face(player, snapper)
		return

	if _answer_overload(player):
		return

	var exit_marker := room.get("exit") as Marker3D
	if exit_marker == null:
		_walk_to_pad(player, room.get_node("GoalPad") as Node3D)
		return

	var gallery := _unsolved_gallery(room)
	if gallery != null:
		_work_gallery(player, gallery)
		return

	var key := _key_to_fetch(room)
	if key != null:
		_walk_to_key(player, key)
		return

	var door_point := exit_marker.global_transform
	var forward := -door_point.basis.z
	var depth := (player.global_position - door_point.origin).dot(forward) ## Negative in front of the door.
	if depth > PASSED_DEPTH:
		door_index += 1
		return

	# First aim at the middle of the doorway, close to it straight through.
	var aim := door_point.origin if depth < -THROUGH_DEPTH else door_point.origin + forward * 3.0
	var beside := absf((player.global_position - door_point.origin).dot(door_point.basis.x))
	if depth >= -THROUGH_DEPTH and depth < 0.0 and beside > DOORWAY_HALF:
		aim = door_point.origin - forward * 1.5 # beside the opening (it turned to the Snapper there): back off first, the frame is in the way
	var direction := aim - player.global_position
	var error := wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI)
	_steer(error)
	if absf(error) < TURN_IN_PLACE:
		Input.action_press("move_forward")
	else:
		Input.action_release("move_forward")

## The Overload is coming: to the nearest hiding place, E, wait, E. True while there is something to do about it.
func _answer_overload(player: CharacterBody3D) -> bool:
	var overload := _level.get("overload") as Node3D
	var coming: bool = overload != null and _is_coming(overload)
	_overload_ticks = _overload_ticks + 1 if coming else 0
	_hide_wait = maxi(_hide_wait - 1, 0)
	var hider := player.get_node("Hider")
	var state: int = hider.get("state")
	if state != OUT:
		release()
		if state == HIDDEN and not coming and _hide_wait == 0:
			_press("hide")
		return true
	if not coming:
		if overload == null or overload.get("state") == OVERLOAD_AWAY:
			return _back_to_middle(player)
		release() # it is past the player and in the next room: running after it is death too
		return true
	var spot := _nearest_spot(player)
	if spot == null:
		return false # no hiding place in this room: on to the next door
	if (hider.get("near") as Array).has(spot) and hider.call("_faced_spot") == spot:
		release()
		if _hide_wait == 0:
			_press("hide")
			if hider.get("state") != OUT:
				_hid_in = _level.current
				overloads += 1
				slowest_hide = maxi(slowest_hide, _overload_ticks)
		return true
	var target := spot.global_transform * Vector3(0.0, 0.0, -SPOT_FRONT)
	var entrance := (_level.rooms[_level.current].get("entrance") as Marker3D).global_transform
	if (player.global_position - entrance.origin).dot(-entrance.basis.z) >= CLEAR_OF_DOOR:
		_clear_of = _level.current
	if _clear_of != _level.current:
		target = entrance * Vector3(0.0, 0.0, -CLEAR_OF_DOOR - 1.0) # straight in first: the door it came through stands open beside it
	_walk_along(player, target - player.global_position)
	return true

## After the closet: back to the middle of the room, from where the way to the door and to the key is clear. True while it walks there.
func _back_to_middle(player: CharacterBody3D) -> bool:
	if _hid_in != _level.current:
		return false
	var direction := (_level.rooms[_hid_in] as Node3D).global_position - player.global_position
	direction.y = 0.0
	if direction.length() < 0.8:
		_hid_in = -1
		return false
	_walk_along(player, direction)
	return true

func _walk_along(player: CharacterBody3D, direction: Vector3) -> void:
	var error := wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI)
	_steer(error)
	if absf(error) < TURN_IN_PLACE:
		Input.action_press("move_forward")
	else:
		Input.action_release("move_forward")

## True from the first flicker until it has passed the middle of the player's room: what hid comes out then, before the Lodger is there.
func _is_coming(overload: Node3D) -> bool:
	if overload.get("state") != OVERLOAD_SWEEPING:
		return overload.get("state") != OVERLOAD_AWAY
	var left := (overload.get("route") as Array).size()
	return overload.get("room_index") < _level.current or (overload.get("room_index") == _level.current and left == 2)

## The Reach of the nearest closet or bed of the room the player is in, or null.
func _nearest_spot(player: CharacterBody3D) -> Node3D:
	var nearest: Node3D = null
	for child in (_level.rooms[_level.current] as Node3D).get_children():
		var reach := child.get_node_or_null("Reach") as Node3D
		if reach == null or reach.get("can_peek") == null: # a container has a Reach too, and no Peek
			continue
		if nearest == null or player.global_position.distance_to(reach.global_position) < player.global_position.distance_to(nearest.global_position):
			nearest = reach
	return nearest

## One press of an action, like a tap on its key.
func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	_hide_wait = PRESS_GAP

## How far the player is in front of the door of room index; negative before it.
## The goal room has no door: the player never gets past it (-INF).
func depth_at(index: int) -> float:
	var room: Node3D = _level.rooms.get(index)
	if room == null:
		return INF
	if room.get("exit") == null:
		return -INF
	var door_point: Transform3D = (room.get("exit") as Marker3D).global_transform
	var player: CharacterBody3D = _level.player
	return (player.global_position - door_point.origin).dot(-door_point.basis.z)

## The key the player has to fetch before this room's door can be passed, or null: the door is
## locked and shut, the player holds no key and the room still has one.
func _key_to_fetch(room: Node3D) -> Node3D:
	if not fetch_keys or _level.get("keys") != 0:
		return null
	var door: Node3D = room.get("door")
	if door == null or door.get("is_open") == true or (door.get("locked") != true and not fetch_every_key):
		return null
	var key := room.get_node_or_null("Key") as Node3D
	return key if key != null and not key.is_queued_for_deletion() else null

## Look at the key and walk until the key is gone (picked up).
func _walk_to_key(player: CharacterBody3D, key: Node3D) -> void:
	var direction := key.global_position - player.global_position
	var error := wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI)
	_steer(error)
	if absf(error) < TURN_IN_PLACE:
		Input.action_press("move_forward")
	else:
		Input.action_release("move_forward")

## The goal room: look at the middle of the pad and walk until the player stands on it.
func _walk_to_pad(player: CharacterBody3D, pad: Node3D) -> void:
	var direction := pad.global_position - player.global_position
	var error := wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI)
	_steer(error)
	if absf(error) < TURN_IN_PLACE and Vector2(direction.x, direction.z).length() > PAD_REACHED:
		Input.action_press("move_forward")
	else:
		Input.action_release("move_forward")

## The painting puzzle of the room while it is not solved, or null.
func _unsolved_gallery(room: Node3D) -> Node3D:
	for child in room.get_children():
		if child.get("hooks") != null and child.get("is_solved") == false:
			return child as Node3D
	return null

## One tick of solving: the hook to go to, then walk, face, press.
func _work_gallery(player: CharacterBody3D, gallery: Node3D) -> void:
	var hands: Node = player.get_node("Hands")
	var held: Node3D = hands.get("held")
	var target: Area3D
	for hook: Area3D in gallery.get("hooks"):
		var right: bool = hook.call("is_right")
		if held == null and not right:
			target = hook # empty hands: take down the first painting that hangs wrong
			break
		if held != null and hook.get("outline") == held.get("shape"):
			target = hook # a painting in the hands: hang it in its outline
			break
	if target == null:
		release()
		return
	var wall := target.global_transform
	var stand := wall.origin - wall.basis.z * STAND_OUT
	var to_stand := Vector3(stand.x - player.global_position.x, 0.0, stand.z - player.global_position.z)
	_press_wait = maxi(_press_wait - 1, 0)
	if to_stand.length() > STAND_REACHED:
		var error := wrapf(atan2(-to_stand.x, -to_stand.z) - player.rotation.y, -PI, PI)
		_steer(error)
		if absf(error) < TURN_IN_PLACE:
			Input.action_press("move_forward")
		else:
			Input.action_release("move_forward")
		return
	Input.action_release("move_forward")
	var to_hook := wall.origin - player.global_position
	var facing := wrapf(atan2(-to_hook.x, -to_hook.z) - player.rotation.y, -PI, PI)
	_steer(facing)
	if absf(facing) < FACE_ERROR and _press_wait == 0 and (hands.get("near") as Array).has(target):
		var press := InputEventAction.new()
		press.action = "search"
		press.pressed = true
		Input.parse_input_event(press)
		var lift := InputEventAction.new()
		lift.action = "search"
		lift.pressed = false
		Input.parse_input_event(lift)
		presses += 1
		_press_wait = PRESS_GAP

## Stand still and turn until the target is straight ahead.
func _face(player: CharacterBody3D, target: Node3D) -> void:
	Input.action_release("move_forward")
	var direction := target.global_position - player.global_position
	_steer(wrapf(atan2(-direction.x, -direction.z) - player.rotation.y, -PI, PI))

func release() -> void:
	for action: String in ["move_forward", "look_left", "look_right"]:
		Input.action_release(action)

## Positive error: the target is to the left, so the stick goes left (yaw grows).
func _steer(error: float) -> void:
	Input.action_release("look_left")
	Input.action_release("look_right")
	if absf(error) < 0.01:
		return
	var strength := clampf(0.2 + absf(error) * STICK_GAIN, 0.0, 1.0)
	Input.action_press("look_left" if error > 0.0 else "look_right", strength)
