extends Node3D
## The Overload runs through the power lines. Before it comes, every lamp flickers: the warning.

const Chain := preload("room_chain.gd")
const Room := preload("room.gd")
const Seeds := preload("seeds.gd")

enum State {
	AWAY, ## Nothing happens.
	WARNING, ## The lamps flicker.
}

const WARN_TIME := 3.5 ## Seconds the lamps flicker.
const FLICKER_MIN := 0.2 ## Seconds between switches at least: fast flashes can trigger seizures.
const FLICKER_MAX := 0.5 ## The same, at most.

var rooms: Dictionary[int, Room] ## Not a copy: always the rooms that exist right now.
var chain: Chain
var state := State.AWAY
var time_left := 0.0 ## Seconds of the warning left.
var until_switch := 0.0 ## Seconds until the lamps switch again.
var lit := true ## The lamps are on, right now in the flicker.
var rng := RandomNumberGenerator.new()

@onready var warning_sound: AudioStreamPlayer = $WarningSound

func setup(level_rooms: Dictionary[int, Room]) -> void:
	rooms = level_rooms

## A new run: new plans, and nothing is left of the last warning.
func new_run(new_chain: Chain) -> void:
	chain = new_chain
	go_away()

## The player entered a room of the Overload. The same seed flickers the same way.
func warn(chain_seed: int, index: int) -> void:
	if state != State.AWAY:
		return
	rng.seed = Seeds.child(chain_seed, "flicker", index)
	state = State.WARNING
	time_left = WARN_TIME
	until_switch = 0.0
	lit = true

## Every room gets its plan's light back: a dark room is dark again.
func go_away() -> void:
	state = State.AWAY
	for index: int in rooms:
		rooms[index].set_lights(not chain.plans[index].dark)

func _physics_process(delta: float) -> void:
	if state == State.WARNING:
		_flicker(delta)

## All lamps switch together, a dark room's too: the Overload is power, in every wire.
func _flicker(delta: float) -> void:
	time_left -= delta
	until_switch -= delta
	if until_switch <= 0.0:
		until_switch = rng.randf_range(FLICKER_MIN, FLICKER_MAX)
		lit = not lit
		_switch_lamps(lit)
		warning_sound.play() # one sound for every switch, so the two can never drift apart
	if time_left <= 0.0:
		go_away()

func _switch_lamps(on: bool) -> void:
	for room: Room in rooms.values():
		room.set_lights(on)
