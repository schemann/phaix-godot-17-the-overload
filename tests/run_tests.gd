extends SceneTree
## Headless tests for tutorial 17. From the repository root:
##   godot --headless --path godot/17-the-overload -s res://tests/run_tests.gd
## Prints PASS or FAIL per test and exits with 0 only if every test passed.
## `-- --only=text` runs the tests whose name contains the text (for example `-- --only=skitter`).
## `-- --previous=/abs/dir` points the comparison with tutorial 16 at a copy of its project (default: the folder
## `../16-dark-rooms` next to this project); without either of them those tests are skipped and say so.
##
## Saves: every level the tests load gets its own temporary save file and its own settings file (OS temp dir), so a test run
## never reads or writes the real best_times.json or settings.json.
## What the tests prove is what the narration and the README claim; the video shows the game, the figures
## are measured here and printed (the lines that start with spaces under a PASS).

const Autopilot := preload("res://tools/autopilot.gd")
const ArcView := preload("res://tools/skitter_arc_view.gd") ## The debug view of the slow-motion take of `_arc`: a take helper, not part of any step.
const Chain := preload("res://steps/step_03_hide_or_die/room_chain.gd") ## The finished chain: only its types and its constants are used.

const STEPS: Array[String] = [
	"step_00_start",
	"step_01_the_warning",
	"step_02_the_sweep",
	"step_03_hide_or_die",
]
const FINAL_STEP := "step_03_hide_or_die"
const OVERLOAD_STEPS: Array[String] = ["step_01_the_warning", "step_02_the_sweep", "step_03_hide_or_die"] ## The steps with the Overload.
const SWEEP_STEPS: Array[String] = ["step_02_the_sweep", "step_03_hide_or_die"] ## The steps in which it comes through the rooms.
const OVERLOAD_SEEDS := 1000 ## Seeds 1..1000 for the Overload rooms of the plans.
## The Overload's sound players: the file each one plays and its pitch.
const OVERLOAD_SOUNDS: Dictionary[String, String] = {
	"WarningSound": "res://sounds/overload_warning.ogg",
	"ApproachSound": "res://sounds/overload_approach.ogg",
	"PassSound": "res://sounds/overload_pass.ogg",
}
const OVERLOAD_PITCH: Dictionary[String, float] = {"WarningSound": 1.0, "ApproachSound": 0.6, "PassSound": 0.7}
const OVERLOAD_AWAY := 0 ## Overload.State
const OVERLOAD_WARNING := 1
const OVERLOAD_SWEEPING := 2
const HANG_STEPS: Array[String] = [FINAL_STEP] ## Tutorial 15's paintings and hooks, carried: tested in the finished step.
const PUZZLE_STEPS: Array[String] = [FINAL_STEP] ## Tutorial 15's outlines and the gallery's lock, carried.
const SEEDED_STEP := FINAL_STEP ## The gallery decided by the seed.
const DARK_STEPS: Array[String] = [FINAL_STEP] ## Tutorial 16's dark rooms, the lighter and the Snapper, carried: tested in the finished step.
const LIGHTER_STEPS: Array[String] = [FINAL_STEP]
const SNAPPER_STEP := FINAL_STEP
const DARK_SEEDS := 1000 ## Seeds 1..1000 for the dark rooms of the plans.
const GALLERY_SEEDS := 1000 ## Seeds 1..1000 for the gallery plans.
const VITAMIN_STEP := FINAL_STEP ## Tutorial 14's vitamins, carried: tested in the finished step.
const LOCKPICK_STEP := FINAL_STEP
const SKITTER_STEP := FINAL_STEP
const ARC_SLOW := 0.09 ## Engine.time_scale of the slow-motion take of the jump (the jump of 0.35 s lasts about 3.9 s).
const FLASHLIGHT_STEP := FINAL_STEP ## The flashlight of tutorial 13, carried: tested in the finished step.
const LOOT_STEPS: Array[String] = STEPS ## Every step has the containers (tutorial 13's).
const ITEM_STEPS: Array[String] = STEPS ## Every step has items and the bar.
const USE_STEPS: Array[String] = [FINAL_STEP] ## Tutorial 14's vitamins, lockpick and Skitter are in every step; they are tested in the finished one.
const LOCKPICK_STEPS: Array[String] = [FINAL_STEP]
const SPIDER_STEPS: Array[String] = [FINAL_STEP]
const TITLES: Dictionary[String, String] = {"flashlight": "Flashlight", "battery": "Battery", "vitamins": "Vitamins", "lockpick": "Lockpick", "lighter": "Lighter"}
## The loot table of every step, tutorial 16's: the items in its order with their weights.
const TABLE: Array = [["flashlight", 2.0], ["battery", 2.0], ["vitamins", 3.0], ["lockpick", 2.0], ["lighter", 2.0]]
const TABLES: Dictionary[String, Array] = {
	"step_00_start": TABLE,
	"step_01_the_warning": TABLE,
	"step_02_the_sweep": TABLE,
	"step_03_hide_or_die": TABLE,
}
const EMPTY_WEIGHT := 5.0 ## The weight of nothing, tutorial 13's, the same in every step.
const CARRIED_STEPS: Array[String] = [FINAL_STEP] ## Hiding, the Lodger and the Peek of tutorial 12, the flashlight of tutorial 13 and tutorial 15's items, copied forward unchanged; they are tested in the finished step (step 0 is tutorial 16's final step, compared file for file).
const LODGER_STEP := FINAL_STEP
const PEEK_STEP := FINAL_STEP
const HIDING_STEPS: Array[String] = CARRIED_STEPS
const MOVE_STEPS: Array[String] = CARRIED_STEPS
const LODGER_STEPS: Array[String] = CARRIED_STEPS
const THIS_FOLDER := "17-the-overload"
const PREVIOUS_FOLDER := "16-dark-rooms" ## Tutorial 16, which sits next to this project in the repository.
const PREVIOUS_FINAL_STEP := "step_03_the_snapper" ## Its last step is this tutorial's step 0.
const NEW_ACTIONS: Array[String] = [] ## This tutorial adds no action to project.godot: the answer to the Overload is E, tutorial 12's hide.

## What each step changes against the one before (file names under the step folder; .uid files do not count).
const CHANGES: Dictionary[String, Dictionary] = {
	"step_01_the_warning": {changed = ["level.gd", "room_chain.gd"], added = ["overload.gd", "overload.tscn"]},
	"step_02_the_sweep": {changed = ["overload.gd", "overload.tscn"], added = []},
	"step_03_hide_or_die": {changed = ["level.gd", "overload.gd", "overload.tscn"], added = []},
}

## The labels of a step's HUD scene that step 0 does not have: by path below the HUD, with the text the scene holds.
const HUD_EXTRA: Dictionary[String, Dictionary] = {
	"step_00_start": {},
	"step_01_the_warning": {},
	"step_02_the_sweep": {},
	"step_03_hide_or_die": {},
}

## The actions of tutorial 13 (search and the five slots are its own; this tutorial adds none).
const ACTIONS: Array[String] = [
	"move_forward", "move_back", "move_left", "move_right", "jump", "walk", "look_left", "look_right", "look_up", "look_down",
	"toggle_debug", "regenerate", "next_seed", "edit_seed", "copy_seed", "capture_mouse",
	"toggle_view", "toggle_gizmos", "toggle_watch", "step_generation", "open_settings",
	"revive", "hide", "search", "slot_1", "slot_2", "slot_3", "slot_4", "slot_5",
]

const HEALTH_STEPS: Array[String] = STEPS ## The steps with a Health node: all of them, step 0 is tutorial 13's final state.
const HAZARD_STEPS: Array[String] = ["step_00_start", "step_03_hide_or_die"] ## The steps whose hazards are tested: tutorial 16's state and this tutorial's final one (steps 1 and 2 copy the hazards forward unchanged, see test_copy_forward).
const DEATH_STEPS: Array[String] = HAZARD_STEPS ## The steps whose death and revive are tested.
const DOORS_OPEN_DEGREES := 10.0 ## How far the closet's doors stand open while the player hides: a crack.
const DOORS_PEEK_DEGREES := 20.0 ## How far they open for the Peek.
const QUIET_SEED := 42 ## The seed of the level tests: its first 20 presses of E at a closet never show a Peek (test_the_peek_is_seeded).
const QUIET_PRESSES := 20

const STATE_READY := 0 ## Level.State
const STATE_RUNNING := 1
const STATE_FINISHED := 2
const STATE_DEAD := 3
const SPEED_UP := 4 ## The walking tests run this many times faster than real time.
const PLAN_SEEDS := 200 ## Seeds 1..200 for the comparisons between steps.
const SWEEP_SEEDS := 200 ## Seeds 1..200 of the finished game for the autopilot sweep.
const CONTENT_SEEDS := 200 ## Seeds 1..200 for the contents check of tutorial 05.
const SWEEP_WORKERS := 5 ## Processes the sweep is split over (tools/sweep_seeds.gd, 8 times real time each).
const GOAL_ROOM := 20 ## The goal room of the game, and of the numbers tests.
const REST_FOV := 75.0 ## Degrees, vertical: the camera's default.
const NUMBER_SEEDS := 60 ## Seeds 1..60 for the numbers of every door of a run.
const NODE_SEEDS := 10 ## Seeds 1..10 for the hazard nodes a level makes.
const WALKED_SEEDS: Array[int] = [42, 7, 141] ## The seeds the real player walks to the goal room.
const MOVEMENT_SEEDS: Array[int] = [42, 1000] ## The seeds whose runs are compared tick for tick.
const HIT_INTERVAL_TICKS := 30 ## The hazards' 0.5 s at 60 physics ticks a second.
const WIRE_START := Vector3(0.0, 0.0, -3.5) ## The player in the small test scene, looking along -z at the hazard 1.5 m ahead.
const WIRE_AT := Vector3(0.0, 0.0, -5.0) ## The hazard's origin: its box covers z -6 to -5, x -0.5 to 0.5, 0 to 0.6 m up.
const WIRE_MIDDLE_Z := -5.5 ## The middle of the box: standing here the player is inside it for good.

## Counts the errors the engine logs. A test that hits a script error stops at that line and the engine hands back an
## empty array, which reads as a pass: `_report` charges the count to the test that ran.
class ScriptErrorCounter extends Logger:
	var count := 0
	var script_only := true ## false: warnings and errors of the engine count, too.
	var _lock := Mutex.new() ## The engine calls a logger from any thread.

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if script_only and error_type != ERROR_TYPE_SCRIPT:
			return
		_lock.lock()
		count += 1
		_lock.unlock()

## Calls its callback once per physics tick, before the player's own tick.
class Driver extends Node:
	signal finished
	var tick: Callable

	func _physics_process(_delta: float) -> void:
		if tick.is_valid() and tick.call():
			tick = Callable()
			finished.emit()

var _passed := 0
var _failed := 0
var _skipped := 0
var _script_errors := ScriptErrorCounter.new() ## Registered with the engine's logger for the whole run.
var _script_errors_reported := 0 ## How many script errors the tests reported so far have been charged with.
var _notes: Array[String] = [] ## The figures the running test measured: printed under its PASS or FAIL line.
var _skipped_whole := false ## The running test skipped itself completely: no PASS line for it.
var _save_dir := ""
var _save_counter := 0
var _plans_cache := {} ## "step:seed" -> the plans of that run up to the goal room: several tests read the same plans.

func _initialize() -> void:
	OS.add_logger(_script_errors)
	await process_frame
	var started := Time.get_ticks_msec()
	_save_dir = OS.get_temp_dir().path_join("phaix-godot-17-tests-%d" % OS.get_process_id()) # one folder per run: two runs at the same time must not wipe each other's save files
	_wipe_save_dir()

	await _run("code rules: no class_name, no global random, no wall clock, input only through named actions", test_code_rules)
	await _run("steps: each step changes only what its concept needs, everything else is copied forward", test_copy_forward)
	await _run("steps: every script has a .uid file, no two share one, step 0's are tutorial 16's", test_uid_files)
	await _run("step_00_start: the final state of tutorial 16, file for file (only the folder names differ)", test_step_zero_is_previous_project)
	await _run("steps: the usage comments in every step name this project, not tutorial 16", test_steps_name_this_project)
	await _run("project root: the figure, the sounds, the materials and the buses are tutorial 16's, byte for byte, plus the Overload's three sounds, which sounds/CREDITS.md adds to 16's rows; project.godot differs in exactly the name, the main scene and the user dir", test_root_is_previous_project)
	await _run("project: Jolt, the actions of tutorial 13 (search on F, the slots on 1 to 5), the main scene is the final step", test_project_settings)
	await _run("hud: every step says what step 0 says, and no step adds a label; the Input Map is tutorial 16's", test_hud_and_input_map)
	await _run("plans: all four steps plan the rooms, locks, keys, lamps, galleries, props and dark rooms of step 0 (seeds 1-%d): the Overload moves nothing" % PLAN_SEEDS, test_steps_plan_the_same)
	await _run("readme: the credits name the folders that stand in the project, every path the README names exists, every step is in it", test_readme_matches_folders)

	# Step 1: the warning. Step 2: the sweep. Step 3: hide or die.
	await _run("overload: decided on its own stream, only in a room with a closet or a bed, never room 0 or the goal room, at OVERLOAD_CHANCE, the same in every step (seeds 1-%d)" % OVERLOAD_SEEDS, test_overload_rooms_are_seeded)
	for step: String in OVERLOAD_STEPS:
		await _run("overload warning %s: entering its room makes every lamp of every loaded room flicker together for WARN_TIME, the dead lamps of a dark room too, never more than three flashes in a second, the same seed the same flicker; afterwards every room has the light of its plan" % step, test_overload_warning.bind(step))
	for step: String in SWEEP_STEPS:
		await _run("overload sweep %s: lamps out, it starts START_BACK behind the oldest loaded room, goes through the middle and the exit of every loaded room in order, throws open the shut doors between them and ends at the next shut door; then it is gone, the doors are shut, the lamps are back" % step, test_overload_sweep.bind(step))
	await _run("overload sweep: it never enters the goal room, a room freed while it is inside stops nothing, R and the goal pad send it away, the seed box holds it", test_overload_edges)
	await _run("overload sounds: each step has the players of its chapter with their file and pitch, one warning sound per switch of the lamps, the approach plays as long as it sweeps, the pass plays at the middle of every room", test_overload_sounds)
	await _run("overload: in step 2 it hurts nobody; in step 3 whoever stands in a room when it reaches the middle is dead and the cause is The Overload, in its own room, one room on and one room back", test_overload_kills)
	await _run("overload: hidden in a closet or under a bed the player keeps every point, on the way in too; out of the closet before it has passed is dead", test_overload_hidden_survives)
	await _run("overload: every closet and bed of every room type is reached before it strikes, and the Lodger throws nobody out before it has passed, whichever room came before", test_overload_times)
	await _run("overload: a door it throws open while the player stands in its way does not hold or bury the player", test_overload_door_and_player)

	# Tutorial 16, carried: dark rooms, the lighter, the Snapper, in the finished step.
	await _run("dark rooms: decided on their own stream: never room 0 or the goal room, the others at DARK_CHANCE, the same seed the same rooms (seeds 1-%d)" % DARK_SEEDS, test_dark_rooms_are_seeded)
	for step: String in DARK_STEPS:
		await _run("dark rooms %s: the level turns every lamp of a dark room off (energy 0, no shadow, the glass does not glow) and leaves every other lamp at 1.5 (seeds 1-%d)" % [step, NODE_SEEDS], test_dark_rooms_in_the_level.bind(step))
	for step: String in LIGHTER_STEPS:
		await _run("lighter %s: a unique item of lighter.gd; its key turns the flame in the hand on and off and keeps it; a small warm OmniLight3D with no battery; hidden no light; R puts it out" % step, test_lighter.bind(step))
	await _run("snapper: it comes behind you at eye level and shakes the view; looked at (within LOOK_ANGLE, no wall between) it backs off; not looked at it bites 35 after LOOK_TIME; hiding sends it away; its bite can kill", test_the_snapper)
	await _run("snapper: one random number every CHECK_TIME in a dark room, CHANCE in the dark, LIGHT_CHANCE with a light, none in a lit room; every coming as the replayed stream of the seed predicts", test_the_snapper_chances)

	# Tutorial 15, carried: paintings to carry and hang, the right arrangement opens the door, placed by seed; in the finished step.
	for step: String in HANG_STEPS:
		await _run("paintings %s: four paintings of painting.gd, one per shape, meshes only with GI Mode Disabled; the hook is an Area3D on mask 2 with one box and a View marker, from step 2 on with four hidden outlines and the one of its shape shown" % step, test_painting_scenes.bind(step))
		await _run("hands %s: F at the faced hook takes the painting, hangs it on an empty hook, swaps it with the one there; never in the inventory; dead nothing, R empties the hands; a fixed hook ignores F" % step, test_carry_and_hang.bind(step))
		await _run("hooks %s: no hook's Reach overlaps a prop's area, no prop stands in front of a painting, at any hook and prop spot of the long room" % step, test_hooks_clear_of_props.bind(step))
		await _run("galleries %s: the level hangs the planned hooks, outlines and paintings, locks a gallery's door, and no other room has a hook (seeds 1-%d)" % [step, NODE_SEEDS], test_levels_make_the_planned_galleries.bind(step))
	for step: String in PUZZLE_STEPS:
		await _run("gallery %s: a key and a lockpick do not open its door and both stay; every hang that leaves a painting wrong keeps it locked; the last one solves it once, clicks the lock, opens the door and fixes the hooks" % step, test_the_gallery_opens_the_door.bind(step))
	await _run("seeded: the gallery is decided on its own stream: only in an open long room, about half of them, four different hook spots, every outline and painting once, none starts right, the same seed the same gallery (seeds 1-%d)" % GALLERY_SEEDS, test_the_gallery_is_seeded)

	# The containers of tutorial 13, in every step.
	await _run("loot sets: the dresser and the cupboard are in six prop sets in every step (tutorial 13's), with their weights", test_loot_in_the_prop_sets)
	for step in LOOT_STEPS:
		await _run("containers %s: the scenes are a static body with one box, a Reach on mask 2 only that runs the step's Searchable, a View marker, the part that moves and the node the contents go into" % step, test_container_scenes.bind(step))
		await _run("containers %s: every mesh that moves, the drawer's six, the door's three, the loot that rides in the drawer, Skitter and the closet's two doors and peek eyes, has GI Mode Disabled (SDFGI cannot follow a moving mesh); the carcass keeps the default" % step, test_moving_meshes_have_no_gi.bind(step))
		await _run("lamps %s: every lamp of a room points its Z axis up, so the seam between the two halves of its shadow lies level with the light, above the furniture; the fixture hangs 0.36 m above the light, unturned" % step, test_lamps_turned_up.bind(step))
		await _run("search %s: F at a container opens it (a drawer slides 0.38 m, a door swings 100 degrees, in 0.4 s), shows what is in it for 0.8 s and takes the coins; F again does nothing" % step, test_search_opens_and_takes.bind(step))
		await _run("levels %s: the level puts one container into a room for every one the plan holds and gives each the run's seed and its own loot id (seeds 1-%d)" % [step, NODE_SEEDS], test_levels_make_the_planned_containers.bind(step))
		await _run("search %s: a second F while the container is still opening takes nothing; the coins and the item are taken once, when the showing is over" % step, test_search_waits_for_the_showing.bind(step))
		await _run("items %s: Item is a Resource with an id, a title, an icon (a render of its model) and a model; every item is a file of data, the loot table lists them with weights" % step, test_item_resources.bind(step))
		await _run("inventory %s: five slots, add() fills the first free one and says no when all are full, the full inventory leaves the item in the container and says so, a free slot takes it on the next F" % step, test_inventory_slots.bind(step))
		await _run("inventory %s: the key's pickup sound plays when an F took something and not when it took nothing: a second F at a drawer whose item was refused is silent, and take() says what it did" % step, test_a_refused_f_plays_no_sound.bind(step))
		await _run("loot table %s: the odds of the table over 4000 containers by its weights, drawn from the same stream as the coins; the coins are step 0's in every step" % step, test_the_loot_table_odds.bind(step))
	await _run("search: F takes the container the player looks at; hidden or dead, F opens nothing; a revive and a death keep the coins, R empties the pockets", test_search_rules)
	await _run("loot: the coins of a container are decided by the run's seed and the container's id (1 to 5, about the same share each), the same every time, neighbouring seeds strangers", test_the_coins_are_seeded)
	await _run("loot: opening every container of a run twice on the same seed gives the same coins, items and spiders; another seed gives other loot", test_the_loot_of_a_run_is_seeded)
	await _run("how often: containers, their loot and the locked doors in the plans of the final step (seeds 1-%d, goal room %d)" % [PLAN_SEEDS, GOAL_ROOM], test_how_often_loot_comes_up)
	await _run("inventory bar: five slots numbered 1 to 5 on the screen, the icon (the render of the item's model) and the title of each held item, empty ones dark", test_inventory_bar)

	# Tutorial 14, carried: vitamins and the lockpick.
	for step: String in USE_STEPS:
		await _run("vitamins %s: the number key heals 35 (never above 100), speeds the player by 1.5 for 10 s, shows the boost on the screen and uses the item up; an empty slot and a dead player do nothing" % step, test_vitamins.bind(step))
	for step: String in LOCKPICK_STEPS:
		await _run("lockpick %s: a locked door with no key opens with a lockpick in any slot and uses it up; a key is used first; the number key does not use a lockpick" % step, test_lockpick.bind(step))

	# Tutorial 14, carried: Skitter.
	await _run("skitter: whether a container holds the spider is decided by its own stream of the seed and the loot id: about 5 percent (one dresser in twenty), the same every time, never changing the coins and items of the same container", test_the_spider_is_seeded)
	for step: String in SPIDER_STEPS:
		await _run("skitter %s: a drawer with the spider shows it, gives no loot, the spider jumps at the face in 0.35 s, bites for 10 and kicks the view, goes home in 0.5 s; it never bites twice; with 10 health the cause is Skitter" % step, test_skitter_bites.bind(step))
		await _run("skitter %s: the cupboard has no spider node, the dresser's is hidden until the drawer opens; eight legs, four on each side and mirrored, each in two parts with a knee above the body, rooted at the body, the feet on the ground" % step, test_skitter_nodes.bind(step))
		await _run("skitter %s: the debug view of the slow-motion take: off by default, three unlit spheres and 21 dots of `_arc` at equal steps of t, the middle dot half of ARC_HEIGHT below the bend, the jump slowed to about 4 s passes through every dot" % step, test_skitter_arc_view.bind(step))

	# Tutorial 13, carried: the flashlight and the battery, in the finished step.
	await _run("flashlight: the beam is a SpotLight3D under the player's camera; the key of the slot turns it on and off, a full charge lasts 60 s and the HUD shows it; empty, hiding and dead it gives no light and drains nothing; R puts it back", test_flashlight)
	await _run("battery: the number key refills the flashlight and is used up; it stays in the slot with no flashlight held or a full charge", test_battery)
	await _run("flashlight: a second flashlight is not taken (the notice says Already carried), a full inventory still says Inventory full", test_one_flashlight_only)

	# Tutorial 11, carried: health, the hazards, death and one revive.
	for step in HEALTH_STEPS:
		await _run("health %s: hurt takes off the amount, never below 0, a hit of 0 or less does nothing, died goes out once with the last cause, reset fills" % step, test_health_node.bind(step))
		await _run("health %s: the player has one child named Health, the level keeps it, the HUD shows it and R fills it again" % step, test_health_in_the_scene.bind(step))
	await _run("health: after protect() no hit counts for one second of physics time (grace 1.0), the first hit after it counts, without protect() a hit counts at once", test_health_grace)
	for step in HAZARD_STEPS:
		await _run("hazard %s: the scenes are a box, a Timer in the physics step and a mask of layer 2 only; the Broken Glass is the same script with other values" % step, test_hazard_scenes.bind(step))
		await _run("hazard %s: a real player walks into the Live Wire: one hit on entering, one every 0.5 s while inside, four reach 0, stepping out stops them" % step, test_live_wire_hits.bind(step))
		await _run("hazard %s: a body without a Health child is ignored, a body of any kind with one is hurt, the walls and the floor are never reported" % step, test_hazard_looks_only_for_health.bind(step))
		await _run("hazard %s: the Broken Glass takes 10 a hit, ten hits kill, and the cause is Broken Glass" % step, test_broken_glass_hits.bind(step))
	await _run("hazard nodes: the level puts one hazard into a room for every one the plan holds, at its prop spot (seeds 1-%d)" % NODE_SEEDS, test_levels_make_the_planned_hazards)
	for step in DEATH_STEPS:
		await _run("death %s: health 0 sets DEAD, freezes the player, stops the clock and keeps the cause; the seed box does not unfreeze; R starts again at full health; the death screen shows only while DEAD" % step, test_death.bind(step))
	await _run("revive: E while dead gives full health at the entrance of the room, keeps keys, rooms and clock, once per run; start refills it", test_revive)
	await _run("revive: a revive is not hit again by the hazard the player died in, not even when E is pressed on the very tick the hazard hits", test_revive_is_not_hit_again)

	# Tutorial 12, carried: hiding, the Lodger and the Peek, in the finished step.
	for step in HIDING_STEPS:
		await _run("hiding %s: the scenes are a static body with one box, a Reach on mask 2 only and a View marker inside the body" % step, test_hiding_scenes.bind(step))
		await _run("hiding %s: a run's end takes the player out of the closet: R" % step, test_hiding_ends_with_the_run.bind(step))
		await _run("hiding %s: the level puts one closet and one bed into a room for every one the plan holds (seeds 1-%d)" % [step, NODE_SEEDS], test_levels_make_the_planned_hiding_places.bind(step))
	for step in MOVE_STEPS:
		await _run("hiding %s: GOING_IN, HIDDEN, COMING_OUT, OUT; the view moves 0.6 s each way with a sine ease from the eyes to the View marker and back; E during the move does nothing" % step, test_hide_moves.bind(step))
	for step in LODGER_STEPS:
		await _run("hidden %s: a hit on the way in and while hidden counts for nothing, and a Live Wire the player stands in takes nothing" % step, test_hidden_takes_no_hit.bind(step))
		await _run("lodger %s: 6 s after the player is hidden a shove of 0.25 s and a hit of 30, the screen reddens over the last 2 s, coming out by E stops it, 25 health do not survive it" % step, test_the_lodger.bind(step))
		await _run("spots %s: a bed beside a closet puts both in reach, and E takes the spot the player looks at" % step, test_two_spots_in_reach.bind(step))
	await _run("one key: E hides next to a closet while alive and revives on the death screen, never both", test_one_key_for_hide_and_revive)
	await _run("peek: whether a press of E shows a Peek is decided by the seed and the number of the press: about 5 %, the same every time, neighbouring seeds strangers; the seed of the level tests has none in its first 20 presses", test_the_peek_is_seeded)
	await _run("peek: in the level the Peek shows at the presses the seeded function names, the player stays out, it stays 0.8 s, kicks the view, R counts from 0 again", test_the_peek_in_the_level)
	await _run("peek: a bed has no Peek node, can_peek is false, and twelve presses at a bed on the seed that peeks at press 10 all hide the player", test_the_bed_never_peeks)

	# Contents of the rooms: the check of tutorial 05 with the containers in.
	for step: String in [STEPS[0], FINAL_STEP]:
		await _run("contents %s: tutorial 05's check passes with the containers in (seeds 1-%d, both lock chances): none stands on the way through a room or to its key" % [step, CONTENT_SEEDS], test_contents.bind(step))
	await _run("contents: the check sees a hazard (its footprint is the whole box) and calls one that stands on the way through a room", test_contents_check_sees_the_hazard)
	await _run("hazards, hiding places and containers: the point a run starts at and a revive puts the player on (1.5 m inside the entrance) is never inside a hazard, a closet, a bed, a dresser or a cupboard (seeds 1-%d, every step)" % PLAN_SEEDS, test_spawn_point_is_clear_of_hazards)

	# Tutorial 10, carried: every door says the room behind it.
	await _run("numbers %s: every door of %d runs says the number of the room behind it (1 to the goal), the goal room has no door, the door into it says the goal" % [FINAL_STEP, NUMBER_SEEDS], test_numbers_of_every_door.bind(FINAL_STEP))
	await _run("numbers %s: walking seeds %s to the goal, the door the player goes through says the number the HUD shows after it, with the rooms behind freed" % [FINAL_STEP, WALKED_SEEDS], test_numbers_walked.bind(FINAL_STEP))

	await _run("movement: the same inputs give the same run in every step, with the camera effects on and off, up to the first gallery, the first Snapper or the first Overload (seeds %s, 900 ticks)" % [MOVEMENT_SEEDS], test_effects_change_no_movement)
	for step in STEPS:
		await _run("%s: a room stays until the door behind it has closed, nothing goes while it stands open" % step, test_rooms_wait_for_the_door.bind(step))
	await _run("full run: seed 42, goal room 20: the autopilot fetches every key, hangs the paintings of every gallery right, hides from every Overload and finishes", test_full_run)
	await _run("restart: R while running leaves the body standing in room 0, in Move, at blend position 0, with full health", test_restart)
	for step in STEPS:
		await _run("%s: main scene runs 30 frames" % step, test_scene_runs.bind(step))
	await _run("sweep: the autopilot walks seeds 1-%d of the finished game to the goal room, solving every gallery and hiding from every Overload on the way, never held in place, never dead; every door said the number the HUD showed after it" % SWEEP_SEEDS, test_autopilot_seed_sweep)

	_wipe_save_dir()
	OS.remove_logger(_script_errors)
	await create_timer(0.3).timeout # the audio server lets go of the stopped sounds in its own thread
	print("\n%d passed, %d failed, %d skipped in %.1f s" % [_passed, _failed, _skipped, (Time.get_ticks_msec() - started) / 1000.0])
	print("FAILED" if _failed > 0 else "OK (%d tests)" % _passed) # the last line of the log says it in one word
	quit(1 if _failed > 0 else 0)


#region Source rules

func test_code_rules() -> Array[String]:
	var failures: Array[String] = []
	var global_random := RegEx.create_from_string("(^|[^.\\w])(randi|randf|randi_range|randf_range|randomize|pick_random)\\(")
	var wall_clock := RegEx.create_from_string("(Time\\.get_|OS\\.get_ticks|OS\\.get_unix|OS\\.delay)")
	var scripts := _files_in("res://steps", ".gd")
	_expect(failures, scripts.size() >= 100, "found only %d scripts under steps" % scripts.size())
	for path in scripts:
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			var line := lines[i].strip_edges()
			if line.begins_with("#"):
				continue
			var where := "%s:%d" % [path.trim_prefix("res://"), i + 1]
			_expect(failures, not line.begins_with("class_name"), "%s: class_name" % where)
			_expect(failures, global_random.search(line) == null, "%s: global random call" % where)
			_expect(failures, wall_clock.search(line) == null, "%s: reads the wall clock" % where)
			_expect(failures, not line.contains("Input.is_key_pressed") and not line.contains("Input.is_physical_key_pressed"), "%s: reads a key directly" % where)
			_expect(failures, not line.contains("event is InputEventKey") and not line.contains("event is InputEventJoypad"), "%s: reads a key or button event directly" % where)
	_note("%d scripts under steps/ read" % scripts.size())
	return failures

## Every file of a folder and its sub folders that ends with the suffix.
func _files_in(dir_path: String, suffix: String) -> Array[String]:
	var found: Array[String] = []
	var dir := DirAccess.open(dir_path)
	for sub in dir.get_directories():
		found.append_array(_files_in(dir_path.path_join(sub), suffix))
	for file in dir.get_files():
		if file.ends_with(suffix):
			found.append(dir_path.path_join(file))
	return found

func test_copy_forward() -> Array[String]:
	var failures: Array[String] = []
	for i in range(1, STEPS.size()):
		var before := STEPS[i - 1]
		var after := STEPS[i]
		var before_files := _step_files(before)
		var after_files := _step_files(after)
		var changed: Array[String] = []
		var added: Array[String] = []
		for file in before_files:
			if not after_files.has(file):
				failures.append("%s lost %s" % [after, file])
			elif _step_text(before, file) != _step_text(after, file):
				changed.append(file)
		for file in after_files:
			if not before_files.has(file):
				added.append(file)
		changed.sort()
		added.sort()
		var expected: Dictionary = CHANGES[after]
		var expected_changed: Array = expected.changed.duplicate()
		var expected_added: Array = expected.added.duplicate()
		expected_changed.sort()
		expected_added.sort()
		_expect(failures, changed == expected_changed, "%s changes %s, expected %s" % [after, changed, expected_changed])
		_expect(failures, added == expected_added, "%s adds %s, expected %s" % [after, added, expected_added])
		_note("%s changes %s and adds %s" % [after, changed, added])
	return failures

func _step_files(step: String) -> Array[String]:
	var files: Array[String] = []
	for file in DirAccess.get_files_at("res://steps/" + step):
		if not file.ends_with(".uid") and not file.ends_with(".import"):
			files.append(file)
	for folder: String in ["props", "items", "paintings"]:
		if DirAccess.dir_exists_absolute("res://steps/%s/%s" % [step, folder]):
			for file in DirAccess.get_files_at("res://steps/%s/%s" % [step, folder]):
				if not file.ends_with(".uid") and not file.ends_with(".import"):
					files.append(folder + "/" + file)
	return files

## The file's text with the step folder name blanked out, so copies compare equal.
func _step_text(step: String, file: String) -> String:
	if file.ends_with(".png"):
		return FileAccess.get_md5("res://steps/%s/%s" % [step, file])
	return FileAccess.get_file_as_string("res://steps/%s/%s" % [step, file]).replace(step, "STEP")

## The editor writes a .uid file beside every script. They are never compared by text between steps (a copy gets its own), but
## every script has one and no two files of the project share one: a shared uid makes the engine warn and pick one.
func test_uid_files() -> Array[String]:
	var failures: Array[String] = []
	var seen := {}
	var scripts := 0
	var tools_without: Array[String] = []
	for path in _files_in("res://steps", ".gd") + _files_in("res://tools", ".gd"):
		var in_steps := path.begins_with("res://steps/")
		if not FileAccess.file_exists(path + ".uid"):
			if in_steps:
				failures.append("%s has no .uid file" % path.trim_prefix("res://"))
			else:
				tools_without.append(path.trim_prefix("res://"))
			continue
		scripts += 1
		var uid := FileAccess.get_file_as_string(path + ".uid").strip_edges()
		_expect(failures, uid.begins_with("uid://") and uid.length() > 8, "%s.uid says \"%s\"" % [path.trim_prefix("res://"), uid])
		if seen.has(uid):
			failures.append("%s and %s share %s" % [path.trim_prefix("res://"), String(seen[uid]).trim_prefix("res://"), uid])
		seen[uid] = path
	_note("%d scripts under steps/ and tools/ have a .uid file, none shares it with another%s" % [scripts, "; without one in tools/ (not a step): %s" % [tools_without] if not tools_without.is_empty() else ""])
	var tutorial := _previous_project()
	var original := tutorial.path_join("steps/" + PREVIOUS_FINAL_STEP)
	if tutorial.is_empty() or not DirAccess.dir_exists_absolute(original):
		_skip("uid files: step_00_start has tutorial 16's", "tutorial 16 is not next to this project (no ../%s, and no --previous=<its project folder>)" % PREVIOUS_FOLDER, false)
		return failures
	var same := 0
	for file in DirAccess.get_files_at(original):
		if file.ends_with(".uid"):
			same += 1
			_expect(failures, FileAccess.file_exists("res://steps/step_00_start/" + file) and FileAccess.get_file_as_string(original.path_join(file)) == FileAccess.get_file_as_string("res://steps/step_00_start/" + file), "step_00_start/%s is not tutorial 16's .uid file" % file)
	_expect(failures, same > 20, "found only %d .uid files in the last step of tutorial 16" % same)
	_note("%d .uid files of step_00_start are the ones of tutorial 16's last step" % same)
	return failures

## The project folder of tutorial 16: the folder `--previous=` names, else the one next to this project. Empty if there is none.
func _previous_project() -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--previous="):
			var given := argument.trim_prefix("--previous=")
			return given if DirAccess.dir_exists_absolute(given) else ""
	var folder := ProjectSettings.globalize_path("res://").path_join("../" + PREVIOUS_FOLDER).simplify_path()
	return folder if DirAccess.dir_exists_absolute(folder) else ""

## Step 0 is the last step of tutorial 16, copied. When that tutorial is not next to this project the test skips.
func test_step_zero_is_previous_project() -> Array[String]:
	var failures: Array[String] = []
	var tutorial := _previous_project()
	var original := tutorial.path_join("steps/" + PREVIOUS_FINAL_STEP)
	if tutorial.is_empty() or not DirAccess.dir_exists_absolute(original):
		_skip("step_00_start equals the last step of tutorial 16", "tutorial 16 is not next to this project (no ../%s, and no --previous=<its project folder>)" % PREVIOUS_FOLDER)
		return failures
	var original_files: Array[String] = []
	for file in DirAccess.get_files_at(original):
		if not file.ends_with(".uid"):
			original_files.append(file)
	for folder: String in ["props", "items", "paintings"]:
		for file in DirAccess.get_files_at(original.path_join(folder)):
			if not file.ends_with(".uid") and not file.ends_with(".import"):
				original_files.append(folder + "/" + file)
	_expect(failures, original_files.size() > 40, "found only %d files in the last step of tutorial 16" % original_files.size())
	for file in original_files:
		if not FileAccess.file_exists("res://steps/step_00_start/" + file):
			failures.append("step_00_start has no %s" % file)
			continue
		var theirs := FileAccess.get_md5(original.path_join(file)) if file.ends_with(".png") else _without_project_names(FileAccess.get_file_as_string(original.path_join(file)))
		var ours := FileAccess.get_md5("res://steps/step_00_start/" + file) if file.ends_with(".png") else _without_project_names(FileAccess.get_file_as_string("res://steps/step_00_start/" + file))
		_expect(failures, theirs == ours, "%s differs from the last step of tutorial 16" % file)
	_expect(failures, original_files.size() == _step_files("step_00_start").size(), "step_00_start has %d files, the last step of tutorial 16 has %d" % [_step_files("step_00_start").size(), original_files.size()])
	_note("%d files of %s/steps/%s compared with step_00_start (compared at %s)" % [original_files.size(), PREVIOUS_FOLDER, PREVIOUS_FINAL_STEP, tutorial])
	return failures

## The files of tutorial 16 point at one of its step folders, the copies here at the start folder; the usage comments name a
## project folder (test_steps_name_this_project checks that it is this one).
func _without_step_names(text: String) -> String:
	return RegEx.create_from_string("step_\\d\\d_[a-z_]+").sub(text, "STEP", true)

func _without_project_names(text: String) -> String:
	return _without_step_names(text).replace("godot/" + PREVIOUS_FOLDER, "godot/PROJECT").replace("godot/" + THIS_FOLDER, "godot/PROJECT")

## The usage comments of the scripts (`godot --headless --path godot/<project> -s res://steps/<step>/check_echo.gd`) name this
## project: a step copied from tutorial 16 that still says `godot/16-dark-rooms` sends the viewer to a folder
## where the step does not exist.
func test_steps_name_this_project() -> Array[String]:
	var failures: Array[String] = []
	var stale: Array[String] = []
	var named := 0
	for path in _files_in("res://steps", ".gd") + _files_in("res://steps", ".tscn") + _files_in("res://steps", ".tres"):
		var text := FileAccess.get_file_as_string(path)
		if text.contains("godot/" + THIS_FOLDER):
			named += 1
		if text.contains(PREVIOUS_FOLDER) or text.contains("phaix-godot-16"):
			stale.append(path.trim_prefix("res://steps/"))
	_expect(failures, stale.is_empty(), "%d files under steps/ name %s, this project is %s: %s" % [stale.size(), PREVIOUS_FOLDER, THIS_FOLDER, stale.slice(0, 5)])
	_expect(failures, named >= 20, "only %d files under steps/ name godot/%s in a usage comment" % [named, THIS_FOLDER])
	_note("%d files under steps/ name godot/%s in a usage comment, %d name %s" % [named, THIS_FOLDER, stale.size(), PREVIOUS_FOLDER])
	return failures

## Everything that is not a step is tutorial 16's too: the buses, the figure, the sounds, the materials, and project.godot with
## exactly these differences: its name, its main scene and its user dir.
func test_root_is_previous_project() -> Array[String]:
	var failures: Array[String] = []
	var tutorial := _previous_project()
	if tutorial.is_empty():
		_skip("the root of the project equals the root of tutorial 16", "tutorial 16 is not next to this project (no ../%s, and no --previous=<its project folder>)" % PREVIOUS_FOLDER)
		return failures
	var skipped_lines := ["config/name=", "run/main_scene=", "config/custom_user_dir_name="]
	var theirs_text := FileAccess.get_file_as_string(tutorial.path_join("project.godot"))
	var ours_text := FileAccess.get_file_as_string("res://project.godot")
	for prefix: String in skipped_lines:
		_expect(failures, _count_lines(theirs_text, prefix) == 1 and _count_lines(ours_text, prefix) == 1, "%s is not in both project files exactly once" % prefix)
	for action: String in NEW_ACTIONS:
		_expect(failures, ours_text.count("\n%s={" % action) == 1 and not theirs_text.contains("\n%s={" % action), "project.godot has the %s action %d times, tutorial 16's has it %d times" % [action, ours_text.count("\n%s={" % action), theirs_text.count("\n%s={" % action)])
	_expect(failures, ours_text.count("\nhide={") == 1 and theirs_text.count("\nhide={") == 1, "the hide action is not in both project files exactly once")
	_expect(failures, ours_text.count("\nrevive={") == 1 and theirs_text.count("\nrevive={") == 1 and ours_text.count("\nui_accept={") == 1 and theirs_text.count("\nui_accept={") == 1, "revive and ui_accept are not in both project files exactly once")
	var theirs := _without_lines(theirs_text, skipped_lines)
	var ours_without := ours_text
	for action: String in NEW_ACTIONS:
		ours_without = _without_action(ours_without, action)
	var ours := _without_lines(ours_without, skipped_lines)
	_expect(failures, theirs.length() > 1000 and theirs == ours, "project.godot differs from tutorial 16's besides its name, its main scene and its user dir")
	_expect(failures, ours_text.contains("config/name=\"Phaix Godot 17 - The Overload\"") and ours_text.contains("run/main_scene=\"res://steps/%s/main.tscn\"" % FINAL_STEP) and ours_text.contains("config/custom_user_dir_name=\"phaix-godot-17\""), "the name, the main scene or the user dir of project.godot is not this tutorial's")
	var compared := 1
	for file: String in ["default_bus_layout.tres"]:
		_expect(failures, FileAccess.file_exists(tutorial.path_join(file)) and FileAccess.get_sha256(tutorial.path_join(file)) == FileAccess.get_sha256("res://" + file), "%s differs from tutorial 16's" % file)
		compared += 1
	for folder: String in ["character", "sounds", "materials"]:
		var theirs_files := _files_below(tutorial.path_join(folder), folder)
		var ours_files := _files_below(ProjectSettings.globalize_path("res://" + folder), folder)
		if folder == "sounds": # the Overload's three sounds are this tutorial's own, and CREDITS.md names them
			for path: String in OVERLOAD_SOUNDS.values():
				_expect(failures, ours_files.has(path.trim_prefix("res://")) and not theirs_files.has(path.trim_prefix("res://")), "%s is not this tutorial's own sound" % path)
			ours_files = ours_files.filter(func(file: String) -> bool: return not OVERLOAD_SOUNDS.values().has("res://" + file))
		_expect(failures, theirs_files.size() > 5 and theirs_files == ours_files, "%s/ holds %d files, tutorial 16's holds %d (or other names)" % [folder, ours_files.size(), theirs_files.size()])
		for file in theirs_files:
			if file == "sounds/CREDITS.md": # it names the Overload's three sounds too: tutorial 16's rows stand in it unchanged
				var credits := _credits_add_only_the_overload(tutorial.path_join(file))
				_expect(failures, credits.is_empty(), credits)
			elif FileAccess.file_exists("res://" + file):
				_expect(failures, FileAccess.get_sha256(tutorial.path_join(file)) == FileAccess.get_sha256("res://" + file), "%s differs from tutorial 16's" % file)
				compared += 1
	_note("project.godot (name, main scene and user dir are the three differences), the bus layout and %d more files compared byte for byte; sounds/CREDITS.md holds tutorial 16's rows and one more row for each of the Overload's %d sounds" % [compared - 2, OVERLOAD_SOUNDS.size()])
	return failures

## sounds/CREDITS.md of this tutorial against tutorial 16's: every table row of 16's stands in it unchanged, and the only rows it adds are one for each
## of the Overload's sounds, starting with its file name. An empty string when that holds, else what does not.
func _credits_add_only_the_overload(theirs_path: String) -> String:
	var rows := func(text: String) -> Array[String]:
		var found: Array[String] = []
		for line in text.split("\n"):
			if line.begins_with("|"):
				found.append(line)
		return found
	var theirs: Array[String] = rows.call(FileAccess.get_file_as_string(theirs_path))
	var ours: Array[String] = rows.call(FileAccess.get_file_as_string("res://sounds/CREDITS.md"))
	if theirs.size() < 7:
		return "tutorial 16's sounds/CREDITS.md has only %d table rows" % theirs.size()
	for row in theirs:
		if not ours.has(row):
			return "sounds/CREDITS.md lost tutorial 16's row %s" % row
	var added := ours.filter(func(row: String) -> bool: return not theirs.has(row))
	if added.size() != OVERLOAD_SOUNDS.size():
		return "sounds/CREDITS.md adds %d rows to tutorial 16's, not one for each of the %d Overload sounds: %s" % [added.size(), OVERLOAD_SOUNDS.size(), added]
	for path: String in OVERLOAD_SOUNDS.values():
		var mine := added.filter(func(row: String) -> bool: return row.begins_with("| `%s` |" % path.get_file()))
		if mine.size() != 1:
			return "sounds/CREDITS.md has %d rows for %s" % [mine.size(), path.get_file()]
	return ""

func _count_lines(text: String, prefix: String) -> int:
	var count := 0
	for line in text.split("\n"):
		if line.begins_with(prefix):
			count += 1
	return count

func _without_lines(text: String, prefixes: Array) -> String:
	var kept: Array[String] = []
	for line in text.split("\n"):
		var skip := false
		for prefix: String in prefixes:
			skip = skip or line.begins_with(prefix)
		if not skip:
			kept.append(line)
	return "\n".join(kept)

## A project.godot without one action: from the line "<action>={" to the closing brace.
func _without_action(text: String, action: String) -> String:
	var start := text.find("\n%s={" % action)
	if start < 0:
		return text
	var end := text.find("\n}", start)
	return text.substr(0, start) + text.substr(end + 2)

## The files below a folder as "folder/sub/file" paths, sorted; .import and .uid files (the editor writes them) do not count.
func _files_below(absolute: String, relative: String) -> Array[String]:
	var found: Array[String] = []
	var dir := DirAccess.open(absolute)
	if dir == null:
		return found
	for sub in dir.get_directories():
		found.append_array(_files_below(absolute.path_join(sub), relative.path_join(sub)))
	for file in dir.get_files():
		if not file.ends_with(".import") and not file.ends_with(".uid"):
			found.append(relative.path_join(file))
	found.sort()
	return found

func test_project_settings() -> Array[String]:
	var failures: Array[String] = []
	for action in ACTIONS:
		_expect(failures, ProjectSettings.has_setting("input/" + action), "no %s action" % action)
	_expect(failures, ProjectSettings.get_setting("physics/3d/physics_engine") == "Jolt Physics", "the physics engine is not Jolt")
	_expect(failures, _physical_keys("toggle_gizmos") == ["F3"], "toggle_gizmos is %s, expected F3" % [_physical_keys("toggle_gizmos")])
	_expect(failures, _physical_keys("toggle_watch") == ["F4"], "toggle_watch is %s, expected F4" % [_physical_keys("toggle_watch")])
	_expect(failures, _physical_keys("open_settings") == ["O"], "open_settings has the keys %s, expected O" % [_physical_keys("open_settings")])
	_expect(failures, _physical_keys("revive") == ["E"], "revive has the keys %s, expected E" % [_physical_keys("revive")])
	_expect(failures, InputMap.action_get_events("revive").size() == 1, "revive has %d events, expected the one key" % InputMap.action_get_events("revive").size())
	_expect(failures, _physical_keys("hide") == ["E"], "hide has the keys %s, expected E: the same key as revive, one acts while the player is alive and the other while it is dead" % [_physical_keys("hide")])
	_expect(failures, InputMap.action_get_events("hide").size() == 1, "hide has %d events, expected the one key" % InputMap.action_get_events("hide").size())
	_expect(failures, _physical_keys("search") == ["F"] and InputMap.action_get_events("search").size() == 1, "search has the keys %s, expected F" % [_physical_keys("search")])
	for i in range(1, 6):
		_expect(failures, _physical_keys("slot_%d" % i) == [str(i)] and InputMap.action_get_events("slot_%d" % i).size() == 1, "slot_%d has the keys %s, expected %d" % [i, _physical_keys("slot_%d" % i), i])
	_expect(failures, ProjectSettings.get_setting("layer_names/3d_render/layer_3") == "Body", "render layer 3 is not named Body")
	_expect(failures, ProjectSettings.get_setting("layer_names/3d_physics/layer_1") == "world" and ProjectSettings.get_setting("layer_names/3d_physics/layer_2") == "player", "physics layers 1 and 2 are not named world and player: the hazards' mask of layer 2 is the player's layer")
	_expect(failures, ProjectSettings.get_setting("application/run/main_scene") == "res://steps/%s/main.tscn" % FINAL_STEP, "the main scene is not the final step")
	_expect(failures, ProjectSettings.get_setting("application/config/name") == "Phaix Godot 17 - The Overload", "the project is named '%s'" % ProjectSettings.get_setting("application/config/name"))
	_expect(failures, ProjectSettings.get_setting("application/config/custom_user_dir_name") == "phaix-godot-17", "the user dir is '%s'" % ProjectSettings.get_setting("application/config/custom_user_dir_name"))
	return failures

## The text on the screen: every step says what step 0 says, and no step adds a label. The Input Map is tutorial 16's.
func test_hud_and_input_map() -> Array[String]:
	var failures: Array[String] = []
	var reference := _hud_texts(STEPS[0])
	var hint := reference.get("Stats/DebugHint", "") as String
	_expect(failures, hint == "F3  gizmos      F4  watch it plan", "step 0 says '%s' as its debug hint" % hint)
	_expect(failures, reference.get("Stats/SettingsHint") == "O  settings", "step 0 says '%s' as its settings hint" % reference.get("Stats/SettingsHint"))
	_expect(failures, reference.size() >= 10, "found only %d labels in the HUD of step 0" % reference.size())
	for step in STEPS:
		var texts := _hud_texts(step)
		for label_path: String in reference:
			_expect(failures, texts.get(label_path) == reference[label_path], "%s: %s says '%s' in the HUD scene, step 0 says '%s'" % [step, label_path, texts.get(label_path), reference[label_path]])
		var extra := {}
		for label_path: String in texts:
			if not reference.has(label_path):
				extra[label_path] = texts[label_path]
		_expect(failures, extra == HUD_EXTRA[step], "%s: the HUD scene has the extra labels %s, expected %s" % [step, extra, HUD_EXTRA[step]])
		var main := await _load_step(step, false)
		await _wait_physics(5)
		var label := main.get_node_or_null("HUD/Stats/DebugHint") as Label
		_expect(failures, label != null and label.text == hint, "%s: the hint on the screen says '%s', step 0 says '%s'" % [step, label.text if label != null else "no label", hint])
		var health_label := main.get_node_or_null("HUD/Stats/HealthLabel") as Label
		_expect(failures, health_label != null and health_label.text == "Health 100", "%s: the health line on the screen says '%s'" % [step, health_label.text if health_label != null else "(none)"])
		var hide_label := main.get_node_or_null("HUD/HideHint") as Label
		_expect(failures, hide_label != null and hide_label.text == "E  hide" and not hide_label.visible, "%s: the hide hint on the screen says '%s', visible %s: expected hidden until a closet is near" % [step, hide_label.text if hide_label != null else "(none)", hide_label.visible if hide_label != null else false])
		var search_label := main.get_node_or_null("HUD/SearchHint") as Label
		var coins_label := main.get_node_or_null("HUD/Stats/CoinsLabel") as Label
		_expect(failures, LOOT_STEPS.has(step) == (search_label != null and coins_label != null) and (search_label == null or (search_label.text == "F  search" and not search_label.visible and coins_label.text == "Coins 0")), "%s: the search hint is %s and the coins line says '%s'" % [step, "(none)" if search_label == null else "'%s' (visible %s)" % [search_label.text, search_label.visible], coins_label.text if coins_label != null else "(none)"])
		await _unload(main)
	_note("%d labels in the HUD of every step (health line, boost line and death screen included); no step adds one" % reference.size())
	var tutorial := _previous_project()
	if tutorial.is_empty():
		_skip("hud: the Input Map is the one of tutorial 16", "tutorial 16 is not next to this project (no ../%s, and no --previous=<its project folder>)" % PREVIOUS_FOLDER, false)
		return failures
	var theirs := _input_section(tutorial.path_join("project.godot"))
	var ours := _input_section(ProjectSettings.globalize_path("res://project.godot"))
	for action: String in NEW_ACTIONS:
		ours = _without_action(ours, action)
	_expect(failures, theirs.length() > 1000, "found no [input] section in the project.godot of tutorial 16")
	_expect(failures, theirs == ours, "the [input] section of project.godot is not the one of tutorial 16")
	return failures

## The text of every label of a step's HUD scene, by its path below the HUD.
func _hud_texts(step: String) -> Dictionary:
	var texts := {}
	var main := (load("res://steps/%s/main.tscn" % step) as PackedScene).instantiate()
	var hud := main.get_node("HUD")
	for label: Node in hud.find_children("*", "Label", true, false):
		texts[str(hud.get_path_to(label))] = (label as Label).text
	main.free()
	return texts

## Everything from the line "[input]" to the end of a project.godot.
func _input_section(path: String) -> String:
	var text := FileAccess.get_file_as_string(path)
	var start := text.find("\n[input]")
	return text.substr(start) if start >= 0 else ""

## The README is the public text of the episode: its credits name the folders that stand in the project (the figure, the
## sounds, with the files that carry the licences), every step folder is named, and every project path it names in backticks exists.
## In the public repo the README is the short one for viewers ("Project files for tutorial NN ...": the steps, the tests command,
## the credits of the licences), so it is checked for what it says; the project's own long README has the full list.
func test_readme_matches_folders() -> Array[String]:
	var failures: Array[String] = []
	var readme := FileAccess.get_file_as_string("res://README.md")
	var viewers := readme.contains("Project files for tutorial")
	_expect(failures, readme.length() > (1000 if viewers else 2000), "README.md is missing or has only %d characters" % readme.length())
	var musts: Array[String] = ["Animated Characters Protagonists", "character/License.txt", "RPG Audio", "Impact Sounds", "Foley Sounds", "sounds/CREDITS.md", "Kenney", "CC0", "run_tests.gd"]
	if not viewers:
		musts.append_array(["`character/`", "`sounds/`", "--only=", "search", "vitamins", "lockpick", "Skitter", "flashlight", "painting", "room_chain.gd", "DARK_CHANCE", "lamp.gd", "fixture_off.tres", "flame.gd", "lighter.gd", "snapper.gd", "overload.gd", "overload.tscn", "OVERLOAD_CHANCE", "WARN_TIME", "health.gd"])
	for must: String in musts:
		_expect(failures, readme.contains(must), "README.md does not say \"%s\"" % must)
	if not viewers:
		for step in STEPS:
			_expect(failures, readme.contains("`%s`" % step), "README.md does not name the step folder `%s`" % step)
	for forbidden: String in ["Blender", "kit_", "capture.gd", "capture.tscn", "check_coverage", "make_materials", "tools/variants"]:
		_expect(failures, not readme.contains(forbidden), "README.md still says \"%s\"" % forbidden)
	_expect(failures, FileAccess.get_file_as_string("res://character/License.txt").contains("CC0") and FileAccess.get_file_as_string("res://sounds/CREDITS.md").contains("CC0"), "character/License.txt or sounds/CREDITS.md does not say CC0")
	var named := RegEx.create_from_string("`((?:tools|tests|steps|materials|sounds|character)/[A-Za-z0-9_./-]*)`")
	var checked := 0
	var seen: Array[String] = []
	for found in named.search_all(readme):
		var path := found.get_string(1)
		if seen.has(path) or path.contains("NN_") or path.contains("<"):
			continue
		seen.append(path)
		checked += 1
		_expect(failures, FileAccess.file_exists("res://" + path) or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://" + path)), "README.md names `%s`, which does not exist" % path)
	_expect(failures, checked >= (4 if viewers else 12), "README.md names only %d project paths" % checked)
	_note("%d paths named in the README exist" % checked)
	return failures

#endregion

#region Chains (pure data, no scene)

## A chain of any step's script.
func _new_chain(chain_script: GDScript, chain_seed: int, goal_room: int, chance := 0.0) -> RefCounted:
	return chain_script.new(chain_seed, goal_room, chance)

## The room_chain.gd of a step.
func _chain_script(step: String) -> GDScript:
	return load("res://steps/%s/room_chain.gd" % step) as GDScript

## What the chain's Type enum calls the goal room.
func _goal_type(chain_script: GDScript) -> int:
	return (chain_script.get_script_constant_map()["Type"] as Dictionary)["GOAL"]

func _same_plans(a: Array, b: Array, with_props := true) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if not _same_plan(a[i], b[i], with_props):
			return false
	return true

## One plan against another: the room, its lock, its lamp and its gallery, and with_props also its props.
func _same_plan(a: Object, b: Object, with_props := true) -> bool:
	if a.index != b.index or a.type != b.type or a.transform != b.transform or a.bounds != b.bounds:
		return false
	if with_props and a.props != b.props:
		return false
	if a.gallery != b.gallery or a.hooks != b.hooks or a.outlines != b.outlines or a.paintings != b.paintings:
		return false
	return a.locked == b.locked and a.key_spot == b.key_spot and a.props.size() == b.props.size() and a.lamp == b.lamp and a.dark == b.dark

## All plans of a chain up to and including its goal room (at most `limit` plans).
func _plans_to_goal(chain_script: GDScript, chain_seed: int, goal_room: int, chance := 0.4, limit := 400) -> RefCounted:
	var chain := _new_chain(chain_script, chain_seed, goal_room, chance)
	while chain.plans.size() < limit:
		var plan: Object = chain.next_plan()
		if plan.type == _goal_type(chain_script):
			break
	return chain

## The plans of the run of a seed in a step, to the goal room (lock chance 0.4, the level's default). Made once, then kept.
func _run_plans(step: String, chain_seed: int) -> Array:
	var key := "%s:%d" % [step, chain_seed]
	if not _plans_cache.has(key):
		_plans_cache[key] = _plans_to_goal(_chain_script(step), chain_seed, GOAL_ROOM).plans
	return _plans_cache[key]

## The prop sets of a step, in the order of the room types.
func _prop_sets(step: String) -> Array:
	return _chain_script(step).get_script_constant_map()["PROP_SETS"]

## The hazards a room's plan puts down: x Live Wires, y Broken Glass.
func _hazards_in(plan: Object, prop_sets: Array) -> Vector2i:
	var wires := 0
	var glass := 0
	for prop: int in plan.props:
		if prop == Chain.NO_PROP:
			continue
		var file := ((prop_sets[plan.type].scenes[prop]) as PackedScene).resource_path.get_file()
		wires += 1 if file == "live_wire.tscn" else 0
		glass += 1 if file == "broken_glass.tscn" else 0
	return Vector2i(wires, glass)

## Every step plans the rooms, locks, keys, lamps, galleries and props of step 0 for every seed: the dark rooms are decided on a stream of
## their own, the lighter and the Snapper never touch the generator, and the prop sets are tutorial 13's in every step. Steps 1 to 3 plan the
## same dark rooms.
func test_steps_plan_the_same() -> Array[String]:
	var failures: Array[String] = []
	var rooms := 0
	for chain_seed in range(1, PLAN_SEEDS + 1):
		if chain_seed % 20 == 0:
			await process_frame
		var base: Array = _run_plans(STEPS[0], chain_seed)
		rooms += base.size()
		for i in range(1, STEPS.size()):
			_expect(failures, _same_plans(base, _run_plans(STEPS[i], chain_seed)), "seed %d: %s plans other rooms, locks, keys, lamps, galleries, props or dark rooms than %s" % [chain_seed, STEPS[i], STEPS[0]])
		if failures.size() > 8:
			return failures
	_note("%d seeds, %d plans each step: the types, places, locks, keys, lamp tints, galleries, props and dark rooms of all %d steps are tutorial 16's" % [PLAN_SEEDS, rooms, STEPS.size()])
	return failures

#endregion

#region Walking the real player

## Runs tick once per physics tick until it returns true. (With Engine.time_scale above 1
## several ticks happen per frame, and `await physics_frame` would only see one of them.)
func _drive(tick: Callable) -> void:
	var driver := Driver.new()
	driver.process_priority = -100
	driver.tick = tick
	root.add_child(driver)
	await driver.finished
	root.remove_child(driver)
	driver.queue_free()

## This many physics ticks, at any speed.
func _ticks(count: int) -> void:
	var state := {"left": count}
	await _drive(func() -> bool:
		state["left"] -= 1
		return state["left"] <= 0)

## Physics ticks until the condition holds (checked before the player's own tick), at most `budget`. Returns whether it held.
func _until(condition: Callable, budget: int) -> bool:
	var state := {"left": budget, "met": false}
	await _drive(func() -> bool:
		state["met"] = condition.call()
		state["left"] -= 1
		return state["met"] or state["left"] <= 0)
	return state["met"]

## Walks until the player is in room `goal`. dawdle: ticks of standing still at the start and at every new door.
func _walk(level: Node3D, pilot: RefCounted, goal: int, dawdle: int, on_tick: Callable) -> bool:
	var state := {"budget": 1500 * goal, "wait": dawdle, "target": pilot.door_index}
	await _drive(func() -> bool:
		if state["wait"] > 0:
			state["wait"] -= 1
		else:
			pilot.physics_step()
			if pilot.door_index != state["target"]:
				state["target"] = pilot.door_index
				state["wait"] = dawdle
				pilot.release()
		if on_tick.is_valid():
			on_tick.call()
		state["budget"] -= 1
		return level.current >= goal or level.state == STATE_DEAD or state["budget"] <= 0)
	pilot.release()
	return level.current >= goal

## Walks until the run is finished (the player stands on the goal pad), the player is dead or the budget of ticks is gone.
func _walk_to_finish(level: Node3D, pilot: RefCounted, budget: int, on_tick: Callable) -> bool:
	var state := {"budget": budget}
	await _drive(func() -> bool:
		pilot.physics_step()
		if on_tick.is_valid():
			on_tick.call()
		state["budget"] -= 1
		return level.state == STATE_FINISHED or level.state == STATE_DEAD or state["budget"] <= 0)
	pilot.release()
	return level.state == STATE_FINISHED

#endregion

#region Health, carried from tutorial 11 (step 1 of this tutorial adds heal())

## The health node alone, as a viewer builds it: a Node with the script. The signals are written down in the order they come.
func test_health_node(step: String) -> Array[String]:
	var failures: Array[String] = []
	var health := (load("res://steps/%s/health.gd" % step) as GDScript).new() as Node
	var events: Array[String] = []
	health.connect("changed", func(value: int) -> void: events.append("changed %d" % value))
	health.connect("died", func(cause: String) -> void: events.append("died %s" % cause))
	_expect(failures, health.max_health == 100, "max_health is %d, expected 100" % health.max_health)
	var exported := false
	for property: Dictionary in health.get_property_list():
		exported = exported or (property["name"] == "max_health" and (int(property["usage"]) & PROPERTY_USAGE_EDITOR) != 0)
	_expect(failures, exported, "max_health is not an export: the inspector cannot change it")
	root.add_child(health) # _ready: the node starts full
	_expect(failures, health.health == 100 and not health.dead and events == ["changed 100"], "after _ready: health %d, dead %s, events %s; expected full health and one changed(100)" % [health.health, health.dead, events])
	events.clear()
	health.hurt(30, "Spike")
	_expect(failures, health.health == 70 and not health.dead and events == ["changed 70"], "hurt(30): health %d, dead %s, events %s" % [health.health, health.dead, events])
	events.clear()
	health.hurt(0, "Nothing")
	health.hurt(-25, "Healing")
	_expect(failures, health.health == 70 and events.is_empty(), "a hit of 0 or less changed something: health %d, events %s" % [health.health, events])
	health.hurt(20, "Spike")
	health.hurt(20, "Spike")
	_expect(failures, health.health == 30 and events == ["changed 50", "changed 30"], "two hits of 20: health %d, events %s; changed must come after every hit" % [health.health, events])
	events.clear()
	health.hurt(500, "Crush")
	_expect(failures, health.health == 0 and health.dead and events == ["changed 0", "died Crush"], "hurt(500): health %d, dead %s, events %s; expected 0 (never below), changed(0), then died(Crush)" % [health.health, health.dead, events])
	events.clear()
	health.hurt(10, "After")
	health.hurt(1, "After")
	_expect(failures, health.health == 0 and events.is_empty(), "a dead body took another hit: health %d, events %s" % [health.health, events])
	health.reset()
	_expect(failures, health.health == 100 and not health.dead and events == ["changed 100"], "reset(): health %d, dead %s, events %s; expected full, alive, one changed(100)" % [health.health, health.dead, events])
	events.clear()
	health.hurt(60, "First")
	health.hurt(60, "Last")
	health.hurt(60, "Never")
	var died := events.filter(func(event: String) -> bool: return event.begins_with("died"))
	_expect(failures, events == ["changed 40", "changed 0", "died Last"] and died.size() == 1, "two hits of 60 and one more: events %s; expected died exactly once, with the cause of the hit that reached 0" % [events])
	events.clear()
	health.reset()
	events.clear()
	health.hurt(100, "Exactly")
	_expect(failures, health.health == 0 and health.dead and events == ["changed 0", "died Exactly"], "a hit of exactly the health: health %d, events %s" % [health.health, events])
	health.max_health = 50
	health.reset()
	_expect(failures, health.health == 50, "reset() with max_health 50 gave %d" % health.health)
	events.clear()
	for hit in 5:
		health.hurt(10, "Tick")
	_expect(failures, events == ["changed 40", "changed 30", "changed 20", "changed 10", "changed 0", "died Tick"], "five hits of 10 from 50: events %s" % [events])
	_note("max_health 100 (an export); hurt(30) 100 -> 70; hurt(0) and hurt(-25) do nothing; hurt(500) -> 0 with changed(0) then died once; a dead node takes no hit; reset() -> 100; two hits of 60 -> died once with the cause of the second")
	root.remove_child(health)
	health.free()
	return failures

## The node in the player scene, the level that keeps it, the HUD that shows it, and start() that fills it.
func test_health_in_the_scene(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": 42})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var healths := player.get_children().filter(func(child: Node) -> bool: return child.name == &"Health")
	_expect(failures, healths.size() == 1, "the player has %d children named Health, expected one" % healths.size())
	var health: Node = player.get_node_or_null("Health")
	_expect(failures, health != null and (health.get_script() as Script).resource_path == "res://steps/%s/health.gd" % step and health.get_class() == "Node", "the Health child is %s" % [health])
	_expect(failures, level.health == health, "the level keeps another health than the player's")
	_expect(failures, player.collision_layer == 2, "the player is on layer %d: the hazards look for layer 2" % player.collision_layer)
	var label := main.get_node("HUD/Stats/HealthLabel") as Label
	_expect(failures, label.text == "Health 100" and health.health == 100, "the HUD says '%s' for %d health at the start" % [label.text, health.health])
	health.hurt(25, "Test")
	_expect(failures, label.text == "Health 75", "after a hit of 25 the HUD says '%s'" % label.text)
	health.hurt(15, "Test")
	_expect(failures, label.text == "Health 60", "after a hit of 15 more the HUD says '%s'" % label.text)
	await _action("regenerate")
	_expect(failures, health.health == 100 and not health.dead and label.text == "Health 100", "R left %d health, dead %s, the HUD says '%s'" % [health.health, health.dead, label.text])
	var died_listeners := health.get_signal_connection_list("died").size()
	_expect(failures, died_listeners == 1, "%d listeners on died, expected the level's one" % died_listeners)
	_note("one Node child named Health on the player (layer %d), kept by the level, shown by the HUD (Health 100, 75, 60), refilled by R; %d listener(s) on died" % [player.collision_layer, died_listeners])
	await _unload(main)
	return failures

## The grace on its own, as health.gd has it: a Health in the tree (it counts down in its own _physics_process), protect(),
## then one hurt(1) a tick until one counts. The ticks are physics ticks at 60 a second: one second is 60 of them.
func test_health_grace() -> Array[String]:
	var failures: Array[String] = []
	var health := (load("res://steps/%s/health.gd" % FINAL_STEP) as GDScript).new() as Node
	root.add_child(health)
	await _ticks(1)
	_expect(failures, is_equal_approx(health.grace, 1.0) and health.safe_left == 0.0, "grace %.2f s, safe_left %.2f at the start; expected 1.0 and 0" % [health.grace, health.safe_left])
	health.hurt(10, "Test")
	_expect(failures, health.health == 90, "without protect() a hit counts at once: health %d, expected 90" % health.health)
	health.protect()
	health.hurt(50, "Test")
	_expect(failures, health.health == 90, "a hit right after protect() counted: health %d, expected 90" % health.health)
	var counted_at := -1
	for tick in 3 * Engine.physics_ticks_per_second:
		await _ticks(1)
		health.hurt(1, "Test")
		if health.health < 90:
			counted_at = tick + 1
			break
	var hz := Engine.physics_ticks_per_second
	_expect(failures, counted_at >= hz and counted_at <= hz + 1, "the first hit after protect() counted on tick %d, expected tick %d or %d (one second)" % [counted_at, hz, hz + 1])
	_expect(failures, health.health == 89 and not health.dead, "after the grace one hit of 1 counted: health %d, expected 89" % health.health)
	health.protect()
	health.hurt(1000, "Test")
	_expect(failures, health.health == 89 and not health.dead, "a deadly hit inside the grace counted: health %d, dead %s" % [health.health, health.dead])
	_note("protect(): hits on ticks 1 to %d did not count, the hit on tick %d (%.3f s) did; a deadly hit inside the grace does nothing" % [counted_at - 1, counted_at, float(counted_at) / hz])
	root.remove_child(health)
	health.free()
	return failures

func _code_lines(path: String) -> Array[String]:
	var lines: Array[String] = []
	for line in FileAccess.get_file_as_string(path).split("\n"):
		var code := line.split("##")[0].strip_edges()
		if not code.is_empty() and not code.begins_with("#"):
			lines.append(code)
	return lines

#endregion

#region Hazards, carried from tutorial 11 (the Live Wire and the Broken Glass are in every step)

func _prop_scene_file(step: String, set_name: String) -> Array[String]:
	var set_data := load("res://steps/%s/props/%s_set.tres" % [step, set_name]) as Resource
	var files: Array[String] = []
	for scene: PackedScene in set_data.scenes:
		files.append(scene.resource_path.get_file())
	return files

## The scenes of the hazards: an Area3D with the step's hazard script, a box and a Timer, a mask of layer 2 and nothing else.
func test_hazard_scenes(step: String) -> Array[String]:
	var failures: Array[String] = []
	var specs := {"live_wire": {cause = "Live Wire", damage = 25}, "broken_glass": {cause = "Broken Glass", damage = 10}}
	for hazard_name: String in specs:
		if not FileAccess.file_exists("res://steps/%s/props/%s.tscn" % [step, hazard_name]):
			_expect(failures, false, "%s has no props/%s.tscn" % [step, hazard_name])
			continue
		var wire := (load("res://steps/%s/props/%s.tscn" % [step, hazard_name]) as PackedScene).instantiate() as Area3D
		var spec: Dictionary = specs[hazard_name]
		_expect(failures, (wire.get_script() as Script).resource_path == "res://steps/%s/hazard.gd" % step, "%s: the hazard's script is %s: a new hazard needs no new code" % [hazard_name, (wire.get_script() as Script).resource_path])
		_expect(failures, wire.cause == spec.cause and wire.damage == spec.damage and is_equal_approx(wire.interval, 0.5), "%s: cause '%s', damage %d, interval %s; expected '%s', %d, 0.5" % [hazard_name, wire.cause, wire.damage, wire.interval, spec.cause, spec.damage])
		_expect(failures, wire.collision_layer == 0 and wire.collision_mask == 2 and wire.get_collision_mask_value(2) and not wire.get_collision_mask_value(1), "%s: layer %d, mask %d; expected layer 0 and a mask of layer 2 only" % [hazard_name, wire.collision_layer, wire.collision_mask])
		var shapes := wire.find_children("*", "CollisionShape3D", false, false)
		var timers := wire.find_children("*", "Timer", false, false)
		_expect(failures, shapes.size() == 1 and (shapes[0] as CollisionShape3D).shape is BoxShape3D, "%s: %d collision shapes, expected one box" % [hazard_name, shapes.size()])
		_expect(failures, timers.size() == 1 and timers[0].name == &"Timer", "%s: %d timers, expected one named Timer" % [hazard_name, timers.size()])
		var meshes := wire.find_children("*", "MeshInstance3D", false, false)
		_expect(failures, wire.get_child_count() == 2 + meshes.size() and meshes.size() >= 3, "%s: %d children, %d of them meshes: expected the box, the Timer and the pictures on top" % [hazard_name, wire.get_child_count(), meshes.size()])
		var timer := timers[0] as Timer
		_expect(failures, timer.process_callback == Timer.TIMER_PROCESS_PHYSICS, "%s: the Timer runs in %d (physics is %d)" % [hazard_name, timer.process_callback, Timer.TIMER_PROCESS_PHYSICS])
		_expect(failures, not timer.one_shot and not timer.autostart, "%s: the Timer is one shot %s or starts alone %s" % [hazard_name, timer.one_shot, timer.autostart])
		wire.interval = 0.2
		root.add_child(wire) # _ready copies the interval into the Timer's wait time
		await process_frame
		_expect(failures, is_equal_approx(timer.wait_time, 0.2) and timer.is_stopped() and wire.inside.is_empty(), "%s: wait time %s for an interval of 0.2, stopped %s, %d inside" % [hazard_name, timer.wait_time, timer.is_stopped(), wire.inside.size()])
		var box := (shapes[0] as CollisionShape3D)
		if hazard_name == "live_wire":
			_note("%s: Area3D with %s, layer %d, mask %d (layer 2 only), one BoxShape3D %s at %s, a Timer in the physics step (its wait time comes from the interval), %d pictures on top; Broken Glass is the same script with its own cause and 10" % [step, (wire.get_script() as Script).resource_path.get_file(), wire.collision_layer, wire.collision_mask, (box.shape as BoxShape3D).size, box.position, meshes.size()])
		root.remove_child(wire)
		wire.free()
	return failures

## A floor, the real player of the step on it and a hazard scene of the step 1.5 m ahead of the player, who looks along -z.
## The floor is layer 1 (the world), the player layer 2.
func _arena(step: String, hazard_scene: String, with_player := true) -> Dictionary:
	var arena := Node3D.new()
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(40.0, 1.0, 40.0)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	floor_body.position = Vector3(0.0, -0.5, 0.0)
	arena.add_child(floor_body)
	var wire := (load("res://steps/%s/props/%s.tscn" % [step, hazard_scene]) as PackedScene).instantiate() as Area3D
	wire.position = WIRE_AT
	arena.add_child(wire)
	var player: CharacterBody3D = null
	if with_player:
		player = (load("res://steps/%s/player.tscn" % step) as PackedScene).instantiate() as CharacterBody3D
		player.position = WIRE_START
		arena.add_child(player)
	root.add_child(arena)
	return {arena = arena, wire = wire, player = player}

## Writes down every change of a health: the physics frame, the health after it and where the body was; and every death.
func _record(health: Node) -> Dictionary:
	var rec := {hits = [] as Array[Vector2i], zs = [] as Array[float], died = [] as Array[String]}
	var body := health.get_parent() as Node3D
	health.connect("changed", func(value: int) -> void:
		(rec["hits"] as Array[Vector2i]).append(Vector2i(Engine.get_physics_frames(), value))
		(rec["zs"] as Array[float]).append(body.global_position.z))
	health.connect("died", func(cause: String) -> void: (rec["died"] as Array[String]).append(cause))
	return rec

## The real player walks 1.5 m into a hazard, stands in the middle of it until it is dead and then 2 s longer.
func _walk_in_and_stay(step: String, hazard_scene: String) -> Dictionary:
	_fast_forward(true)
	var arena := _arena(step, hazard_scene)
	var player: CharacterBody3D = arena.player
	var health: Node = player.get_node("Health")
	var rec := _record(health)
	await _ticks(10)
	var quiet: bool = (rec.hits as Array).is_empty() and health.health == 100
	Input.action_press("move_forward")
	await _until(func() -> bool: return player.global_position.z <= WIRE_MIDDLE_Z, 300)
	Input.action_release("move_forward")
	await _until(func() -> bool: return health.dead, 800)
	await _ticks(120)
	var result := {hits = rec.hits, zs = rec.zs, died = rec.died, quiet = quiet, health = health.health, stopped = player.global_position.z}
	_fast_forward(false)
	await _unload(arena.arena)
	return result

## The sentences about the Live Wire, with a real player in a small scene, in physics frames (60 a second): one hit the moment
## the body steps in, one more every half second while it stays, four hits from 100 reach 0 (1.5 s), no hit after death; stepping
## out stops the hits and stepping in again hits at once.
func test_live_wire_hits(step: String) -> Array[String]:
	var failures: Array[String] = []
	var live := await _walk_in_and_stay(step, "live_wire")
	var hits: Array = live.hits
	_expect(failures, live.quiet, "a hit came while the player stood 1.5 m from the wire")
	var values: Array[int] = []
	var frames: Array[int] = []
	for hit: Vector2i in hits:
		frames.append(hit.x)
		values.append(hit.y)
	_expect(failures, values == [75, 50, 25, 0], "the health after each hit is %s, expected [75, 50, 25, 0]: four hits of 25, and no hit after 0" % [values])
	_expect(failures, live.died == ["Live Wire"], "died went out %s, expected once with Live Wire" % [live.died])
	if frames.size() == 4:
		var gaps: Array[int] = []
		for i in range(1, frames.size()):
			gaps.append(frames[i] - frames[i - 1])
			_expect(failures, gaps[-1] >= HIT_INTERVAL_TICKS - 1 and gaps[-1] <= HIT_INTERVAL_TICKS + 1, "hits %d and %d are %d physics ticks apart, expected 30 (0.5 s)" % [i, i + 1, gaps[-1]])
		var span := frames[3] - frames[0]
		_expect(failures, span >= 3 * HIT_INTERVAL_TICKS - 3 and span <= 3 * HIT_INTERVAL_TICKS + 3, "the first hit to the fourth took %d ticks (%.2f s), expected about 90 (1.5 s)" % [span, span / 60.0])
		_expect(failures, absf(float(live.zs[0]) - (WIRE_AT.z + 0.4)) < 0.2, "the first hit came with the player at z %.2f; the capsule (radius 0.4) reaches the wire's edge (z %.1f) at %.2f" % [live.zs[0], WIRE_AT.z, WIRE_AT.z + 0.4])
		_note("%s: walking in, hits at physics ticks %s, the health after them %s: %s ticks apart (%.2f s each), %.2f s from the first hit to 0; the first hit with the player at z %.2f (the wire's edge is at %.1f, the capsule's radius 0.4)" % [step, frames.map(func(frame: int) -> int: return frame - frames[0]), values, gaps, gaps[0] / 60.0, (frames[3] - frames[0]) / 60.0, live.zs[0], WIRE_AT.z])
	_expect(failures, hits.size() == 4 and live.health == 0, "after 2 s more in the wire there were %d hits, the health is %d" % [hits.size(), live.health])
	_note("%s: standing dead in the wire for 2 s took no further hit (%d hits in all, health %d)" % [step, hits.size(), live.health])
	# Stepping out stops the hits, stepping in again hits at once.
	_fast_forward(true)
	var arena := _arena(step, "live_wire")
	var player: CharacterBody3D = arena.player
	var wire: Area3D = arena.wire
	var health: Node = player.get_node("Health")
	var rec := _record(health)
	await _ticks(10)
	Input.action_press("move_forward")
	await _until(func() -> bool: return player.global_position.z <= WIRE_MIDDLE_Z, 300)
	Input.action_release("move_forward")
	await _until(func() -> bool: return (rec.hits as Array).size() >= 2, 120)
	_expect(failures, health.health == 50 and wire.inside.size() == 1 and not wire.timer.is_stopped(), "two hits in: health %d, %d inside, timer stopped %s" % [health.health, wire.inside.size(), wire.timer.is_stopped()])
	Input.action_press("move_back")
	var left := await _until(func() -> bool: return wire.inside.is_empty(), 120)
	Input.action_release("move_back")
	await _ticks(2 * HIT_INTERVAL_TICKS + 15) # more than two intervals: a third hit would have come
	_expect(failures, left and health.health == 50 and (rec.hits as Array).size() == 2, "after stepping out: left %s, health %d, %d hits in all; expected 50 and two" % [left, health.health, (rec.hits as Array).size()])
	_expect(failures, wire.timer.is_stopped() and wire.inside.is_empty(), "after stepping out the Timer is stopped %s, %d still inside" % [wire.timer.is_stopped(), wire.inside.size()])
	Input.action_press("move_forward")
	await _until(func() -> bool: return not wire.inside.is_empty(), 120)
	Input.action_release("move_forward")
	_expect(failures, health.health == 25 and (rec.hits as Array).size() == 3 and not wire.timer.is_stopped(), "stepping in again: health %d, %d hits in all, Timer stopped %s; expected 25, three, running" % [health.health, (rec.hits as Array).size(), wire.timer.is_stopped()])
	_note("%s: two hits (50), then stepping out: no hit in %d ticks (%.1f s) and the Timer stopped; stepping in again hit at once (25) and the Timer runs" % [step, 2 * HIT_INTERVAL_TICKS + 15, (2 * HIT_INTERVAL_TICKS + 15) / 60.0])
	_fast_forward(false)
	await _unload(arena.arena)
	return failures

## What a hazard reports and what it hurts: bodies of its mask only, and of them only the ones with a child named Health.
func test_hazard_looks_only_for_health(step: String) -> Array[String]:
	var failures: Array[String] = []
	_fast_forward(true)
	var arena := _arena(step, "live_wire", false)
	var wire: Area3D = arena.wire
	var health_script := load("res://steps/%s/health.gd" % step) as GDScript
	var middle := Vector3(WIRE_AT.x, 0.3, WIRE_MIDDLE_Z)
	# The world: a wall on layer 1 right in the box, and the floor under it. Nothing of that is reported.
	var wall := StaticBody3D.new()
	var wall_shape := CollisionShape3D.new()
	var wall_box := BoxShape3D.new()
	wall_box.size = Vector3(0.4, 0.4, 0.4)
	wall_shape.shape = wall_box
	wall.add_child(wall_shape)
	wall.position = middle
	arena.arena.add_child(wall)
	var mover := _dummy_body(RigidBody3D.new(), middle + Vector3(0.0, 0.0, 0.3), 1) # a body of the world that is not static: a control for what the mask keeps out
	arena.arena.add_child(mover)
	await _ticks(6)
	var reported: Array = wire.get_overlapping_bodies()
	_expect(failures, reported.is_empty() and wire.inside.is_empty() and wire.timer.is_stopped(), "the wire reports %s (a wall and a body on layer 1 are in it and the floor under it)" % [reported])
	wire.collision_mask = 3 # the control: with layer 1 in the mask the body of the world is reported, so the check above can see
	await _ticks(6)
	var with_world: Array = wire.get_overlapping_bodies()
	_expect(failures, with_world.has(mover), "with layer 1 in the mask the wire does not report a body of layer 1 that stands in it: the test cannot see the world")
	wire.collision_mask = 2
	await _ticks(6)
	_expect(failures, wire.get_overlapping_bodies().is_empty(), "back at layer 2 the wire still reports %s" % [wire.get_overlapping_bodies()])
	wall.free()
	mover.free()
	# A body of the player's layer without a Health child: seen (it is in the mask), never hurt, never put on the list.
	var plain := _dummy_body(RigidBody3D.new(), middle)
	arena.arena.add_child(plain)
	await _ticks(6)
	_expect(failures, wire.get_overlapping_bodies().has(plain) and wire.inside.is_empty() and wire.timer.is_stopped(), "a body without a Health child: reported %s, %d on the list, Timer stopped %s" % [wire.get_overlapping_bodies().has(plain), wire.inside.size(), wire.timer.is_stopped()])
	plain.global_position = middle + Vector3(10.0, 0.0, 0.0)
	await _ticks(6)
	_expect(failures, wire.get_overlapping_bodies().is_empty() and wire.inside.is_empty() and wire.timer.is_stopped(), "after the body without Health left: %d on the list, Timer stopped %s" % [wire.inside.size(), wire.timer.is_stopped()])
	plain.free()
	# A Health under another name: not found, not hurt.
	var misnamed := _dummy_body(RigidBody3D.new(), middle)
	var hitpoints := health_script.new() as Node
	hitpoints.name = &"Hitpoints"
	misnamed.add_child(hitpoints)
	arena.arena.add_child(misnamed)
	await _ticks(6)
	_expect(failures, wire.get_overlapping_bodies().has(misnamed) and wire.inside.is_empty() and hitpoints.health == 100, "a health node named Hitpoints: on the list %d, health %d; the hazard looks for the name Health only" % [wire.inside.size(), hitpoints.health])
	misnamed.free()
	# Another kind of body with a child named Health: hurt at once, then on the timer. The hazard never asks what the body is.
	var crate := _dummy_body(RigidBody3D.new(), middle)
	var crate_health := health_script.new() as Node
	crate_health.name = &"Health"
	crate.add_child(crate_health)
	arena.arena.add_child(crate)
	var rec := _record(crate_health) # after the node is in the tree: its _ready sent changed(100) already
	await _until(func() -> bool: return (rec.hits as Array).size() >= 2, 90)
	var crate_hits: Array = rec.hits
	_expect(failures, crate_hits.size() == 2 and wire.inside.size() == 1 and crate_health.health == 50, "a RigidBody3D with a Health child: %d hits, %d on the list, health %d; expected two, one, 50" % [crate_hits.size(), wire.inside.size(), crate_health.health])
	if crate_hits.size() == 2:
		var gap: int = crate_hits[1].x - crate_hits[0].x
		_expect(failures, gap >= HIT_INTERVAL_TICKS - 1 and gap <= HIT_INTERVAL_TICKS + 1, "the two hits are %d ticks apart" % gap)
	# Two bodies inside at once: both are hit, the timer keeps going until the last one leaves.
	var second := _dummy_body(RigidBody3D.new(), middle + Vector3(0.2, 0.0, 0.0))
	var second_health := health_script.new() as Node
	second_health.name = &"Health"
	second.add_child(second_health)
	arena.arena.add_child(second)
	await _until(func() -> bool: return second_health.health < 100, 20)
	_expect(failures, wire.inside.size() == 2 and second_health.health == 75, "a second body stepped in: %d on the list, its health %d; expected two and 75" % [wire.inside.size(), second_health.health])
	await _until(func() -> bool: return crate_health.health <= 25, 60)
	_expect(failures, crate_health.health == 25 and second_health.health == 50, "on the next hit both are hurt: %d and %d, expected 25 and 50" % [crate_health.health, second_health.health])
	crate.global_position = middle + Vector3(10.0, 0.0, 0.0)
	await _ticks(6)
	_expect(failures, wire.inside.size() == 1 and not wire.timer.is_stopped(), "one body left: %d on the list, Timer stopped %s; the Timer must run for the one that stays" % [wire.inside.size(), wire.timer.is_stopped()])
	second.global_position = middle + Vector3(-10.0, 0.0, 0.0)
	await _ticks(6)
	_expect(failures, wire.inside.is_empty() and wire.timer.is_stopped(), "both left: %d on the list, Timer stopped %s" % [wire.inside.size(), wire.timer.is_stopped()])
	_note("%s: a wall, the floor and a moving body of layer 1 are not reported (with layer 1 added to the mask the moving body is, as a control; Jolt's areas leave static bodies out anyway); a body of layer 2 without a Health child is seen and ignored; a node named Hitpoints is ignored; a RigidBody3D with a child named Health is hurt on entering and every half second; two bodies are hit together and the Timer stops when the last one leaves" % step)
	_fast_forward(false)
	await _unload(arena.arena)
	return failures

## A rigid body with a small sphere shape, placed at a point, on the player's layer unless told otherwise. It collides with nothing
## (mask 0), feels no gravity and never sleeps: Jolt's areas only see bodies that are awake.
func _dummy_body(body: RigidBody3D, place: Vector3, layer := 2) -> RigidBody3D:
	body.collision_layer = layer
	body.collision_mask = 0
	body.gravity_scale = 0.0
	body.can_sleep = false
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.2
	shape.shape = sphere
	body.add_child(shape)
	body.position = place
	return body

## The Broken Glass is the same script with 10 a hit: ten hits from 100 kill, half a second apart, and the cause is its own.
func test_broken_glass_hits(step: String) -> Array[String]:
	var failures: Array[String] = []
	var glass := await _walk_in_and_stay(step, "broken_glass")
	var hits: Array = glass.hits
	var values: Array[int] = []
	var frames: Array[int] = []
	for hit: Vector2i in hits:
		frames.append(hit.x)
		values.append(hit.y)
	_expect(failures, glass.quiet, "a hit came while the player stood 1.5 m from the glass")
	_expect(failures, values == [90, 80, 70, 60, 50, 40, 30, 20, 10, 0], "the health after each hit is %s, expected 90 down to 0 in tens" % [values])
	_expect(failures, glass.died == ["Broken Glass"], "died went out %s, expected once with Broken Glass" % [glass.died])
	if frames.size() == 10:
		var worst := 0
		for i in range(1, frames.size()):
			worst = maxi(worst, absi(frames[i] - frames[i - 1] - HIT_INTERVAL_TICKS))
		_expect(failures, worst <= 1, "the hits are up to %d ticks off the 30 of half a second" % worst)
		var span := frames[-1] - frames[0]
		_expect(failures, span >= 9 * HIT_INTERVAL_TICKS - 4 and span <= 9 * HIT_INTERVAL_TICKS + 4, "the first hit to the tenth took %d ticks, expected about 270" % span)
		_note("%s: Broken Glass: ten hits of 10, %d ticks (%.2f s) from the first to the last, at most %d tick off the half second; died with '%s'" % [step, span, span / 60.0, worst, glass.died[0] if not (glass.died as Array).is_empty() else ""])
	return failures

#endregion

#region Loot: the containers of tutorial 13, vitamins, the lockpick, Skitter and the flashlight

const DRESSER_WEIGHTS := {"straight": 2.0, "long": 1.5, "turn_left": 1.5, "turn_right": 1.5, "wide": 2.0, "vault": 3.0} ## The prop sets that hold a dresser, with its weight.
const CUPBOARD_WEIGHTS := {"straight": 1.5, "long": 1.0, "turn_left": 1.0, "turn_right": 1.0, "wide": 1.5, "vault": 3.0} ## The prop sets that hold a cupboard.
const OPEN_TICKS := 24 ## The 0.4 s a drawer slides or a door swings, at 60 physics ticks a second.
const TAKEN_TICKS := 72 ## From F to the coins in the pockets: 0.4 s of opening and 0.8 s of showing.
const SLIDE_Z := -0.38 ## How far the drawer comes out, metres.
const SWING_DEGREES := 100.0 ## How far the cupboard door swings.
const BEAM_SECONDS := 60.0 ## What a full charge of the flashlight lasts.
const BEAM_TICKS := 3600 ## The same at 60 physics ticks a second.
const HEAL_AMOUNT := 35
const BOOST_SCALE := 1.5
const BOOST_TICKS := 600 ## The 10 s a boost lasts.
const WALK_SPEED := 5.0
const SPIDER_DAMAGE := 10
const SPIDER_CHANCE := 0.05
const JUMP_TICKS := 21 ## The 0.35 s of the jump.
const RETURN_TICKS := 30 ## The 0.5 s the spider takes back to its drawer.
const LOOT_DRAWS := 4000 ## Containers for the odds: seeds 1..80 times ids 0..49.

func _seeds_script(step: String) -> GDScript:
	return load("res://steps/%s/seeds.gd" % step) as GDScript

## What the container with this loot id holds on this seed, worked out the way Searchable.open() does it from the step's own seed
## function and loot table: the coins, the id of the item ("" for none) and whether Skitter sits in it.
func _loot_of(step: String, chain_seed: int, loot_id: int) -> Dictionary:
	var seeds := _seeds_script(step)
	var rng := RandomNumberGenerator.new()
	rng.seed = seeds.call("child", chain_seed, "loot", loot_id)
	var table := load("res://steps/%s/loot_table.tres" % step) as Resource
	var loot: Object = table.call("pick", rng)
	var item: Object = loot.get("item")
	var spider := false
	if SPIDER_STEPS.has(step):
		var spider_rng := RandomNumberGenerator.new()
		spider_rng.seed = seeds.call("child", chain_seed, "skitter", loot_id)
		spider = spider_rng.randf() < float(table.get("spider_chance"))
	return {coins = loot.get("coins"), item = String(item.get("id")) if item != null else "", spider = spider}

## The first loot id (0 up) whose loot the callable accepts, or -1.
func _find_loot_id(step: String, chain_seed: int, wanted: Callable) -> int:
	for loot_id in 4000:
		if wanted.call(_loot_of(step, chain_seed, loot_id)):
			return loot_id
	return -1

## The containers the room the player is in made for itself go, and so does the searcher's list: the tests put their own where they want them.
func _clear_containers(level: Node3D) -> void:
	for child in (level.rooms[level.current] as Node3D).get_children():
		var reach := child.get_node_or_null("Reach")
		if reach != null and reach.get_script() != null and (reach.get_script() as Script).resource_path.ends_with("/searchable.gd"):
			child.queue_free()
	level.searcher.reset()
	await _ticks(2)

## A container of a step in the room the player is in, turned to face the player, its front `gap` m in front of the player (the player
## looks along -z), so the player stands inside its Reach. It gets the run's seed and the loot id.
func _container_ahead(level: Node3D, step: String, scene_name: String, loot_id: int, gap := 0.9) -> Node3D:
	var spot := (load("res://steps/%s/props/%s.tscn" % [step, scene_name]) as PackedScene).instantiate() as Node3D
	(level.rooms[level.current] as Node3D).add_child(spot)
	var at := (level.player as Node3D).global_position
	spot.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3(at.x, at.y, at.z - gap - 0.5))
	var reach := spot.get_node("Reach")
	reach.set("chain_seed", level.chain_seed)
	reach.set("loot_id", loot_id)
	return spot

## The same, behind the player, its front turned away from it: the player stands inside its Reach, looking away from it.
func _container_behind(level: Node3D, step: String, scene_name: String, loot_id: int) -> Node3D:
	var spot := (load("res://steps/%s/props/%s.tscn" % [step, scene_name]) as PackedScene).instantiate() as Node3D
	(level.rooms[level.current] as Node3D).add_child(spot)
	var at := (level.player as Node3D).global_position
	spot.global_transform = Transform3D(Basis.IDENTITY, Vector3(at.x, at.y, at.z + 1.0))
	var reach := spot.get_node("Reach")
	reach.set("chain_seed", level.chain_seed)
	reach.set("loot_id", loot_id)
	return spot

## The transform of a node in the space of one of its ancestors.
func _relative_transform(base: Node3D, node: Node3D) -> Transform3D:
	var result := Transform3D.IDENTITY
	var current: Node = node
	while current != base:
		result = (current as Node3D).transform * result
		current = current.get_parent()
	return result

## The box around every mesh of a scene in the scene's own space (a drawer shut, a door shut), without the nodes named in `skip`.
func _visual_bounds(base: Node3D, skip: Array[Node] = []) -> AABB:
	var bounds := AABB()
	var first := true
	for mesh: MeshInstance3D in base.find_children("*", "MeshInstance3D", true, false):
		var skipped := false
		for node in skip:
			skipped = skipped or node.is_ancestor_of(mesh)
		if skipped:
			continue
		var box := _relative_transform(base, mesh) * mesh.mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	return bounds

func _size_text(box: AABB) -> String:
	return "%.2f x %.2f x %.2f m (width, height, depth)" % [box.size.x, box.size.y, box.size.z]

## Where the dresser and the cupboard are, and with which weights: the six room sets of every step hold both (tutorial 13's, the vault holds
## them and its old props), every step's sets are step 0's.
func test_loot_in_the_prop_sets() -> Array[String]:
	var failures: Array[String] = []
	var sets := ["straight", "long", "turn_left", "turn_right", "wide", "vault"]
	for step in STEPS:
		var expect_loot := LOOT_STEPS.has(step)
		for set_name: String in sets:
			var set_data := load("res://steps/%s/props/%s_set.tres" % [step, set_name]) as Resource
			var files := _prop_scene_file(step, set_name)
			var weights: Array = set_data.weights
			_expect(failures, files.size() == weights.size(), "%s %s_set: %d scenes, %d weights" % [step, set_name, files.size(), weights.size()])
			var dresser_at := files.find("dresser.tscn")
			var cupboard_at := files.find("cupboard.tscn")
			_expect(failures, (dresser_at >= 0) == expect_loot, "%s %s_set: the dresser is %s" % [step, set_name, "in it" if dresser_at >= 0 else "not in it"])
			_expect(failures, (cupboard_at >= 0) == expect_loot, "%s %s_set: the cupboard is %s" % [step, set_name, "in it" if cupboard_at >= 0 else "not in it"])
			if dresser_at >= 0:
				_expect(failures, is_equal_approx(weights[dresser_at], DRESSER_WEIGHTS[set_name]), "%s %s_set: the dresser weighs %s, expected %s" % [step, set_name, weights[dresser_at], DRESSER_WEIGHTS[set_name]])
			if cupboard_at >= 0:
				_expect(failures, is_equal_approx(weights[cupboard_at], CUPBOARD_WEIGHTS[set_name]), "%s %s_set: the cupboard weighs %s, expected %s" % [step, set_name, weights[cupboard_at], CUPBOARD_WEIGHTS[set_name]])
			var base_files := _prop_scene_file(STEPS[0], set_name)
			var base_weights: Array = (load("res://steps/%s/props/%s_set.tres" % [STEPS[0], set_name]) as Resource).weights
			for i in base_files.size():
				_expect(failures, i < files.size() and files[i] == base_files[i] and is_equal_approx(weights[i], base_weights[i]), "%s %s_set: the old prop %d (%s) moved or changed its weight" % [step, set_name, i, base_files[i]])
			_expect(failures, files.size() == base_files.size(), "%s %s_set holds %d scenes, step 0's set holds %d" % [step, set_name, files.size(), base_files.size()])
			_expect(failures, (files.find("closet.tscn") >= 0) == CLOSET_WEIGHTS.has(set_name) and (files.find("bed.tscn") >= 0) == BED_WEIGHTS.has(set_name), "%s %s_set: the closet or the bed of tutorial 12 is gone or new" % [step, set_name])
	_note("dresser (every step): straight 2, long 1.5, turn_left 1.5, turn_right 1.5, wide 2, vault 3; cupboard: straight 1.5, long 1, turn_left 1, turn_right 1, wide 1.5, vault 3; the sets of every step are step 0's (tutorial 13's)")
	return failures

## The scenes of the containers: a static body with one box as its collision (the contents check reads the footprint from it), the Reach
## as an Area3D that only looks for the player's layer and runs the step's Searchable, the marker the player looks at, the part that
## moves when it opens and the node the contents go into.
## The parts of a container that move when it opens, below its mover, and the ones that stand still; the loot models and Skitter move too.
func test_moving_meshes_have_no_gi(step: String) -> Array[String]:
	var failures: Array[String] = []
	for scene_name: String in ["dresser", "cupboard"]:
		var spot := (load("res://steps/%s/props/%s.tscn" % [step, scene_name]) as PackedScene).instantiate() as Node3D
		var mover := spot.get_node("Reach").get("mover") as Node3D
		var moving := 0
		for mesh: Node in spot.find_children("*", "MeshInstance3D", true, false):
			var instance := mesh as MeshInstance3D
			if mover.is_ancestor_of(instance):
				moving += 1
				_expect(failures, instance.gi_mode == GeometryInstance3D.GI_MODE_DISABLED, "%s: %s moves with %s and has GI Mode %d, expected Disabled" % [scene_name, spot.get_path_to(instance), mover.name, instance.gi_mode])
			else:
				_expect(failures, instance.gi_mode == GeometryInstance3D.GI_MODE_STATIC, "%s: %s stands still and has GI Mode %d, expected the default Static" % [scene_name, spot.get_path_to(instance), instance.gi_mode])
		_expect(failures, moving >= (6 if scene_name == "dresser" else 3), "%s: %d meshes move, expected at least %d" % [scene_name, moving, 6 if scene_name == "dresser" else 3])
		_note("%s: %d moving meshes with GI Mode Disabled" % [scene_name, moving])
		spot.free()
	var closet := (load("res://steps/%s/props/closet.tscn" % step) as PackedScene).instantiate() as Node3D
	var closet_moving := 0
	for mesh: Node in closet.find_children("*", "MeshInstance3D", true, false):
		var path := String(closet.get_path_to(mesh))
		var moves := path.begins_with("HingeLeft/") or path.begins_with("HingeRight/") or path.begins_with("Reach/Peek/")
		if moves:
			closet_moving += 1
		var wanted := GeometryInstance3D.GI_MODE_DISABLED if moves else GeometryInstance3D.GI_MODE_STATIC
		_expect(failures, (mesh as MeshInstance3D).gi_mode == wanted, "closet: %s has GI Mode %d, expected %d" % [path, (mesh as MeshInstance3D).gi_mode, wanted])
	_expect(failures, closet_moving == 10, "closet: %d meshes under the hinges and the peek, expected 10" % closet_moving)
	closet.free()
	var models: Array[String] = ["coin.tscn"]
	for path: String in ["items/flashlight.tscn", "items/battery.tscn", "items/vitamins.tscn", "items/lockpick.tscn", "props/skitter.tscn"]:
		if ResourceLoader.exists("res://steps/%s/%s" % [step, path]):
			models.append(path)
	for path: String in models:
		var model := (load("res://steps/%s/%s" % [step, path]) as PackedScene).instantiate() as Node3D
		var meshes := model.find_children("*", "MeshInstance3D", true, false)
		_expect(failures, not meshes.is_empty(), "%s has no mesh" % path)
		for mesh: Node in meshes:
			_expect(failures, (mesh as MeshInstance3D).gi_mode == GeometryInstance3D.GI_MODE_DISABLED, "%s: %s has GI Mode %d, expected Disabled (it moves)" % [path, model.get_path_to(mesh), (mesh as MeshInstance3D).gi_mode])
		_note("%s: %d meshes, all GI Mode Disabled" % [path, meshes.size()])
		model.free()
	return failures

## A room puts a lamp at every lamp spot; the lamp scene turns the light -90 degrees on X and its fixture back, and the room sets only the position.
func test_lamps_turned_up(step: String) -> Array[String]:
	var failures: Array[String] = []
	var lamps := 0
	for type: String in ["straight", "long", "turn_left", "turn_right", "wide", "vault", "goal"]:
		var room := (load("res://steps/%s/room_%s.tscn" % [step, type]) as PackedScene).instantiate() as Node3D
		root.add_child(room)
		for lamp: Node in room.find_children("*", "OmniLight3D", true, false):
			var light := lamp as OmniLight3D
			if light.get_node_or_null("Fixture") == null:
				continue # the goal room's own light at the pad is no ceiling lamp
			lamps += 1
			_expect(failures, light.global_transform.basis.z.is_equal_approx(Vector3.UP), "%s: a lamp's Z axis is %s, expected straight up" % [type, light.global_transform.basis.z])
			var fixture := light.get_node("Fixture") as Node3D
			_expect(failures, fixture.global_position.is_equal_approx(light.global_position + Vector3(0.0, 0.36, 0.0)), "%s: the fixture is at %s, expected 0.36 m above the light at %s" % [type, fixture.global_position, light.global_position])
			_expect(failures, fixture.global_transform.basis.is_equal_approx(Basis.IDENTITY), "%s: the fixture is turned, %s" % [type, fixture.global_transform.basis])
		room.free()
	_expect(failures, lamps > 0, "no ceiling lamp found in the seven room scenes")
	_note("%d ceiling lamps in the seven room scenes, every one with its Z axis up and its fixture level, 0.36 m above it" % lamps)
	return failures

func test_container_scenes(step: String) -> Array[String]:
	var failures: Array[String] = []
	for scene_name: String in ["dresser", "cupboard"]:
		var spot := (load("res://steps/%s/props/%s.tscn" % [step, scene_name]) as PackedScene).instantiate() as Node3D
		_expect(failures, spot is StaticBody3D, "%s: the root is a %s, expected a StaticBody3D" % [scene_name, spot.get_class()])
		var shapes := spot.find_children("*", "CollisionShape3D", false, false)
		_expect(failures, shapes.size() == 1 and (shapes[0] as CollisionShape3D).shape is BoxShape3D, "%s: %d collision shapes below the root, expected one box (the contents check reads only a direct box)" % [scene_name, shapes.size()])
		var reach := spot.get_node_or_null("Reach") as Area3D
		_expect(failures, reach != null, "%s has no Reach" % scene_name)
		if reach == null or shapes.size() != 1:
			spot.free()
			continue
		_expect(failures, (reach.get_script() as Script).resource_path == "res://steps/%s/searchable.gd" % step, "%s: the Reach runs %s" % [scene_name, (reach.get_script() as Script).resource_path])
		_expect(failures, reach.collision_layer == 0 and reach.collision_mask == 2 and not reach.get_collision_mask_value(1), "%s: the Reach has layer %d and mask %d, expected layer 0 and a mask of layer 2 only" % [scene_name, reach.collision_layer, reach.collision_mask])
		var reach_shapes := reach.find_children("*", "CollisionShape3D", false, false)
		_expect(failures, reach_shapes.size() == 1 and (reach_shapes[0] as CollisionShape3D).shape is BoxShape3D, "%s: the Reach has %d collision shapes, expected one box" % [scene_name, reach_shapes.size()])
		var marker := reach.get_node_or_null("View") as Marker3D
		_expect(failures, marker != null, "%s: the Reach has no View marker" % scene_name)
		var mover := reach.get("mover") as Node3D
		var contents := reach.get("contents") as Node3D
		_expect(failures, mover != null and contents != null and contents.get_child_count() == 0, "%s: mover %s, contents %s (empty when the scene starts)" % [scene_name, mover, contents])
		if mover == null or contents == null or marker == null or reach_shapes.size() != 1:
			spot.free()
			continue
		var body_shape := shapes[0] as CollisionShape3D
		var body_size: Vector3 = (body_shape.shape as BoxShape3D).size
		var reach_box := reach_shapes[0] as CollisionShape3D
		var reach_size: Vector3 = (reach_box.shape as BoxShape3D).size
		var in_reach := (reach.transform * marker.position) - (reach.transform * reach_box.position)
		_expect(failures, absf(in_reach.x) <= reach_size.x / 2.0 + 0.05 and absf(in_reach.y) <= reach_size.y / 2.0 + 0.05 and absf(in_reach.z) <= reach_size.z / 2.0 + 0.05, "%s: the View marker at %s lies outside the Reach (by more than 0.05 m)" % [scene_name, reach.transform * marker.position])
		var slide: Vector3 = reach.get("slide")
		var swing: float = reach.get("swing")
		var skitter := reach.get("skitter") as Node3D if SPIDER_STEPS.has(step) and scene_name == "dresser" else null
		var skip: Array[Node] = []
		if skitter != null:
			skip.append(skitter)
		var bounds := _visual_bounds(spot, skip)
		if scene_name == "dresser":
			_expect(failures, mover.name == &"Drawer" and slide.is_equal_approx(Vector3(0.0, 0.0, SLIDE_Z)) and is_zero_approx(swing), "dresser: the part that moves is %s, slide %s, swing %s; expected the Drawer sliding %s m" % [mover.name, slide, swing, SLIDE_Z])
			_expect(failures, mover.is_ancestor_of(contents), "dresser: the contents are not in the drawer: they would stay behind when it slides")
			var parts_ok := true
			for part: String in ["SideLeft", "SideRight", "Back", "Base", "Top", "Plinth", "FrontLow", "HandleLow", "FrontMiddle", "HandleMiddle", "Drawer/Front", "Drawer/Handle", "Drawer/Left", "Drawer/Right", "Drawer/Rear", "Drawer/Bottom"]:
				parts_ok = parts_ok and spot.get_node_or_null(part) is MeshInstance3D
			_expect(failures, parts_ok, "the dresser lacks a part (sides, back, base, top, plinth, three drawer fronts with handles, and the open drawer's four walls)")
			if parts_ok:
				var left := spot.get_node("Drawer/Left") as Node3D
				var right := spot.get_node("Drawer/Right") as Node3D
				var bottom := spot.get_node("Drawer/Bottom") as MeshInstance3D
				var rear := spot.get_node("Drawer/Rear") as Node3D
				var front := spot.get_node("Drawer/Front") as Node3D
				var floor_top: float = bottom.position.y + (bottom.mesh as BoxMesh).size.y / 2.0
				_expect(failures, contents.position.x > left.position.x and contents.position.x < right.position.x and contents.position.z < rear.position.z and contents.position.z > front.position.z and absf(contents.position.y - floor_top) < 0.02, "dresser: the contents lie at %s in the drawer, between its walls (x %.3f to %.3f, z %.3f to %.3f) on its floor (top %.3f)" % [contents.position, left.position.x, right.position.x, rear.position.z, front.position.z, floor_top])
				var fronts := [spot.get_node("FrontLow") as MeshInstance3D, spot.get_node("FrontMiddle") as MeshInstance3D, front as MeshInstance3D]
				var front_ok := true
				for piece: MeshInstance3D in fronts:
					front_ok = front_ok and absf((piece.mesh as BoxMesh).size.x - 0.93) < 0.08 and absf(_relative_transform(spot, piece).origin.z - (front as Node3D).position.z) < 0.04
				_expect(failures, front_ok, "dresser: the three drawer fronts are not in one plane or not of one width")
			_note("dresser: StaticBody3D with one box %s at %s; the Reach on mask 2 only, a box of %s; the Drawer slides %s m; the drawer holds the contents %s; the whole piece measures %s" % [body_size, body_shape.position, reach_size, SLIDE_Z, contents.position, _size_text(bounds)])
		else:
			_expect(failures, mover.name == &"Hinge" and slide == Vector3.ZERO and is_equal_approx(swing, SWING_DEGREES), "cupboard: the part that moves is %s, slide %s, swing %s; expected the Hinge turning %s degrees" % [mover.name, slide, swing, SWING_DEGREES])
			_expect(failures, not mover.is_ancestor_of(contents), "cupboard: the contents hang below the hinge: they would turn with the door")
			var parts_ok := true
			for part: String in ["SideLeft", "SideRight", "Back", "Base", "Shelf", "Top", "Plinth", "Hinge/Door", "Hinge/Panel", "Hinge/Knob"]:
				parts_ok = parts_ok and spot.get_node_or_null(part) is MeshInstance3D
			_expect(failures, parts_ok, "the cupboard lacks a part (sides, back, base, shelf, top, plinth, a door on a hinge with a panel and a knob)")
			_expect(failures, is_zero_approx(mover.rotation_degrees.y), "the cupboard door is not shut when the scene starts (%.1f degrees)" % mover.rotation_degrees.y)
			var shelf := spot.get_node("Shelf") as MeshInstance3D
			var shelf_top: float = shelf.position.y + (shelf.mesh as BoxMesh).size.y / 2.0
			_expect(failures, absf(contents.position.y - shelf_top) < 0.05, "cupboard: the contents lie at height %.3f, the shelf's top is at %.3f" % [contents.position.y, shelf_top])
			_note("cupboard: StaticBody3D with one box %s at %s; the Reach on mask 2 only, a box of %s; the Hinge swings %s degrees; the contents lie on the shelf at %s; the whole piece measures %s" % [body_size, body_shape.position, reach_size, SWING_DEGREES, contents.position, _size_text(bounds)])
		spot.free()
	return failures

## F at a container, one container per scene so the first one's reach cannot take the second's press: it opens in 0.4 s, shows what
## is in it for 0.8 s and the coins land in the pockets. F at the empty container does nothing.
func test_search_opens_and_takes(step: String) -> Array[String]:
	var failures: Array[String] = []
	for scene_name: String in ["dresser", "cupboard"]:
		var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
		var level: Node3D = main.get_node("Level")
		var searcher: Node = level.searcher
		var inventory: Node = level.inventory
		var hint := main.get_node("HUD/SearchHint") as Label
		_fast_forward(true)
		await _clear_containers(level)
		await _action("search")
		_expect(failures, searcher.near.is_empty() and inventory.coins == 0 and not hint.visible, "%s: F with no container near changed something: %d near, %d coins" % [step, searcher.near.size(), inventory.coins])
		var loot_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.coins >= 3 and loot.item == "" and not loot.spider)
		var expected := _loot_of(step, level.chain_seed, loot_id)
		var spot := _container_ahead(level, step, scene_name, loot_id)
		var reach := spot.get_node("Reach") as Area3D
		var mover := reach.get("mover") as Node3D
		var contents := reach.get("contents") as Node3D
		var slide: Vector3 = reach.get("slide")
		var swing: float = reach.get("swing")
		var closed_at := mover.position
		var closed_turn := mover.rotation_degrees.y
		await _ticks(5)
		_expect(failures, searcher.near.size() == 1 and searcher.near.has(reach) and hint.visible and hint.text == "F  search", "%s %s: next to it near holds %d containers, the hint is %s with '%s'" % [step, scene_name, searcher.near.size(), hint.visible, hint.text])
		_expect(failures, not reach.get("is_open") and contents.get_child_count() == 0, "%s %s: open or full before F" % [step, scene_name])
		var pressed_at := Engine.get_physics_frames()
		await _action("search")
		_expect(failures, reach.get("is_open") and not hint.visible, "%s %s: after F open %s, the hint %s (expected open and gone)" % [step, scene_name, reach.get("is_open"), hint.visible])
		_expect(failures, reach.get("coins") == expected.coins and contents.get_child_count() == expected.coins, "%s %s: the container holds %s coins and %d models, seed %d and id %d say %d" % [step, scene_name, reach.get("coins"), contents.get_child_count(), level.chain_seed, loot_id, expected.coins])
		var body_shape := spot.find_children("*", "CollisionShape3D", false, false)[0] as CollisionShape3D
		var half: Vector3 = (body_shape.shape as BoxShape3D).size / 2.0
		var inside := true
		for model: Node3D in contents.get_children():
			var local := spot.global_transform.affine_inverse() * model.global_position - body_shape.position
			inside = inside and absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
		_expect(failures, inside, "%s %s: a coin lies outside the body of the shut container" % [step, scene_name])
		var open_at := -1
		var taken_at := -1
		while Engine.get_physics_frames() - pressed_at < 200 and taken_at < 0:
			await _ticks(1)
			var elapsed := Engine.get_physics_frames() - pressed_at
			var moved := mover.position.distance_to(closed_at + slide) < 0.002 if slide != Vector3.ZERO else absf(mover.rotation_degrees.y - closed_turn - swing) < 0.2
			if open_at < 0 and moved:
				open_at = elapsed
			if inventory.coins == expected.coins:
				taken_at = elapsed
		_expect(failures, open_at > 0 and absi(open_at - OPEN_TICKS) <= 8, "%s %s: open after %d ticks, expected %d (0.4 s)" % [step, scene_name, open_at, OPEN_TICKS])
		_expect(failures, taken_at > 0 and absi(taken_at - TAKEN_TICKS) <= 8, "%s %s: the coins were in the pockets after %d ticks, expected %d (1.2 s)" % [step, scene_name, taken_at, TAKEN_TICKS])
		await _ticks(5)
		_expect(failures, inventory.coins == expected.coins and contents.get_child_count() == 0 and reach.get("coins") == 0, "%s %s: %d coins in the pockets (expected %d), %d models left, %s coins left in the container" % [step, scene_name, inventory.coins, expected.coins, contents.get_child_count(), reach.get("coins")])
		var label := main.get_node("HUD/Stats/CoinsLabel") as Label
		_expect(failures, label.text == "Coins %d" % expected.coins, "%s %s: the HUD says '%s'" % [step, scene_name, label.text])
		await _action("search")
		await _ticks(10)
		_expect(failures, inventory.coins == expected.coins and contents.get_child_count() == 0, "%s %s: F at the empty container changed something (%d coins, %d models)" % [step, scene_name, inventory.coins, contents.get_child_count()])
		_note("%s %s: seed %d, id %d: %d coins; open after %d ticks (%.2f s), the coins in the pockets after %d ticks (%.2f s), the HUD says '%s'" % [step, scene_name, level.chain_seed, loot_id, expected.coins, open_at, open_at / 60.0, taken_at, taken_at / 60.0, label.text])
		_fast_forward(false)
		await _unload(main)
	return failures

## A second F while the container is still opening takes nothing: the item and the coins are taken once, when the showing is over.
func test_search_waits_for_the_showing(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var inventory: Node = level.inventory
	var loot_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.item == "battery" and not loot.spider)
	var expected := _loot_of(step, level.chain_seed, loot_id)
	_fast_forward(true)
	await _clear_containers(level)
	var spot := _container_ahead(level, step, "dresser", loot_id)
	var reach := spot.get_node("Reach")
	await _ticks(5)
	var pressed_at := Engine.get_physics_frames()
	await _action("search")
	await _until(func() -> bool: return Engine.get_physics_frames() - pressed_at >= 34, 100)
	var second_at := Engine.get_physics_frames() - pressed_at
	await _action("search")
	var early: int = inventory.coins
	var early_items: int = inventory.slots.filter(func(slot: Variant) -> bool: return slot != null).size()
	_expect(failures, early == 0 and early_items == 0 and reach.item != null, "a second F during the opening took %d coins and %d items" % [early, early_items])
	await _until(func() -> bool: return inventory.coins == expected.coins, 200)
	await _ticks(5)
	var held: int = inventory.slots.filter(func(slot: Variant) -> bool: return slot != null).size()
	_expect(failures, inventory.coins == expected.coins and held == 1 and inventory.slots[0].id == &"battery" and reach.item == null, "after the showing: %d coins (expected %d), %d items, the container holds %s" % [inventory.coins, expected.coins, held, reach.item])
	_note("%s: F at tick 0 opened the dresser, F again at tick %d took nothing, the %d coins and the battery were taken once at about tick 72" % [step, second_at, expected.coins])
	_fast_forward(false)
	await _unload(main)
	return failures

## The level makes what the plan holds: one dresser or cupboard in a room for every one in its plan, each with the run's seed and its
## own loot id (room index times 100 plus the prop spot), no id twice in a run.
func test_levels_make_the_planned_containers(step: String) -> Array[String]:
	var failures: Array[String] = []
	var prop_sets := _prop_sets(step)
	var made := {"dresser": 0, "cupboard": 0}
	for chain_seed in range(1, NODE_SEEDS + 1):
		var main := await _load_step(step, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
		var level: Node3D = main.get_node("Level")
		_open_every_door(level)
		var ids := {}
		for index: int in level.rooms:
			var room: Node3D = level.rooms[index]
			var plan: Object = level.chain.plans[index]
			var found := {"dresser": 0, "cupboard": 0}
			for child in room.get_children():
				for scene_name: String in ["dresser", "cupboard"]:
					if not child.scene_file_path.ends_with("/%s.tscn" % scene_name):
						continue
					found[scene_name] += 1
					var reach := child.get_node("Reach")
					var spot_index: int = int(reach.loot_id) % 100
					_expect(failures, reach.chain_seed == level.chain_seed and floori(float(reach.loot_id) / 100.0) == index and spot_index < plan.props.size(), "%s seed %d room %d: a %s with seed %s and id %s" % [step, chain_seed, index, scene_name, reach.chain_seed, reach.loot_id])
					if spot_index < plan.props.size() and plan.props[spot_index] != Chain.NO_PROP:
						var planned := ((prop_sets[plan.type].scenes[plan.props[spot_index]]) as PackedScene).resource_path.get_file()
						_expect(failures, planned == "%s.tscn" % scene_name, "%s seed %d room %d: the %s has the loot id of prop spot %d, which holds %s" % [step, chain_seed, index, scene_name, spot_index, planned])
					_expect(failures, not ids.has(reach.loot_id), "%s seed %d: the loot id %s is used twice" % [step, chain_seed, reach.loot_id])
					ids[reach.loot_id] = true
			_expect(failures, found["dresser"] == _count_prop(plan, prop_sets, "dresser.tscn") and found["cupboard"] == _count_prop(plan, prop_sets, "cupboard.tscn"), "%s seed %d room %d: %d dressers and %d cupboards, the plan holds %d and %d" % [step, chain_seed, index, found["dresser"], found["cupboard"], _count_prop(plan, prop_sets, "dresser.tscn"), _count_prop(plan, prop_sets, "cupboard.tscn")])
			made["dresser"] += found["dresser"]
			made["cupboard"] += found["cupboard"]
		await _unload(main)
		if failures.size() > 8:
			return failures
	_expect(failures, made["dresser"] > 0 and made["cupboard"] > 0, "%d dressers and %d cupboards were made in %d runs" % [made["dresser"], made["cupboard"], NODE_SEEDS])
	_note("%s: %d dressers and %d cupboards made in seeds 1-%d (every room opened), each as many as its plan holds, each with the run's seed and the loot id room*100+spot, no id twice in a run" % [step, made["dresser"], made["cupboard"], NODE_SEEDS])
	return failures

## Rules of F in the finished step: the container the player looks at, nothing while hidden or dead, coins kept by a revive, emptied by R.
func test_search_rules() -> Array[String]:
	var failures: Array[String] = []
	var step := FINAL_STEP
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var searcher: Node = level.searcher
	var inventory: Node = level.inventory
	var hider: Node = level.hider
	var health: Node = level.health
	var plain := func(loot: Dictionary) -> bool: return loot.item == "" and not loot.spider
	var first_id := _find_loot_id(step, level.chain_seed, plain)
	var second_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.item == "" and not loot.spider and loot.coins != _loot_of(step, level.chain_seed, first_id).coins)
	var first := _loot_of(step, level.chain_seed, first_id)
	var second := _loot_of(step, level.chain_seed, second_id)
	_fast_forward(true)
	await _clear_containers(level)
	var dresser := _container_ahead(level, step, "dresser", first_id)
	var cupboard := _container_behind(level, step, "cupboard", second_id)
	var dresser_reach := dresser.get_node("Reach")
	var cupboard_reach := cupboard.get_node("Reach")
	await _ticks(5)
	_expect(failures, searcher.near.size() == 2 and searcher.near.has(dresser_reach) and searcher.near.has(cupboard_reach), "two containers in reach: near holds %d" % searcher.near.size())
	var forward := -(player.get_node("Head/Camera3D") as Camera3D).global_basis.z
	_expect(failures, forward.dot(Vector3.BACK) < -0.9, "the player looks along -Z, towards the dresser (dot %.2f)" % forward.dot(Vector3.BACK))
	await _action("search")
	_expect(failures, dresser_reach.is_open and not cupboard_reach.is_open, "facing the dresser, F opened the dresser %s and the cupboard %s" % [dresser_reach.is_open, cupboard_reach.is_open])
	await _until(func() -> bool: return inventory.coins == first.coins, 200)
	player.rotation.y += PI
	await _ticks(3)
	await _action("search")
	_expect(failures, cupboard_reach.is_open, "turned round to the cupboard, F did not open it")
	await _until(func() -> bool: return inventory.coins == first.coins + second.coins, 200)
	_expect(failures, inventory.coins == first.coins + second.coins, "the pockets hold %d coins, expected %d and %d" % [inventory.coins, first.coins, second.coins])
	var held: int = inventory.coins
	_note("a dresser 0.9 m ahead and a cupboard behind, both Reaches hold the player: F facing the dresser opened it (%d coins), F turned to the cupboard opened it (%d coins), %d in the pockets" % [first.coins, second.coins, held])
	# R empties the pockets and the near list.
	await _action("regenerate")
	_expect(failures, inventory.coins == 0 and inventory.slots.all(func(slot: Variant) -> bool: return slot == null) and searcher.near.is_empty(), "R left %d coins, %d items, %d containers near" % [inventory.coins, inventory.slots.filter(func(slot: Variant) -> bool: return slot != null).size(), searcher.near.size()])
	await _clear_containers(level)
	# Hidden: F opens nothing.
	var third_id := _find_loot_id(step, level.chain_seed, plain)
	var closet := _spot_behind(level, step)
	var closet_reach := closet.get_node("Reach")
	var table := _container_ahead(level, step, "dresser", third_id)
	var table_reach := table.get_node("Reach")
	await _ticks(5)
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_HIDDEN, 100)
	_expect(failures, hider.state == STATE_HIDDEN and hider.current == closet_reach, "the player did not hide in the closet (state %d)" % hider.state)
	await _action("search")
	await _ticks(10)
	_expect(failures, not table_reach.is_open and inventory.coins == 0, "F while hidden opened the dresser (%s)" % table_reach.is_open)
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_OUT, 100)
	# Dead: F opens nothing, a revive keeps the coins.
	await _action("search")
	await _until(func() -> bool: return inventory.coins > 0, 200)
	var kept: int = inventory.coins
	_expect(failures, table_reach.is_open and kept == _loot_of(step, level.chain_seed, third_id).coins, "out of the closet F opened the dresser: %s, %d coins" % [table_reach.is_open, kept])
	health.hurt(100, "Test")
	_expect(failures, level.state == STATE_DEAD and player.frozen, "the player did not die: state %d" % level.state)
	var fourth_id := _find_loot_id(step, level.chain_seed, plain)
	var spare := _container_behind(level, step, "cupboard", fourth_id)
	await _ticks(5)
	await _action("search")
	await _ticks(10)
	_expect(failures, not spare.get_node("Reach").is_open, "F on the death screen opened a container")
	await _action("revive")
	await _ticks(5)
	_expect(failures, level.state != STATE_DEAD and not player.frozen and inventory.coins == kept, "after the revive: state %d, frozen %s, %d coins, expected %d kept" % [level.state, player.frozen, inventory.coins, kept])
	_note("hidden in the closet and dead on the death screen F opened nothing; a revive kept the %d coins; R emptied the pockets and the near list" % kept)
	_fast_forward(false)
	await _unload(main)
	return failures

## The odds of the coins: the stream of a container is its own, seeded by the run's seed and the container's id; 1 to 5 coins, each about
## a fifth, the same every time, neighbouring seeds strangers. Every step holds the same first draw.
func test_the_coins_are_seeded() -> Array[String]:
	var failures: Array[String] = []
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	var total := 0
	var same := true
	for chain_seed in range(1, 61):
		for index in 10:
			for spot in 5:
				var loot_id := index * 100 + spot
				var coins: int = _loot_of(STEPS[0], chain_seed, loot_id).coins
				same = same and coins == _loot_of(STEPS[0], chain_seed, loot_id).coins
				counts[coins] += 1
				total += 1
		if chain_seed % 10 == 0:
			await process_frame
	_expect(failures, same, "the same seed and id gave two answers")
	for coins: int in counts:
		var share := float(counts[coins]) / total
		_expect(failures, share > 0.17 and share < 0.23, "%d coins came up %.1f %% of %d containers, expected about 20 %%" % [coins, share * 100.0, total])
	var neighbours := 0
	var pairs := 0
	for index in 10:
		for spot in 5:
			var loot_id := index * 100 + spot
			neighbours += 1 if _loot_of(STEPS[0], 42, loot_id).coins == _loot_of(STEPS[0], 43, loot_id).coins else 0
			pairs += 1
	_expect(failures, float(neighbours) / pairs < 0.4, "seeds 42 and 43 give the same coins for %d of %d containers: neighbouring seeds must be strangers" % [neighbours, pairs])
	var by_id := {}
	for loot_id in 50:
		by_id[_loot_of(STEPS[0], 42, loot_id).coins] = true
	_expect(failures, by_id.size() >= 4, "50 containers of one run hold only %d different coin counts" % by_id.size())
	for step: String in STEPS.slice(1):
		for chain_seed in range(1, 41):
			for loot_id in 25:
				_expect(failures, _loot_of(step, chain_seed, loot_id).coins == _loot_of(STEPS[0], chain_seed, loot_id).coins, "%s seed %d id %d: another first draw than step 0's coins" % [step, chain_seed, loot_id])
	var row := ""
	for loot_id in 40:
		row += str(_loot_of(STEPS[0], 42, loot_id).coins)
	_note("%d containers (seeds 1-60, 10 rooms, 5 spots): %s coins; seeds 42 and 43 agree on %d of %d" % [total, ", ".join(counts.keys().map(func(coins: int) -> String: return "%d: %.1f %%" % [coins, 100.0 * counts[coins] / total])), neighbours, pairs])
	_note("seed 42, containers 0 to 39: %s" % row)
	return failures

## The real level, twice on one seed: every container of the run opened by hand, in order, and the coins, items and spiders written down.
func _loot_of_run(chain_seed: int) -> Array:
	var main := await _load_step(FINAL_STEP, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
	var level: Node3D = main.get_node("Level")
	_open_every_door(level)
	var written: Array = []
	for index: int in level.rooms:
		var room: Node3D = level.rooms[index]
		for child in room.get_children():
			var reach := child.get_node_or_null("Reach")
			if reach == null or reach.get_script() == null or not (reach.get_script() as Script).resource_path.ends_with("/searchable.gd"):
				continue
			reach.open()
			var item: Variant = reach.item
			written.append([index, reach.loot_id, reach.coins, str(item.id) if item != null else "", reach.has_spider, reach.skitter != null])
	await _unload(main)
	return written

func test_the_loot_of_a_run_is_seeded() -> Array[String]:
	var failures: Array[String] = []
	var total := 0
	var runs := {}
	for chain_seed: int in [42, 7, 141]:
		var one := await _loot_of_run(chain_seed)
		var two := await _loot_of_run(chain_seed)
		_expect(failures, one == two, "seed %d: two runs opened the same containers and found %s and %s" % [chain_seed, one.slice(0, 3), two.slice(0, 3)])
		_expect(failures, one.size() > 0, "seed %d: no container in the run" % chain_seed)
		var expected_ok := true
		for entry: Array in one:
			var loot := _loot_of(FINAL_STEP, chain_seed, entry[1])
			var holds_spider: bool = loot.spider and entry[5] # only a dresser has a Skitter node: a cupboard whose id picks the spider gives its loot
			expected_ok = expected_ok and entry[4] == holds_spider and (entry[4] or (entry[2] == loot.coins and entry[3] == loot.item))
		_expect(failures, expected_ok, "seed %d: a container holds other loot than the seeded functions give" % chain_seed)
		total += one.size()
		runs[chain_seed] = one
	_expect(failures, runs[42] != runs[7] and runs[7] != runs[141], "different seeds gave the same loot")
	_note("seeds 42, 7 and 141, every container of the run opened twice: the same coins, items and spiders both times and the ones the seeded functions name; %d containers in all" % roundi(total / 3.0))
	return failures

## Plans only: how often containers, their loot and locked doors come up in a run of the final step (seeds 1-200, goal room 20, the lock chance
## 0.4 of the level). A lockpick is only worth something with a locked door at or after the room it lies in, so that is counted too.
func test_how_often_loot_comes_up() -> Array[String]:
	var failures: Array[String] = []
	var prop_sets := _prop_sets(FINAL_STEP)
	var runs := 0
	var containers := 0
	var most := 0
	var least := 1000
	var coins := 0
	var counts := {"flashlight": 0, "battery": 0, "vitamins": 0, "lockpick": 0, "lighter": 0, "": 0}
	var spiders := 0
	var runs_without := {"flashlight": 0, "vitamins": 0, "lockpick": 0, "lighter": 0}
	var locked := 0
	var most_locked := 0
	var least_locked := 1000
	var runs_without_lock := 0
	var runs_with_a_use := 0
	var closets := 0
	var beds := 0
	for chain_seed in range(1, PLAN_SEEDS + 1):
		if chain_seed % 20 == 0:
			await process_frame
		var here := 0
		var found := {"flashlight": 0, "vitamins": 0, "lockpick": 0, "lighter": 0}
		var first_pick := -1
		var last_lock := -1
		var locks_here := 0
		for plan: Object in _run_plans(FINAL_STEP, chain_seed):
			closets += _count_prop(plan, prop_sets, "closet.tscn")
			beds += _count_prop(plan, prop_sets, "bed.tscn")
			if plan.locked:
				locks_here += 1
				last_lock = plan.index
			for spot: int in range(plan.props.size()):
				if plan.props[spot] == Chain.NO_PROP:
					continue
				var file := ((prop_sets[plan.type].scenes[plan.props[spot]]) as PackedScene).resource_path.get_file()
				if file != "dresser.tscn" and file != "cupboard.tscn":
					continue
				var loot := _loot_of(FINAL_STEP, chain_seed, plan.index * 100 + spot)
				here += 1
				if loot.spider and file == "dresser.tscn": # only a dresser has a Skitter node
					spiders += 1
					continue
				coins += loot.coins
				counts[loot.item] += 1
				if found.has(loot.item):
					found[loot.item] += 1
				if loot.item == "lockpick" and first_pick < 0:
					first_pick = plan.index
		runs += 1
		containers += here
		most = maxi(most, here)
		least = mini(least, here)
		for item_id: String in runs_without:
			runs_without[item_id] += 1 if found[item_id] == 0 else 0
		locked += locks_here
		most_locked = maxi(most_locked, locks_here)
		least_locked = mini(least_locked, locks_here)
		runs_without_lock += 1 if locks_here == 0 else 0
		runs_with_a_use += 1 if first_pick >= 0 and last_lock >= first_pick else 0
	_expect(failures, containers > 0 and coins > 0 and spiders > 0 and counts.values().all(func(count: int) -> bool: return count > 0), "%d containers, %d coins, %d spiders, items %s in %d runs: a figure is missing" % [containers, coins, spiders, counts, runs])
	_expect(failures, locked > 0 and runs_with_a_use > 0, "%d locked doors in %d runs, %d runs with a lockpick before a locked door: the lockpick has nothing to open" % [locked, runs, runs_with_a_use])
	_note("final step, seeds 1-%d, goal room %d: %.1f containers per run (least %d, most %d), %.1f coins, %.2f flashlights, %.2f batteries, %.2f vitamins, %.2f lockpicks, %.2f lighters, %.2f spiders and %.1f empty containers per run; runs without a flashlight %d, without vitamins %d, without a lockpick %d, without a lighter %d; %.1f closets and %.1f beds per run" % [PLAN_SEEDS, GOAL_ROOM, float(containers) / runs, least, most, float(coins) / runs, float(counts["flashlight"]) / runs, float(counts["battery"]) / runs, float(counts["vitamins"]) / runs, float(counts["lockpick"]) / runs, float(counts["lighter"]) / runs, float(spiders) / runs, float(counts[""]) / runs, runs_without["flashlight"], runs_without["vitamins"], runs_without["lockpick"], runs_without["lighter"], float(closets) / runs, float(beds) / runs])
	_note("locked doors (lock chance 0.4): %.2f per run (least %d, most %d), %d runs without one; in %d of %d runs a lockpick lies in a room at or before a locked door" % [float(locked) / runs, least_locked, most_locked, runs_without_lock, runs_with_a_use, runs])
	return failures

## Item is data: a Resource with an id, a title, an icon and a model. Every item is a file; the loot table lists them. The flashlight runs
## flashlight.gd (unique), the battery battery.gd, the vitamins vitamins.gd; the lockpick is plain data (item.gd): the door uses it. From step 2 on the
## lighter runs lighter.gd (unique).
func test_item_resources(step: String) -> Array[String]:
	var failures: Array[String] = []
	var item_script := "res://steps/%s/item.gd" % step
	var entries: Array = TABLES[step]
	for entry: Array in entries:
		var item_id: String = entry[0]
		var item := load("res://steps/%s/items/%s.tres" % [step, item_id]) as Resource
		_expect(failures, item != null and item is Resource, "%s: items/%s.tres is no Resource" % [step, item_id])
		if item == null:
			continue
		var script_path := (item.get_script() as Script).resource_path
		var own_script := item_script if item_id == "lockpick" else "res://steps/%s/%s.gd" % [step, item_id]
		_expect(failures, script_path == own_script, "%s: %s runs %s, expected %s" % [step, item_id, script_path, own_script])
		_expect(failures, item.get("id") == StringName(item_id) and item.get("title") == TITLES[item_id], "%s: %s has the id %s and the title '%s'" % [step, item_id, item.get("id"), item.get("title")])
		var icon := item.get("icon") as Texture2D
		_expect(failures, icon != null and icon.resource_path == "res://steps/%s/items/%s.png" % [step, item_id] and icon.get_size() == Vector2(256, 128), "%s: %s has the icon %s (%s), expected items/%s.png of 256 x 128 pixels" % [step, item_id, icon.resource_path if icon != null else "(none)", icon.get_size() if icon != null else Vector2.ZERO, item_id])
		_expect(failures, (item.get("unique") == true) == (item_id in ["flashlight", "lighter"]), "%s: %s has unique %s" % [step, item_id, item.get("unique")])
		var model := (item.get("model") as PackedScene).instantiate() as Node3D
		var meshes := model.find_children("*", "MeshInstance3D", true, false)
		_expect(failures, meshes.size() >= 4 and model.find_children("*", "CollisionObject3D", true, false).is_empty(), "%s: the %s model has %d meshes and %s a collision object: a picture, not a body" % [step, item_id, meshes.size(), "no" if model.find_children("*", "CollisionObject3D", true, false).is_empty() else "has"])
		_note("%s: %s is %s with the icon %s (%s) and a model of %d meshes, %s" % [step, item_id, script_path.get_file(), icon.resource_path.get_file() if icon != null else "(none)", icon.get_size() if icon != null else Vector2.ZERO, meshes.size(), _size_text(_visual_bounds(model))])
		model.free()
	for missing: String in TITLES:
		if not entries.any(func(entry: Array) -> bool: return entry[0] == missing):
			_expect(failures, not FileAccess.file_exists("res://steps/%s/items/%s.tres" % [step, missing]), "%s has items/%s.tres before its step" % [step, missing])
	var table := load("res://steps/%s/loot_table.tres" % step) as Resource
	var items: Array = table.get("items")
	var weights: Array = table.get("weights")
	var same := items.size() == entries.size() and weights.size() == entries.size()
	for i in mini(items.size(), entries.size()):
		same = same and String((items[i] as Resource).get("id")) == entries[i][0] and i < weights.size() and is_equal_approx(weights[i], entries[i][1])
	_expect(failures, same and is_equal_approx(float(table.get("empty_weight")), EMPTY_WEIGHT) and int(table.get("min_coins")) == 1 and int(table.get("max_coins")) == 5, "%s: the loot table lists %s with the weights %s and the empty weight %s, expected %s and %s" % [step, items.map(func(item: Resource) -> String: return String(item.get("id"))), weights, table.get("empty_weight"), entries, EMPTY_WEIGHT])
	_expect(failures, table.get("spider_chance") != null and is_equal_approx(float(table.get("spider_chance")), SPIDER_CHANCE), "%s: spider_chance is %s, tutorial 15's is %s in every step" % [step, table.get("spider_chance"), SPIDER_CHANCE])
	return failures

## The odds of the loot table over 4000 containers (seeds 1-80, ids 0-49) by the weights of the step (TABLES); the coins do not depend on the item
## and are step 0's in every step; a step with step 0's table picks step 0's items, a step with the lighter picks what step 2 picks (the
## spider has a stream of its own).
func test_the_loot_table_odds(step: String) -> Array[String]:
	var failures: Array[String] = []
	var entries: Array = TABLES[step]
	var total_weight := EMPTY_WEIGHT
	for entry: Array in entries:
		total_weight += float(entry[1])
	var expected := {}
	for entry: Array in entries:
		expected[entry[0]] = float(entry[1]) / total_weight
	expected[""] = EMPTY_WEIGHT / total_weight
	var counts := {}
	var coin_sums := {}
	for item_id: String in expected:
		counts[item_id] = 0
		coin_sums[item_id] = 0
	var total := 0
	for chain_seed in range(1, 81):
		for loot_id in 50:
			var loot := _loot_of(step, chain_seed, loot_id)
			counts[loot.item] += 1
			coin_sums[loot.item] += loot.coins
			total += 1
			if loot_id % 10 == 0:
				var same_table := STEPS[0] if TABLES[step] == TABLES[STEPS[0]] else LIGHTER_STEPS[0]
				_expect(failures, loot.coins == _loot_of(STEPS[0], chain_seed, loot_id).coins, "seed %d id %d: %s draws other coins than step 0" % [chain_seed, loot_id, step])
				_expect(failures, loot.item == _loot_of(same_table, chain_seed, loot_id).item, "seed %d id %d: %s picks another item than %s" % [chain_seed, loot_id, step, same_table])
		if chain_seed % 10 == 0:
			await process_frame
	var text: Array[String] = []
	for item_id: String in expected:
		var share := float(counts[item_id]) / total
		_expect(failures, absf(share - expected[item_id]) < 0.03, "'%s' came up %.1f %% of %d containers, expected %.0f %%" % [item_id, share * 100.0, total, expected[item_id] * 100.0])
		var mean := float(coin_sums[item_id]) / maxi(counts[item_id], 1)
		_expect(failures, absf(mean - 3.0) < 0.35, "'%s': %.2f coins on average, expected 3.0: the coins and the item must not depend on each other" % [item_id, mean])
		text.append("%s %.1f %% (expected %.1f %%, mean coins %.2f)" % [item_id if item_id != "" else "nothing", 100.0 * counts[item_id] / total, 100.0 * expected[item_id], mean])
	_note("%s, %d containers: %s (weights %s and nothing %.0f)" % [step, total, ", ".join(text), ", ".join(entries.map(func(entry: Array) -> String: return "%s %.0f" % [entry[0], entry[1]])), EMPTY_WEIGHT])
	return failures

## Five slots, add() fills the first free one and says no when all are full; a full inventory leaves the item in the container and the
## HUD says so; a free slot takes it on the next F.
func test_inventory_slots(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var inventory: Node = level.inventory
	var searcher: Node = level.searcher
	var notice := main.get_node("HUD/NoticeLabel") as Label
	var flashlight := load("res://steps/%s/items/flashlight.tres" % step) as Resource
	var battery := load("res://steps/%s/items/battery.tres" % step) as Resource
	var changes := {"count": 0}
	inventory.changed.connect(func() -> void: changes["count"] += 1)
	_expect(failures, inventory.size == 5 and inventory.slots.size() == 5 and inventory.slots.all(func(slot: Variant) -> bool: return slot == null) and inventory.coins == 0, "the inventory has size %d, %d slots, %d coins at the start" % [inventory.size, inventory.slots.size(), inventory.coins])
	for i in 5:
		var accepted: bool = inventory.add(flashlight if i == 0 else battery)
		_expect(failures, accepted and inventory.slots[i] == (flashlight if i == 0 else battery), "add() number %d: accepted %s, slot holds %s" % [i + 1, accepted, inventory.slots[i]])
	_expect(failures, changes["count"] == 5, "changed went out %d times for five items" % changes["count"])
	var sixth: bool = inventory.add(battery)
	_expect(failures, not sixth and changes["count"] == 5 and inventory.slots[0] == flashlight and inventory.slots[1] == battery, "a sixth item: accepted %s, changed %d times" % [sixth, changes["count"]])
	inventory.slots[2] = null
	var refilled: bool = inventory.add(battery)
	_expect(failures, refilled and inventory.slots[2] == battery, "with slot 3 free add() put the item into slot %d" % inventory.slots.find(battery, 2))
	inventory.reset()
	_expect(failures, inventory.slots.all(func(slot: Variant) -> bool: return slot == null) and inventory.coins == 0, "reset() left items or coins")
	# A full inventory in the level: five batteries, and a drawer with a flashlight.
	for i in 5:
		inventory.add(battery)
	var loot_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.item == "flashlight" and not loot.spider)
	var expected := _loot_of(step, level.chain_seed, loot_id)
	_fast_forward(true)
	await _clear_containers(level)
	var spot := _container_ahead(level, step, "dresser", loot_id)
	var reach := spot.get_node("Reach")
	await _ticks(5)
	var refusals := {"count": 0}
	searcher.refused.connect(func() -> void: refusals["count"] += 1)
	await _action("search")
	await _until(func() -> bool: return inventory.coins == expected.coins, 200)
	await _ticks(3)
	_expect(failures, inventory.coins == expected.coins and reach.item != null and reach.item.id == &"flashlight" and refusals["count"] == 1, "full inventory: %d coins (expected %d), the item %s stayed in the container, %d refusals" % [inventory.coins, expected.coins, reach.item, refusals["count"]])
	_expect(failures, notice.visible and notice.text == "Inventory full" and is_instance_valid(reach.item_model) and not (reach.item_model as Node).is_queued_for_deletion(), "full inventory: the notice says '%s' (visible %s), the model of the item %s" % [notice.text, notice.visible, "is there" if is_instance_valid(reach.item_model) else "is gone"])
	inventory.slots[3] = null
	inventory.changed.emit()
	await _action("search")
	await _ticks(3)
	_expect(failures, inventory.slots[3] != null and inventory.slots[3].id == &"flashlight" and reach.item == null and inventory.coins == expected.coins, "a free slot: slot 4 holds %s, the container holds %s, %d coins (still %d)" % [inventory.slots[3], reach.item, inventory.coins, expected.coins])
	_note("%s: five slots, a sixth add() says no; with all five full F took the %d coins, left the flashlight in the drawer and the screen said 'Inventory full'; with slot 4 free the next F took it" % [step, expected.coins])
	_fast_forward(false)
	await _unload(main)
	return failures

## The key's pickup sound plays when an F took something (the coins, the item) and never when it took nothing: a second F at a drawer
## whose item was refused (all five slots full) is silent, and an F at an emptied one is silent. `Searchable.take` says whether it
## took anything and `Searcher._take` plays the sound on that. The sound is read at normal speed (it is 0.34 s long).
func test_a_refused_f_plays_no_sound(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var inventory: Node = level.inventory
	var searcher: Node = level.searcher
	var pickup := (level.player as Node).get_node("KeyPickup") as AudioStreamPlayer
	var battery := load("res://steps/%s/items/battery.tres" % step) as Resource
	_expect(failures, pickup.stream != null and pickup.stream.get_length() > 0.3 and not pickup.playing, "the pickup sound is %s, %.2f s, and plays before any F: %s" % [pickup.stream, pickup.stream.get_length() if pickup.stream != null else 0.0, pickup.playing])
	for i in 5:
		inventory.add(battery)
	var loot_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.item == "flashlight" and not loot.spider)
	var expected := _loot_of(step, level.chain_seed, loot_id)
	await _clear_containers(level)
	var spot := _container_ahead(level, step, "dresser", loot_id)
	var reach := spot.get_node("Reach")
	await _ticks(5)
	var refusals := {"count": 0}
	searcher.refused.connect(func() -> void: refusals["count"] += 1)
	# The first F opens the drawer; the coins are taken and the flashlight is refused: something was taken, so the sound plays.
	await _action("search")
	await _until(func() -> bool: return inventory.coins == expected.coins, 200)
	await _ticks(2)
	var first_played := pickup.playing
	_expect(failures, first_played and reach.item != null and refusals["count"] == 1, "the F that took %d coins and refused the flashlight: the sound plays %s, the drawer holds %s, %d refusals" % [inventory.coins, first_played, reach.item, refusals["count"]])
	# A second F: nothing to take, the flashlight is refused again: no sound.
	pickup.stop()
	await _action("search")
	await _ticks(3)
	var second_played := pickup.playing
	_expect(failures, not second_played and reach.item != null and refusals["count"] == 2 and inventory.coins == expected.coins, "a second F with all five slots full: the sound plays %s (expected no), the drawer holds %s, %d refusals, %d coins (still %d)" % [second_played, reach.item, refusals["count"], inventory.coins, expected.coins])
	# A slot is free: this F takes the flashlight and the sound plays.
	inventory.slots[3] = null
	inventory.changed.emit()
	await _action("search")
	await _ticks(2)
	var third_played := pickup.playing
	_expect(failures, third_played and reach.item == null and inventory.slots[3] != null and inventory.slots[3].id == &"flashlight", "an F with slot 4 free: the sound plays %s, the drawer holds %s, slot 4 holds %s" % [third_played, reach.item, inventory.slots[3]])
	# An F at the emptied drawer does nothing and says nothing.
	pickup.stop()
	await _action("search")
	await _ticks(3)
	var fourth_played := pickup.playing
	_expect(failures, not fourth_played, "an F at the emptied drawer: the sound plays %s (expected no)" % fourth_played)
	# Searchable.take says what it did: the coins and the item true, the refusal and the emptied drawer false.
	spot.queue_free()
	await _ticks(3)
	searcher.reset()
	inventory.reset()
	for i in 5:
		inventory.add(battery)
	var other := _container_ahead(level, step, "dresser", loot_id)
	var other_reach := other.get_node("Reach")
	other_reach.call("open")
	var took_coins: Variant = other_reach.call("take", inventory)
	var took_nothing: Variant = other_reach.call("take", inventory)
	inventory.slots[0] = null
	var took_item: Variant = other_reach.call("take", inventory)
	var took_emptied: Variant = other_reach.call("take", inventory)
	_expect(failures, took_coins == true and took_nothing == false and took_item == true and took_emptied == false, "take() said %s for the coins (expected true), %s for the refused item (false), %s for the item with a free slot (true), %s for the emptied drawer (false)" % [took_coins, took_nothing, took_item, took_emptied])
	_note("%s: F with the five slots full: the %d coins were taken and the sound played, the second F took nothing and was silent, the F with a free slot took the flashlight and the sound played, the F at the emptied drawer was silent; take() answers true, false, true, false" % [step, expected.coins])
	await _unload(main)
	return failures

## The bar on the screen: five slots numbered 1 to 5, the icon and the title of a held item, an empty slot dark.
func test_inventory_bar() -> Array[String]:
	var failures: Array[String] = []
	var step := FINAL_STEP
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var inventory: Node = level.inventory
	var bar := main.get_node("HUD/InventoryBar") as Control
	await _wait_physics(5)
	_expect(failures, bar.get_child_count() == 5, "the bar has %d slots, expected 5" % bar.get_child_count())
	var width := bar.offset_right - bar.offset_left
	_expect(failures, is_equal_approx(bar.anchor_left, 0.5) and is_equal_approx(bar.anchor_right, 0.5) and is_equal_approx(bar.anchor_top, 1.0) and is_equal_approx(bar.anchor_bottom, 1.0) and is_equal_approx(bar.offset_left, -bar.offset_right), "the bar is anchored at %s to %s (x) and %s to %s (y), offsets %s to %s: expected centred on the bottom edge" % [bar.anchor_left, bar.anchor_right, bar.anchor_top, bar.anchor_bottom, bar.offset_left, bar.offset_right])
	_expect(failures, bar.offset_bottom <= -16.0 and bar.get_combined_minimum_size().x <= width, "the bar ends %s px above the bottom edge and needs %s px of its %s" % [-bar.offset_bottom, bar.get_combined_minimum_size().x, width])
	var notice := main.get_node("HUD/NoticeLabel") as Control
	_expect(failures, is_equal_approx(notice.anchor_top, 1.0) and is_equal_approx(notice.anchor_bottom, 1.0) and notice.offset_bottom <= bar.offset_top, "the notice label (\"Inventory full\") is anchored at %s to %s (y) with its bottom at %s, the bar's top is at %s: expected the notice above the bar at every window size" % [notice.anchor_top, notice.anchor_bottom, notice.offset_bottom, bar.offset_top])
	var flashlight := load("res://steps/%s/items/flashlight.tres" % step) as Resource
	var battery := load("res://steps/%s/items/battery.tres" % step) as Resource
	var vitamins := load("res://steps/%s/items/vitamins.tres" % step) as Resource
	var lockpick := load("res://steps/%s/items/lockpick.tres" % step) as Resource
	inventory.add(vitamins)
	inventory.add(lockpick)
	inventory.add(flashlight)
	inventory.add(battery)
	var shown: Array[String] = []
	for i in 5:
		var slot := bar.get_child(i)
		var number := slot.get_node("Rows/Number") as Label
		var icon := slot.get_node("Rows/Icon") as TextureRect
		var title := slot.get_node("Rows/Title") as Label
		_expect(failures, number.text == str(i + 1), "slot %d says '%s' as its number" % [i + 1, number.text])
		var held: Resource = inventory.slots[i]
		if held != null:
			_expect(failures, icon.texture != null and icon.texture == held.icon and title.text == held.title and icon.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "slot %d shows the icon %s and '%s', the item is %s '%s'" % [i + 1, icon.texture, title.text, held.icon, held.title])
			shown.append("%s %s" % [title.text, icon.texture.get_size()])
		else:
			_expect(failures, icon.texture == null and title.text == "", "empty slot %d shows %s '%s'" % [i + 1, icon.texture, title.text])
	inventory.reset()
	_expect(failures, (bar.get_child(0).get_node("Rows/Title") as Label).text == "" and (bar.get_child(1).get_node("Rows/Title") as Label).text == "" and (bar.get_child(0).get_node("Rows/Icon") as TextureRect).texture == null, "after reset() the bar still shows titles or icons")
	_note("the bar: five slots numbered 1 to 5, %.0f px wide and centred %.0f px above the bottom edge of the window (the slots need %.0f px); it shows %s as icon and title, empty slots dark; the notice label ends %.0f px above the bar's top edge (bottom anchored, so at every window size)" % [width, -bar.offset_bottom, bar.get_combined_minimum_size().x, shown, bar.offset_top - notice.offset_bottom])
	await _unload(main)
	return failures

## Using items: the number key of the slot calls Item.use(); vitamins heal 35 (at most to 100), speed the player up by 1.5 for 10 s and are
## used up; an empty slot and the death screen do nothing; R ends the boost.
func test_vitamins(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var health: Node = level.health
	var inventory: Node = level.inventory
	var boost_label := main.get_node("HUD/Stats/BoostLabel") as Label
	var vitamins := load("res://steps/%s/items/vitamins.tres" % step) as Resource
	_fast_forward(true)
	await _clear_containers(level)
	_expect(failures, float(vitamins.get("heal")) == HEAL_AMOUNT and is_equal_approx(float(vitamins.get("boost")), BOOST_SCALE) and is_equal_approx(float(vitamins.get("boost_time")), 10.0), "the vitamins heal %s, boost %s for %s s" % [vitamins.get("heal"), vitamins.get("boost"), vitamins.get("boost_time")])
	await _action("slot_1")
	_expect(failures, health.health == 100 and player.speed_scale == 1.0 and not boost_label.visible, "an empty slot did something: health %d, speed scale %s" % [health.health, player.speed_scale])
	inventory.add(vitamins)
	inventory.add(vitamins)
	health.hurt(50, "Test")
	await _action("slot_1")
	_expect(failures, health.health == 50 + HEAL_AMOUNT and inventory.slots[0] == null and inventory.slots[1] == vitamins, "slot 1: health %d (expected %d), slot 1 %s, slot 2 %s" % [health.health, 50 + HEAL_AMOUNT, inventory.slots[0], inventory.slots[1]])
	_expect(failures, is_equal_approx(player.speed_scale, BOOST_SCALE) and player.boost_left > 9.8 and player.boost_left <= 10.0, "the boost is %s for %.2f s" % [player.speed_scale, player.boost_left])
	await _ticks(2)
	_expect(failures, boost_label.visible and boost_label.text.begins_with("Boost "), "the boost line says '%s' (visible %s)" % [boost_label.text, boost_label.visible])
	Input.action_press("move_forward")
	await _ticks(12)
	var boosted := Vector2(player.velocity.x, player.velocity.z).length()
	Input.action_release("move_forward")
	_expect(failures, absf(boosted - WALK_SPEED * BOOST_SCALE) < 0.1, "boosted, the walking speed is %.2f m/s, expected %.2f" % [boosted, WALK_SPEED * BOOST_SCALE])
	await _ticks(10)
	# A second portion at full health: it heals nothing past the top, uses itself up and starts the 10 s again.
	health.reset()
	await _action("slot_2")
	_expect(failures, health.health == 100 and inventory.slots[1] == null and player.boost_left > 9.8, "a second portion at full health: health %d, slot 2 %s, boost %.2f s" % [health.health, inventory.slots[1], player.boost_left])
	var second_at := Engine.get_physics_frames()
	var ended := await _until(func() -> bool: return player.boost_left == 0.0, BOOST_TICKS + 60)
	var lasted := Engine.get_physics_frames() - second_at
	_expect(failures, ended and absi(lasted - BOOST_TICKS) <= 8 and player.speed_scale == 1.0, "the boost ended after %d ticks (%.2f s), speed scale %s; expected %d (10 s) and 1.0" % [lasted, lasted / 60.0, player.speed_scale, BOOST_TICKS])
	await _ticks(2)
	_expect(failures, not boost_label.visible, "the boost line still shows after the boost")
	Input.action_press("move_forward")
	await _ticks(12)
	var plain_speed := Vector2(player.velocity.x, player.velocity.z).length()
	Input.action_release("move_forward")
	_expect(failures, absf(plain_speed - WALK_SPEED) < 0.1, "after the boost the walking speed is %.2f m/s, expected %.2f" % [plain_speed, WALK_SPEED])
	# Dead: the number key does nothing. R ends a boost.
	inventory.add(vitamins)
	health.hurt(100, "Test")
	_expect(failures, level.state == STATE_DEAD, "the player did not die")
	await _action("slot_1")
	_expect(failures, inventory.slots[0] == vitamins and player.speed_scale == 1.0, "the number key on the death screen used the item")
	await _action("regenerate")
	inventory.add(vitamins)
	await _action("slot_1")
	_expect(failures, player.speed_scale == BOOST_SCALE, "no boost in the new run")
	await _action("regenerate")
	_expect(failures, player.speed_scale == 1.0 and player.boost_left == 0.0 and inventory.slots.all(func(slot: Variant) -> bool: return slot == null), "R left the speed scale %s, %.2f s of boost" % [player.speed_scale, player.boost_left])
	_note("%s: at 50 health slot 1 healed to %d, the boost took the walking speed from %.1f to %.2f m/s and ended after %d ticks (%.2f s); a second portion at full health stayed at 100, used itself up; an empty slot and the death screen did nothing; R ended the boost" % [step, 50 + HEAL_AMOUNT, plain_speed, boosted, lasted, lasted / 60.0])
	_fast_forward(false)
	await _unload(main)
	return failures

## The lockpick: a locked door and no key. The level asks the keys first, then the inventory; a lockpick is used up by the door and never by
## the number key (its use() says no).
func test_lockpick(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var inventory: Node = level.inventory
	var door: Node = level.rooms[0].door
	var vitamins := load("res://steps/%s/items/vitamins.tres" % step) as Resource
	var lockpick := load("res://steps/%s/items/lockpick.tres" % step) as Resource
	var blocked := {"count": 0}
	level.door_blocked.connect(func() -> void: blocked["count"] += 1)
	level.keys = 0
	door.lock()
	door.unlock_requested.emit()
	_expect(failures, door.locked and blocked["count"] == 1, "no key and no lockpick: the door is %s, blocked %d times" % ["locked" if door.locked else "open", blocked["count"]])
	inventory.add(vitamins)
	inventory.add(vitamins)
	inventory.add(lockpick)
	door.unlock_requested.emit()
	_expect(failures, not door.locked and inventory.slots[2] == null and inventory.slots[0] == vitamins and inventory.slots[1] == vitamins and blocked["count"] == 1 and level.keys == 0, "a lockpick in slot 3: the door is %s, slot 3 holds %s, blocked %d times, %d keys" % ["locked" if door.locked else "open", inventory.slots[2], blocked["count"], level.keys])
	door.lock()
	inventory.add(lockpick)
	level.keys = 1
	door.unlock_requested.emit()
	_expect(failures, not door.locked and level.keys == 0 and inventory.slots[2] == lockpick, "a key and a lockpick: the door is %s, %d keys left, slot 3 holds %s (the key is used first)" % ["locked" if door.locked else "open", level.keys, inventory.slots[2]])
	inventory.reset()
	inventory.add(lockpick)
	await _action("slot_1")
	_expect(failures, inventory.slots[0] == lockpick, "the number key used up the lockpick")
	_note("%s: no key and no lockpick: the door stays locked and blocks; a lockpick in slot 3 unlocks it and is used up (the vitamins stay); with a key the key goes first and the lockpick stays; slot 1 with a lockpick in it does nothing" % step)
	await _unload(main)
	return failures

## Skitter's odds: the spider has a stream of its own (the seed, "skitter", the loot id), about one drawer in twenty, the same every time,
## and it never changes what the container's loot stream draws.
func test_the_spider_is_seeded() -> Array[String]:
	var failures: Array[String] = []
	var seeds := _seeds_script(SKITTER_STEP)
	var spiders := 0
	var total := 0
	var with_coins := {1: [0, 0], 2: [0, 0], 3: [0, 0], 4: [0, 0], 5: [0, 0]}
	var same := true
	var first_ids: Array[int] = []
	for chain_seed in range(1, 81):
		for loot_id in 50:
			var now := _loot_of(SKITTER_STEP, chain_seed, loot_id)
			var before := _loot_of(LIGHTER_STEPS[0], chain_seed, loot_id) # the same loot table, the spider carried from tutorial 14
			same = same and now == _loot_of(SKITTER_STEP, chain_seed, loot_id)
			_expect(failures, now.coins == before.coins and now.item == before.item, "seed %d id %d: the spider's stream changed the loot stream (%s against %s)" % [chain_seed, loot_id, now, before])
			total += 1
			spiders += 1 if now.spider else 0
			with_coins[now.coins][0] += 1
			with_coins[now.coins][1] += 1 if now.spider else 0
			if now.spider and chain_seed == 42:
				first_ids.append(loot_id)
			_expect(failures, seeds.call("child", chain_seed, "loot", loot_id) != seeds.call("child", chain_seed, "skitter", loot_id), "seed %d id %d: the loot stream and the spider stream have one seed" % [chain_seed, loot_id])
		if chain_seed % 10 == 0:
			await process_frame
		if failures.size() > 8:
			return failures
	_expect(failures, same, "the same seed and id gave two answers")
	var rate := float(spiders) / total
	_expect(failures, rate > 0.035 and rate < 0.065, "%d spiders in %d containers (%.1f %%), expected about 5 %%" % [spiders, total, rate * 100.0])
	var worst := 0.0
	for coins: int in with_coins:
		var share := float(with_coins[coins][1]) / maxi(with_coins[coins][0], 1)
		worst = maxf(worst, absf(share - SPIDER_CHANCE))
		_expect(failures, absf(share - SPIDER_CHANCE) < 0.03, "%d coins: the spider sits in %.1f %% of such containers, expected about 5 %%: the spider must not depend on the loot" % [coins, share * 100.0])
	_note("%d containers (seeds 1-80, ids 0-49): %d spiders (%.1f %%, the chance is %.2f); the share per coin count is within %.1f points of it; on seed 42 the spiders sit in the containers %s of the first 50; the coins and items of a container are the ones step 0 picks" % [total, spiders, rate * 100.0, SPIDER_CHANCE, worst * 100.0, first_ids])
	return failures

## Skitter in the real level: a drawer with the spider shows it and no loot, after the showing the spider jumps at the face in 0.35 s, bites
## for 10, kicks the view and goes home in 0.5 s; F again does nothing. With 10 health the bite kills and the cause is Skitter.
func test_skitter_bites(step: String) -> Array[String]:
	var failures: Array[String] = []
	var causes: Array[String] = []
	for health_before: int in [100, 10]:
		var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
		var level: Node3D = main.get_node("Level")
		var player: CharacterBody3D = level.player
		var health: Node = level.health
		var inventory: Node = level.inventory
		var hud := main.get_node("HUD")
		var eyes := player.get_node("Head/Camera3D") as Camera3D
		var loot_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.spider)
		_expect(failures, loot_id >= 0, "no container of seed %d holds the spider" % level.chain_seed)
		health.hurt(100 - health_before, "Test")
		_fast_forward(true)
		await _clear_containers(level)
		var spot := _container_ahead(level, step, "dresser", loot_id)
		var reach := spot.get_node("Reach")
		var skitter := reach.skitter as Node3D
		var contents := reach.contents as Node3D
		await _ticks(5)
		_expect(failures, skitter != null and not skitter.visible, "the spider is %s before the drawer opens" % ["visible" if skitter != null and skitter.visible else "missing"])
		var home := skitter.global_position
		var home_set := false
		var pressed_at := Engine.get_physics_frames()
		await _action("search")
		_expect(failures, reach.has_spider and skitter.visible and reach.coins == 0 and reach.item == null and contents.get_child_count() == 0, "a drawer with the spider: has_spider %s, visible %s, %s coins, %d models" % [reach.has_spider, skitter.visible, reach.coins, contents.get_child_count()])
		var bitten_at := -1
		var nearest := INF
		var widest := eyes.fov
		var home_at := -1
		while Engine.get_physics_frames() - pressed_at < 300 and home_at < 0:
			await _ticks(1)
			var elapsed := Engine.get_physics_frames() - pressed_at
			if not home_set and elapsed >= 50:
				home = skitter.global_position # the drawer is open and the spider rests in it
				home_set = true
			nearest = minf(nearest, skitter.global_position.distance_to(eyes.global_position))
			widest = maxf(widest, eyes.fov)
			if bitten_at < 0 and health.health < health_before:
				bitten_at = elapsed
			if bitten_at > 0 and home_set and skitter.global_position.distance_to(home) < 0.01:
				home_at = elapsed
			if level.state == STATE_DEAD and bitten_at < 0:
				bitten_at = elapsed
		_expect(failures, bitten_at > 0 and absi(bitten_at - (TAKEN_TICKS + JUMP_TICKS)) <= 8, "health %d: the bite came after %d ticks (%.2f s), expected %d (1.2 s showing, 0.35 s jump)" % [health_before, bitten_at, bitten_at / 60.0, TAKEN_TICKS + JUMP_TICKS])
		_expect(failures, health.health == maxi(health_before - SPIDER_DAMAGE, 0) and inventory.coins == 0, "health %d: %d left after the bite, %d coins (expected %d and 0)" % [health_before, health.health, inventory.coins, maxi(health_before - SPIDER_DAMAGE, 0)])
		_expect(failures, nearest < 0.4, "the spider came no closer than %.2f m to the eyes" % nearest)
		_expect(failures, widest > REST_FOV + 0.5, "no kick: the field of view stayed at %.1f" % widest)
		if health_before == 100:
			_expect(failures, home_at > 0 and absi(home_at - (TAKEN_TICKS + JUMP_TICKS + 9 + RETURN_TICKS)) <= 12, "the spider was back in its drawer after %d ticks (%.2f s), expected about %d" % [home_at, home_at / 60.0, TAKEN_TICKS + JUMP_TICKS + 9 + RETURN_TICKS])
			await _action("search")
			await _ticks(120)
			_expect(failures, health.health == 90 and level.state != STATE_DEAD, "F at the opened drawer bit again: health %d" % health.health)
			_note("%s, health 100: the spider showed 1.2 s, jumped (bite after %d ticks, %.2f s), came to %.2f m from the eyes, the view kicked to %.1f degrees, health 90, the spider was home after %d ticks (%.2f s); no coins; F again did nothing" % [step, bitten_at, bitten_at / 60.0, nearest, widest, home_at, home_at / 60.0])
		else:
			await _until(func() -> bool: return level.state == STATE_DEAD, 60)
			_expect(failures, level.state == STATE_DEAD and level.death_cause == "Skitter" and (hud.get_node("DeathPanel/Rows/DeathCause") as Label).text == "Hit by Skitter", "10 health: state %d, cause '%s', the screen says '%s'" % [level.state, level.death_cause, (hud.get_node("DeathPanel/Rows/DeathCause") as Label).text])
			causes.append(level.death_cause)
			_note("%s, health 10: the bite killed, the cause is '%s' and the screen says 'Hit by Skitter'" % [step, causes[0] if not causes.is_empty() else "(none)"])
		_fast_forward(false)
		await _unload(main)
	return failures

## Skitter's scene: a body with a head (two eyes, two fangs) and an abdomen, eight legs (four on each side, mirrored), each in two parts joined at a knee
## that is above the body, rooted at the head's side, the foot on the ground; in the dresser's drawer, hidden until it opens; the cupboard has none; steps 0 to 2 have none.
func test_skitter_nodes(step: String) -> Array[String]:
	var failures: Array[String] = []
	var dresser := (load("res://steps/%s/props/dresser.tscn" % step) as PackedScene).instantiate() as Node3D
	var cupboard := (load("res://steps/%s/props/cupboard.tscn" % step) as PackedScene).instantiate() as Node3D
	var skitter := dresser.get_node_or_null("Drawer/Skitter") as Node3D
	_expect(failures, skitter != null and not skitter.visible, "the dresser's Skitter is %s" % ["missing" if skitter == null else "visible at the start"])
	_expect(failures, cupboard.find_children("Skitter", "", true, false).is_empty() and cupboard.get_node("Reach").get("skitter") == null, "the cupboard has a Skitter")
	if skitter != null:
		_expect(failures, (skitter.get_script() as Script).resource_path == "res://steps/%s/skitter.gd" % step and dresser.get_node("Reach").get("skitter") == skitter, "the Reach's skitter is %s" % dresser.get_node("Reach").get("skitter"))
		var legs := skitter.get_node("Legs").get_children()
		var eyes := ["Body/EyeLeft", "Body/EyeRight"]
		var fangs := ["Body/FangLeft", "Body/FangRight"]
		var parts_ok := legs.size() == 8
		for part: String in eyes + fangs + ["Body/Abdomen", "Body/Head"]:
			parts_ok = parts_ok and skitter.get_node_or_null(part) is MeshInstance3D
		_expect(failures, parts_ok, "Skitter has %d legs, expected 8, and two eyes, two fangs, a head and an abdomen" % legs.size())
		_expect(failures, skitter.find_children("*", "CollisionObject3D", true, false).is_empty() and skitter.find_children("*", "Light3D", true, false).is_empty(), "Skitter has a collision object or a light")
		var eye_material := ((skitter.get_node("Body/EyeLeft") as MeshInstance3D).mesh as PrimitiveMesh).material as StandardMaterial3D
		_expect(failures, eye_material.emission_enabled and eye_material.emission.r > 0.9 and eye_material.emission.g < 0.4, "Skitter's eyes do not glow red")
		var body_box := _visual_bounds(skitter.get_node("Body") as Node3D)
		var head := skitter.get_node("Body/Head") as MeshInstance3D
		var head_box := _relative_transform(skitter, head) * head.mesh.get_aabb()
		var abdomen_top := (_relative_transform(skitter, skitter.get_node("Body/Abdomen") as Node3D) * ((skitter.get_node("Body/Abdomen") as MeshInstance3D).mesh.get_aabb())).end.y
		var lowest_knee := INF
		var longest_femur := 0.0
		var longest_tibia := 0.0
		for k in 4:
			var left := skitter.get_node_or_null("Legs/LegLeft%d" % k) as Node3D
			var right := skitter.get_node_or_null("Legs/LegRight%d" % k) as Node3D
			_expect(failures, left != null and right != null, "leg %d is missing on one side" % k)
			if left == null or right == null:
				continue
			var points := {}
			for leg: Node3D in [left, right]:
				var femur := leg.get_node("Femur") as MeshInstance3D
				var tibia := leg.get_node("Tibia") as MeshInstance3D
				_expect(failures, femur != null and tibia != null and leg.get_node("HipJoint") is MeshInstance3D and leg.get_node("KneeJoint") is MeshInstance3D, "%s has not two parts and two joints" % leg.name)
				var hip := _relative_transform(skitter, leg).origin
				var knee := _relative_transform(skitter, leg.get_node("Knee") as Node3D).origin
				var foot := _relative_transform(skitter, leg.get_node("Foot") as Node3D).origin
				points[leg.name] = [hip, knee, foot]
				_expect(failures, head_box.grow(0.001).has_point(hip), "%s: the hip %s is not in the head's box %s: the leg is not rooted at the body" % [leg.name, hip, head_box])
				_expect(failures, knee.y > abdomen_top + 0.01 and knee.y > body_box.end.y + 0.01, "%s: the knee is at %.3f m, the body ends at %.3f m: the knee is not above the body" % [leg.name, knee.y, body_box.end.y])
				_expect(failures, absf(foot.y) < 0.002, "%s: the foot is at %.4f m: not on the ground" % [leg.name, foot.y])
				for part: Array in [[femur, hip, knee], [tibia, knee, foot]]:
					var mesh_node := part[0] as MeshInstance3D
					var from: Vector3 = part[1]
					var to: Vector3 = part[2]
					var placed := _relative_transform(skitter, mesh_node)
					var middle := (from + to) / 2.0
					var along := (to - from).normalized()
					var length := (mesh_node.mesh as CylinderMesh).height
					_expect(failures, placed.origin.distance_to(middle) < 0.0005 and placed.basis.y.normalized().dot(along) > 0.9999 and absf(length - from.distance_to(to)) < 0.0005, "%s %s: its middle is %.4f m from the middle of the joints, its axis %.5f along them, its length %.4f against %.4f: the part does not join its two joints" % [leg.name, mesh_node.name, placed.origin.distance_to(middle), placed.basis.y.normalized().dot(along), length, from.distance_to(to)])
				lowest_knee = minf(lowest_knee, knee.y)
				longest_femur = maxf(longest_femur, hip.distance_to(knee))
				longest_tibia = maxf(longest_tibia, knee.distance_to(foot))
			var l: Array = points[left.name]
			var r: Array = points[right.name]
			var mirrored := true
			for j in 3:
				mirrored = mirrored and absf((l[j] as Vector3).x + (r[j] as Vector3).x) < 0.0005 and absf((l[j] as Vector3).y - (r[j] as Vector3).y) < 0.0005 and absf((l[j] as Vector3).z - (r[j] as Vector3).z) < 0.0005
			_expect(failures, mirrored and (l[2] as Vector3).x < 0.0 and (r[2] as Vector3).x > 0.0, "legs %d: the left and the right leg are not mirrors of each other (left %s, right %s)" % [k, l, r])
		var spider_bounds := _visual_bounds(skitter)
		var drawer_inside := _visual_bounds(dresser.get_node("Drawer") as Node3D, [])
		_note("%s, Skitter: eight legs (four on each side, each the mirror of the other), each in two parts with a knee joint: the knees at least %.3f m up where the body ends at %.3f m, the feet on the ground, the hips in the head's box; the longest femur %.3f m, the longest tibia %.3f m; two glowing red eyes, two fangs, a head and an abdomen, no collision and no light, %s; hidden in the dresser's Drawer until it opens" % [step, lowest_knee, body_box.end.y, longest_femur, longest_tibia, _size_text(spider_bounds)])
		_note("the drawer with the spider in it measures %s" % _size_text(drawer_inside))
	dresser.free()
	cupboard.free()
	return failures

## The debug view of the jump (`tools/skitter_arc_view.gd`, a take helper for the slow-motion take of `_arc`): it is off by default (no file of a step names it, the
## main scene holds none); built for a dresser with the spider it has the three spheres and 21 dots, the dots are the path of the spider's own `_arc` at equal steps of t
## (the formula of the voice, computed here again from `home`, `bend` and `face`), the middle dot lies half of ARC_HEIGHT below the bend, and the real jump, slowed to
## about 4 s with Engine.time_scale, passes through every dot and ends at the target.
func test_skitter_arc_view(step: String) -> Array[String]:
	var failures: Array[String] = []
	var named: Array[String] = []
	for path: String in _files_in("res://steps", ".gd") + _files_in("res://steps", ".tscn"):
		if FileAccess.get_file_as_string(path).contains("skitter_arc_view"):
			named.append(path)
	_expect(failures, named.is_empty(), "files of the steps name the debug view: %s" % [named])
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	_expect(failures, main.find_children("*", "Node3D", true, false).filter(func(node: Node) -> bool: return node.get_script() == ArcView).is_empty(), "the main scene holds the debug view")
	var constants := (load("res://steps/%s/skitter.gd" % step) as GDScript).get_script_constant_map()
	var arc_height: float = constants["ARC_HEIGHT"]
	var jump_time: float = constants["JUMP_TIME"]
	var loot_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.spider)
	await _clear_containers(level)
	var spot := _container_ahead(level, step, "dresser", loot_id)
	var reach := spot.get_node("Reach")
	var skitter := reach.skitter as Node3D
	await _ticks(5)
	# The slow motion starts when the showing is over, one handler before the Searcher's own: the jump itself runs slowed down.
	reach.opened.connect(func() -> void: Engine.time_scale = ARC_SLOW, CONNECT_ONE_SHOT)
	await _action("search")
	await _ticks(30) # the drawer is open (0.4 s) and the spider rests in it for another 0.8 s
	var view := ArcView.new() as Node3D
	level.add_child(view)
	view.call("show_jump", skitter, player)
	var home: Vector3 = view.get("home")
	var bend: Vector3 = view.get("bend")
	var face: Vector3 = view.get("face")
	var dots: Array[Vector3] = view.get("dots")
	_expect(failures, view.get_child_count() == 24 and dots.size() == 21 and skitter.global_position.is_equal_approx(home), "the view has %d nodes (expected 24: three spheres and 21 dots), %d dots, the spider stands %.4f m from its home" % [view.get_child_count(), dots.size(), skitter.global_position.distance_to(home)])
	var unshaded := true
	var flat_colors := {}
	for child: Node in view.get_children():
		var sphere := child as MeshInstance3D
		unshaded = unshaded and sphere != null and (sphere.mesh.material as StandardMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
		flat_colors[(sphere.mesh.material as StandardMaterial3D).albedo_color] = true
	_expect(failures, unshaded and flat_colors.size() == 4, "the spheres and dots are %s, %d colours (expected unlit and 4: home, bend, face, dots)" % ["unlit" if unshaded else "lit", flat_colors.size()])
	_expect(failures, absf(bend.distance_to(home.lerp(face, 0.5)) - arc_height) < 0.0001 and bend.x == home.lerp(face, 0.5).x and bend.z == home.lerp(face, 0.5).z, "the bend is %.4f m from the middle of the way (expected ARC_HEIGHT %.2f, straight up)" % [bend.distance_to(home.lerp(face, 0.5)), arc_height])
	var worst := 0.0
	for i in dots.size():
		var t := float(i) / 20.0
		var by_formula := home.lerp(bend, t).lerp(bend.lerp(face, t), t)
		worst = maxf(worst, dots[i].distance_to(by_formula))
	_expect(failures, worst < 0.0001 and dots[0].distance_to(home) < 0.0001 and dots[20].distance_to(face) < 0.0001, "the dots are %.6f m off the quadratic of home, bend and face at t = 0, 0.05 ... 1; first %.6f m from home, last %.6f m from face" % [worst, dots[0].distance_to(home), dots[20].distance_to(face)])
	var middle_gap: float = view.call("middle_below_bend")
	var nearest_to_bend := INF
	for point in dots:
		nearest_to_bend = minf(nearest_to_bend, point.distance_to(bend))
	_expect(failures, absf(middle_gap - arc_height / 2.0) < 0.0001 and Vector2(dots[10].x - bend.x, dots[10].z - bend.z).length() < 0.0001, "the middle dot is %.4f m below the bend (expected half of ARC_HEIGHT, %.2f), straight below it" % [middle_gap, arc_height / 2.0])
	_expect(failures, nearest_to_bend > arc_height / 4.0, "a dot is %.4f m from the bend: the path touches it (expected more than %.2f)" % [nearest_to_bend, arc_height / 4.0])
	# The real jump, slowed down, passes through every dot and ends at the face.
	var started := Time.get_ticks_msec()
	var slow_from := -1
	var arrived_after := -1.0
	var track: Array[Vector3] = []
	while Time.get_ticks_msec() - started < 12000 and arrived_after < 0.0:
		await process_frame
		if Engine.time_scale == ARC_SLOW and reach.shown:
			if slow_from < 0:
				slow_from = Time.get_ticks_msec() # the slow motion starts with the jump
			track.append(skitter.global_position)
			if skitter.global_position.distance_to(face) < 0.005:
				arrived_after = (Time.get_ticks_msec() - slow_from) / 1000.0
	var farthest_dot := 0.0
	for point in dots:
		var closest := INF
		for sample in track:
			closest = minf(closest, point.distance_to(sample))
		farthest_dot = maxf(farthest_dot, closest)
	var slowed_for := track.size()
	Engine.time_scale = 1.0
	_expect(failures, arrived_after > jump_time / ARC_SLOW * 0.9 and arrived_after < jump_time / ARC_SLOW * 1.15 and farthest_dot < 0.01, "the slowed jump arrived at the face after %.2f s (expected about %.2f: %.2f s at time scale %.2f) and passed within %.4f m of every dot (%d frames sampled, expected under 0.01)" % [arrived_after, jump_time / ARC_SLOW, jump_time, ARC_SLOW, farthest_dot, slowed_for])
	_expect(failures, Engine.time_scale == 1.0 and skitter.global_position.distance_to(face) < 0.05, "the time scale is %s after the take, the spider stands %.3f m from the face" % [Engine.time_scale, skitter.global_position.distance_to(face)])
	_note("%s: the view draws 3 spheres and 21 dots, the dots %.6f m from the quadratic of home, bend and face; the middle dot (t = 0.5) is %.4f m below the bend (ARC_HEIGHT %.2f); the nearest dot to the bend is %.4f m from it (the chord leans, so it is not the middle one); the jump of %.2f s took %.2f s at time scale %.2f (%d frames) and passed within %.4f m of every dot; nothing in the steps names the view" % [step, worst, middle_gap, arc_height, nearest_to_bend, jump_time, arrived_after, ARC_SLOW, slowed_for, farthest_dot])
	view.queue_free()
	await _unload(main)
	return failures

## The flashlight (tutorial 13, carried): the beam is a SpotLight3D under the player's camera (a node `Beam` with beam.gd); the number key of its slot turns it on and off and
## the item stays in the slot; the HUD shows "Flashlight on 83 %" while it is carried; a full charge lasts 60 s of light; with the charge gone it does not light;
## hidden or dead it gives no light and drains nothing; R starts a run with it off and full.
func test_flashlight() -> Array[String]:
	var failures: Array[String] = []
	var step := FLASHLIGHT_STEP
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var inventory: Node = level.inventory
	var health: Node = level.health
	var camera := player.get_node("Head/Camera3D") as Camera3D
	var beam := camera.get_node_or_null("Beam") as SpotLight3D
	var label := main.get_node("HUD/Stats/LightLabel") as Label
	var flashlight := load("res://steps/%s/items/flashlight.tres" % step) as Resource
	_expect(failures, beam != null and (beam.get_script() as Script).resource_path == "res://steps/%s/beam.gd" % step and level.beam == beam, "the player's camera has no Beam with beam.gd, or the level keeps another")
	if beam == null:
		await _unload(main)
		return failures
	_expect(failures, beam.get_parent() == camera and not beam.visible and not beam.on and is_equal_approx(beam.charge, BEAM_SECONDS) and is_equal_approx(beam.capacity, BEAM_SECONDS), "the beam at the start: visible %s, on %s, charge %s of %s" % [beam.visible, beam.on, beam.charge, beam.capacity])
	_expect(failures, beam.shadow_enabled and beam.spot_range >= 12.0 and beam.spot_angle > 15.0 and beam.spot_angle < 40.0 and beam.light_energy > 2.0 and (beam.light_cull_mask & 4) == 0 and (beam.shadow_caster_mask & 4) == 0 and beam.shadow_caster_mask != 0, "the beam's light: shadow %s, range %.1f m, angle %.1f degrees, energy %.1f, cull mask %d, shadow caster mask %d (the body's layer 3 must be left out of both: the cull mask keeps the light off the body, the shadow caster mask keeps the body's shadow out of the beam)" % [beam.shadow_enabled, beam.spot_range, beam.spot_angle, beam.light_energy, beam.light_cull_mask, beam.shadow_caster_mask])
	_expect(failures, not label.visible and label.text == "Flashlight off 100 %", "the light line at the start: visible %s, '%s'" % [label.visible, label.text])
	_fast_forward(true)
	await _clear_containers(level)
	await _action("slot_1")
	_expect(failures, not beam.on and not beam.visible, "the key of an empty slot turned the beam on")
	inventory.add(flashlight)
	await _ticks(2)
	_expect(failures, label.visible and label.text == "Flashlight off 100 %", "carrying the flashlight, the light line says '%s' (visible %s)" % [label.text, label.visible])
	await _action("slot_1")
	await _ticks(2)
	_expect(failures, beam.on and beam.visible and inventory.slots[0] == flashlight and label.text.begins_with("Flashlight on "), "key 1: on %s, visible %s, slot 1 %s, the light line '%s'" % [beam.on, beam.visible, inventory.slots[0], label.text])
	# The drain: a charge of 60 s lasts 3600 ticks, a percent every 36 ticks; the line is sampled every 10 s.
	var started := Engine.get_physics_frames()
	var samples: Array[String] = ["0 s %s" % label.text.trim_prefix("Flashlight on ")]
	var next_sample := 600
	var out_at := -1
	while Engine.get_physics_frames() - started < BEAM_TICKS + 120 and out_at < 0:
		await _ticks(1)
		var elapsed := Engine.get_physics_frames() - started
		if elapsed >= next_sample:
			samples.append("%d s %s" % [int(elapsed / 60.0), label.text.trim_prefix("Flashlight on ").trim_prefix("Flashlight off ")])
			next_sample += 600
		if out_at < 0 and not beam.on:
			out_at = elapsed
	await _ticks(3)
	_expect(failures, out_at > 0 and absi(out_at - BEAM_TICKS) <= 5, "the beam went out after %d ticks (%.2f s), expected %d (%.0f s)" % [out_at, out_at / 60.0, BEAM_TICKS, BEAM_SECONDS])
	_expect(failures, not beam.visible and beam.charge == 0.0 and label.text == "Flashlight off 0 %" and inventory.slots[0] == flashlight, "empty: visible %s, charge %s, the light line '%s', slot 1 %s" % [beam.visible, beam.charge, label.text, inventory.slots[0]])
	await _action("slot_1")
	await _ticks(2)
	_expect(failures, not beam.on and not beam.visible, "with the charge gone the key turned the beam on")
	# Hiding: no light and no drain; coming out gives both back.
	beam.refill()
	await _action("slot_1")
	await _ticks(2)
	var before_hiding: float = beam.charge
	player.hiding = true
	await _ticks(60)
	_expect(failures, not beam.visible and beam.on and is_equal_approx(beam.charge, before_hiding), "hiding: visible %s, on %s, charge %.3f of %.3f: no light and no drain expected" % [beam.visible, beam.on, beam.charge, before_hiding])
	player.hiding = false
	await _ticks(60)
	_expect(failures, beam.visible and absf((before_hiding - beam.charge) - 1.0) < 0.05, "out again: visible %s, the charge fell by %.3f s in 60 ticks, expected 1.0" % [beam.visible, before_hiding - beam.charge])
	# Dead: no drain (the death screen keeps the light as it was); R starts again with the flashlight gone and the beam off and full.
	var charge_at_death: float = beam.charge
	health.hurt(100, "Test")
	await _ticks(60)
	_expect(failures, level.state == STATE_DEAD and is_equal_approx(beam.charge, charge_at_death), "dead: state %d, the charge went from %.3f to %.3f" % [level.state, charge_at_death, beam.charge])
	await _action("regenerate")
	await _ticks(2)
	_expect(failures, not beam.on and not beam.visible and is_equal_approx(beam.charge, BEAM_SECONDS) and inventory.slots.all(func(slot: Variant) -> bool: return slot == null) and not label.visible, "after R: on %s, charge %.2f, the light line visible %s, items kept %s" % [beam.on, beam.charge, label.visible, inventory.slots])
	_note("the beam is a SpotLight3D under the player's camera (range %.0f m, angle %.0f degrees, energy %.0f, shadows on, the body's layer left out of the cull mask and of the shadow caster mask); a full charge lasts %.0f s: the beam went out after %d ticks (%.2f s); the light line by the second: %s; empty it does not light again; hidden it gives no light and no drain (60 ticks, the charge stayed at %.2f), out again it falls 1.00 s in 60 ticks; dead no drain; R: off and full, the flashlight gone" % [beam.spot_range, beam.spot_angle, beam.light_energy, BEAM_SECONDS, out_at, out_at / 60.0, ", ".join(samples), before_hiding])
	_fast_forward(false)
	await _unload(main)
	return failures

## The battery: the number key refills the flashlight to full and the battery is used up; with no flashlight carried, or a full charge, it stays in its slot.
func test_battery() -> Array[String]:
	var failures: Array[String] = []
	var step := FLASHLIGHT_STEP
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var inventory: Node = level.inventory
	var beam := level.beam as SpotLight3D
	var flashlight := load("res://steps/%s/items/flashlight.tres" % step) as Resource
	var battery := load("res://steps/%s/items/battery.tres" % step) as Resource
	_fast_forward(true)
	await _clear_containers(level)
	inventory.add(battery)
	beam.charge = 12.0
	await _action("slot_1")
	_expect(failures, inventory.slots[0] == battery and is_equal_approx(beam.charge, 12.0), "no flashlight carried: the battery was used (slot 1 %s, charge %.1f)" % [inventory.slots[0], beam.charge])
	inventory.add(flashlight)
	beam.refill()
	await _action("slot_1")
	_expect(failures, inventory.slots[0] == battery and is_equal_approx(beam.charge, BEAM_SECONDS), "a full charge: the battery was used (slot 1 %s)" % inventory.slots[0])
	beam.charge = 12.0
	_expect(failures, inventory.slots[1] == flashlight, "the flashlight is not in slot 2 (it should be, it was added second)")
	await _action("slot_1")
	_expect(failures, inventory.slots[0] == null and inventory.slots[1] == flashlight and beam.charge == BEAM_SECONDS and not beam.on, "a battery at 12 s: slot 1 %s, charge %.1f, the flashlight %s" % [inventory.slots[0], beam.charge, inventory.slots[1]])
	# While the light is on: the refill goes on lighting.
	inventory.add(battery)
	await _action("slot_2")
	await _ticks(2)
	beam.charge = 5.0
	var on_before: bool = beam.on
	await _action("slot_1")
	await _ticks(2)
	_expect(failures, on_before and beam.on and beam.visible and beam.charge > BEAM_SECONDS - 0.5 and inventory.slots[0] == null, "a battery while the light is on: on %s, charge %.2f, slot 1 %s" % [beam.on, beam.charge, inventory.slots[0]])
	# Empty and off: a battery makes the key work again.
	beam.on = false
	beam.charge = 0.0
	inventory.add(battery)
	await _action("slot_1")
	await _action("slot_2")
	await _ticks(2)
	_expect(failures, beam.on and beam.visible and inventory.slots[0] == null, "after a battery the key does not turn the light on again (on %s)" % beam.on)
	_note("a battery with no flashlight carried and with a full charge stays in its slot; at 12 s of charge the key refills to %.0f s and the battery is gone, the flashlight stays in its slot; with the light on the refill goes on lighting; an empty, dark flashlight lights again after a battery" % BEAM_SECONDS)
	_fast_forward(false)
	await _unload(main)
	return failures

## One flashlight is enough: a second one in a drawer is not taken (the item stays, the coins go to the pockets, the notice says "Already carried");
## with all five slots full the notice still says "Inventory full".
func test_one_flashlight_only() -> Array[String]:
	var failures: Array[String] = []
	var step := FLASHLIGHT_STEP
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var inventory: Node = level.inventory
	var searcher: Node = level.searcher
	var notice := main.get_node("HUD/NoticeLabel") as Label
	var flashlight := load("res://steps/%s/items/flashlight.tres" % step) as Resource
	var battery := load("res://steps/%s/items/battery.tres" % step) as Resource
	_expect(failures, inventory.add(flashlight) and not inventory.add(flashlight) and inventory.slots.filter(func(slot: Variant) -> bool: return slot != null).size() == 1, "a second flashlight was taken by add()")
	_expect(failures, inventory.holds(&"flashlight") and not inventory.holds(&"battery"), "holds() says %s for the flashlight and %s for a battery" % [inventory.holds(&"flashlight"), inventory.holds(&"battery")])
	var loot_id := _find_loot_id(step, level.chain_seed, func(loot: Dictionary) -> bool: return loot.item == "flashlight" and not loot.spider)
	_expect(failures, loot_id >= 0, "no container of seed %d holds a flashlight" % level.chain_seed)
	var expected := _loot_of(step, level.chain_seed, loot_id)
	_fast_forward(true)
	await _clear_containers(level)
	var spot := _container_ahead(level, step, "dresser", loot_id)
	var reach := spot.get_node("Reach")
	await _ticks(5)
	var refusals := {"count": 0}
	searcher.refused.connect(func() -> void: refusals["count"] += 1)
	await _action("search")
	await _until(func() -> bool: return inventory.coins == expected.coins, 200)
	await _ticks(3)
	_expect(failures, inventory.coins == expected.coins and reach.item != null and reach.item.id == &"flashlight" and refusals["count"] == 1 and inventory.slots.filter(func(slot: Variant) -> bool: return slot != null).size() == 1, "a second flashlight in a drawer: %d coins (expected %d), the item %s, %d refusals" % [inventory.coins, expected.coins, reach.item, refusals["count"]])
	_expect(failures, notice.visible and notice.text == "Already carried", "the notice says '%s' (visible %s), expected 'Already carried'" % [notice.text, notice.visible])
	# All five full (no flashlight among them): the other notice.
	inventory.reset()
	for i in 5:
		inventory.add(battery)
	spot.queue_free()
	await _ticks(3)
	level.searcher.reset()
	var spot_two := _container_ahead(level, step, "dresser", loot_id, 0.9)
	var reach_two := spot_two.get_node("Reach")
	await _ticks(5)
	notice.hide()
	await _action("search")
	await _until(func() -> bool: return reach_two.shown, 200)
	await _ticks(3)
	_expect(failures, notice.visible and notice.text == "Inventory full" and reach_two.item != null, "all slots full: the notice says '%s' (visible %s), the item %s" % [notice.text, notice.visible, reach_two.item])
	_note("a second flashlight: add() says no, in a drawer the coins are taken and the flashlight stays, the notice says 'Already carried'; with five full slots the notice says 'Inventory full'")
	_fast_forward(false)
	await _unload(main)
	return failures

#endregion

#region Hiding, the Lodger and the Peek: tutorial 12's, tested in the finished step

const CLOSET_WEIGHTS := {"straight": 2.0, "long": 2.0, "wide": 1.5} ## The prop sets that hold a closet, with its weight.
const BED_WEIGHTS := {"straight": 1.5, "long": 1.5, "turn_left": 2.0, "turn_right": 2.0, "wide": 1.5} ## The prop sets that hold a bed.
const MOVE_TICKS := 36 ## The 0.6 s the view takes into the closet and back, at 60 physics ticks a second.
const PUSH_TICKS := 15 ## The 0.25 s of the shove.
const LODGER_TICKS := 360 ## The 6 s the Lodger waits.
const LODGER_DAMAGE := 30
const STATE_OUT := 0 ## Hider.State from step 2 on.
const STATE_GOING_IN := 1
const STATE_HIDDEN := 2
const STATE_COMING_OUT := 3

## The scenes of the hiding places: a static body with one box as its collision (the contents check reads the footprint from it),
## the reach as an Area3D that only looks for the player's layer, and the marker the camera goes to inside the body.
func test_hiding_scenes(step: String) -> Array[String]:
	var failures: Array[String] = []
	var names: Array[String] = ["closet"]
	if MOVE_STEPS.has(step):
		names.append("bed")
	for scene_name: String in names:
		var spot := (load("res://steps/%s/props/%s.tscn" % [step, scene_name]) as PackedScene).instantiate()
		_expect(failures, spot is StaticBody3D, "%s: the root is a %s, expected a StaticBody3D" % [scene_name, spot.get_class()])
		var shapes := spot.find_children("*", "CollisionShape3D", false, false)
		_expect(failures, shapes.size() == 1 and (shapes[0] as CollisionShape3D).shape is BoxShape3D, "%s: %d collision shapes below the root, expected one box (the contents check reads only a direct box)" % [scene_name, shapes.size()])
		var reach := spot.get_node_or_null("Reach") as Area3D
		_expect(failures, reach != null, "%s has no Reach" % scene_name)
		if reach == null or shapes.size() != 1:
			spot.free()
			continue
		_expect(failures, (reach.get_script() as Script).resource_path == "res://steps/%s/hiding_spot.gd" % step, "%s: the Reach runs %s" % [scene_name, (reach.get_script() as Script).resource_path])
		_expect(failures, reach.collision_layer == 0 and reach.collision_mask == 2 and not reach.get_collision_mask_value(1), "%s: the Reach has layer %d and mask %d, expected layer 0 and a mask of layer 2 only" % [scene_name, reach.collision_layer, reach.collision_mask])
		var reach_shapes := reach.find_children("*", "CollisionShape3D", false, false)
		_expect(failures, reach_shapes.size() == 1 and (reach_shapes[0] as CollisionShape3D).shape is BoxShape3D, "%s: the Reach has %d collision shapes, expected one box" % [scene_name, reach_shapes.size()])
		var marker := reach.get_node_or_null("View") as Marker3D
		_expect(failures, marker != null, "%s: the Reach has no View marker" % scene_name)
		if marker != null:
			var body_shape := shapes[0] as CollisionShape3D
			var size: Vector3 = (body_shape.shape as BoxShape3D).size
			var inside := (reach.transform * marker.position) - body_shape.position
			_expect(failures, absf(inside.x) <= size.x / 2.0 and absf(inside.y) <= size.y / 2.0 and absf(inside.z) <= size.z / 2.0, "%s: the View marker at %s lies outside the body's box (%s around %s)" % [scene_name, reach.transform * marker.position, size, body_shape.position])
			_note("%s: StaticBody3D with one box %s at %s; Reach on mask 2 only, a box of %s at %s; the View marker at %s, inside the body" % [scene_name, size, body_shape.position, ((reach_shapes[0] as CollisionShape3D).shape as BoxShape3D).size, (reach_shapes[0] as CollisionShape3D).position, reach.transform * marker.position])
		if scene_name == "bed":
			var frame := spot.get_node("Frame") as MeshInstance3D
			var mattress := spot.get_node("Mattress") as MeshInstance3D
			var pillow := spot.get_node("Pillow") as MeshInstance3D
			var headboard := spot.get_node("Headboard") as MeshInstance3D
			var footboard := spot.get_node("Footboard") as MeshInstance3D
			var blanket := spot.get_node("Blanket") as MeshInstance3D
			var frame_light: float = ((frame.mesh as BoxMesh).material as StandardMaterial3D).albedo_color.v
			var mattress_light: float = ((mattress.mesh as BoxMesh).material as StandardMaterial3D).albedo_color.v
			var pillow_light: float = ((pillow.mesh as BoxMesh).material as StandardMaterial3D).albedo_color.v
			_expect(failures, mattress_light > frame_light + 0.2 and pillow_light > mattress_light, "the mattress (%.2f) is not lighter than the frame (%.2f) or the pillow (%.2f) not lighter than the mattress" % [mattress_light, frame_light, pillow_light])
			var head_end: float = mattress.position.x - (mattress.mesh as BoxMesh).size.x / 2.0 # the bed lies along the wall: the head is at one end of x, the foot at the other
			_expect(failures, absf(pillow.position.x - head_end) < absf(pillow.position.x - (mattress.position.x + (mattress.mesh as BoxMesh).size.x / 2.0)) and headboard.position.x < head_end + 0.1 and footboard.position.x > mattress.position.x + 0.5, "the pillow (x %.2f) is not at the head end (x %.2f), or the headboard (x %.2f) is not at the head and the footboard (x %.2f) at the foot" % [pillow.position.x, head_end, headboard.position.x, footboard.position.x])
			var head_top: float = headboard.position.y + (headboard.mesh as BoxMesh).size.y / 2.0
			var foot_top: float = footboard.position.y + (footboard.mesh as BoxMesh).size.y / 2.0
			_expect(failures, head_top > foot_top + 0.25, "the headboard (top %.2f m) is not at least 0.25 m taller than the footboard (top %.2f m)" % [head_top, foot_top])
			var legs := spot.find_children("Leg*", "MeshInstance3D", false, false)
			var frame_bottom: float = frame.position.y - (frame.mesh as BoxMesh).size.y / 2.0
			var leg_ok := legs.size() == 4
			for leg in legs:
				var leg_top: float = (leg as Node3D).position.y + ((leg as MeshInstance3D).mesh as BoxMesh).size.y / 2.0
				leg_ok = leg_ok and absf(leg_top - frame_bottom) < 0.001 and frame_bottom >= 0.35
			_expect(failures, leg_ok, "the bed stands on %d legs, the frame's underside is at %.2f m (four legs that carry it, at least 0.35 m of room under it)" % [legs.size(), frame_bottom])
			_expect(failures, marker != null and (reach.transform * marker.position).y < frame_bottom, "the View marker is not under the frame (%.2f m, the frame's underside %.2f m)" % [(reach.transform * marker.position).y if marker != null else 0.0, frame_bottom])
			var blanket_color: Color = ((blanket.mesh as BoxMesh).material as StandardMaterial3D).albedo_color
			var mattress_color: Color = ((mattress.mesh as BoxMesh).material as StandardMaterial3D).albedo_color
			var covered: float = (blanket.mesh as BoxMesh).size.x / (mattress.mesh as BoxMesh).size.x
			var blanket_at_foot: bool = blanket.position.x > mattress.position.x and blanket.position.x + (blanket.mesh as BoxMesh).size.x / 2.0 >= mattress.position.x + (mattress.mesh as BoxMesh).size.x / 2.0 - 0.1
			_expect(failures, absf(covered - 2.0 / 3.0) < 0.05 and blanket_at_foot and absf(blanket_color.h - mattress_color.h) > 0.03 and blanket_color.v < mattress_color.v, "the blanket covers %.2f of the mattress (two thirds), from the foot end (%s), in another tone (hue %.2f against %.2f)" % [covered, blanket_at_foot, blanket_color.h, mattress_color.h])
			_expect(failures, spot.get_node_or_null("Reach/Peek") == null and spot.get_node_or_null("HingeLeft") == null, "the bed has a Peek node or hinges: a bed has neither")
			_note("bed: lengthwise along the wall, head at one end, foot at the other, frame on four legs (underside %.2f m), mattress (value %.2f against the frame's %.2f), a blanket over %.2f of the mattress in another tone, pillow (%.2f) at the head end, headboard %.2f m and footboard %.2f m; no Peek node, no doors" % [frame_bottom, mattress_light, frame_light, covered, pillow_light, head_top, foot_top])
		if scene_name == "closet":
			_expect(failures, spot.get_node_or_null("DoorLeft") == null and spot.get_node_or_null("DoorRight") == null, "the doors hang on hinge nodes, not directly on the closet")
			var hinge_left := spot.get_node_or_null("HingeLeft") as Node3D
			var hinge_right := spot.get_node_or_null("HingeRight") as Node3D
			var door_left := spot.get_node_or_null("HingeLeft/DoorLeft") as MeshInstance3D
			var door_right := spot.get_node_or_null("HingeRight/DoorRight") as MeshInstance3D
			var parts_ok := hinge_left != null and hinge_right != null and door_left != null and door_right != null
			for part: String in ["Back", "SideLeft", "SideRight", "Top", "Base", "Plinth", "Cornice", "HingeLeft/PanelLeft", "HingeRight/PanelRight", "HingeLeft/HandleLeft", "HingeRight/HandleRight"]:
				parts_ok = parts_ok and spot.get_node_or_null(part) is MeshInstance3D
			_expect(failures, parts_ok, "the closet lacks a part of the wardrobe (back, sides, top, base, plinth, cornice, two doors on hinges, panels and handles)")
			if parts_ok:
				var door_size: Vector3 = (door_left.mesh as BoxMesh).size
				var left_edge := hinge_left.position.x + door_left.position.x + door_size.x / 2.0 # the free edge of the shut left door
				var right_edge := hinge_right.position.x + door_right.position.x - door_size.x / 2.0
				var seam := right_edge - left_edge
				var inner_width := (spot.get_node("SideRight") as Node3D).position.x - (spot.get_node("SideLeft") as Node3D).position.x - (spot.get_node("SideLeft").get("mesh") as BoxMesh).size.x
				var door_span := absf(hinge_right.position.x) + absf(hinge_left.position.x)
				var plinth := spot.get_node("Plinth") as MeshInstance3D
				var cornice := spot.get_node("Cornice") as MeshInstance3D
				var door_bottom: float = hinge_left.position.y - door_size.y / 2.0
				var door_top: float = hinge_left.position.y + door_size.y / 2.0
				var below: float = door_bottom - (plinth.position.y + (plinth.mesh as BoxMesh).size.y / 2.0)
				var above: float = (cornice.position.y - (cornice.mesh as BoxMesh).size.y / 2.0) - door_top
				_expect(failures, hinge_left.rotation_degrees.y == 0.0 and hinge_right.rotation_degrees.y == 0.0, "the doors are not shut when the scene starts (%.1f and %.1f degrees)" % [hinge_left.rotation_degrees.y, hinge_right.rotation_degrees.y])
				_expect(failures, seam > 0.0 and seam <= 0.03 and door_span <= inner_width + 0.001 and below >= 0.0 and below <= 0.02 and above >= 0.0 and above <= 0.02, "shut, the doors leave a seam of %.3f m (at most 0.03), meet the sides (the hinges span %.3f of %.3f m inside) and leave %.3f m under and %.3f m over them (at most 0.02): no hole" % [seam, door_span, inner_width, below, above])
				var door_z := hinge_left.position.z
				_expect(failures, marker != null and (reach.transform * marker.position).z > door_z and (reach.transform * marker.position).z - door_z <= 0.15, "the View marker must sit just behind the doors (at most 0.15 m, the crack is narrow): z %.2f, the doors at %.2f" % [(reach.transform * marker.position).z if marker != null else 0.0, door_z])
				_note("closet: a wardrobe, two doors on hinges that meet with a seam of %.3f m, plinth and cornice leave no hole, the View marker %.2f m behind the doors" % [seam, (reach.transform * marker.position).z - door_z])
			_expect(failures, (spot.get_node_or_null("Reach/Peek") != null) == (step == PEEK_STEP), "%s: the Peek node is %s" % [step, "there" if spot.get_node_or_null("Reach/Peek") != null else "not there"])
			if step == PEEK_STEP:
				var peek := spot.get_node("Reach/Peek") as Node3D
				var parts := peek.get_children()
				_expect(failures, not peek.visible and parts.size() == 4 and parts.all(func(part: Node) -> bool: return part is MeshInstance3D), "the Peek has %d children and is %s: four meshes (two eyes, two glows), hidden at the start" % [parts.size(), "visible" if peek.visible else "hidden"])
				var eye_left := peek.get_node("EyeLeft") as MeshInstance3D
				var eye_right := peek.get_node("EyeRight") as MeshInstance3D
				var eye_material := (eye_left.mesh as PrimitiveMesh).material as StandardMaterial3D
				var apart := eye_right.position.x - eye_left.position.x
				_expect(failures, eye_material.emission_enabled and eye_material.albedo_color.v > 0.9 and absf(apart - 0.09) < 0.005 and (eye_right.mesh as PrimitiveMesh).material == eye_material, "the Peek's eyes: two glowing white eyes (value %.2f, emission %s) %.3f m apart, expected 0.09" % [eye_material.albedo_color.v, eye_material.emission_enabled, apart])
				var glow_material := ((peek.get_node("GlowLeft") as MeshInstance3D).mesh as PrimitiveMesh).material as StandardMaterial3D
				_expect(failures, glow_material.blend_mode == BaseMaterial3D.BLEND_MODE_ADD and glow_material.billboard_mode == BaseMaterial3D.BILLBOARD_ENABLED and peek.find_children("*", "Light3D", true, false).is_empty(), "the glow is a tight billboard added to the picture around each eye, with no light node")
				_note("the Peek: two glowing eyes %.2f m apart with a tight glow each, hidden until it peeks" % apart)
		spot.free()
	return failures

## A closet or a bed of a step in the room the player is in, 1.6 m behind the player (the player looks along -z), so the player
## stands in the middle of its Reach, and nothing else of the room is in the way.
func _spot_behind(level: Node3D, step: String, scene_name := "closet") -> Node3D:
	var spot := (load("res://steps/%s/props/%s.tscn" % [step, scene_name]) as PackedScene).instantiate() as Node3D
	(level.rooms[level.current] as Node3D).add_child(spot)
	var at := (level.player as Node3D).global_position
	spot.global_transform = Transform3D(Basis.IDENTITY, Vector3(at.x, at.y, at.z + 1.6))
	return spot

## The two doors of a closet: their angles in degrees, left and right (the left door turns by +, the right by -, so a crack of 10 degrees reads 10 and -10).
func _door_angles(closet: Node3D) -> Array[float]:
	return [(closet.get_node("HingeLeft") as Node3D).rotation_degrees.y, (closet.get_node("HingeRight") as Node3D).rotation_degrees.y]

func _doors_are(closet: Node3D, degrees: float, tolerance := 0.01) -> bool:
	var angles := _door_angles(closet)
	return absf(angles[0] - degrees) <= tolerance and absf(angles[1] + degrees) <= tolerance

## Whether the Hider holds the player: step 1 keeps a flag, step 2 a state, from step 3 on the flag is a property again.
func _hides(hider: Node) -> bool:
	var flag: Variant = hider.get("hidden")
	if flag != null:
		return flag
	return hider.state == STATE_GOING_IN or hider.state == STATE_HIDDEN

## What takes the player out of the closet without E: R, and a death in steps 1 and 2 (from step 3 on a hidden player takes no hit).
func test_hiding_ends_with_the_run(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var hud := main.get_node("HUD")
	var player: CharacterBody3D = level.player
	var hider: Node = level.hider
	var health: Node = level.health
	var eyes := player.get_node("Head/Camera3D") as Camera3D
	var view := hider.get_node("View") as Camera3D
	_fast_forward(true)
	_spot_behind(level, step)
	await _ticks(5)
	await _action("hide")
	await _ticks(60)
	_expect(failures, _hides(hider) and player.hiding and view.current, "the player did not hide: hidden %s, hiding %s" % [_hides(hider), player.hiding])
	await _action("regenerate")
	_expect(failures, not _hides(hider) and not player.hiding and player.body.visible and eyes.current and not view.current and level.state == STATE_READY, "R while hidden: hidden %s, hiding %s, the body visible %s, the player's camera current %s, state %d" % [_hides(hider), player.hiding, player.body.visible, eyes.current, level.state])
	var ended := "R while hidden brought the player out"
	if not LODGER_STEPS.has(step):
		_spot_behind(level, step)
		await _ticks(5)
		await _action("hide")
		_expect(failures, _hides(hider) and player.hiding, "the player did not hide for the death")
		health.hurt(100, "Test")
		_expect(failures, level.state == STATE_DEAD and not _hides(hider) and not player.hiding and player.body.visible and eyes.current and not view.current, "a death while hidden: state %d, hidden %s, hiding %s, the body visible %s, the player's camera current %s" % [level.state, _hides(hider), player.hiding, player.body.visible, eyes.current])
		_expect(failures, not (hud.get_node("HideHint") as Label).visible, "the hide hint shows on the death screen")
		await _action("regenerate")
		ended += "; so did a death (steps 1 and 2: a hit takes a hidden player's health)"
	_note("%s: %s" % [step, ended])
	_fast_forward(false)
	await _unload(main)
	return failures

## E is revive and hide on the same key: dead, E revives (and never hides), alive next to a closet E hides (and never revives).
func test_one_key_for_hide_and_revive() -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(LODGER_STEP, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var hider: Node = level.hider
	var health: Node = level.health
	_fast_forward(true)
	_spot_behind(level, LODGER_STEP)
	await _ticks(5)
	level.rooms[0].door.open()
	await _ticks(60)
	var press := InputEventKey.new()
	press.physical_keycode = KEY_E
	press.keycode = KEY_E
	press.pressed = true
	var spent_before: int = level.revives
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await _ticks(2)
	_expect(failures, hider.state != STATE_OUT and level.revives == spent_before and level.state == STATE_RUNNING, "the key E next to the closet, alive: hider state %d, revives %d (was %d), state %d" % [hider.state, level.revives, spent_before, level.state])
	press.pressed = false
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await _ticks(60)
	await _action("hide")
	await _ticks(60)
	_expect(failures, hider.state == STATE_OUT, "E did not bring the player out (state %d)" % hider.state)
	# Dead next to the closet: E revives, the closet does not get a say.
	health.hurt(100, "Test")
	_expect(failures, level.state == STATE_DEAD and player.frozen, "the player did not die: state %d" % level.state)
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await _ticks(2)
	press.pressed = false
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await _ticks(2)
	_expect(failures, level.state == STATE_RUNNING and level.revives == spent_before - 1 and hider.state == STATE_OUT and not player.hiding and health.health == 100, "the key E on the death screen next to the closet: state %d, revives %d, hider state %d, health %d" % [level.state, level.revives, hider.state, health.health])
	_note("one physical key E: alive next to the closet it hid (revives %d, unchanged); on the death screen it revived (revives %d left, health %d) and the hider stayed out" % [spent_before, level.revives, health.health])
	_fast_forward(false)
	await _unload(main)
	return failures

## Steps 2 to 4: hiding is a state machine, GOING_IN, HIDDEN, COMING_OUT, OUT, and the view moves with a tween: 0.6 s each way, a sine
## ease at both ends, from the player's eyes to the View marker and back. E does nothing while the view moves.
func test_hide_moves(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var hud := main.get_node("HUD")
	var player: CharacterBody3D = level.player
	var hider: Node = level.hider
	var hint := hud.get_node("HideHint") as Label
	var eyes := player.get_node("Head/Camera3D") as Camera3D
	var view := hider.get_node("View") as Camera3D
	var states: Dictionary = (hider.get_script() as GDScript).get_script_constant_map()["State"]
	_expect(failures, states.keys() == ["OUT", "GOING_IN", "HIDDEN", "COMING_OUT"] and states["OUT"] == STATE_OUT and states["HIDDEN"] == STATE_HIDDEN, "the hider's states are %s, expected OUT, GOING_IN, HIDDEN, COMING_OUT" % [states])
	_fast_forward(true)
	var closet := _spot_behind(level, step)
	var marker := closet.get_node("Reach/View") as Marker3D
	await _ticks(5)
	var start := eyes.global_position
	var goal := marker.global_position
	var total := start.distance_to(goal)
	_expect(failures, hider.state == STATE_OUT and total > 0.5, "the eyes are %.2f m from the View marker" % total)
	_expect(failures, _doors_are(closet, 0.0), "%s: before E the doors are not shut (%s degrees)" % [step, _door_angles(closet)])
	var pressed_at := Engine.get_physics_frames()
	await _action("hide")
	_expect(failures, hider.state == STATE_GOING_IN and player.hiding and not player.body.visible and view.current and not eyes.current, "after E: state %d, hiding %s, the body visible %s, the hider's camera current %s" % [hider.state, player.hiding, player.body.visible, view.current])
	_expect(failures, view.global_position.distance_to(start) < 0.5 and not hint.visible, "right after E the view is %.2f m from the eyes (it starts there), the hint is %s" % [view.global_position.distance_to(start), hint.visible])
	var half_at := -1
	var half_doors := -1.0
	var interrupted := false
	var first_step := 0.0
	var ticks_in := 0
	while hider.state == STATE_GOING_IN and Engine.get_physics_frames() - pressed_at < 120:
		await _ticks(1)
		var done := 1.0 - view.global_position.distance_to(goal) / total
		if first_step == 0.0:
			first_step = done
		if half_at < 0 and done >= 0.5:
			half_at = Engine.get_physics_frames() - pressed_at
			half_doors = _door_angles(closet)[0]
		if not interrupted and Engine.get_physics_frames() - pressed_at >= 10:
			interrupted = true
			await _action("hide") # E on the way in changes nothing
			_expect(failures, hider.state == STATE_GOING_IN, "E on the way in changed the state to %d" % hider.state)
	ticks_in = Engine.get_physics_frames() - pressed_at
	_expect(failures, hider.state == STATE_HIDDEN and absf(ticks_in - MOVE_TICKS) <= 6, "going in took %d ticks (state %d), expected %d (0.6 s)" % [ticks_in, hider.state, MOVE_TICKS])
	_expect(failures, half_at > 0 and absf(half_at - ticks_in / 2.0) <= 5.0 and first_step < 0.1, "half the way after %d of %d ticks (a sine ease is half way at half the time), the first tick covered %.3f of it" % [half_at, ticks_in, first_step])
	_expect(failures, view.global_position.distance_to(goal) < 0.001 and (-view.global_basis.z).dot(-marker.global_basis.z) > 0.999, "inside, the view is %.4f m from the marker" % view.global_position.distance_to(goal))
	_expect(failures, absf(half_doors - DOORS_OPEN_DEGREES / 2.0) < 1.0 and _doors_are(closet, DOORS_OPEN_DEGREES), "the doors turn with the camera: %.2f degrees when the view is half way (expected %s), %s inside (expected %s and -%s)" % [half_doors, DOORS_OPEN_DEGREES / 2.0, _door_angles(closet), DOORS_OPEN_DEGREES, DOORS_OPEN_DEGREES])
	_expect(failures, hint.visible and hint.text == "E  come out", "inside, the hint says '%s' (visible %s)" % [hint.text, hint.visible])
	var left_at := Engine.get_physics_frames()
	await _action("hide")
	_expect(failures, hider.state == STATE_COMING_OUT and player.hiding and not player.body.visible, "E inside: state %d, hiding %s, the body visible %s" % [hider.state, player.hiding, player.body.visible])
	while hider.state == STATE_COMING_OUT and Engine.get_physics_frames() - left_at < 120:
		await _ticks(1)
	var ticks_out := Engine.get_physics_frames() - left_at
	_expect(failures, hider.state == STATE_OUT and absf(ticks_out - MOVE_TICKS) <= 6, "coming out took %d ticks (state %d), expected %d" % [ticks_out, hider.state, MOVE_TICKS])
	_expect(failures, _doors_are(closet, 0.0), "out again the doors are not shut (%s degrees)" % [_door_angles(closet)])
	_expect(failures, not player.hiding and player.body.visible and eyes.current and not view.current and view.global_position.distance_to(eyes.global_position) < 0.01, "out again: hiding %s, the body visible %s, the player's camera current %s, the view %.3f m from the eyes" % [player.hiding, player.body.visible, eyes.current, view.global_position.distance_to(eyes.global_position)])
	var standing := player.global_position
	Input.action_press("move_left")
	await _ticks(20)
	Input.action_release("move_left")
	_expect(failures, player.global_position.distance_to(standing) > 0.5, "the player did not walk after coming out")
	_note("%s: the eyes %.2f m from the View marker; GOING_IN for %d ticks (%.2f s), half the way after %d, then HIDDEN at the marker; COMING_OUT for %d ticks (%.2f s), then OUT with the body visible, the player's camera current and the player walking; E during the way in did nothing" % [step, total, ticks_in, ticks_in / 60.0, half_at, ticks_out, ticks_out / 60.0])
	_fast_forward(false)
	await _unload(main)
	return failures

## Step 3 on: a hidden player takes no hit, and neither does one on the way in. One check in Health.hurt asks the Hider; the hazard
## does not know about it. Steps 1 and 2 are the control: there a hidden player is hurt like any other.
func test_hidden_takes_no_hit(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var hider: Node = level.hider
	var health: Node = level.health
	var protected := LODGER_STEPS.has(step)
	_fast_forward(true)
	_spot_behind(level, step)
	await _ticks(5)
	health.hurt(10, "Test")
	_expect(failures, health.health == 90, "a hit of 10 while out left %d health" % health.health)
	await _action("hide")
	await _ticks(2)
	health.hurt(10, "Test")
	_expect(failures, health.health == (90 if protected else 80), "a hit of 10 on the way in left %d health, expected %d" % [health.health, 90 if protected else 80])
	await _ticks(60)
	_expect(failures, _hides(hider), "the player is not hidden")
	var before: int = health.health
	health.hurt(50, "Test")
	_expect(failures, health.health == (before if protected else before - 50), "a hit of 50 while hidden left %d health, expected %d" % [health.health, before if protected else before - 50])
	if protected:
		health.reset()
		var wire := _hazard_under(level, step)
		await _ticks(120)
		_expect(failures, health.health == 100 and wire.inside.size() == 1, "2 s in a Live Wire while hidden: health %d, %d on the wire's list (the wire sees the player and the player takes nothing)" % [health.health, wire.inside.size()])
		await _action("hide")
		await _ticks(60)
		_expect(failures, hider.state == STATE_OUT and health.health < 100, "after coming out the wire hits again: state %d, health %d" % [hider.state, health.health])
		_note("%s: hits of 10 and 50 on the way in and while hidden changed nothing; 2 s in a Live Wire while hidden took no health, the wire hit at once after coming out (health %d)" % [step, health.health])
	else:
		_note("%s: no protection yet: a hit of 10 on the way in and a hit of 50 while hidden both counted (health %d)" % [step, health.health])
	_fast_forward(false)
	await _unload(main)
	return failures

## The Lodger (steps 3 and 4): a Timer under the Hider that starts when the player is hidden and stops when it comes out. After 6 s
## it pushes the player out in 0.25 s and hits for 30, and the screen reddens over the last 2 s.
func test_the_lodger(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var hud := main.get_node("HUD")
	var player: CharacterBody3D = level.player
	var hider: Node = level.hider
	var health: Node = level.health
	var lodger := hider.get_node_or_null("Lodger") as Timer
	var warning := hud.get_node("LodgerWarning") as TextureRect
	_expect(failures, lodger != null and (lodger.get_script() as Script).resource_path == "res://steps/%s/lodger.gd" % step, "the Hider has no Lodger timer with this step's script")
	if lodger == null:
		await _unload(main)
		return failures
	_expect(failures, is_equal_approx(lodger.wait_time, 6.0) and lodger.one_shot and not lodger.autostart and lodger.process_callback == Timer.TIMER_PROCESS_IDLE, "the Lodger waits %s s, one shot %s, autostart %s, process callback %d (the default, idle, is %d)" % [lodger.wait_time, lodger.one_shot, lodger.autostart, lodger.process_callback, Timer.TIMER_PROCESS_IDLE])
	var edge := (warning.texture as GradientTexture2D).gradient
	_expect(failures, lodger.is_stopped() and warning.modulate.a == 0.0 and warning.mouse_filter == Control.MOUSE_FILTER_IGNORE and edge.colors[0].a == 0.0 and edge.colors[1].a == 1.0 and edge.colors[1].r > 0.5 and edge.colors[1].g < 0.2, "at the start: the timer stopped %s, the warning's alpha %.2f, mouse filter %d, the gradient %s: expected clear in the middle, red at the edge" % [lodger.is_stopped(), warning.modulate.a, warning.mouse_filter, edge.colors])
	_fast_forward(true)
	_spot_behind(level, step)
	await _ticks(5)
	# Hidden for 3 s, then out by E: no hit, the timer stops.
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_HIDDEN, 100)
	_expect(failures, not lodger.is_stopped() and lodger.time_left > 5.5 and lodger.time_left <= 6.0, "hidden: the Lodger's timer runs with %.2f s left (stopped %s)" % [lodger.time_left, lodger.is_stopped()])
	await _ticks(180)
	_expect(failures, absf(lodger.time_left - 3.0) < 0.2 and warning.modulate.a == 0.0, "3 s in: %.2f s left, the warning's alpha %.3f (expected 0 until the last 2 s)" % [lodger.time_left, warning.modulate.a])
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_OUT, 100)
	await _ticks(5)
	_expect(failures, lodger.is_stopped() and health.health == 100 and warning.modulate.a == 0.0, "out by E at 3 s: the timer stopped %s, health %d, the warning's alpha %.3f" % [lodger.is_stopped(), health.health, warning.modulate.a])
	await _ticks(LODGER_TICKS)
	_expect(failures, health.health == 100, "the Lodger hit a player who was out (health %d)" % health.health)
	# Hidden for good: the warning grows over the last 2 s, then the push and the hit.
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_HIDDEN, 100)
	var hidden_ticks := 0
	var alphas := {}
	var pushed_at := -1
	while hidden_ticks < LODGER_TICKS + 60 and pushed_at < 0:
		await _ticks(1)
		hidden_ticks += 1
		if hider.state == STATE_COMING_OUT:
			pushed_at = hidden_ticks
		elif hidden_ticks % 60 == 0:
			alphas[int(hidden_ticks / 60.0)] = [snappedf(lodger.time_left, 0.01), snappedf(warning.modulate.a, 0.001)]
	_expect(failures, pushed_at > 0 and absf(pushed_at - LODGER_TICKS) <= 6, "the push came after %d ticks (%.2f s), expected %d (6 s)" % [pushed_at, pushed_at / 60.0, LODGER_TICKS])
	_expect(failures, health.health == 100 - LODGER_DAMAGE, "the Lodger's hit left %d health, expected %d" % [health.health, 100 - LODGER_DAMAGE])
	_expect(failures, alphas.has(3) and alphas[3][1] == 0.0 and alphas.has(4) and alphas[4][1] < 0.02 and alphas[5][1] > 0.30 and alphas[5][1] < 0.50, "the warning's alpha by the second (time left, alpha): %s; expected 0 up to 3 s, under 0.02 at 4 s (2 s left: the start of the red) and about 0.4 at 5 s (1 s left of 2: half of the 0.8)" % [alphas])
	var ticks_out := 0
	while hider.state == STATE_COMING_OUT and ticks_out < 120:
		await _ticks(1)
		ticks_out += 1
	_expect(failures, hider.state == STATE_OUT and absf(ticks_out - PUSH_TICKS) <= 5 and not player.hiding and player.body.visible, "the push took %d ticks (%.2f s) and ended in state %d; expected %d (0.25 s), hiding %s" % [ticks_out, ticks_out / 60.0, hider.state, PUSH_TICKS, player.hiding])
	_expect(failures, lodger.is_stopped() and warning.modulate.a == 0.0, "after the push the timer is stopped %s and the alpha is %.3f" % [lodger.is_stopped(), warning.modulate.a])
	# Hiding again works at once, and the Lodger waits again.
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_HIDDEN, 100)
	_expect(failures, not lodger.is_stopped() and lodger.time_left > 5.5, "hidden again after the push: the timer's time left is %.2f s (stopped %s)" % [lodger.time_left, lodger.is_stopped()])
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_OUT, 100)
	# The Lodger can kill: 25 health left, hidden for 6 s.
	health.reset()
	health.hurt(75, "Test")
	var causes: Array[String] = []
	health.connect("died", func(cause: String) -> void: causes.append(cause))
	await _action("hide")
	await _until(func() -> bool: return level.state == STATE_DEAD, 600)
	_expect(failures, level.state == STATE_DEAD and causes == ["The Lodger"] and level.death_cause == "The Lodger" and (hud.get_node("DeathPanel/Rows/DeathCause") as Label).text == "Hit by The Lodger", "25 health, hidden: state %d, causes %s, the screen says '%s'" % [level.state, causes, (hud.get_node("DeathPanel/Rows/DeathCause") as Label).text])
	_expect(failures, hider.state == STATE_OUT and not player.hiding and player.body.visible and player.frozen, "dead by the Lodger: hider state %d, hiding %s, the body visible %s, frozen %s" % [hider.state, player.hiding, player.body.visible, player.frozen])
	_note("%s: hidden 3 s and out by E: no hit, the timer stopped; hidden for good: the alpha by the second %s, the push after %d ticks (%.2f s), %d ticks long (%.2f s), health 100 -> %d; hidden again at once; with 25 health the Lodger killed (cause '%s', screen 'Hit by The Lodger')" % [step, alphas, pushed_at, pushed_at / 60.0, ticks_out, ticks_out / 60.0, 100 - LODGER_DAMAGE, causes[0] if not causes.is_empty() else "-"])
	_fast_forward(false)
	await _unload(main)
	return failures

## Step 4: whether a press of E at a closet hides or shows a Peek is decided by the run's seed and the number of the press, nothing else.
func test_the_peek_is_seeded() -> Array[String]:
	var failures: Array[String] = []
	var hider_script := load("res://steps/%s/hider.gd" % PEEK_STEP) as GDScript
	var chance: float = hider_script.get_script_constant_map()["PEEK_CHANCE"]
	var peeks := 0
	var total := 0
	var same := true
	for chain_seed in range(1, 1001):
		for attempt in range(1, 41):
			var first: bool = hider_script.call("peeks", chain_seed, attempt)
			same = same and first == hider_script.call("peeks", chain_seed, attempt)
			peeks += 1 if first else 0
			total += 1
		if chain_seed % 100 == 0:
			await process_frame
	var table: Array[String] = []
	for chain_seed: int in [1, 2, 42, 100]:
		var row := ""
		for attempt in range(1, 41):
			row += "X" if hider_script.call("peeks", chain_seed, attempt) else "."
		table.append("seed %d: %s" % [chain_seed, row])
	_expect(failures, is_equal_approx(chance, 0.05), "PEEK_CHANCE is %s, expected 0.05" % chance)
	var quiet := 0
	for attempt in range(1, QUIET_PRESSES + 1):
		quiet += 1 if hider_script.call("peeks", QUIET_SEED, attempt) else 0
	_expect(failures, quiet == 0, "seed %d peeks %d times in its first %d presses: the other tests of this file need it quiet" % [QUIET_SEED, quiet, QUIET_PRESSES])
	_expect(failures, same, "the same seed and the same press gave two answers")
	var rate := float(peeks) / total
	_expect(failures, rate > 0.04 and rate < 0.06, "%d peeks in %d presses (%.2f %%), expected about 5 %%" % [peeks, total, rate * 100.0])
	var neighbour_matches := 0
	for attempt in range(1, 41):
		neighbour_matches += 1 if hider_script.call("peeks", 42, attempt) == hider_script.call("peeks", 43, attempt) and hider_script.call("peeks", 42, attempt) else 0
	_expect(failures, neighbour_matches <= 3, "seeds 42 and 43 peek together %d times in 40 presses: neighbouring seeds must be strangers" % neighbour_matches)
	_note("seeds 1-1000, presses 1-40: %d peeks in %d presses (%.2f %%, the chance is %.2f)" % [peeks, total, rate * 100.0, chance])
	for row in table:
		_note(row)
	return failures

## Step 4 in the real level: the closet's door opens on the two eyes when the seeded press says so, and the player does not go in; every
## other press goes in. The log of what the real presses did is the log the seeded function gives for the same seed.
func test_the_peek_in_the_level() -> Array[String]:
	var failures: Array[String] = []
	var hider_script := load("res://steps/%s/hider.gd" % PEEK_STEP) as GDScript
	var chain_seed := 0
	var expected: Array[bool] = []
	for candidate in range(1, 400):
		expected.clear()
		for attempt in range(1, 31):
			expected.append(hider_script.call("peeks", candidate, attempt))
		if expected.count(true) >= 2 and not expected[0] and not expected[1]:
			chain_seed = candidate
			break
	_expect(failures, chain_seed > 0, "no seed of 1-399 peeks twice in its first 30 presses")
	if chain_seed == 0:
		return failures
	var main := await _load_step(PEEK_STEP, true, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var hider: Node = level.hider
	var eyes := player.get_node("Head/Camera3D") as Camera3D
	_fast_forward(true)
	var closet := _spot_behind(level, PEEK_STEP)
	var peek := closet.get_node("Reach/Peek") as Node3D
	await _ticks(5)
	_expect(failures, level.chain_seed == chain_seed and hider.run_seed == chain_seed and hider.attempts == 0 and not peek.visible, "run seed %d (the level says %d), %d presses so far, the Peek visible %s" % [hider.run_seed, level.chain_seed, hider.attempts, peek.visible])
	var seen: Array[bool] = []
	var peek_ticks: Array[int] = []
	var kicked := 0.0
	for attempt in range(1, 31):
		var peek_started := Engine.get_physics_frames()
		await _action("hide")
		var peeked := peek.visible
		seen.append(peeked)
		_expect(failures, hider.attempts == attempt, "press %d: the hider counted %d presses" % [attempt, hider.attempts])
		if peeked:
			_expect(failures, hider.state == STATE_OUT and not player.hiding and eyes.current, "press %d: a Peek, but the player is hidden or the camera moved (state %d)" % [attempt, hider.state])
			_expect(failures, _doors_are(closet, DOORS_PEEK_DEGREES), "press %d: the Peek shows, the doors stand %s degrees, expected %s and -%s (a little wider than for hiding)" % [attempt, _door_angles(closet), DOORS_PEEK_DEGREES, DOORS_PEEK_DEGREES])
			await _action("hide") # a press while it peeks does nothing and counts for nothing
			_expect(failures, hider.state == STATE_OUT and hider.attempts == attempt, "press %d: a press during the Peek changed something (state %d, %d presses)" % [attempt, hider.state, hider.attempts])
			var shown_at := peek_started
			while peek.visible and Engine.get_physics_frames() - shown_at < 200:
				kicked = maxf(kicked, eyes.fov)
				await _ticks(1)
			peek_ticks.append(Engine.get_physics_frames() - shown_at)
			_expect(failures, hider.state == STATE_OUT, "press %d: the player was moved by the Peek (state %d)" % [attempt, hider.state])
			_expect(failures, _doors_are(closet, 0.0), "press %d: the Peek is gone, the doors are not shut (%s degrees)" % [attempt, _door_angles(closet)])
		else:
			await _until(func() -> bool: return hider.state == STATE_HIDDEN, 100)
			_expect(failures, hider.state == STATE_HIDDEN and not peek.visible and _doors_are(closet, DOORS_OPEN_DEGREES), "press %d: went in, state %d, the doors %s degrees (expected a crack of %s)" % [attempt, hider.state, _door_angles(closet), DOORS_OPEN_DEGREES])
			await _action("hide")
			await _until(func() -> bool: return hider.state == STATE_OUT, 100)
	_expect(failures, seen == expected, "the presses showed %s, the seeded function says %s" % [seen, expected])
	_expect(failures, peek_ticks.size() >= 2 and peek_ticks.all(func(ticks: int) -> bool: return absi(ticks - 48) <= 5), "the Peek stayed %s ticks, expected 48 (0.8 s)" % [peek_ticks])
	_expect(failures, kicked > 75.5, "no kick: the player's field of view stayed at %.1f" % kicked)
	# R starts the count again.
	await _action("regenerate")
	_expect(failures, hider.attempts == 0 and hider.run_seed == chain_seed, "R: %d presses, run seed %d" % [hider.attempts, hider.run_seed])
	var peeked_at: Array[int] = []
	for i in seen.size():
		if seen[i]:
			peeked_at.append(i + 1)
	_note("seed %d, 30 presses at a closet: the Peek came at presses %s and nowhere else, exactly the answers of Hider.peeks(seed, press); each Peek stayed %s ticks and kicked the field of view to %.1f; the player never moved on a Peek; R counts from 0 again" % [chain_seed, peeked_at, peek_ticks, kicked])
	_fast_forward(false)
	await _unload(main)
	return failures

## A bed can stand next to a closet, so two reaches can hold the player at once. E takes the spot the player looks at: the largest dot of the camera's forward with the direction to the spot's view.
func test_two_spots_in_reach(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var hider: Node = level.hider
	var room := level.rooms[level.current] as Node3D
	_fast_forward(true)
	var at := player.global_position
	var closet := (load("res://steps/%s/props/closet.tscn" % step) as PackedScene).instantiate() as Node3D
	room.add_child(closet)
	closet.global_transform = Transform3D(Basis.IDENTITY, Vector3(at.x, at.y, at.z + 1.6)) # behind the player: its Reach (a box 1.4 deep, centred on the player) holds the player
	var bed := (load("res://steps/%s/props/bed.tscn" % step) as PackedScene).instantiate() as Node3D
	room.add_child(bed)
	bed.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3(at.x, at.y, at.z - 1.5)) # in front of the player, turned round: its Reach, too, holds the player
	await _ticks(5)
	var closet_reach := closet.get_node("Reach") as Area3D
	var bed_reach := bed.get_node("Reach") as Area3D
	_expect(failures, hider.near.size() == 2 and hider.near.has(closet_reach) and hider.near.has(bed_reach), "two overlapping reaches: near holds %d spots, expected the closet's and the bed's" % hider.near.size())
	var forward := -(player.get_node("Head/Camera3D") as Camera3D).global_basis.z
	_expect(failures, forward.dot(Vector3.BACK) < -0.9, "the player looks along -Z, towards the bed (dot %.2f)" % forward.dot(Vector3.BACK))
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_HIDDEN, 100)
	_expect(failures, hider.state == STATE_HIDDEN and hider.current == bed_reach, "facing the bed, E went into %s, expected the bed's Reach" % [hider.current])
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_OUT, 100)
	player.rotation.y += PI
	await _ticks(3)
	await _action("hide")
	await _until(func() -> bool: return hider.state == STATE_HIDDEN, 100)
	_expect(failures, hider.state == STATE_HIDDEN and hider.current == closet_reach, "turned round to the closet, E went into %s, expected the closet's Reach" % [hider.current])
	_expect(failures, _doors_are(closet, DOORS_OPEN_DEGREES) and bed.get_node_or_null("HingeLeft") == null, "the closet's doors stand open %s degrees inside the closet" % [_door_angles(closet)])
	_note("%s: a closet 1.6 m behind the player and a bed 1.5 m in front, both Reaches hold the player; E facing the bed hid in the bed, E turned to the closet hid in the closet" % step)
	_fast_forward(false)
	await _unload(main)
	return failures

## A bed has no Peek: its spot cannot peek, and on a seed that shows a Peek at press 10 of a closet, twelve presses at a bed all hide the player.
func test_the_bed_never_peeks() -> Array[String]:
	var failures: Array[String] = []
	var hider_script := load("res://steps/%s/hider.gd" % PEEK_STEP) as GDScript
	var chain_seed := 3
	var peeking_presses: Array[int] = []
	for attempt in range(1, 13):
		if hider_script.call("peeks", chain_seed, attempt):
			peeking_presses.append(attempt)
	_expect(failures, peeking_presses == [10], "seed 3 peeks at the presses %s of the first 12, expected [10]: the control is gone" % [peeking_presses])
	var main := await _load_step(PEEK_STEP, true, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
	var level: Node3D = main.get_node("Level")
	var hider: Node = level.hider
	_fast_forward(true)
	var bed := _spot_behind(level, PEEK_STEP, "bed")
	var reach := bed.get_node("Reach")
	await _ticks(5)
	_expect(failures, hider.near.has(reach) and not reach.can_peek and not reach.peeking, "next to the bed: near is %s, can_peek %s" % [hider.near, reach.can_peek])
	var hid := 0
	for press in 12:
		await _action("hide")
		await _until(func() -> bool: return hider.state == STATE_HIDDEN or hider.state == STATE_OUT, 100)
		var went_in: bool = hider.state == STATE_HIDDEN or hider.state == STATE_GOING_IN
		hid += 1 if went_in else 0
		_expect(failures, went_in and not reach.peeking, "press %d at the bed: state %d, peeking %s" % [press + 1, hider.state, reach.peeking])
		await _action("hide")
		await _until(func() -> bool: return hider.state == STATE_OUT, 100)
	_expect(failures, hid == 12, "%d of 12 presses at the bed hid the player" % hid)
	_note("a bed has no Peek node and can_peek is false; on seed 3, whose press 10 at a closet shows the Peek, 12 presses at a bed hid the player 12 times")
	_fast_forward(false)
	await _unload(main)
	return failures

## How many props of one scene file a room's plan holds.
func _count_prop(plan: Object, prop_sets: Array, file_name: String) -> int:
	var found := 0
	for prop: int in plan.props:
		if prop != Chain.NO_PROP and ((prop_sets[plan.type].scenes[prop]) as PackedScene).resource_path.get_file() == file_name:
			found += 1
	return found

## The level makes what the plan holds: one closet node in a room for every closet in its plan, one bed for every bed, and the closet of
## step 4 has its Peek (the two eyes).
func test_levels_make_the_planned_hiding_places(step: String) -> Array[String]:
	var failures: Array[String] = []
	var prop_sets := _prop_sets(step)
	var made_closets := 0
	var made_beds := 0
	for chain_seed in range(1, NODE_SEEDS + 1):
		var main := await _load_step(step, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
		var level: Node3D = main.get_node("Level")
		_open_every_door(level)
		for index: int in level.rooms:
			var room: Node3D = level.rooms[index]
			var plan: Object = level.chain.plans[index]
			var closets := 0
			var beds := 0
			for child in room.get_children():
				closets += 1 if child.scene_file_path.ends_with("/closet.tscn") else 0
				beds += 1 if child.scene_file_path.ends_with("/bed.tscn") else 0
			_expect(failures, closets == _count_prop(plan, prop_sets, "closet.tscn") and beds == _count_prop(plan, prop_sets, "bed.tscn"), "%s seed %d room %d: %d closets and %d beds, the plan holds %d and %d" % [step, chain_seed, index, closets, beds, _count_prop(plan, prop_sets, "closet.tscn"), _count_prop(plan, prop_sets, "bed.tscn")])
			made_closets += closets
			made_beds += beds
		await _unload(main)
		if failures.size() > 8:
			return failures
	_expect(failures, made_closets > 0 and (made_beds > 0) == MOVE_STEPS.has(step), "%d closets and %d beds were made in %d runs" % [made_closets, made_beds, NODE_SEEDS])
	_note("%s: %d closets and %d beds made in seeds 1-%d (every room opened), each as many as its plan holds" % [step, made_closets, made_beds, NODE_SEEDS])
	return failures

#endregion

#region Contents of the rooms: tutorial 05's check, with the hiding places and the containers in

## Tutorial 05's check_contents.gd, the copy of this step, over seeds 1 to 200 and both lock chances (the level's 0.4 and the worst
## case 1.0), with the hazards in the prop sets: no prop of the sets, hazard or not, stands in the corridor from the entrance to the
## exit, within 1 m of a key, on the way to a key, in a door or on a pillar of the room. This proves the narration's sentence
## "the contents check of tutorial five still passes".
func test_contents(step: String) -> Array[String]:
	var failures: Array[String] = []
	var contents := load("res://steps/%s/check_contents.gd" % step) as GDScript
	var solvable := load("res://steps/%s/check_solvable.gd" % step) as GDScript
	var chances: Array = contents.get_script_constant_map()["LOCK_CHANCES"]
	var layouts: Array = contents.call("read_layouts")
	var prop_sets := _prop_sets(step)
	var rooms := 0
	var props := 0
	var spots := 0
	var wires := 0
	var glass := 0
	var wire_rooms := 0
	var glass_rooms := 0
	var closets := 0
	var beds := 0
	var dressers := 0
	var cupboards := 0
	var bad_seeds := 0
	for chance: float in chances:
		for chain_seed in range(1, CONTENT_SEEDS + 1):
			if chain_seed % 20 == 0:
				await process_frame
			var chain: RefCounted = solvable.call("build", chain_seed, GOAL_ROOM, chance)
			var bare: RefCounted = contents.call("build_without_props", chain_seed, GOAL_ROOM, chance)
			var problems: Array = contents.call("problems_of", chain, bare, layouts)
			problems.append_array(solvable.call("problems_of", chain, solvable.call("build", chain_seed, GOAL_ROOM, 0.0)))
			for plan: Object in chain.plans:
				rooms += 1
				spots += plan.props.size()
				var here := _hazards_in(plan, prop_sets)
				wires += here.x
				glass += here.y
				wire_rooms += 1 if here.x > 0 else 0
				glass_rooms += 1 if here.y > 0 else 0
				closets += _count_prop(plan, prop_sets, "closet.tscn")
				beds += _count_prop(plan, prop_sets, "bed.tscn")
				dressers += _count_prop(plan, prop_sets, "dresser.tscn")
				cupboards += _count_prop(plan, prop_sets, "cupboard.tscn")
				for prop: int in plan.props:
					props += 1 if prop != Chain.NO_PROP else 0
			if not problems.is_empty():
				bad_seeds += 1
				if bad_seeds <= 6:
					failures.append("seed %d, lock chance %.1f: %s" % [chain_seed, chance, problems.slice(0, 2)])
	_expect(failures, bad_seeds == 0, "%d seeds of %d fail the contents check of tutorial 05 (step %s)" % [bad_seeds, CONTENT_SEEDS * chances.size(), step])
	_expect(failures, wires > 0 and glass > 0 and closets > 0 and beds > 0 and dressers > 0 and cupboards > 0, "%d Live Wires, %d Broken Glass, %d closets, %d beds, %d dressers and %d cupboards in the plans checked: the check proves nothing without them in" % [wires, glass, closets, beds, dressers, cupboards])
	_note("%s: seeds 1-%d, lock chances %s: %d rooms, %d props on %d prop spots, %d Live Wires in %d rooms, %d Broken Glass in %d rooms, %d closets, %d beds, %d dressers, %d cupboards, %d seeds with problems" % [step, CONTENT_SEEDS, chances, rooms, props, spots, wires, wire_rooms, glass, glass_rooms, closets, beds, dressers, cupboards, bad_seeds])
	return failures

## The check passes only if it can see a hazard. The footprint is read from the box of the Area3D (1 x 1 m), and a Live Wire put
## on the way through a room is called.
func test_contents_check_sees_the_hazard() -> Array[String]:
	var failures: Array[String] = []
	var step := FINAL_STEP
	var contents := load("res://steps/%s/check_contents.gd" % step) as GDScript
	var solvable := load("res://steps/%s/check_solvable.gd" % step) as GDScript
	var wire_scene := load("res://steps/%s/props/live_wire.tscn" % step) as PackedScene
	var foot: Rect2 = contents.call("footprint", wire_scene, Transform3D.IDENTITY)
	_expect(failures, foot.position.is_equal_approx(Vector2(-0.5, -1.0)) and foot.size.is_equal_approx(Vector2(1.0, 1.0)), "the footprint of the Live Wire is %s, expected the box: x -0.5 to 0.5, z -1 to 0" % foot)
	var layouts: Array = contents.call("read_layouts")
	var layout: Object = layouts[Chain.Type.STRAIGHT]
	var corridor: PackedVector2Array = layout.corridor
	var middle := (corridor[0] + corridor[2]) / 2.0
	layout.prop_spots[0] = Transform3D(Basis.IDENTITY, Vector3(middle.x, 0.0, middle.y + 0.5)) # prop spot 0 of the straight room now lies in the corridor
	var wire_index := _prop_scene_file(step, "straight").find("live_wire.tscn")
	_expect(failures, wire_index >= 0, "the straight room's set has no Live Wire")
	var found: Array[String] = []
	for chain_seed in range(1, 40):
		var chain: RefCounted = solvable.call("build", chain_seed, GOAL_ROOM, 0.4)
		var bare: RefCounted = contents.call("build_without_props", chain_seed, GOAL_ROOM, 0.4)
		var straight: Object = null
		for plan: Object in chain.plans:
			if plan.type == Chain.Type.STRAIGHT and plan.props.size() > 0:
				straight = plan
				break
		if straight == null:
			continue
		straight.props[0] = wire_index
		for problem: String in contents.call("problems_of", chain, bare, layouts):
			if problem.contains("live_wire") and problem.contains("corridor"):
				found.append(problem)
		if not found.is_empty():
			break
	_expect(failures, not found.is_empty(), "a Live Wire put into the corridor of a straight room was not called by the contents check")
	_note("the Live Wire's footprint is the box: %s; with its prop spot moved into the straight room's corridor the check says: %s" % [foot, found[0] if not found.is_empty() else "(nothing)"])
	return failures

## The level makes what the plan holds: one hazard node in a room for every hazard prop of its plan, at the prop spot, with the
## step's script.
func test_levels_make_the_planned_hazards() -> Array[String]:
	var failures: Array[String] = []
	var made := 0
	for step in HAZARD_STEPS:
		var prop_sets := _prop_sets(step)
		for chain_seed in range(1, NODE_SEEDS + 1):
			var main := await _load_step(step, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
			var level: Node3D = main.get_node("Level")
			_open_every_door(level)
			for index: int in level.rooms:
				var room: Node3D = level.rooms[index]
				var plan: Object = level.chain.plans[index]
				var nodes: Array[Node] = []
				for child in room.get_children():
					if child is Area3D and child.get_script() != null and (child.get_script() as Script).resource_path == "res://steps/%s/hazard.gd" % step:
						nodes.append(child)
				var planned := _hazards_in(plan, prop_sets)
				_expect(failures, nodes.size() == planned.x + planned.y, "%s seed %d room %d: %d hazard nodes, the plan holds %d" % [step, chain_seed, index, nodes.size(), planned.x + planned.y])
				for node in nodes:
					made += 1
					_expect(failures, (node as Area3D).collision_mask == 2 and (node as Area3D).collision_layer == 0, "%s seed %d room %d: a hazard with mask %d" % [step, chain_seed, index, (node as Area3D).collision_mask])
			await _unload(main)
			if failures.size() > 8:
				return failures
	_expect(failures, made > 0, "no hazard node was made in %d runs" % NODE_SEEDS)
	_note("%d hazard nodes made in seeds 1-%d of steps 0 and 4 (every room opened), each as many as its plan holds, each on mask 2" % [made, NODE_SEEDS])
	return failures

## The point a run starts at is 1.5 m inside the entrance of room 0, and a revive puts the player on the same point of the room it died
## in. A hazard that reaches it would hurt the player the moment it appears. So no hazard of any plan may come within the capsule's
## radius of that point: its footprint is read from the box of the scene, the point from the room scene's entrance marker.
func test_spawn_point_is_clear_of_hazards() -> Array[String]:
	var failures: Array[String] = []
	var depth: float = (load("res://steps/%s/level.gd" % FINAL_STEP) as GDScript).get_script_constant_map()["SPAWN_DEPTH"]
	var player := (load("res://steps/%s/player.tscn" % FINAL_STEP) as PackedScene).instantiate()
	var radius: float = ((player.get_node("CollisionShape3D") as CollisionShape3D).shape as CapsuleShape3D).radius
	player.free()
	var nearest := INF
	var checked := 0
	var where := ""
	for step in STEPS:
		var contents := load("res://steps/%s/check_contents.gd" % step) as GDScript
		var layouts: Array = contents.call("read_layouts")
		var prop_sets := _prop_sets(step)
		var scenes: Array = _chain_script(step).get_script_constant_map()["SCENES"]
		var spawns: Array[Vector2] = []
		for scene: PackedScene in scenes:
			var room := scene.instantiate()
			var point := (room.get_node("Entrance") as Marker3D).transform * Vector3(0.0, 0.0, -depth)
			spawns.append(Vector2(point.x, point.z))
			room.free()
		for chain_seed in range(1, PLAN_SEEDS + 1):
			if chain_seed % 20 == 0:
				await process_frame
			for plan: Object in _run_plans(step, chain_seed):
				var layout: Object = layouts[plan.type]
				for spot: int in plan.props.size():
					var prop: int = plan.props[spot]
					if prop == Chain.NO_PROP:
						continue
					var scene := prop_sets[plan.type].scenes[prop] as PackedScene
					var file := scene.resource_path.get_file()
					if not ["live_wire.tscn", "broken_glass.tscn", "closet.tscn", "bed.tscn", "dresser.tscn", "cupboard.tscn"].has(file):
						continue
					var foot: Rect2 = contents.call("footprint", scene, layout.prop_spots[spot])
					var distance := _distance_to_rect(spawns[plan.type], foot)
					checked += 1
					if distance < nearest:
						nearest = distance
						where = "%s seed %d room %d (%s) spot %d" % [step, chain_seed, plan.index, Chain.Type.keys()[plan.type].to_lower(), spot]
					_expect(failures, distance >= radius, "%s seed %d room %d spot %d: the %s is %.2f m from the point a player starts or revives at, the capsule is %.1f m wide" % [step, chain_seed, plan.index, spot, file.get_basename(), distance, radius * 2.0])
	_expect(failures, checked > 1000, "only %d hazards were checked" % checked)
	_note("%d hazards, closets, beds, dressers and cupboards of all steps over seeds 1-%d: the nearest one is %.2f m from the point %.1f m inside the entrance (%s), the capsule's radius is %.1f m" % [checked, PLAN_SEEDS, nearest, depth, where, radius])
	return failures

## The distance from a point to a rectangle on the floor, 0 inside it.
func _distance_to_rect(point: Vector2, rect: Rect2) -> float:
	var outside := Vector2(maxf(maxf(rect.position.x - point.x, 0.0), point.x - rect.end.x), maxf(maxf(rect.position.y - point.y, 0.0), point.y - rect.end.y))
	return outside.length()

#endregion

#region Death and revive, carried from tutorial 11

## A hazard of the step on the spot where the player stands, in the room the player is in (it goes with the room).
func _hazard_under(level: Node3D, step: String, hazard_scene := "live_wire") -> Area3D:
	var wire := (load("res://steps/%s/props/%s.tscn" % [step, hazard_scene]) as PackedScene).instantiate() as Area3D
	(level.rooms[level.current] as Node3D).add_child(wire)
	wire.global_transform = Transform3D(Basis.IDENTITY, (level.player as Node3D).global_position + Vector3(0.0, 0.0, 0.5)) # the box's middle is 0.5 m in front of its origin
	return wire

## The run ends in DEAD. A real Live Wire under the player in the real level.
func test_death(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": 42})
	var level: Node3D = main.get_node("Level")
	var hud := main.get_node("HUD")
	var player: CharacterBody3D = level.player
	var health: Node = level.health
	var panel := hud.get_node("DeathPanel") as PanelContainer
	var cause_label := hud.get_node("DeathPanel/Rows/DeathCause") as Label
	var title_label := hud.get_node("DeathPanel/Rows/DeathTitle") as Label
	var seed_box := hud.get_node("SeedEntry")
	var shown: Array[bool] = [panel.visible] # whether the death screen shows, in each state of this test
	var states: Dictionary = (level.get_script() as GDScript).get_script_constant_map()["State"]
	_expect(failures, states.keys() == ["READY", "RUNNING", "FINISHED", "DEAD"] and states["DEAD"] == STATE_DEAD, "the states are %s, expected READY, RUNNING, FINISHED, DEAD" % [states])
	_expect(failures, health.get_signal_connection_list("died").size() == 1, "%d listeners on died, expected the level's one" % health.get_signal_connection_list("died").size())
	_expect(failures, level.state == STATE_READY and not player.frozen and not panel.visible and health.health == 100, "at the start: state %d, frozen %s, death screen %s, health %d" % [level.state, player.frozen, panel.visible, health.health])
	_fast_forward(true)
	level.rooms[0].door.open() # the run starts: the clock runs
	await _ticks(60)
	shown.append(panel.visible)
	_expect(failures, level.state == STATE_RUNNING and level.run_time > 0.5, "the run did not start: state %d, %.2f s" % [level.state, level.run_time])
	# A hit that leaves some health is no death.
	health.hurt(30, "Test")
	_expect(failures, level.state == STATE_RUNNING and not player.frozen and not panel.visible, "a hit of 30 changed the run: state %d, frozen %s, death screen %s" % [level.state, player.frozen, panel.visible])
	health.reset()
	# Alive, the seed box takes the controls and gives them back.
	seed_box.call("open")
	_expect(failures, level.typing and player.frozen, "the seed box is up: typing %s, frozen %s" % [level.typing, player.frozen])
	seed_box.call("close")
	_expect(failures, not level.typing and not player.frozen, "alive, closing the seed box gave no controls back (typing %s, frozen %s)" % [level.typing, player.frozen])
	# The real hazard kills.
	var died_log: Array[String] = []
	health.connect("died", func(cause: String) -> void: died_log.append(cause))
	_hazard_under(level, step)
	var killed := await _until(func() -> bool: return level.state == STATE_DEAD, 400)
	shown.append(panel.visible)
	_expect(failures, killed and health.health == 0 and health.dead, "the Live Wire did not end the run: state %d, health %d" % [level.state, health.health])
	_expect(failures, died_log == ["Live Wire"] and level.death_cause == "Live Wire", "died went out %s, the level keeps '%s'; expected once, Live Wire" % [died_log, level.death_cause])
	_expect(failures, player.frozen, "the dead player is not frozen")
	_expect(failures, panel.visible and cause_label.text == "Hit by Live Wire" and title_label.text == "You died", "the death screen shows %s with '%s' and '%s'" % [panel.visible, title_label.text, cause_label.text])
	_expect(failures, not (hud.get_node("FinishPanel") as Control).visible, "the finish panel shows with the death screen")
	# The clock stops by itself.
	var stopped_at: float = level.run_time
	await _ticks(90)
	_expect(failures, level.run_time == stopped_at, "the clock went on after death: %.3f s, then %.3f s" % [stopped_at, level.run_time])
	# The dead player does not walk.
	var spot := player.global_position
	Input.action_press("move_forward")
	await _ticks(40)
	Input.action_release("move_forward")
	var walked := Vector2(player.global_position.x - spot.x, player.global_position.z - spot.z).length()
	_expect(failures, walked < 0.001, "the dead player walked %.3f m" % walked)
	# Opening and closing the seed box while dead leaves the player frozen.
	seed_box.call("open")
	_expect(failures, level.typing and player.frozen and level.state == STATE_DEAD, "seed box up while dead: typing %s, frozen %s, state %d" % [level.typing, player.frozen, level.state])
	seed_box.call("close")
	_expect(failures, not level.typing and player.frozen and level.state == STATE_DEAD, "closing the seed box gave the dead player the controls back: typing %s, frozen %s, state %d" % [level.typing, player.frozen, level.state])
	Input.action_press("move_forward")
	await _ticks(40)
	Input.action_release("move_forward")
	walked = Vector2(player.global_position.x - spot.x, player.global_position.z - spot.z).length()
	_expect(failures, walked < 0.001, "after the seed box closed the dead player walked %.3f m" % walked)
	# R: a new run at full health.
	await _action("regenerate")
	shown.append(panel.visible)
	_expect(failures, level.state == STATE_READY and health.health == 100 and not health.dead and not player.frozen and level.run_time == 0.0, "R after death: state %d, health %d, dead %s, frozen %s, clock %.2f" % [level.state, health.health, health.dead, player.frozen, level.run_time])
	_expect(failures, (hud.get_node("Stats/HealthLabel") as Label).text == "Health 100" and not panel.visible, "R after death: the HUD says '%s', death screen %s" % [(hud.get_node("Stats/HealthLabel") as Label).text, panel.visible])
	var fresh := player.global_position
	Input.action_press("move_left")
	await _ticks(20)
	Input.action_release("move_left")
	_expect(failures, Vector2(player.global_position.x - fresh.x, player.global_position.z - fresh.z).length() > 0.5, "the player does not walk after R")
	# The other cause: Broken Glass, ten hits.
	level.rooms[0].door.open()
	_hazard_under(level, step, "broken_glass")
	killed = await _until(func() -> bool: return level.state == STATE_DEAD, 800)
	_expect(failures, killed and level.death_cause == "Broken Glass" and cause_label.text == "Hit by Broken Glass" and panel.visible, "the Broken Glass did not end the run with its cause: state %d, cause '%s', the screen says '%s'" % [level.state, level.death_cause, cause_label.text])
	await _action("regenerate")
	shown.append(panel.visible)
	_expect(failures, shown == [false, false, true, false, false], "the death screen showed %s over ready, running, dead, ready after R, ready after R again; expected only while dead" % [shown])
	_note("%s: a Live Wire under the player ended the run in DEAD (health 0, cause 'Live Wire', the screen 'You died' / 'Hit by Live Wire'); the clock stopped at %.2f s and stayed; the dead player walked %.3f m; the seed box opened and closed left it frozen; R gave READY, 100 health, a walking player; the Broken Glass gave 'Hit by Broken Glass'; the death screen showed in %s of ready, running, dead, ready: only while dead" % [step, stopped_at, walked, shown.slice(0, 4)])
	_fast_forward(false)
	await _unload(main)
	return failures

## One revive per run, in the room the player died in.
func test_revive() -> Array[String]:
	var failures: Array[String] = []
	var step := FINAL_STEP
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": 42})
	var level: Node3D = main.get_node("Level")
	var hud := main.get_node("HUD")
	var player: CharacterBody3D = level.player
	var health: Node = level.health
	var panel := hud.get_node("DeathPanel") as PanelContainer
	var hint := hud.get_node("DeathPanel/Rows/DeathHint") as Label
	var health_label := hud.get_node("Stats/HealthLabel") as Label
	var constants: Dictionary = (level.get_script() as GDScript).get_script_constant_map()
	var spawn_depth: float = constants["SPAWN_DEPTH"]
	_expect(failures, constants["REVIVES_PER_RUN"] == 1 and level.revives == 1, "revives per run %s, left %d; expected one" % [constants["REVIVES_PER_RUN"], level.revives])
	_expect(failures, hint.text == "E  revive    R  run again", "the hint says '%s' with a revive left" % hint.text)
	# Alive: E does nothing at all (no refill either).
	health.hurt(40, "Test")
	var standing := player.global_position
	await _action("revive")
	_expect(failures, health.health == 60 and level.revives == 1 and level.state == STATE_READY and player.global_position.distance_to(standing) < 0.01, "E while alive: health %d (was 60), revives %d, state %d, moved %.3f m" % [health.health, level.revives, level.state, player.global_position.distance_to(standing)])
	health.reset()
	# To room 3 with the real autopilot; the run is RUNNING and has a clock.
	var pilot := Autopilot.new(level)
	_fast_forward(true)
	var arrived := await _walk(level, pilot, 3, 0, Callable())
	await _ticks(10)
	_expect(failures, arrived and level.current == 3 and level.state == STATE_RUNNING and level.run_time > 3.0, "the walk to room 3: arrived %s, room %d, state %d, %.1f s, health %d" % [arrived, level.current, level.state, level.run_time, health.health])
	if not arrived or level.state != STATE_RUNNING:
		_fast_forward(false)
		await _unload(main)
		return failures
	health.reset()
	level.keys += 2 # keys in hand: a revive must not take them
	var room: Node3D = level.rooms[level.current]
	var entrance := room.get("entrance") as Marker3D
	var spawn := entrance.global_transform.translated_local(Vector3(0.0, 0.0, -spawn_depth))
	# The player stands 3 m inside the room, in a Live Wire.
	player.global_transform = entrance.global_transform.translated_local(Vector3(0.0, 0.0, -3.0))
	player.velocity = Vector3.ZERO
	await _ticks(5)
	var wire := _hazard_under(level, step)
	var killed := await _until(func() -> bool: return level.state == STATE_DEAD, 400)
	_expect(failures, killed and health.health == 0, "the wire did not end the run: state %d, health %d" % [level.state, health.health])
	var death_spot := player.global_position
	var rooms_at_death: Array = level.rooms.keys()
	var room_at_death: int = level.current
	var keys_at_death: int = level.keys
	var time_at_death: float = level.run_time
	_expect(failures, panel.visible and hint.text == "E  revive    R  run again", "the death screen shows %s with the hint '%s'" % [panel.visible, hint.text])
	# The control: without moving the player a full health alone is not a revive, the puddle hits again.
	health.reset()
	await _ticks(HIT_INTERVAL_TICKS + 5)
	_expect(failures, health.health < 100, "full health again, but the player still in the wire was not hit within 35 ticks (health %d): the sentence about getting up in the puddle proves nothing" % health.health)
	await _until(func() -> bool: return health.dead, 200)
	_expect(failures, level.state == STATE_DEAD and health.dead, "the control did not kill the player again (state %d, health %d)" % [level.state, health.health])
	# E: the revive.
	await _action("revive")
	var landed := Vector2(player.global_position.x - spawn.origin.x, player.global_position.z - spawn.origin.z).length()
	_expect(failures, health.health == 100 and not health.dead and health_label.text == "Health 100", "E while dead: health %d, dead %s, the HUD says '%s'" % [health.health, health.dead, health_label.text])
	_expect(failures, landed < 0.05, "the player is %.3f m from the point %.1f m inside the entrance of room %d" % [landed, spawn_depth, room_at_death])
	_expect(failures, death_spot.distance_to(spawn.origin) > 1.0, "the player died %.2f m from where the revive puts it: the test cannot tell the move from standing still" % death_spot.distance_to(spawn.origin))
	_expect(failures, level.revives == 0 and level.current == room_at_death and level.rooms.keys() == rooms_at_death and level.keys == keys_at_death, "after the revive: revives %d, room %d (was %d), rooms %s (were %s), keys %d (were %d)" % [level.revives, level.current, room_at_death, level.rooms.keys(), rooms_at_death, level.keys, keys_at_death])
	_expect(failures, level.state == STATE_RUNNING and not player.frozen and not panel.visible and player.velocity.length() < 0.5, "after the revive: state %d (RUNNING is %d), frozen %s, death screen %s, velocity %s" % [level.state, STATE_RUNNING, player.frozen, panel.visible, player.velocity])
	_expect(failures, absf(level.run_time - time_at_death) < 0.3, "the clock is at %.2f s after the revive, it stopped at %.2f s" % [level.run_time, time_at_death])
	await _ticks(HIT_INTERVAL_TICKS * 3)
	var clock_running_on: float = level.run_time
	_expect(failures, clock_running_on > time_at_death + 1.4 and health.health == 100 and wire.inside.is_empty(), "1.5 s after the revive: clock %.2f s (stopped at %.2f), health %d, %d in the wire; the clock goes on and the player is out of the puddle" % [clock_running_on, time_at_death, health.health, wire.inside.size()])
	var revived_at := player.global_position
	Input.action_press("move_left")
	await _ticks(15)
	Input.action_release("move_left")
	var walked := Vector2(player.global_position.x - revived_at.x, player.global_position.z - revived_at.z).length()
	_expect(failures, walked > 0.5, "the revived player walked %.2f m in 15 ticks, expected it to have the controls back" % walked)
	# The second death: no revive left, E does nothing.
	health.hurt(100, "Broken Glass")
	_expect(failures, level.state == STATE_DEAD and panel.visible and hint.text == "No revive left    R  run again", "second death: state %d, death screen %s, hint '%s'" % [level.state, panel.visible, hint.text])
	var second_spot := player.global_position
	await _action("revive")
	_expect(failures, level.state == STATE_DEAD and health.health == 0 and level.revives == 0 and player.frozen and panel.visible and player.global_position.distance_to(second_spot) < 0.01, "E with no revive left: state %d, health %d, revives %d, frozen %s, moved %.3f m" % [level.state, health.health, level.revives, player.frozen, player.global_position.distance_to(second_spot)])
	_expect(failures, hint.text == "No revive left    R  run again" and (hud.get_node("DeathPanel/Rows/DeathCause") as Label).text == "Hit by Broken Glass", "the second death screen says '%s' and '%s'" % [hint.text, (hud.get_node("DeathPanel/Rows/DeathCause") as Label).text])
	# R fills the revive again.
	await _action("regenerate")
	_expect(failures, level.revives == 1 and level.state == STATE_READY and health.health == 100 and hint.text == "E  revive    R  run again", "R: revives %d, state %d, health %d, hint '%s'" % [level.revives, level.state, health.health, hint.text])
	# A death before the first door opened: the revive goes back to READY, the clock never ran.
	health.hurt(100, "Live Wire")
	_expect(failures, level.state == STATE_DEAD and level.run_time == 0.0, "a death in room 0 before the first door: state %d, clock %.2f" % [level.state, level.run_time])
	await _action("revive")
	var ready_spawn := (level.rooms[0].entrance as Marker3D).global_transform.translated_local(Vector3(0.0, 0.0, -spawn_depth))
	_expect(failures, level.state == STATE_READY and level.run_time == 0.0 and health.health == 100 and level.revives == 0 and level.keys == 0 and not player.frozen, "revive before the clock ran: state %d (READY is %d), clock %.2f, health %d, revives %d, keys %d, frozen %s" % [level.state, STATE_READY, level.run_time, health.health, level.revives, level.keys, player.frozen])
	_expect(failures, Vector2(player.global_position.x - ready_spawn.origin.x, player.global_position.z - ready_spawn.origin.z).length() < 0.05 and level.current == 0, "revive in room 0: the player is %.3f m from the entrance point" % Vector2(player.global_position.x - ready_spawn.origin.x, player.global_position.z - ready_spawn.origin.z).length())
	level.rooms[0].door.open()
	await _ticks(30)
	_expect(failures, level.state == STATE_RUNNING and level.run_time > 0.3, "the run does not go on after a revive in READY: state %d, clock %.2f" % [level.state, level.run_time])
	_note("room 3, %d keys, clock stopped at %.2f s: died %.1f m from the revive point; E gave 100 health, state RUNNING, the player %.3f m from the point %.1f m inside the entrance, keys, room and rooms unchanged, the clock at %.2f s 1.5 s later, controls back (walked %.1f m); without the move, a full health alone was hit again within 35 ticks" % [keys_at_death, time_at_death, death_spot.distance_to(spawn.origin), landed, spawn_depth, clock_running_on, walked])
	_note("the second death says 'No revive left    R  run again' and E does nothing; R gives the revive back; a revive before the clock ran goes to READY with the clock at 0; E while alive changed nothing (health stayed 60)")
	_fast_forward(false)
	await _unload(main)
	return failures

## The player dies in a hazard and stays on its list: the hazard drops a Health only when body_exited arrives, which is one physics
## step after the physics step that sees the player gone. The hazard's Timer hits every 30 ticks, so a revive on the very tick of a
## hit moves the player and then still gets the hit in that tick: without the grace of protect(), 75 health at the entrance of the room,
## where there is no hazard, not the full health the revive promises. One tick of thirty. The test presses E (calls revive()) on that tick (the Timer has less
## than 0.01 s left), and, as the control, on the tick before it (0.0167 s left); the player died 3 m inside the room in a Live Wire
## that is nowhere near the revive point.
func test_revive_is_not_hit_again() -> Array[String]:
	var failures: Array[String] = []
	var due := await _revive_on_timer_phase(-1.0, 0.01, -1.0)
	var before := await _revive_on_timer_phase(0.012, 0.02, -1.0)
	var no_grace := await _revive_on_timer_phase(-1.0, 0.01, 0.0)
	_expect(failures, due.pressed and before.pressed and due.state == STATE_READY and before.state == STATE_READY, "the revive was not pressed or did not work (states %d and %d)" % [due.state, before.state])
	_expect(failures, due.distance < 0.1 and before.distance < 0.1 and due.inside == 0 and before.inside == 0, "after the revive the player is %.2f and %.2f m from the revive point, %d and %d on the hazard's list" % [due.distance, before.distance, due.inside, before.inside])
	_expect(failures, before.after_three == 100 and before.final == 100, "E pressed one tick before the hit was due (%.4f s left): health %d three ticks later and %d a second after that, expected 100" % [before.left, before.after_three, before.final])
	_expect(failures, due.after_three == 100 and due.final == 100, "E pressed on the tick the hazard's Timer was due (%.4f s left): health %d three ticks later and %d a second after that, a hit of 25 came after the revive at the entrance, expected 100: the hazard still held the player's health on its list" % [due.left, due.after_three, due.final])
	_expect(failures, no_grace.pressed and no_grace.after_three == 75, "the control with grace 0, E on the same tick (%.4f s left): health %d three ticks later, expected 75 (the hit the grace keeps off); without it the test does not pin the tick" % [no_grace.left, no_grace.after_three])
	_note("revive on the tick the hazard's Timer had %.4f s left (its hit was due in that tick): health %d three ticks later, %d one second after that, the player %.2f m from the revive point, %d on the list" % [due.left, due.after_three, due.final, due.distance, due.inside])
	_note("the control, one tick earlier (%.4f s left): health %d three ticks later, %d one second after that" % [before.left, before.after_three, before.final])
	_note("the control with grace 0 on the due tick (%.4f s left): health %d three ticks later: the hit the grace keeps off" % [no_grace.left, no_grace.after_three])
	return failures

## Runs one level: the player 3 m inside room 0 dies in a Live Wire, then E (revive()) is pressed on the first tick the wire's Timer has
## a time left in [low, high). grace: the Health's grace for this run (below 0: the scene's own). Returns what the revive made of it.
func _revive_on_timer_phase(low: float, high: float, grace: float) -> Dictionary:
	var main := await _load_step(FINAL_STEP, true, {"goal_room": GOAL_ROOM, "chain_seed": 42})
	var level: Node3D = main.get_node("Level")
	var health: Node = level.health
	if grace >= 0.0:
		health.grace = grace
	var player: CharacterBody3D = level.player
	var entrance := (level.rooms[0] as Node3D).get("entrance") as Marker3D
	player.global_transform = entrance.global_transform.translated_local(Vector3(0.0, 0.0, -3.0))
	player.velocity = Vector3.ZERO
	var revive_point := entrance.global_transform.translated_local(Vector3(0.0, 0.0, -1.5)).origin
	_fast_forward(true)
	await _ticks(5)
	var wire := _hazard_under(level, FINAL_STEP)
	await _until(func() -> bool: return level.state == STATE_DEAD, 400)
	var left := {"value": -1.0}
	var revive_now := func() -> bool:
		var time_left: float = wire.timer.time_left
		if time_left < low or time_left >= high:
			return false
		left["value"] = time_left
		level.revive()
		return true
	var pressed := await _until(revive_now, 100)
	await _ticks(3)
	var after_three: int = health.health
	await _ticks(2 * HIT_INTERVAL_TICKS)
	var result := {pressed = pressed, state = level.state, left = left["value"], after_three = after_three, final = health.health, inside = wire.inside.size(), distance = Vector2(player.global_position.x - revive_point.x, player.global_position.z - revive_point.z).length()}
	_fast_forward(false)
	await _unload(main)
	return result

#endregion

#region Tutorial 10, carried: a number on every door

func _label_of(door: Node) -> Label3D:
	return door.get_node_or_null("Hinge/Number") as Label3D

## What the number on a door says: four digits, zeros in front (0005).
func _number_text(number: int) -> String:
	return "%04d" % number

## What a door's number should be, for the doors that are in the level now: the plan's index and one, on the door of that room.
func _door_number_problems(level: Node3D) -> Array[String]:
	var problems: Array[String] = []
	for index: int in level.rooms:
		var room: Node3D = level.rooms[index]
		var door := room.get("door") as Node3D
		if door == null:
			continue
		var label := _label_of(door)
		var plan_index: int = level.chain.plans[index].index
		if label == null or label.text != _number_text(plan_index + 1):
			problems.append("room %d: the door says \"%s\", the plan says %s" % [index, label.text if label != null else "(no label)", _number_text(plan_index + 1)])
		if door.get_parent() != room or label == null or not label.is_visible_in_tree():
			problems.append("room %d: its number is not on its own door, or is hidden" % index)
	return problems

## Opens the newest door of a level again and again until the goal room stands: every door a run makes, none walked through.
func _open_every_door(level: Node3D) -> void:
	while level.chain.plans.size() <= level.chain.goal_index:
		var newest: Node3D = level.rooms[level.chain.plans.size() - 1]
		(newest.get("door") as Node3D).call("open")

func test_numbers_of_every_door(step: String) -> Array[String]:
	var failures: Array[String] = []
	var goal_numbers := 0
	var doors := 0
	for chain_seed in range(1, NUMBER_SEEDS + 1):
		var main := await _load_step(step, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
		var level: Node3D = main.get_node("Level")
		_open_every_door(level)
		var plans: Array = level.chain.plans
		_expect(failures, plans.size() == level.chain.goal_index + 1 and plans[-1].type == Chain.Type.GOAL, "seed %d: the run does not end in the goal room" % chain_seed)
		var problems := _door_number_problems(level)
		for problem in problems:
			failures.append("seed %d: %s" % [chain_seed, problem])
		var seen: Array[int] = []
		for index: int in level.rooms:
			var door := (level.rooms[index] as Node3D).get("door") as Node3D
			if index == plans.size() - 1:
				_expect(failures, door == null and (level.rooms[index] as Node3D).find_children("*", "Label3D", true, false).is_empty(), "seed %d: the goal room has a door or a number" % chain_seed)
			else:
				_expect(failures, door != null and (door.find_children("*", "Label3D", true, false)).size() == 1, "seed %d room %d: a door without exactly one number" % [chain_seed, index])
				seen.append(_label_of(door).text.to_int())
		doors += seen.size()
		seen.sort()
		_expect(failures, seen == range(1, plans.size()), "seed %d: the numbers on the doors are %s, expected 1 to %d" % [chain_seed, seen, plans.size() - 1])
		# The door into the goal says the goal's number, and every other door has a room behind it.
		var last := (level.rooms[plans.size() - 2] as Node3D).get("door") as Node3D
		_expect(failures, _label_of(last).text == _number_text(level.chain.goal_index), "seed %d: the door into the goal room says \"%s\", the goal is room %d" % [chain_seed, _label_of(last).text, level.chain.goal_index])
		goal_numbers += 1 if _label_of(last).text == _number_text(level.chain.goal_index) else 0
		await _unload(main)
		if failures.size() > 8:
			break
	_expect(failures, goal_numbers == NUMBER_SEEDS or failures.size() > 8, "the door into the goal room said the goal number in %d of %d seeds" % [goal_numbers, NUMBER_SEEDS])
	_note("%d runs of seeds 1-%d to goal room %d: %d doors, each said the plan's index plus one (as \"%s\" for room 5), the door into the goal said %s in %d runs" % [NUMBER_SEEDS, NUMBER_SEEDS, GOAL_ROOM, doors, _number_text(5), _number_text(GOAL_ROOM), goal_numbers])
	return failures

## Walking: the number on the door the player goes through is the number the HUD shows on the other side, for a whole run,
## while the rooms behind are freed.
func test_numbers_walked(step: String) -> Array[String]:
	var failures: Array[String] = []
	for chain_seed: int in WALKED_SEEDS:
		var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
		var level: Node3D = main.get_node("Level")
		var room_label := main.get_node("HUD/Stats/RoomLabel") as Label
		var state := {"current": 0, "doors": 0, "freed": 0, "most_alive": 0, "ticks": 0, "ticks_at_most": 0, "first_most": "", "wrong": [] as Array[String], "lowest": 100}
		level.health.changed.connect(func(value: int) -> void: state["lowest"] = mini(state["lowest"], value))
		var pilot := Autopilot.new(level)
		_fast_forward(true)
		var finished := await _walk_to_finish(level, pilot, 40000, func() -> void:
			var wrong: Array[String] = state["wrong"]
			if level.current != state["current"]:
				var passed := (level.rooms.get(level.current - 1) as Node3D).get("door") as Node3D
				var said := _label_of(passed).text
				if said != _number_text(level.current) or room_label.text != "Room %d / %d" % [level.current, level.chain.goal_index]:
					wrong.append("through the door that said \"%s\" the HUD says \"%s\" (room %d)" % [said, room_label.text, level.current])
				state["current"] = level.current
				state["doors"] += 1
			state["freed"] = maxi(state["freed"], level.chain.plans.size() - level.rooms.size())
			state["ticks"] += 1
			if level.rooms.size() > state["most_alive"]:
				state["most_alive"] = level.rooms.size()
				state["ticks_at_most"] = 0
				state["first_most"] = "rooms %s, the player in room %d, doors open %s" % [level.rooms.keys(), level.current, level.rooms.keys().filter(func(index: int) -> bool: return level.rooms[index].door != null and level.rooms[index].door.is_open)]
			if level.rooms.size() == state["most_alive"]:
				state["ticks_at_most"] += 1
			wrong.append_array(_door_number_problems(level).slice(0, 2)))
		_fast_forward(false)
		var wrong_here: Array[String] = state["wrong"]
		_expect(failures, finished, "seed %d: the run did not finish (state %d, room %d, health %d)" % [chain_seed, level.state, level.current, level.health.health])
		_expect(failures, wrong_here.is_empty(), "seed %d: %s" % [chain_seed, wrong_here.slice(0, 3)])
		_expect(failures, state["doors"] == level.chain.goal_index and state["freed"] >= level.chain.goal_index - 3 and state["most_alive"] <= 4, "seed %d: %d doors walked through, rooms freed up to %d, at most %d rooms alive" % [chain_seed, state["doors"], state["freed"], state["most_alive"]])
		_note("seed %d: %d doors walked through to goal room %d, each said the number the HUD showed after it; at most %d rooms alive at once (%d of %d ticks; first time: %s), %d freed; the lowest health on the way %d" % [chain_seed, state["doors"], level.chain.goal_index, state["most_alive"], state["ticks_at_most"], state["ticks"], state["first_most"], state["freed"], state["lowest"]])
		await _unload(main)
	return failures

#endregion

#region The game underneath (tutorial 13's final state, with the items added)

func _run_snapshot(level: Node3D) -> Array:
	return [level.state, level.current, level.keys, level.run_time, level.player.global_position, level.player.rotation, level.rooms.keys(), level.chain.plans.size(), level.seed_text]

## Everything the plans say, rejected rooms included; with_props: the props, too.
func _plan_summary(plans: Array, with_props := true) -> Array:
	var summary: Array = []
	for plan: Object in plans:
		var rejected: Array = []
		var turned_down: Variant = plan.get("rejected")
		if turned_down != null:
			for r: Object in turned_down:
				rejected.append([r.type, r.reason, r.transform, r.bounds, r.hit])
		summary.append([plan.index, plan.type, plan.transform, plan.bounds, plan.locked, plan.key_spot, plan.props if with_props else plan.props.size(), plan.get("lamp"), rejected])
	return summary

## One run of a seed, `ticks` long, with the autopilot. effects: the camera's head bob and FOV kick.
func _feel_run(step: String, chain_seed: int, effects: bool, ticks: int) -> Dictionary:
	var main := await _load_step(step, true, {"goal_room": 8, "chain_seed": chain_seed})
	var level: Node3D = main.get_node("Level")
	var camera := level.player.get_node("Head/Camera3D") as Camera3D
	camera.set("head_bob", effects)
	camera.set("fov_kick", effects)
	var lowest := {"value": 100}
	var health: Node = level.get("health") as Node
	if health != null:
		health.connect("changed", func(value: int) -> void: lowest["value"] = mini(lowest["value"], value))
	await _wait_physics(30)
	var pilot := Autopilot.new(level)
	var snapshots: Array = []
	var state := {"ticks": 0, "dip": 0.0, "widest": camera.fov, "came": -1}
	var snapper := level.get("snapper") as Node3D
	_fast_forward(true)
	await _drive(func() -> bool:
		pilot.physics_step()
		state["ticks"] += 1
		var overload := level.get("overload") as Node3D
		if state["came"] < 0 and ((snapper != null and snapper.get("waiting")) or (overload != null and overload.get("state") != OVERLOAD_AWAY)):
			state["came"] = state["ticks"]
		state["dip"] = maxf(state["dip"], -camera.position.y)
		state["widest"] = maxf(state["widest"], camera.fov)
		if state["ticks"] % 30 == 0:
			snapshots.append(_run_snapshot(level) + [(level.player.get_node("Head") as Node3D).transform])
		return state["ticks"] >= ticks or level.state == STATE_FINISHED)
	pilot.release()
	_fast_forward(false)
	snapshots.append(_run_snapshot(level) + [(level.player.get_node("Head") as Node3D).transform])
	var feet: Node = level.player.get_node_or_null("Footsteps")
	var first_gallery := 1 << 30
	for plan: Object in level.chain.plans:
		if _is_gallery(step, plan):
			first_gallery = mini(first_gallery, plan.index)
	var result := {snapshots = snapshots, plans = _plan_summary(level.chain.plans, false), dip = state["dip"], widest = state["widest"], steps = feet.get("steps") if feet != null else 0, lowest = lowest["value"], first_gallery = first_gallery, came = state["came"]}
	await _unload(main)
	return result

## A closet, a bed and a Lodger are for the run's rules and the eye, not for the walking of a player who never presses E: the same
## inputs give the same run, tick for tick, in step 0 (no closet) and in every later step, with the camera effects on and off
## (positions, rotations, the head, rooms, keys, time, the plans without their props). The autopilot never presses E.
func test_effects_change_no_movement() -> Array[String]:
	var failures: Array[String] = []
	for chain_seed: int in MOVEMENT_SEEDS:
		var start := await _feel_run(STEPS[0], chain_seed, true, 900)
		_expect(failures, start.dip > 0.01 and start.widest > REST_FOV + 1.0 and start.steps > 10, "seed %d: the effects did not run (dip %.3f m, widest %.2f degrees, %d steps): the comparison would prove nothing" % [chain_seed, start.dip, start.widest, start.steps])
		var lowest := 100
		var largest := 0.0
		var compared: Array[String] = []
		for step: String in STEPS.slice(1):
			var on := await _feel_run(step, chain_seed, true, 900)
			lowest = mini(lowest, on.lowest)
			var count := mini(_before_snapper(on), _before_snapper(start))
			_expect(failures, count >= 3, "seed %d: only %d snapshots of %s come before the first Snapper, Overload or gallery: the comparison proves nothing" % [chain_seed, count, step])
			_expect(failures, _approx_equal(on.snapshots.slice(0, count), start.snapshots.slice(0, count)), "seed %d: the run of %s differs from step 0's before the Snapper or the Overload came: %s" % [chain_seed, step, _first_difference(start.snapshots.slice(0, count), on.snapshots.slice(0, count))])
			largest = maxf(largest, _largest_gap(on.snapshots.slice(0, count), start.snapshots.slice(0, count)))
			var made := mini(on.plans.size(), start.plans.size())
			_expect(failures, made > 0 and on.plans.slice(0, made) == start.plans.slice(0, made), "seed %d: the plans of %s differ from step 0's" % [chain_seed, step])
			compared.append("%s %d" % [step.substr(0, 7), count])
		var off := await _feel_run(FINAL_STEP, chain_seed, false, 900)
		var off_count := mini(_before_snapper(off), _before_snapper(start))
		_expect(failures, off.dip == 0.0 and off.widest == REST_FOV, "seed %d: with the effects off the camera still moved (dip %.3f m, widest %.2f)" % [chain_seed, off.dip, off.widest])
		_expect(failures, _approx_equal(off.snapshots.slice(0, off_count), start.snapshots.slice(0, off_count)), "seed %d: the run of the finished step with the effects off differs from step 0's before the Snapper came: %s" % [chain_seed, _first_difference(start.snapshots.slice(0, off_count), off.snapshots.slice(0, off_count))])
		largest = maxf(largest, _largest_gap(off.snapshots.slice(0, off_count), start.snapshots.slice(0, off_count)))
		var made_off := mini(off.plans.size(), start.plans.size())
		_expect(failures, made_off > 0 and off.plans.slice(0, made_off) == start.plans.slice(0, made_off), "seed %d: the plans with the effects off differ" % chain_seed)
		_note("seed %d: of %d snapshots (every 30 ticks of 900) these are equal to step 0's (the ones before the player enters the first gallery and before the Snapper or the Overload first came): %s, effects off %d; largest gap of any position %.6f m, with the camera effects on and off (dip %.3f m, widest %.2f degrees, %d steps), the player in room %d in step 0; the lowest health in steps 1 to 3: %d" % [chain_seed, start.snapshots.size(), ", ".join(compared), off_count, largest, start.dip, start.widest, start.steps, start.snapshots[-1][1], lowest])
	return failures

## How many snapshots of a run come before the player is in its first gallery (a snapshot holds the room the player is in at index 1).
## The snapshots before the player enters the first gallery (the autopilot presses F at the hooks there, and which hook a press finds
## is not the same tick for tick in two loads of a scene) and before the Snapper or the Overload first came (the autopilot then turns to the one and hides from the other).
func _before_snapper(run: Dictionary) -> int:
	var snapshots: Array = run.snapshots
	var count := snapshots.size()
	for i in snapshots.size():
		if int(snapshots[i][1]) >= int(run.first_gallery):
			count = i
			break
	if int(run.came) >= 0:
		count = mini(count, floori(int(run.came) / 30.0))
	return count

## Two snapshot lists are the same run when every number agrees up to the float's own noise (is_equal_approx: a relative 1e-5) and every
## whole number and text agrees exactly. The physics engine's contact solver may differ in the sixth digit of a position when a body
## stands near the path without touching it, so the comparison does not ask for the same bits.
func _approx_equal(a: Variant, b: Variant) -> bool:
	if a is Array and b is Array:
		if a.size() != b.size():
			return false
		for i: int in a.size():
			if not _approx_equal(a[i], b[i]):
				return false
		return true
	if typeof(a) != typeof(b):
		return false
	match typeof(a):
		TYPE_FLOAT:
			return is_equal_approx(a, b)
		TYPE_VECTOR3:
			return (a as Vector3).is_equal_approx(b)
		TYPE_TRANSFORM3D:
			return (a as Transform3D).is_equal_approx(b)
	return a == b

## Where two lists of snapshots part: the first snapshot (one every 30 ticks) that differs, and the fields of it that do.
func _first_difference(a: Array, b: Array) -> String:
	if a.size() != b.size():
		return "%d snapshots against %d" % [a.size(), b.size()]
	for i in a.size():
		if not _approx_equal(a[i], b[i]):
			var fields: Array[String] = []
			for field: int in a[i].size():
				if not _approx_equal(a[i][field], b[i][field]):
					fields.append("field %d: %s against %s" % [field, a[i][field], b[i][field]])
			return "snapshot %d (tick %d): %s" % [i, i * 30, "; ".join(fields)]
	return "none"

## The largest distance between two positions, two angles or two numbers of the same place in two snapshot lists.
func _largest_gap(a: Variant, b: Variant) -> float:
	if a is Array and b is Array and a.size() == b.size():
		var largest := 0.0
		for i: int in a.size():
			largest = maxf(largest, _largest_gap(a[i], b[i]))
		return largest
	if typeof(a) != typeof(b):
		return 0.0
	match typeof(a):
		TYPE_FLOAT:
			return absf(a - b)
		TYPE_VECTOR3:
			return (a as Vector3).distance_to(b)
		TYPE_TRANSFORM3D:
			return (a as Transform3D).origin.distance_to((b as Transform3D).origin)
	return 0.0


#endregion

#region The game underneath (tutorial 10's final state)

## Room 2 entered: the door of room 1 starts to close behind the player, room 0 is the oldest room.
func _door_closing_behind_room_2(step: String) -> Node:
	var main := await _load_step(step)
	var level: Node3D = main.get_node("Level")
	level.rooms[0].door.open() # builds room 1
	level._on_room_entered(level.player, 1)
	await _wait_physics(45)
	level.rooms[1].door.open() # builds room 2
	await _wait_physics(45)
	level._on_room_entered(level.player, 2)
	return main

## Through the door behind the player the picture goes along the room just left, to the doorway of the one before it.
func test_rooms_wait_for_the_door(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _door_closing_behind_room_2(step)
	var level: Node3D = main.get_node("Level")
	_expect(failures, level.rooms.has(0), "room 0 went while the door behind the player stood open")
	await _wait_physics(45)
	_expect(failures, not level.rooms.has(0), "room 0 is still there behind the shut door")
	_expect(failures, level.rooms.has(1), "the room just left went with room 0")
	_expect(failures, not level.rooms[1].get_node("Shell/WallEntrance/Opening").visible, "the room just left has no wall at its entrance")
	await _unload(main)
	main = await _door_closing_behind_room_2(step)
	level = main.get_node("Level")
	await _wait_physics(10)
	level.rooms[1].door.open() # the player turned around while the leaf still swings
	await _wait_physics(45)
	_expect(failures, level.rooms.has(0), "room 0 went while the door stood open again")
	level.start()
	if level.has_method("_on_door_closed"):
		level._on_door_closed(2) # a restart is faster than the door of the old run
		_expect(failures, level.rooms.has(0), "the door of the old run took room 0 of the new one")
	else:
		_expect(failures, false, "level.gd has no _on_door_closed")
	await _unload(main)
	return failures

func test_full_run() -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(FINAL_STEP)
	var level: Node3D = main.get_node("Level")
	var room_label := main.get_node("HUD/Stats/RoomLabel") as Label
	var lowest := {"value": 100}
	level.health.changed.connect(func(value: int) -> void: lowest["value"] = mini(lowest["value"], value))
	var pilot := Autopilot.new(level)
	_fast_forward(true)
	var finished := await _walk_to_finish(level, pilot, 60 * 60 * 5, Callable())
	_fast_forward(false)
	_expect(failures, finished, "the run did not finish (room %d, %.1f s, state %d, health %d)" % [level.current, level.run_time, level.state, level.health.health])
	_expect(failures, level.current == GOAL_ROOM, "finished in room %d" % level.current)
	_expect(failures, room_label.text == "Room %d / %d" % [GOAL_ROOM, GOAL_ROOM], "the HUD says '%s' in the goal room" % room_label.text)
	_expect(failures, level.run_time > 30.0 and level.run_time < 240.0, "the run took %.1f s" % level.run_time)
	_note("full run, seed 42: finished in room %d, %.2f s of game time, %d rooms made, %d alive at the end; the lowest health on the way %d, %d revives left" % [level.current, level.run_time, level.chain.plans.size(), level.rooms.size(), lowest["value"], level.revives])
	await _unload(main)
	return failures

func _state(player: CharacterBody3D) -> String:
	var tree := player.get_node("Body/AnimationTree") as AnimationTree
	return (tree.get("parameters/playback") as AnimationNodeStateMachinePlayback).get_current_node()

func test_restart() -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(FINAL_STEP)
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var tree := player.get_node("Body/AnimationTree") as AnimationTree
	level.health.hurt(35, "Test")
	Input.action_press("move_forward")
	await _wait_physics(30)
	Input.action_release("move_forward")
	await _action("regenerate")
	await _wait_physics(40)
	_expect(failures, player.global_position.distance_to(Vector3(0.0, 0.0, 3.5)) < 0.05, "the player is at %s" % player.global_position)
	_expect(failures, _state(player) == "Move", "the tree is in %s" % _state(player))
	_expect(failures, is_zero_approx(tree.get("parameters/Move/blend_position")), "blend position %.2f" % tree.get("parameters/Move/blend_position"))
	_expect(failures, level.health.health == 100 and level.state == STATE_READY, "R left %d health in state %d" % [level.health.health, level.state])
	await _unload(main)
	return failures

func test_scene_runs(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, false)
	for i in 30:
		await process_frame
	_expect(failures, is_instance_valid(main) and main.is_inside_tree(), "scene left the tree")
	await _unload(main)
	return failures

## The autopilot walks the finished game from the first door to the goal for seeds 1-200. It has no eyes and never steers around
## anything, so a place where the player can be held for good shows up as a run that stops moving (this is how the end of the open
## door leaf was found once), and a hazard on its way as a hit or a death. A run is about 3600 physics ticks, so the seeds are split
## over SWEEP_WORKERS processes (tools/sweep_seeds.gd), each at 8 times real time (the engine's limit of 8 physics steps per
## frame; faster, Jolt warns about running out of jobs). A seed walks the same way in any of them. Every door the run goes through
## says the number the HUD shows after it.
func test_autopilot_seed_sweep() -> Array[String]:
	var failures: Array[String] = []
	DirAccess.make_dir_recursive_absolute(_save_dir)
	var per_worker := ceili(float(SWEEP_SEEDS) / SWEEP_WORKERS)
	var workers: Array[Dictionary] = []
	for index in SWEEP_WORKERS:
		var first := index * per_worker + 1
		var last := mini(first + per_worker - 1, SWEEP_SEEDS)
		if first > last:
			continue
		var out := _save_dir.path_join("sweep_%d.txt" % index)
		DirAccess.remove_absolute(out)
		var arguments := ["--headless", "--quiet", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/sweep_seeds.gd", "--", "--from=%d" % first, "--to=%d" % last, "--out=%s" % out]
		var pid := OS.create_process(OS.get_executable_path(), arguments)
		_expect(failures, pid > 0, "could not start the sweep for seeds %d-%d" % [first, last])
		workers.append({"pid": pid, "out": out, "first": first, "last": last})
	while workers.any(func(worker: Dictionary) -> bool: return worker["pid"] > 0 and OS.is_process_running(worker["pid"])):
		await create_timer(1.0).timeout
	var held: Array[String] = []
	var dead: Array[String] = []
	var wrong: Array[String] = []
	var hit_lines: Array[String] = []
	var walked := 0
	var doors := 0
	var longest := 0
	var hits := 0
	var seeds_hit := 0
	var galleries := 0
	var presses := 0
	var overloads := 0
	var slowest := 0
	for worker in workers:
		var text := FileAccess.get_file_as_string(worker["out"])
		var lines := text.strip_edges().split("\n", false)
		_expect(failures, lines.size() > 0 and lines[-1] == "done", "the sweep for seeds %d-%d did not finish (%d lines in %s)" % [worker["first"], worker["last"], lines.size(), worker["out"]])
		for line in lines:
			var parts := line.split(" ")
			if parts[0] == "ok":
				walked += 1
				longest = maxi(longest, int(parts[2]))
				doors += int(parts[3])
				hits += int(parts[4])
				seeds_hit += 1 if int(parts[4]) > 0 else 0
				galleries += int(parts[5])
				presses += int(parts[6])
				overloads += int(parts[7])
				slowest = maxi(slowest, int(parts[8]))
			elif parts[0] == "numbers":
				wrong.append("seed %s, room %s: %s" % [parts[1], parts[2], " ".join(parts.slice(3))])
			elif parts[0] == "hit":
				hit_lines.append("seed %s room %s health %s" % [parts[1], parts[2], parts[3]])
			elif parts[0] == "died":
				walked += 1
				hits += int(parts[4])
				seeds_hit += 1
				dead.append("seed %s: died in room %s of %s after %s ticks (%s hits)" % [parts[1], parts[2], " ".join(parts.slice(5)), parts[3], parts[4]])
			elif parts[0] == "held":
				walked += 1
				hits += int(parts[4])
				held.append("seed %s: held in room %s at %s after %s ticks" % [parts[1], parts[2], " ".join(parts.slice(5)), parts[3]])
		DirAccess.remove_absolute(worker["out"])
	_expect(failures, walked == SWEEP_SEEDS, "%d of %d seeds were walked" % [walked, SWEEP_SEEDS])
	_expect(failures, dead.is_empty(), "%d of %d runs ended in death: %s" % [dead.size(), SWEEP_SEEDS, dead.slice(0, 4)])
	_expect(failures, held.is_empty(), "%d of %d seeds did not reach the goal: %s" % [held.size(), SWEEP_SEEDS, held.slice(0, 4)])
	_expect(failures, wrong.is_empty(), "%d doors said a number other than the plan's or the HUD's: %s" % [wrong.size(), wrong.slice(0, 4)])
	_expect(failures, doors == (SWEEP_SEEDS - dead.size() - held.size()) * GOAL_ROOM, "%d doors were gone through in %d finished runs, expected %d: the number check does not cover every door" % [doors, SWEEP_SEEDS - dead.size() - held.size(), (SWEEP_SEEDS - dead.size() - held.size()) * GOAL_ROOM])
	_expect(failures, galleries * 2 > SWEEP_SEEDS and presses >= galleries * 2, "%d galleries solved with %d presses of F: the sweep does not cover the galleries" % [galleries, presses])
	_expect(failures, overloads > SWEEP_SEEDS, "the runs met %d Overloads: the sweep does not cover them" % overloads)
	_note("the finished runs hid from %d Overloads (%.1f a run); the longest way from the first flicker to being hidden took %d ticks (%.2f s)" % [overloads, float(overloads) / SWEEP_SEEDS, slowest, slowest / 60.0])
	_note("the finished runs solved %d galleries with %d presses of F at a hook (%.1f a gallery)" % [galleries, presses, float(presses) / maxi(galleries, 1)])
	_note("seeds 1-%d to goal room %d: %d of %d runs reached the goal (the longest took %d ticks, %.1f s of game time); the autopilot took %d hits in all, in %d runs (%s); %d died; %d doors gone through, each said the number the HUD showed after it; %d wrong" % [SWEEP_SEEDS, GOAL_ROOM, walked - held.size() - dead.size(), SWEEP_SEEDS, longest, longest / 60.0, hits, seeds_hit, "none" if hit_lines.is_empty() else "; ".join(hit_lines.slice(0, 6)), dead.size(), doors, wrong.size()])
	return failures

#endregion

#region Tutorial 17: the Overload

## The files a room's plan puts in it that the player can hide in.
func _hiding_places(plan: Object, prop_sets: Array) -> int:
	var count := 0
	for prop: int in plan.props:
		if prop >= 0 and ["closet.tscn", "bed.tscn"].has((prop_sets[plan.type].scenes[prop] as PackedScene).resource_path.get_file()):
			count += 1
	return count

## The Overload rooms of the plans: only rooms with a closet or a bed, never room 0 or the goal room, at OVERLOAD_CHANCE on a stream of their own.
func test_overload_rooms_are_seeded() -> Array[String]:
	var failures: Array[String] = []
	var chain_script := _chain_script(FINAL_STEP)
	var chance: float = chain_script.get_script_constant_map()["OVERLOAD_CHANCE"]
	var sets := _prop_sets(FINAL_STEP)
	var rooms := 0
	var could := 0
	var overloads := 0
	var dark := 0
	var locked := 0
	var runs_without := 0
	var most := 0
	var first_at := 0
	for chain_seed in range(1, OVERLOAD_SEEDS + 1):
		var plans := _run_plans(FINAL_STEP, chain_seed)
		var in_run := 0
		for plan: Object in plans:
			rooms += 1
			var places := _hiding_places(plan, sets)
			if plan.overload:
				_expect(failures, plan.index > 0 and plan.type != _goal_type(chain_script) and places > 0, "seed %d room %d (type %d) brings the Overload with %d hiding places" % [chain_seed, plan.index, plan.type, places])
				in_run += 1
				dark += 1 if plan.dark else 0
				locked += 1 if plan.locked else 0
				if in_run == 1:
					first_at += plan.index
			if plan.index > 0 and places > 0:
				could += 1
		overloads += in_run
		most = maxi(most, in_run)
		runs_without += 1 if in_run == 0 else 0
		if chain_seed <= 100:
			var again: Array = _plans_to_goal(chain_script, chain_seed, GOAL_ROOM).plans
			for i in plans.size():
				_expect(failures, plans[i].overload == again[i].overload, "seed %d room %d: the second chain of the same seed says another Overload" % [chain_seed, i])
			for step: String in OVERLOAD_STEPS:
				var other := _run_plans(step, chain_seed)
				for i in plans.size():
					_expect(failures, plans[i].overload == other[i].overload, "seed %d room %d: %s says another Overload than %s" % [chain_seed, i, step, FINAL_STEP])
	var share := float(overloads) / could
	_expect(failures, absf(share - chance) < 0.03, "%.3f of the rooms with a hiding place bring it, OVERLOAD_CHANCE is %.2f" % [share, chance])
	_note("seeds 1-%d to goal room %d: %d rooms, %d with a closet or a bed, %d Overloads (%.1f %% of those, OVERLOAD_CHANCE %.0f %%; %.1f a run, at most %d, %d runs without one; the first on average in room %.1f); %d of them in a dark room, %d behind a locked door" % [OVERLOAD_SEEDS, GOAL_ROOM, rooms, could, overloads, share * 100.0, chance * 100.0, float(overloads) / OVERLOAD_SEEDS, most, runs_without, float(first_at) / maxi(OVERLOAD_SEEDS - runs_without, 1), dark, locked])
	return failures

## A level whose player stands 3 m inside room `index`, the doors behind shut: the rooms index - 1 and index exist. The doors open as if a player had.
func _level_in_room(step: String, index: int, props := {}) -> Node:
	var with := {"goal_room": 8, "chain_seed": QUIET_SEED}
	with.merge(props, true)
	var main := await _load_step(step, true, with)
	var level: Node3D = main.get_node("Level")
	for i in range(1, index + 1):
		level.rooms[i - 1].door.open()
		await _ticks(40)
		_stand_in(level, i)
		await _until(func() -> bool: return level.current == i and not level.rooms[i - 1].door.is_open and not level.rooms.has(i - 2), 240)
		await _ticks(40) # the leaf is in its frame
	level.overload.go_away()
	level.health.reset()
	return main

## The player 3 m inside a room, on the way that every room keeps clear.
func _stand_in(level: Node3D, index: int, depth := 3.0, sideways := 0.0) -> void:
	level.player.global_transform = (level.rooms[index].entrance as Node3D).global_transform.translated_local(Vector3(sideways, 0.05, -depth))
	level.player.velocity = Vector3.ZERO

func _lamps_on(room: Node3D) -> Array[bool]:
	var on: Array[bool] = []
	for lamp: OmniLight3D in room.get("lamps"):
		on.append(lamp.light_energy > 0.0)
	return on

## Every lamp of every loaded room has the light of its plan.
func _planned_light(level: Node3D) -> bool:
	for index: int in level.rooms:
		if _lamps_on(level.rooms[index]).has(level.chain.plans[index].dark):
			return false
	return true

func _overload_consts(level: Node3D) -> Dictionary:
	return (level.overload.get_script() as GDScript).get_script_constant_map()

## Runs one warning and writes down the ticks at which the lamps switched. together: all lamps of all rooms always said the same.
func _record_warning(level: Node3D, index: int) -> Dictionary:
	var record := {"switches": [] as Array[int], "together": true, "ticks": 0, "was": true}
	level.overload.warn(QUIET_SEED, index)
	await _drive(func() -> bool:
		if level.overload.state != OVERLOAD_WARNING:
			return true
		record["ticks"] += 1
		if record["ticks"] == 60:
			level.overload.warn(QUIET_SEED, 99) # a second Overload room while it is there: nothing starts again
		if record["ticks"] < 3:
			return false # the first switch comes in the first tick of the warning
		var all: Array[bool] = []
		for room: Node3D in level.rooms.values():
			all.append_array(_lamps_on(room))
		record["together"] = record["together"] and all.count(all[0]) == all.size()
		if all[0] != record["was"]:
			record["was"] = all[0]
			(record["switches"] as Array[int]).append(record["ticks"])
		return false)
	return record

func test_overload_warning(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _level_in_room(step, 2)
	var level: Node3D = main.get_node("Level")
	var consts := _overload_consts(level)
	level.health.safe_left = 1000.0 # this test is about the lamps: no hit counts
	level.chain.plans[2].dark = true # the room of the player is a dark one now
	level.rooms[2].set_lights(false)
	level.snapper.dark = true
	level.snapper.until_check = 1000.0
	var runs: Array[Dictionary] = []
	for index: int in [2, 2, 5]:
		runs.append(await _record_warning(level, index))
		await _until(func() -> bool: return level.overload.state == OVERLOAD_AWAY, 600)
		_expect(failures, _planned_light(level), "after the warning a room does not have the light of its plan")
		await _ticks(90)
	_expect(failures, level.snapper.dark, "the Snapper forgot that the room is dark")
	var switches: Array[int] = runs[0]["switches"]
	_expect(failures, runs.all(func(run: Dictionary) -> bool: return run["together"]), "the lamps of the loaded rooms did not switch together")
	_expect(failures, runs[0]["switches"] == runs[1]["switches"], "the same seed and room flickered in two ways: %s and %s" % [runs[0]["switches"], runs[1]["switches"]])
	_expect(failures, runs[0]["switches"] != runs[2]["switches"], "another room flickered the same way")
	_expect(failures, absi(runs[0]["ticks"] - int(round(consts["WARN_TIME"] * 60.0))) <= 2, "the warning took %d ticks, WARN_TIME is %.1f s" % [runs[0]["ticks"], consts["WARN_TIME"]])
	var most := 0
	var least_gap := 1 << 30
	for run in runs:
		var list: Array[int] = run["switches"]
		for i in list.size():
			most = maxi(most, list.filter(func(tick: int) -> bool: return tick >= list[i] and tick < list[i] + 60).size())
			if i > 0:
				least_gap = mini(least_gap, list[i] - list[i - 1])
	_expect(failures, switches.size() >= 5, "only %d switches in a warning: %s" % [switches.size(), switches])
	_expect(failures, most <= 6, "%d switches in one second are more than three flashes" % most)
	_expect(failures, least_gap >= int(consts["FLICKER_MIN"] * 60.0), "two switches only %d ticks apart" % least_gap)
	_note("%s: rooms %s, the player's a dark one: %d switches in %.1f s at ticks %s, at most %d in any second (two switches are a flash), at least %d ticks apart; afterwards the dark room is dark and the other lit" % [step, level.rooms.keys(), switches.size(), runs[0]["ticks"] / 60.0, switches, most, least_gap])
	await _unload(main)
	return failures

## Lets one Overload come and writes down where it was at every tick of the sweep, and the angle of every door it passed.
func _record_sweep(level: Node3D, index: int) -> Dictionary:
	var record := {"at": [] as Array[Vector3], "rooms": [] as Array[int], "dark": true, "angles": {}, "ticks": 0}
	level.overload.warn(QUIET_SEED, index)
	await _until(func() -> bool: return level.overload.state == OVERLOAD_SWEEPING, 600)
	await _drive(func() -> bool:
		if level.overload.state != OVERLOAD_SWEEPING:
			return true
		record["ticks"] += 1
		(record["at"] as Array[Vector3]).append(level.overload.global_position)
		var now: int = level.overload.room_index
		if not (record["rooms"] as Array[int]).has(now):
			(record["rooms"] as Array[int]).append(now)
			if level.rooms.has(now - 1):
				record["angles"][now - 1] = rad_to_deg((level.rooms[now - 1].door.hinge as Node3D).rotation.y)
		for room: Node3D in level.rooms.values():
			record["dark"] = record["dark"] and not _lamps_on(room).has(true)
		return false)
	return record

## The first tick at which the path is at the point, or -1.
func _tick_at(path: Array[Vector3], point: Vector3) -> int:
	for i in path.size():
		if path[i].distance_to(point) < 0.01:
			return i
	return -1

func test_overload_sweep(step: String) -> Array[String]:
	var failures: Array[String] = []
	for ahead: bool in [false, true]:
		var main := await _level_in_room(step, 2)
		var level: Node3D = main.get_node("Level")
		var consts := _overload_consts(level)
		level.health.safe_left = 1000.0
		if ahead: # the player has opened the next door and not gone through: room 3 exists
			level.rooms[2].door.open()
			await _ticks(40)
		var loaded: Array = level.rooms.keys()
		var made: int = level.chain.plans.size()
		var points: Array[Vector3] = []
		for index: int in loaded:
			points.append((level.rooms[index] as Node3D).global_position)
			points.append((level.rooms[index].exit as Node3D).global_position)
		var start: Transform3D = (level.rooms[loaded[0]].entrance as Node3D).global_transform
		var record := await _record_sweep(level, 2)
		var path: Array[Vector3] = record["at"]
		var what := "%s, rooms %s" % [step, loaded]
		_expect(failures, record["rooms"] == loaded, "%s: it went through the rooms %s" % [what, record["rooms"]])
		_expect(failures, record["dark"], "%s: a lamp was on while it swept" % what)
		_expect(failures, path[0].distance_to(start * Vector3(0.0, 0.0, consts["START_BACK"])) < 0.5, "%s: it started %.1f m from the entrance" % [what, path[0].distance_to(start.origin)])
		var before := -1
		for i in points.size() - 1: # the last point is the one where it vanishes: the tick before it, it is one step away
			var tick := _tick_at(path, points[i])
			_expect(failures, tick > before, "%s: point %d of its way was reached at tick %d, the one before at %d" % [what, i, tick, before])
			before = tick
		_expect(failures, path[-1].distance_to(points[-1]) <= consts["SPEED"] / 60.0 + 0.01, "%s: it ended %.2f m from the last door" % [what, path[-1].distance_to(points[-1])])
		for i in range(1, path.size()):
			if path[i].distance_to(path[i - 1]) > consts["SPEED"] / 60.0 + 0.01:
				failures.append("%s: it jumped %.2f m at tick %d" % [what, path[i].distance_to(path[i - 1]), i])
		for index: int in record["angles"]:
			_expect(failures, record["angles"][index] < -75.0, "%s: the door of room %d stood at %.0f degrees when it went through" % [what, index, record["angles"][index]])
		_expect(failures, level.overload.state == OVERLOAD_AWAY and not level.overload.visible and _planned_light(level), "%s: gone, but state %d, visible %s, the planned light %s" % [what, level.overload.state, level.overload.visible, _planned_light(level)])
		await _ticks(60)
		_expect(failures, not level.rooms[1].door.is_open and absf((level.rooms[1].door.hinge as Node3D).rotation.y) < 0.01, "%s: the door it threw open is not shut again" % what)
		_expect(failures, level.rooms[2].door.is_open == ahead, "%s: the player's own door is %s" % [what, "shut" if ahead else "open"])
		_expect(failures, level.rooms.keys() == loaded and level.chain.plans.size() == made, "%s: afterwards the rooms are %s, %d plans" % [what, level.rooms.keys(), level.chain.plans.size()])
		_note("%s: %.1f m in %.2f s, doors at %s degrees when it went through" % [what, path.size() * consts["SPEED"] / 60.0, path.size() / 60.0, record["angles"]])
		await _unload(main)
	return failures

func test_overload_sounds() -> Array[String]:
	var failures: Array[String] = []
	var wanted: Dictionary[String, Array] = {
		"step_01_the_warning": ["WarningSound"],
		"step_02_the_sweep": ["WarningSound", "ApproachSound"],
		"step_03_hide_or_die": ["WarningSound", "ApproachSound", "PassSound"],
	}
	for step: String in wanted:
		var overload := (load("res://steps/%s/overload.tscn" % step) as PackedScene).instantiate()
		var found: Array = overload.get_children().filter(func(node: Node) -> bool: return String(node.name).ends_with("Sound")).map(func(node: Node) -> String: return String(node.name))
		_expect(failures, found == wanted[step], "%s: the sound players are %s" % [step, found])
		for sound: String in found:
			var player: Variant = overload.get_node(sound)
			var stream: AudioStream = player.stream
			_expect(failures, stream != null and stream.resource_path == OVERLOAD_SOUNDS[sound] and not stream.loop, "%s: %s plays %s" % [step, sound, stream])
			_expect(failures, is_equal_approx(player.pitch_scale, OVERLOAD_PITCH[sound]) and is_zero_approx(player.volume_db), "%s: %s has pitch %.2f and volume %.1f dB" % [step, sound, player.pitch_scale, player.volume_db])
			_expect(failures, (player is AudioStreamPlayer3D) == (sound != "WarningSound"), "%s: %s is a %s" % [step, sound, player.get_class()])
		overload.free()
	var main := await _level_in_room(FINAL_STEP, 2)
	var level: Node3D = main.get_node("Level")
	level.health.safe_left = 1000.0 # this test is about the sounds: no hit counts
	var heard := {"silent": 0, "passes": [] as Array[int], "switches": 0, "warnings": 0}
	var before := {"lit": true, "warn_at": -1.0}
	level.overload.warn(QUIET_SEED, 2)
	await _until(func() -> bool:
		if level.overload.lit != before["lit"]:
			before["lit"] = level.overload.lit
			heard["switches"] += 1
			if level.overload.warning_sound.playing:
				heard["warnings"] += 1
		return level.overload.state == OVERLOAD_SWEEPING, 600)
	await _until(func() -> bool:
		if level.overload.state != OVERLOAD_SWEEPING:
			return true
		if not level.overload.approach_sound.playing:
			heard["silent"] += 1
		if level.overload.route.size() == 1 and level.overload.pass_sound.playing and not (heard["passes"] as Array[int]).has(level.overload.room_index):
			(heard["passes"] as Array[int]).append(level.overload.room_index)
		return false, 900)
	_expect(failures, heard["switches"] >= 5 and heard["warnings"] == heard["switches"], "%d switches of the lamps, %d with the warning's sound" % [heard["switches"], heard["warnings"]])
	_expect(failures, heard["silent"] == 0 and not level.overload.approach_sound.playing, "the approach was silent for %d ticks of the sweep, or it still plays after it" % heard["silent"])
	_expect(failures, heard["passes"] == level.rooms.keys(), "the pass was heard in the rooms %s of %s" % [heard["passes"], level.rooms.keys()])
	_note("%d switches, each with its sound; the approach for the whole sweep; the pass in the rooms %s" % [heard["switches"], heard["passes"]])
	await _unload(main)
	return failures

func test_overload_edges() -> Array[String]:
	var failures: Array[String] = []
	# The goal room behind an open door: the way ends at that door.
	var main := await _level_in_room(FINAL_STEP, 2, {"goal_room": 3})
	var level: Node3D = main.get_node("Level")
	level.health.safe_left = 1000.0
	level.rooms[2].door.open()
	await _ticks(40)
	_expect(failures, level.rooms.has(3) and level.rooms[3].exit == null, "room 3 is not the goal room")
	var record := await _record_sweep(level, 2)
	_expect(failures, record["rooms"] == [1, 2], "with the goal room ahead it went through the rooms %s" % [record["rooms"]])
	_expect(failures, level.rooms[2].door.is_open, "it shut the player's own door to the goal room")
	# The pad: it is gone the moment the run is won.
	level.overload.warn(QUIET_SEED, 2)
	await _until(func() -> bool: return level.overload.state == OVERLOAD_SWEEPING, 600)
	level._on_goal_reached(level.player)
	_expect(failures, level.state == STATE_FINISHED and level.overload.state == OVERLOAD_AWAY and not level.overload.visible, "on the goal pad: state %d, the Overload's state %d" % [level.state, level.overload.state])
	await _unload(main)
	# The player runs on: the door behind shuts and frees room 1 while the Overload is on its way through it.
	main = await _level_in_room(FINAL_STEP, 2)
	level = main.get_node("Level")
	level.rooms[2].door.open()
	await _ticks(40)
	level.overload.warn(QUIET_SEED, 2)
	await _until(func() -> bool: return level.overload.state == OVERLOAD_WARNING and level.overload.time_left < 0.1, 600)
	_stand_in(level, 3)
	var freed := await _until(func() -> bool: return not level.rooms.has(1), 120)
	_expect(failures, freed and level.overload.state == OVERLOAD_SWEEPING and level.overload.room_index == 1, "room 1 freed: %s, the Overload in state %d in room %d" % [freed, level.overload.state, level.overload.room_index])
	await _until(func() -> bool: return level.overload.state == OVERLOAD_AWAY, 600)
	_expect(failures, level.state == STATE_DEAD and level.death_cause == "The Overload", "the player who ran on is in state %d, cause '%s'" % [level.state, level.death_cause])
	await _unload(main)
	# The player opens the next door while it sweeps: the new room is built with its lamps on, and they are out once it is in there.
	main = await _level_in_room(FINAL_STEP, 2)
	level = main.get_node("Level")
	level.health.safe_left = 1000.0
	level.overload.warn(QUIET_SEED, 2)
	await _until(func() -> bool: return level.overload.state == OVERLOAD_SWEEPING, 600)
	level.rooms[2].door.open()
	await _until(func() -> bool: return level.overload.room_index == 3 or level.overload.state == OVERLOAD_AWAY, 600)
	_expect(failures, level.overload.room_index == 3 and level.rooms.has(3), "with the door opened on the way it ended in room %d" % level.overload.room_index)
	if level.rooms.has(3):
		for lamp: Light3D in level.rooms[3].lamps:
			_expect(failures, lamp.light_energy == 0.0, "a lamp of the room built on the way is on while it is in there")
	await _until(func() -> bool: return level.overload.state == OVERLOAD_AWAY, 600)
	_expect(failures, _planned_light(level), "after that sweep a room does not have the light of its plan")
	await _unload(main)
	# R while it sweeps, and the seed box.
	main = await _level_in_room(FINAL_STEP, 2)
	level = main.get_node("Level")
	level.health.safe_left = 1000.0
	level.overload.warn(QUIET_SEED, 2)
	await _until(func() -> bool: return level.overload.state == OVERLOAD_SWEEPING, 600)
	await _ticks(20)
	level._on_seed_entry_opened()
	var held: Vector3 = level.overload.global_position
	await _ticks(60)
	_expect(failures, level.overload.global_position == held and level.overload.state == OVERLOAD_SWEEPING, "with the seed box up it moved %.2f m" % held.distance_to(level.overload.global_position))
	level._on_seed_entry_closed()
	await _ticks(10)
	_expect(failures, level.overload.global_position.distance_to(held) > 1.0, "with the seed box gone it stays where it is")
	level.start()
	_expect(failures, level.overload.state == OVERLOAD_AWAY and not level.overload.visible and level.rooms.keys() == [0] and _planned_light(level), "after R: state %d, rooms %s" % [level.overload.state, level.rooms.keys()])
	await _ticks(60)
	_expect(failures, level.state == STATE_READY and level.health.health == 100, "after R: level state %d, health %d" % [level.state, level.health.health])
	await _unload(main)
	_note("the goal room is safe; the goal pad and R send it away; the seed box holds it; the player who runs on into the next room dies there though the room behind is freed; a room opened while it sweeps is dark when it goes in")
	return failures

## One Overload with the player where `place` puts them. Returns the health, the state, the cause and how far the Overload was from the middle of the player's room at the hit.
func _meet_overload(step: String, place: Callable) -> Dictionary:
	var main := await _level_in_room(step, 2)
	var level: Node3D = main.get_node("Level")
	var result := {"hit_at": -1.0}
	place.call(level)
	await _ticks(100) # a door behind the player shuts
	level.overload.go_away()
	level.health.changed.connect(func(_health: int) -> void:
		for room: Node3D in level.rooms.values():
			if (room.inside as Area3D).overlaps_body(level.player):
				result["hit_at"] = level.overload.global_position.distance_to(room.global_position))
	level.overload.warn(QUIET_SEED, 2)
	await _until(func() -> bool: return level.overload.state == OVERLOAD_AWAY, 900)
	result.merge({"rooms": level.rooms.keys(), "health": level.health.health, "state": level.state, "cause": level.death_cause})
	await _unload(main)
	return result

func test_overload_kills() -> Array[String]:
	var failures: Array[String] = []
	var stay := func(_level: Node3D) -> void: pass
	var on := func(level: Node3D) -> void:
		level.rooms[2].door.open()
		_stand_in(level, 3)
	var back := func(level: Node3D) -> void: _stand_in(level, 1)
	var harmless := await _meet_overload("step_02_the_sweep", stay)
	_expect(failures, harmless["health"] == 100 and harmless["state"] == STATE_RUNNING, "step 2: health %d, state %d" % [harmless["health"], harmless["state"]])
	var places: Dictionary[String, Callable] = {"its own room": stay, "one room on": on, "one room back": back}
	for where: String in places:
		var met := await _meet_overload(FINAL_STEP, places[where])
		_expect(failures, met["health"] == 0 and met["state"] == STATE_DEAD and met["cause"] == "The Overload", "%s: health %d, state %d, cause '%s'" % [where, met["health"], met["state"], met["cause"]])
		_expect(failures, met["hit_at"] >= 0.0 and met["hit_at"] < 0.01, "%s: the hit came with it %.2f m from the middle of the room" % [where, met["hit_at"]])
	_note("step 2: 100 health left; step 3: dead in its own room, one room on and one room back, each the moment it was at the middle of the player's room")
	return failures

## The Overload in room 0 of a fresh level, with a hiding place behind the player. press: how many seconds before the hit the player presses E; early_out: the
## player is in long before and presses E to come out that many seconds before the hit.
func _hide_from_it(scene_name: String, press: float, early_out := -1.0) -> Dictionary:
	var main := await _load_step(FINAL_STEP, true, {"goal_room": 8, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var hider := level.player.get_node("Hider") as Node
	var speed: float = _overload_consts(level)["SPEED"]
	_stand_in(level, 0, 2.0)
	_spot_behind(level, FINAL_STEP, scene_name)
	await _ticks(5)
	level.overload.warn(QUIET_SEED, 0)
	var until_hit := func() -> float: return (level.overload.global_position as Vector3).distance_to(level.rooms[0].global_position) / speed if level.overload.state == OVERLOAD_SWEEPING else 100.0
	if early_out >= 0.0:
		await _ticks(60)
		await _action("hide")
		await _until(func() -> bool: return hider.state == STATE_HIDDEN, 60)
		await _until(func() -> bool: return until_hit.call() <= early_out, 900)
	else:
		await _until(func() -> bool: return until_hit.call() <= press, 900)
	await _action("hide")
	await _ticks(1)
	var state: int = hider.state
	await _until(func() -> bool: return level.overload.state == OVERLOAD_AWAY, 900)
	var result := {"health": level.health.health, "pressed": state, "cause": level.death_cause}
	await _unload(main)
	return result

func test_overload_hidden_survives() -> Array[String]:
	var failures: Array[String] = []
	for scene_name: String in ["closet", "bed"]:
		for press: float in [1.4, 0.3]: # long inside when it strikes, and still on the way in (the move takes 0.6 s)
			var met := await _hide_from_it(scene_name, press)
			_expect(failures, met["health"] == 100 and met["pressed"] == STATE_GOING_IN, "%s, E pressed %.1f s before: health %d, hider state %d" % [scene_name, press, met["health"], met["pressed"]])
		var early := await _hide_from_it(scene_name, 0.0, 0.2)
		_expect(failures, early["health"] == 0 and early["cause"] == "The Overload" and early["pressed"] == STATE_COMING_OUT, "%s, out 0.2 s before: health %d, cause '%s', hider state %d" % [scene_name, early["health"], early["cause"], early["pressed"]])
	_note("closet and bed: E pressed 1.4 s and 0.3 s before it strikes keep 100 health; coming out 0.2 s before it strikes is death")
	return failures

## The clock of the warning against the player's way. The player walks 5 m a second; the strike comes WARN_TIME, the way behind the oldest room, the room
## before and half the own room after the first flicker. The fastest strike must leave time to see and turn (REACTION); the slowest one must come before the
## Lodger throws out a player who hid at once.
func test_overload_times() -> Array[String]:
	const REACTION := 1.0
	var failures: Array[String] = []
	var main := await _load_step(FINAL_STEP)
	var level: Node3D = main.get_node("Level")
	var consts := _overload_consts(level)
	var chain: RefCounted = level.chain
	var sets := _prop_sets(FINAL_STEP)
	var lengths: Array[float] = []
	for type in sets.size():
		var module: Object = chain.module_of(type)
		lengths.append(module.entrance.origin.length() + module.exit.origin.length())
	var lead: float = consts["WARN_TIME"] + consts["START_BACK"] / consts["SPEED"]
	var least_spare := INF
	var lodger_spare := INF
	var earliest := INF
	var latest := 0.0
	var longest_way := 0.0
	var spots := 0
	for type in sets.size():
		var module: Object = chain.module_of(type)
		var holds := false
		for scene: PackedScene in sets[type].scenes:
			holds = holds or ["closet.tscn", "bed.tscn"].has(scene.resource_path.get_file())
		if not holds:
			continue
		var half: float = module.entrance.origin.length()
		var first_strike: float = lead + (lengths.min() + half) / consts["SPEED"]
		var last_strike: float = lead + (lengths.max() + half) / consts["SPEED"]
		earliest = minf(earliest, first_strike)
		latest = maxf(latest, last_strike)
		for spot: Transform3D in module.prop_spots:
			spots += 1
			var front := spot * Vector3(0.0, 0.0, -1.6)
			var way: float = Vector2(front.x - module.entrance.origin.x, front.z - module.entrance.origin.z).length()
			least_spare = minf(least_spare, first_strike - way / WALK_SPEED)
			longest_way = maxf(longest_way, way / WALK_SPEED)
			var soonest := maxf(way - 1.4, 0.0) / WALK_SPEED # E works from the edge of the Reach box
			lodger_spare = minf(lodger_spare, soonest + MOVE_TICKS / 60.0 + LODGER_TICKS / 60.0 - last_strike)
	_expect(failures, least_spare > REACTION, "at the farthest spot only %.2f s are left to see the flicker and turn" % least_spare)
	_expect(failures, lodger_spare > 0.0, "the Lodger throws a player who hid at once out %.2f s before it has struck" % -lodger_spare)
	_note("%d spots that can hold a closet or a bed: at walking speed the player is there at least %.2f s before the earliest strike; a player who hides at once is thrown out by the Lodger at the earliest %.2f s after the latest strike; from the first flicker to the strike %.2f to %.2f s, the longest way to a spot takes %.2f s" % [spots, least_spare, lodger_spare, earliest, latest, longest_way])
	await _unload(main)
	return failures

func test_overload_door_and_player() -> Array[String]:
	var failures: Array[String] = []
	var lines: Array[String] = []
	for sideways: float in [-0.6, 0.0, 0.6]:
		var main := await _level_in_room(FINAL_STEP, 2)
		var level: Node3D = main.get_node("Level")
		level.health.safe_left = 1000.0
		_stand_in(level, 2, 0.7, sideways) # in the way of the leaf
		await _ticks(5)
		level.overload.warn(QUIET_SEED, 2)
		await _until(func() -> bool: return level.overload.state == OVERLOAD_AWAY, 900)
		await _ticks(30)
		var inside: bool = (level.rooms[2].inside as Area3D).overlaps_body(level.player) or (level.rooms[1].inside as Area3D).overlaps_body(level.player)
		_expect(failures, inside and absf(level.player.global_position.y) < 0.2, "%.1f m to the side: the player is at %s, in no room" % [sideways, level.player.global_position])
		var from: Vector3 = level.player.global_position
		Input.action_press("move_forward")
		await _ticks(50)
		Input.action_release("move_forward")
		var walked: float = from.distance_to(level.player.global_position)
		_expect(failures, walked > 1.0, "%.1f m to the side: afterwards the player walks only %.2f m in 50 ticks" % [sideways, walked])
		lines.append("%.1f m: walks %.1f m" % [sideways, walked])
		await _unload(main)
	_note("the player in the swing of the door it throws open, sideways from its middle: %s in 50 ticks afterwards" % ", ".join(lines))
	return failures

#endregion

#region Tutorial 16: dark rooms, the lighter, the Snapper

## The dark rooms of the plans: room 0 and the goal room never, the others at DARK_CHANCE on a stream of their own, the same seed the same rooms.
func test_dark_rooms_are_seeded() -> Array[String]:
	var failures: Array[String] = []
	var chain_script := _chain_script(FINAL_STEP)
	var chance: float = chain_script.get_script_constant_map()["DARK_CHANCE"]
	var rooms := 0
	var dark := 0
	var no_dark_run := 0
	var longest := 0
	for chain_seed in range(1, DARK_SEEDS + 1):
		if chain_seed % 50 == 0:
			await process_frame
		var plans: Array = _plans_to_goal(chain_script, chain_seed, GOAL_ROOM, 0.4).plans
		var again: Array = _plans_to_goal(chain_script, chain_seed, GOAL_ROOM, 0.4).plans
		var row := 0
		var in_run := 0
		for plan: Object in plans:
			_expect(failures, plan.dark == again[plan.index].dark, "seed %d room %d: dark %s, then %s on the same seed" % [chain_seed, plan.index, plan.dark, again[plan.index].dark])
			if plan.index == 0 or plan.type == _goal_type(chain_script):
				_expect(failures, not plan.dark, "seed %d: room %d is dark (room 0 and the goal room keep their light)" % [chain_seed, plan.index])
				continue
			rooms += 1
			dark += 1 if plan.dark else 0
			in_run += 1 if plan.dark else 0
			row = row + 1 if plan.dark else 0
			longest = maxi(longest, row)
		no_dark_run += 1 if in_run == 0 else 0
		if failures.size() > 8:
			return failures
	var share := float(dark) / rooms
	_expect(failures, absf(share - chance) < 0.015, "%d of %d rooms are dark (%.3f), DARK_CHANCE is %.2f" % [dark, rooms, share, chance])
	_note("seeds 1-%d to goal room %d: %d of %d rooms between room 0 and the goal are dark (%.1f %%, DARK_CHANCE %.2f); the most in a row %d; runs without a dark room %d" % [DARK_SEEDS, GOAL_ROOM, dark, rooms, share * 100.0, chance, longest, no_dark_run])
	return failures

## The level switches the lamps of a dark room off: no light, and the fixture's glass does not glow. A lit room keeps the lamp of step 0.
func test_dark_rooms_in_the_level(step: String) -> Array[String]:
	var failures: Array[String] = []
	var dark_rooms := 0
	var lamps := 0
	for chain_seed in range(1, NODE_SEEDS + 1):
		var main := await _load_step(step, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
		var level: Node3D = main.get_node("Level")
		_open_every_door(level)
		for index: int in level.rooms:
			var plan: Object = level.chain.plans[index]
			dark_rooms += 1 if plan.dark else 0
			for lamp: OmniLight3D in level.rooms[index].get("lamps"):
				lamps += 1
				var fixture := lamp.get_node("Fixture") as MeshInstance3D
				if plan.dark:
					_expect(failures, lamp.light_energy == 0.0 and not lamp.shadow_enabled and fixture.material_override != null and not (fixture.material_override as StandardMaterial3D).emission_enabled, "seed %d room %d (dark): a lamp gives %.2f, glass override %s" % [chain_seed, index, lamp.light_energy, fixture.material_override])
				else:
					_expect(failures, is_equal_approx(lamp.light_energy, 1.5) and lamp.shadow_enabled and fixture.material_override == null, "seed %d room %d (lit): a lamp gives %.2f, glass override %s" % [chain_seed, index, lamp.light_energy, fixture.material_override])
		await _unload(main)
		if failures.size() > 8:
			break
	_note("%s, seeds 1-%d: %d lamps checked, %d dark rooms with every lamp at energy 0, no shadow and a glass that does not glow, every other lamp at 1.5 with its shadow" % [step, NODE_SEEDS, lamps, dark_rooms])
	return failures

## The lighter: an item of lighter.gd; its key turns the flame in the hand on and off and keeps the lighter; the flame is a small warm light
## all around, with no battery; hidden it gives no light; R puts it out; a second lighter is not taken.
func test_lighter(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var inventory: Node = level.inventory
	var flame := player.get_node_or_null("Head/Camera3D/Flame") as OmniLight3D
	var lighter := load("res://steps/%s/items/lighter.tres" % step) as Resource
	_expect(failures, flame != null and level.flame == flame and (flame.get_script() as Script).resource_path == "res://steps/%s/flame.gd" % step, "the camera has no Flame with flame.gd, or the level keeps another")
	_expect(failures, lighter != null and (lighter.get_script() as Script).resource_path == "res://steps/%s/lighter.gd" % step and lighter.unique, "items/lighter.tres is not a unique item of lighter.gd")
	if flame == null or lighter == null:
		await _unload(main)
		return failures
	_expect(failures, not flame.visible and not flame.on and flame.omni_range <= 5.0 and flame.shadow_enabled and (flame.light_cull_mask & 4) == 0, "the flame at the start: visible %s, on %s, range %.1f" % [flame.visible, flame.on, flame.omni_range])
	_expect(failures, flame.find_children("*", "MeshInstance3D", true, false).all(func(mesh: MeshInstance3D) -> bool: return mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF), "a mesh of the lighter in the hand casts a shadow: its own light sits inside it")
	_fast_forward(true)
	await _clear_containers(level)
	_expect(failures, inventory.add(lighter) and not inventory.add(lighter), "a second lighter was taken by add()")
	await _action("slot_1")
	await _ticks(2)
	_expect(failures, flame.on and flame.visible and inventory.slots[0] == lighter, "key 1: on %s, visible %s, slot 1 %s" % [flame.on, flame.visible, inventory.slots[0]])
	await _ticks(600)
	_expect(failures, flame.on and flame.visible, "after 10 s the flame is out: the lighter needs no battery")
	player.hiding = true
	await _ticks(2)
	_expect(failures, flame.on and not flame.visible, "hiding: on %s, visible %s; no light expected" % [flame.on, flame.visible])
	player.hiding = false
	await _ticks(2)
	await _action("slot_1")
	await _ticks(2)
	_expect(failures, not flame.on and not flame.visible and inventory.slots[0] == lighter, "key 1 again: on %s, visible %s, slot 1 %s" % [flame.on, flame.visible, inventory.slots[0]])
	await _action("slot_1")
	await _ticks(2)
	await _action("regenerate")
	await _ticks(2)
	_expect(failures, not flame.on and not flame.visible, "after R the flame is on")
	_note("%s: the flame is an OmniLight3D of range %.1f m and energy %.1f in the hand; on for 10 s with no drain, out while hiding, kept in its slot, out after R" % [step, flame.omni_range, flame.light_energy])
	_fast_forward(false)
	await _unload(main)
	return failures

## A level of the finished step with the player in the middle of room 0, looking along the room, and the Snapper told the room is dark.
func _snapper_level(chain_seed: int) -> Node:
	var main := await _load_step(SNAPPER_STEP, true, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
	var level: Node3D = main.get_node("Level")
	var room: Node3D = level.rooms[0]
	var inside := room.get_node("Inside/CollisionShape3D") as Node3D
	level.player.global_position = Vector3(inside.global_position.x, room.global_position.y + 0.05, inside.global_position.z)
	level.player.velocity = Vector3.ZERO
	room.call("set_lights", false)
	level.snapper.enter_room(chain_seed, 0, true)
	await _ticks(2)
	return main

## Turns the player's view (yaw only, as a mouse would) to the point.
func _turn_to(player: CharacterBody3D, point: Vector3) -> void:
	var to := point - player.global_position
	player.rotation.y = atan2(-to.x, -to.z)

## The Snapper comes behind the player at eye level, the view shakes; looked at in time it backs off and bites nothing; not looked at it bites
## once for 35 after LOOK_TIME; hiding sends it away; at 35 health its bite kills and the cause is The Snapper.
func test_the_snapper() -> Array[String]:
	var failures: Array[String] = []
	var main := await _snapper_level(QUIET_SEED)
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var snapper: Node3D = level.snapper
	var health: Node = level.health
	var eyes := player.get_node("Head/Camera3D") as Camera3D
	var consts: Dictionary = (snapper.get_script() as GDScript).get_script_constant_map()
	var look_ticks := int(round(consts["LOOK_TIME"] * 60.0))
	snapper.set_physics_process(false) # no check of its own while the test brings it
	# It comes: behind, at eye level, at DISTANCE; the view shakes.
	snapper.call("_come")
	await _ticks(1)
	var to_it: Vector3 = eyes.global_position.direction_to(snapper.global_position)
	var behind := (-eyes.global_basis.z).dot(to_it)
	_expect(failures, snapper.waiting and snapper.visible and behind < -0.5 and absf(snapper.global_position.y - eyes.global_position.y) < 0.01 and absf(eyes.global_position.distance_to(snapper.global_position) - consts["DISTANCE"]) < 0.01, "it came: waiting %s, visible %s, forward dot %.2f, height off by %.3f m, %.2f m away" % [snapper.waiting, snapper.visible, behind, snapper.global_position.y - eyes.global_position.y, eyes.global_position.distance_to(snapper.global_position)])
	var shaken := {"most": 0.0}
	for i in 30:
		await _ticks(1)
		shaken["most"] = maxf(shaken["most"], absf(eyes.h_offset))
	_expect(failures, shaken["most"] > 0.01 and eyes.h_offset == 0.0, "the view shook %.3f m and ended at %.3f" % [shaken["most"], eyes.h_offset])
	# Not looked at: one bite after LOOK_TIME.
	var bite_ticks := {"count": 0, "at": -1}
	snapper.set_physics_process(true)
	snapper.until_check = 1000.0
	snapper.call("_come")
	var came := Engine.get_physics_frames()
	await _drive(func() -> bool:
		if health.health < 100 and bite_ticks["at"] < 0:
			bite_ticks["at"] = Engine.get_physics_frames() - came
		return Engine.get_physics_frames() - came > look_ticks + 30)
	_expect(failures, health.health == 100 - consts["DAMAGE"] and absi(bite_ticks["at"] - look_ticks) <= 2 and not snapper.waiting and not snapper.visible, "not looked at: health %d, bit after %d ticks (LOOK_TIME %d), waiting %s, visible %s" % [health.health, bite_ticks["at"], look_ticks, snapper.waiting, snapper.visible])
	# Looked at off by more than LOOK_ANGLE: still not seen. Looked at in time: it backs off, no bite.
	health.reset()
	snapper.call("_come")
	await _ticks(1)
	_turn_to(player, snapper.global_position)
	player.rotation.y += deg_to_rad(consts["LOOK_ANGLE"] + 10.0)
	await _ticks(10)
	_expect(failures, snapper.waiting, "%.0f degrees off it counted as seen" % (consts["LOOK_ANGLE"] + 10.0))
	_turn_to(player, snapper.global_position)
	await _ticks(2)
	_expect(failures, not snapper.waiting, "faced straight on it still waits")
	await _ticks(look_ticks + 30)
	_expect(failures, health.health == 100 and not snapper.visible, "looked at in time: health %d, visible %s" % [health.health, snapper.visible])
	# Through a wall it is not seen: the wall ahead, the Snapper behind it.
	snapper.call("_come")
	snapper.offset = -eyes.global_basis.z * 30.0
	await _ticks(1)
	_expect(failures, snapper.waiting and not snapper.call("_seen"), "straight ahead behind the wall of the room (30 m off) it counted as seen")
	snapper.call("go_away")
	# Hiding sends it away.
	snapper.call("_come")
	await _ticks(1)
	player.hiding = true
	await _ticks(2)
	_expect(failures, not snapper.waiting and not snapper.visible, "hiding: waiting %s, visible %s" % [snapper.waiting, snapper.visible])
	player.hiding = false
	# At 35 health the bite kills.
	health.reset()
	health.hurt(100 - consts["DAMAGE"], "Test")
	snapper.call("_come")
	await _ticks(look_ticks + 10)
	_expect(failures, level.state == STATE_DEAD and level.death_cause == "The Snapper", "at %d health: state %d, cause '%s'" % [consts["DAMAGE"], level.state, level.death_cause])
	_note("it comes %.1f m behind the eyes at eye level, the view shakes %.0f mm; not looked at it bites %d after %d ticks (%.1f s); %.0f degrees off is not looking at it, straight on is; a wall in between hides it; hiding sends it away" % [consts["DISTANCE"], shaken["most"] * 1000.0, consts["DAMAGE"], bite_ticks["at"], consts["LOOK_TIME"], consts["LOOK_ANGLE"] + 10.0])
	await _unload(main)
	return failures

## The checks: every CHECK_TIME in a dark room one random number of the room's own stream; below CHANCE in the dark it comes, below LIGHT_CHANCE with
## a light on; a lit room checks nothing. The test replays the stream of the seed and predicts every coming: the same seed brings it at the same checks.
func test_the_snapper_chances() -> Array[String]:
	var failures: Array[String] = []
	var main := await _snapper_level(QUIET_SEED)
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var snapper: Node3D = level.snapper
	var consts: Dictionary = (snapper.get_script() as GDScript).get_script_constant_map()
	var seeds := load("res://steps/%s/seeds.gd" % SNAPPER_STEP) as GDScript
	var check_ticks := int(round(consts["CHECK_TIME"] * 60.0))
	var checks := 20
	var lines: Array[String] = []
	_fast_forward(true)
	for phase in 3: # 0 dark, 1 dark with the lighter on, 2 lit
		level.flame.on = phase == 1
		snapper.enter_room(QUIET_SEED, phase, phase < 2)
		var replay := RandomNumberGenerator.new()
		replay.seed = seeds.call("child", QUIET_SEED, "snapper", phase)
		var predicted := 0
		if phase < 2:
			for check in checks:
				if replay.randf() < (consts["LIGHT_CHANCE"] if phase == 1 else consts["CHANCE"]):
					predicted += 1
					replay.randf_range(-0.6, 0.6) # the side it comes on
		var state := {"came": 0, "ticks": 0, "was": false}
		await _drive(func() -> bool:
			state["ticks"] += 1
			if snapper.waiting and not state["was"]:
				state["came"] += 1
			state["was"] = snapper.waiting
			if snapper.waiting: # answer it like a player: turn to it
				_turn_to(player, snapper.global_position)
			return state["ticks"] >= checks * check_ticks + floori(check_ticks / 2.0))
		_expect(failures, state["came"] == predicted and _health_full(level), "%s: it came %d times in %d checks, the stream predicts %d" % [["dark", "lighter on", "lit"][phase], state["came"], checks, predicted])
		lines.append("%s %d of %d" % [["dark", "lighter on", "lit"][phase], state["came"], checks])
	# The share over many streams: what CHANCE and LIGHT_CHANCE mean for a player.
	var dark_hits := 0
	var light_hits := 0
	for room in 5000:
		var rng := RandomNumberGenerator.new()
		rng.seed = seeds.call("child", QUIET_SEED, "snapper", room)
		dark_hits += 1 if rng.randf() < consts["CHANCE"] else 0
		light_hits += 1 if rng.randf() < consts["LIGHT_CHANCE"] else 0
	_note("seed %d, one random number every %.0f s, it came: %s, each as the replayed stream predicted; over 5000 rooms %.1f %% of the checks bring it in the dark, %.1f %% with a light" % [QUIET_SEED, consts["CHECK_TIME"], ", ".join(lines), dark_hits / 50.0, light_hits / 50.0])
	_fast_forward(false)
	await _unload(main)
	return failures

func _health_full(level: Node3D) -> bool:
	return level.health.health == 100

#endregion

#region Tutorial 15: paintings, hooks and the gallery

const SHAPE_FILES: Array[String] = ["wide", "tall", "square", "round"] ## The paintings in the order of Painting.Shape.
const OUTLINE_NAMES: Array[String] = ["Wide", "Tall", "Square", "Round"] ## The outlines of a hook, in the same order.
const HOOK_HEIGHT := 1.55 ## Metres. Where a hook spot of the long room sits on the wall.

func _painting(step: String, shape: int) -> Node3D:
	return (load("res://steps/%s/paintings/%s.tscn" % [step, SHAPE_FILES[shape]]) as PackedScene).instantiate() as Node3D

## A hook of a step on a wall `gap` m in front of the player (the player looks along -z), facing the player, or behind the player,
## facing it too, with a painting of `shape` on it (-1: none). The player stands in its Reach.
func _hook_at(level: Node3D, step: String, shape: int, behind := false, gap := 1.1) -> Area3D:
	var hook := (load("res://steps/%s/hook.tscn" % step) as PackedScene).instantiate() as Area3D
	var at := (level.player as Node3D).global_position
	(level.rooms[level.current] as Node3D).add_child(hook)
	if behind:
		hook.global_transform = Transform3D(Basis.IDENTITY, Vector3(at.x, HOOK_HEIGHT, at.z + gap))
	else:
		hook.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3(at.x, HOOK_HEIGHT, at.z - gap))
	if shape >= 0:
		hook.call("hang", _painting(step, shape))
	return hook

## Whether a plan's room is a gallery in a step: step 3's plan says it, in step 2 every open long room is one, step 1 has none.
func _is_gallery(step: String, plan: Object) -> bool:
	if plan.get("gallery") != null:
		return plan.gallery
	return PUZZLE_STEPS.has(step) and plan.type == Chain.Type.LONG and not plan.locked

## The gallery node of a room, or null.
func _gallery_of(room: Node3D) -> Node3D:
	for child in room.get_children():
		if child.get_script() != null and (child.get_script() as Script).resource_path.ends_with("/gallery.gd"):
			return child as Node3D
	return null

## The hooks of a room in the order the level made them.
func _hooks_of(room: Node3D) -> Array[Area3D]:
	var hooks: Array[Area3D] = []
	for child in room.find_children("*", "Area3D", true, false):
		if child.get_script() != null and (child.get_script() as Script).resource_path.ends_with("/hook.gd"):
			hooks.append(child as Area3D)
	return hooks

## The scenes: four paintings of painting.gd, each its own shape, meshes only (no body, no light), every mesh with GI Mode Disabled
## because a painting moves; a hook is an Area3D on mask 2 only with one box, a View marker and, from step 2 on, four hidden outlines.
func test_painting_scenes(step: String) -> Array[String]:
	var failures: Array[String] = []
	var sizes: Array[String] = []
	for shape in SHAPE_FILES.size():
		var painting := _painting(step, shape)
		var script := painting.get_script() as Script
		_expect(failures, script != null and script.resource_path == "res://steps/%s/painting.gd" % step and painting.get("shape") == shape, "%s: paintings/%s.tscn is not a painting.gd of shape %d" % [step, SHAPE_FILES[shape], shape])
		_expect(failures, painting.find_children("*", "CollisionObject3D", true, false).is_empty() and painting.find_children("*", "Light3D", true, false).is_empty(), "%s: the %s painting has a body or a light" % [step, SHAPE_FILES[shape]])
		var meshes := painting.find_children("*", "MeshInstance3D", true, false)
		_expect(failures, meshes.size() >= 3, "%s: the %s painting has %d meshes" % [step, SHAPE_FILES[shape], meshes.size()])
		for mesh: MeshInstance3D in meshes:
			_expect(failures, mesh.gi_mode == GeometryInstance3D.GI_MODE_DISABLED, "%s: %s/%s moves with the painting but has GI mode %d" % [step, SHAPE_FILES[shape], mesh.name, mesh.gi_mode])
		var box := _visual_bounds(painting)
		sizes.append("%s %.2f x %.2f m" % [SHAPE_FILES[shape], box.size.x, box.size.y])
		painting.free()
	var hook := (load("res://steps/%s/hook.tscn" % step) as PackedScene).instantiate() as Area3D
	var shapes := hook.find_children("*", "CollisionShape3D", false, false)
	_expect(failures, hook.collision_layer == 0 and hook.collision_mask == 2, "%s: the hook has layer %d and mask %d, expected 0 and 2 (the player)" % [step, hook.collision_layer, hook.collision_mask])
	_expect(failures, shapes.size() == 1 and (shapes[0] as CollisionShape3D).shape is BoxShape3D, "%s: the hook has %d collision shapes, expected one box" % [step, shapes.size()])
	_expect(failures, hook.get_node_or_null("View") is Marker3D, "%s: the hook has no View marker" % step)
	var outlines := hook.get_node_or_null("Outlines")
	if PUZZLE_STEPS.has(step):
		var names: Array[String] = []
		var hidden := true
		if outlines != null:
			for child: Node3D in outlines.get_children():
				names.append(String(child.name))
				hidden = hidden and not child.visible
		_expect(failures, names == OUTLINE_NAMES and hidden, "%s: the hook's outlines are %s (hidden %s), expected %s, all hidden in the scene" % [step, names, hidden, OUTLINE_NAMES])
		hook.set("outline", 1)
		root.add_child(hook)
		var shown: Array[String] = []
		for child: Node3D in outlines.get_children():
			if child.visible:
				shown.append(String(child.name))
		_expect(failures, shown == ["Tall"], "%s: a hook with the tall outline shows %s" % [step, shown])
		root.remove_child(hook)
	else:
		_expect(failures, outlines == null, "%s: the hook has outlines already" % step)
	var reach_size := "(none)"
	if shapes.size() == 1:
		reach_size = str(((shapes[0] as CollisionShape3D).shape as BoxShape3D).size)
	hook.free()
	_note("%s: the paintings measure %s; the hook's Reach is a box of %s" % [step, ", ".join(sizes), reach_size])
	return failures

## F at a hook: with empty hands it takes the painting down, with a painting in the hands it hangs it on an empty hook or swaps it with
## the one there; the hook the player faces is the one used; a painting is never an item of the inventory; dead, F does nothing; R takes
## the painting out of the hands. From step 2 on a hook that is fixed (its gallery is solved) ignores F.
func test_carry_and_hang(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main := await _load_step(step, true, {"goal_room": GOAL_ROOM, "chain_seed": QUIET_SEED})
	var level: Node3D = main.get_node("Level")
	var player: CharacterBody3D = level.player
	var hands: Node = player.get_node("Hands")
	var inventory: Node = level.inventory
	var grip := player.get_node("Head/Camera3D/Grip") as Node3D
	await _clear_containers(level)
	for old: Area3D in _hooks_of(level.rooms[level.current]):
		old.queue_free()
	hands.near.clear()
	var ahead := _hook_at(level, step, 1)
	var behind := _hook_at(level, step, 3, true)
	var tall: Node3D = ahead.get("painting")
	var round_one: Node3D = behind.get("painting")
	await _ticks(5)
	_expect(failures, hands.near.size() == 2 and hands.near.has(ahead) and hands.near.has(behind), "two hooks in reach: near holds %d" % hands.near.size())
	var slots_before: Array = inventory.slots.duplicate()
	await _action("search")
	_expect(failures, hands.held == tall and ahead.get("painting") == null and tall.get_parent() == grip and behind.get("painting") == round_one, "facing the tall painting, F: the hands hold %s, the hook ahead %s, the hook behind %s" % [hands.held, ahead.get("painting"), behind.get("painting")])
	_expect(failures, inventory.slots == slots_before and inventory.coins == 0, "the painting went into the inventory: %s" % [inventory.slots])
	# godot-16 review point 2: the painting in the hands throws no shadow (a lone grey block on the wall and the floor beside the view), and a painting on the wall none either
	var casting: Array[String] = []
	for scene: PackedScene in level.get_script().get_script_constant_map()["PAINTINGS"]:
		var shown := scene.instantiate() as Node3D
		for mesh: MeshInstance3D in shown.find_children("*", "MeshInstance3D", true, false):
			if mesh.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				casting.append("%s/%s" % [shown.name, mesh.name])
		shown.free()
	_expect(failures, casting.is_empty(), "painting meshes cast a shadow: %s" % [casting])
	await _action("search")
	_expect(failures, hands.held == null and ahead.get("painting") == tall and tall.get_parent() == ahead.get_node("View"), "F at the empty hook with the tall painting in the hands: the hands hold %s, the hook %s" % [hands.held, ahead.get("painting")])
	await _action("search")
	player.rotation.y += PI
	await _ticks(3)
	await _action("search")
	_expect(failures, hands.held == round_one and behind.get("painting") == tall and round_one.get_parent() == grip and tall.get_parent() == behind.get_node("View"), "turned to the round painting with the tall one in the hands, F: the hands hold %s, the hook behind %s" % [hands.held, behind.get("painting")])
	_expect(failures, tall.transform.is_equal_approx(Transform3D.IDENTITY) and round_one.transform.is_equal_approx(Transform3D.IDENTITY), "a painting does not sit exactly on its marker: %s, %s" % [tall.transform, round_one.transform])
	var presses := 4
	if PUZZLE_STEPS.has(step):
		behind.set("fixed", true)
		await _action("search")
		presses += 1
		_expect(failures, hands.held == round_one and behind.get("painting") == tall, "F at a fixed hook swapped the paintings")
		behind.set("fixed", false)
	level.health.hurt(1000, "Test")
	await _ticks(3)
	await _action("search")
	_expect(failures, level.state == STATE_DEAD and hands.held == round_one and behind.get("painting") == tall, "dead, F changed the paintings (state %d)" % level.state)
	await _action("regenerate")
	await _ticks(3)
	_expect(failures, hands.held == null and not is_instance_valid(round_one) and hands.near.is_empty(), "R left %s in the hands and %d hooks near" % [hands.held, hands.near.size()])
	_note("%s: %d presses of F: take the faced painting, hang it on its empty hook, take it again, turn and swap it with the round one%s; the inventory stays empty; dead, F does nothing; R empties the hands" % [step, presses, ", F at a fixed hook does nothing" if PUZZLE_STEPS.has(step) else ""])
	await _unload(main)
	return failures

## The level makes a gallery where the plan has one (step 2: every open long room, the hooks on spots 0 to 3, the outlines of
## level.gd's OUTLINES; step 3: the plan's hooks, outlines and paintings), with a hook on the plan's spot, its outline and its painting,
## and the gallery's door locked; every other room has no hook. Seeds 1-NODE_SEEDS, every door opened.
func test_levels_make_the_planned_galleries(step: String) -> Array[String]:
	var failures: Array[String] = []
	var galleries := 0
	var rooms := 0
	var outlines_const: Array = (load("res://steps/%s/level.gd" % step) as GDScript).get_script_constant_map().get("OUTLINES", [])
	for chain_seed in range(1, NODE_SEEDS + 1):
		var main := await _load_step(step, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
		var level: Node3D = main.get_node("Level")
		_open_every_door(level)
		for index: int in level.rooms:
			var room := level.rooms[index] as Node3D
			var plan: Object = level.chain.plans[index]
			var hooks := _hooks_of(room)
			var gallery := _gallery_of(room)
			rooms += 1
			if HANG_STEPS.has(step) and not PUZZLE_STEPS.has(step):
				var open_long: bool = plan.type == Chain.Type.LONG and not plan.locked
				_expect(failures, hooks.size() == (4 if open_long else 0) and gallery == null, "seed %d room %d: %d hooks and a gallery %s" % [chain_seed, index, hooks.size(), gallery])
				for i in hooks.size():
					_expect(failures, hooks[i].transform == room.get("hook_spots")[i].transform and hooks[i].get("painting").get("shape") == i, "seed %d room %d hook %d: not on spot %d with painting %d" % [chain_seed, index, i, i, i])
				galleries += 1 if open_long else 0
				continue
			if not _is_gallery(step, plan):
				_expect(failures, hooks.is_empty() and gallery == null, "seed %d room %d: no gallery planned, %d hooks made" % [chain_seed, index, hooks.size()])
				continue
			galleries += 1
			var listed: Array = []
			if gallery != null:
				listed = gallery.get("hooks")
			_expect(failures, gallery != null and hooks.size() == 4 and listed.size() == 4 and range(4).all(func(i: int) -> bool: return listed[i] == hooks[i]), "seed %d room %d: a gallery with %d hooks" % [chain_seed, index, hooks.size()])
			_expect(failures, room.get("door").locked, "seed %d room %d: the gallery's door is not locked" % [chain_seed, index])
			for i in hooks.size():
				var spot: int = plan.hooks[i] if plan.get("gallery") != null else i
				var outline: int = plan.outlines[i] if plan.get("gallery") != null else outlines_const[i]
				var shape: int = plan.paintings[i] if plan.get("gallery") != null else i
				_expect(failures, hooks[i].transform == room.get("hook_spots")[spot].transform and hooks[i].get("outline") == outline and hooks[i].get("painting").get("shape") == shape and not hooks[i].call("is_right"), "seed %d room %d hook %d: expected spot %d, outline %d, painting %d" % [chain_seed, index, i, spot, outline, shape])
		await _unload(main)
		if failures.size() > 8:
			break
	_note("%s, seeds 1-%d to goal room %d: %d rooms, %d of them %s, each as planned" % [step, NODE_SEEDS, GOAL_ROOM, rooms, galleries, "galleries with a locked door" if PUZZLE_STEPS.has(step) else "open long rooms with four paintings on hooks 0 to 3"])
	return failures

## A gallery's door opens for the paintings only: a key and a lockpick do not open it (both stay, no "find the key"), each hang that
## leaves a painting wrong keeps it locked, the hang that puts the last painting right solves it once, clicks the lock, unlocks the
## door and fixes every hook.
func test_the_gallery_opens_the_door(step: String) -> Array[String]:
	var failures: Array[String] = []
	var main: Node = null
	var level: Node3D = null
	var room: Node3D = null
	var room_index := -1
	var found_seed := 0
	for chain_seed in range(1, 40):
		main = await _load_step(step, false, {"goal_room": GOAL_ROOM, "chain_seed": chain_seed})
		level = main.get_node("Level")
		_open_every_door(level)
		for index: int in level.rooms:
			if _gallery_of(level.rooms[index]) != null and room == null:
				room = level.rooms[index]
				room_index = index
				found_seed = chain_seed
		if room != null:
			break
		await _unload(main)
	_expect(failures, room != null, "no gallery in seeds 1-39")
	if room == null:
		return failures
	var gallery := _gallery_of(room)
	var door: Node3D = room.get("door")
	var lockpick := load("res://steps/%s/items/lockpick.tres" % step) as Resource
	var blocked := {"count": 0}
	var solved := {"count": 0}
	level.door_blocked.connect(func() -> void: blocked["count"] += 1)
	gallery.connect("solved", func() -> void: solved["count"] += 1)
	level.keys = 1
	level.inventory.add(lockpick)
	door.emit_signal("unlock_requested")
	_expect(failures, door.locked and level.keys == 1 and level.inventory.slots[0] == lockpick and blocked["count"] == 0, "a key and a lockpick at the gallery's door: %s, %d keys, slot 1 %s, blocked %d times" % ["locked" if door.locked else "open", level.keys, level.inventory.slots[0], blocked["count"]])
	# Hang as a player does: take a wrong painting, hang it in its outline, carry the one that hung there.
	var holder := Node3D.new()
	root.add_child(holder)
	var in_hand: Node3D = null
	var hangs := 0
	while not gallery.get("is_solved") and hangs < 8:
		var target: Area3D
		for hook: Area3D in gallery.get("hooks"):
			if (in_hand == null and not hook.call("is_right")) or (in_hand != null and hook.get("outline") == in_hand.get("shape")):
				target = hook
				break
		var from_wall: Node3D = target.get("painting")
		target.call("hang", in_hand)
		in_hand = from_wall
		if in_hand != null:
			in_hand.call("move_to", holder)
		hangs += 1
		if not gallery.get("is_solved"):
			_expect(failures, door.locked and solved["count"] == 0, "hang %d left a painting wrong but the door is open" % hangs)
	_expect(failures, gallery.get("is_solved") and solved["count"] == 1 and not door.locked and (door.get("lock_sound") as AudioStreamPlayer3D).playing, "solved %s (%d times), the door %s, the lock sound playing %s" % [gallery.get("is_solved"), solved["count"], "locked" if door.locked else "open", (door.get("lock_sound") as AudioStreamPlayer3D).playing])
	_expect(failures, (gallery.get("hooks") as Array).all(func(hook: Area3D) -> bool: return hook.get("fixed") and hook.call("is_right")), "not every hook is right and fixed")
	_expect(failures, level.keys == 1 and level.inventory.slots[0] == lockpick, "solving took the key or the lockpick")
	_note("%s: the first gallery of seed %d (room %d): the key and the lockpick stay, the door stays locked through %d hangs and opens on the last one, the lock clicks once, the four hooks are fixed" % [step, found_seed, room_index, hangs - 1])
	holder.free()
	await _unload(main)
	return failures

## Step 3: the gallery is the plan's, on its own stream of the seed. Seeds 1-GALLERY_SEEDS (lock chance 0.4, goal room GOAL_ROOM): a gallery
## only in an open long room, about half of them; four different hook spots of the six; every outline
## once, every painting once, none in its own outline; the same seed plans the same gallery.
func test_the_gallery_is_seeded() -> Array[String]:
	var failures: Array[String] = []
	var chain_script := _chain_script(SEEDED_STEP)
	var spot_count: int = 6
	var open_long := 0
	var galleries := 0
	var spot_use := [0, 0, 0, 0, 0, 0]
	var cycles := {}
	for chain_seed in range(1, GALLERY_SEEDS + 1):
		if chain_seed % 50 == 0:
			await process_frame
		var plans: Array = _plans_to_goal(chain_script, chain_seed, GOAL_ROOM).plans
		var again: Array = _plans_to_goal(chain_script, chain_seed, GOAL_ROOM).plans
		for plan: Object in plans:
			var candidate: bool = plan.type == Chain.Type.LONG and not plan.locked
			open_long += 1 if candidate else 0
			var twin: Object = again[plan.index]
			_expect(failures, twin.gallery == plan.gallery and twin.hooks == plan.hooks and twin.outlines == plan.outlines and twin.paintings == plan.paintings, "seed %d room %d: the same seed planned another gallery" % [chain_seed, plan.index])
			if not plan.gallery:
				continue
			galleries += 1
			_expect(failures, candidate, "seed %d room %d: a gallery in a %s room (locked %s, %d rooms)" % [chain_seed, plan.index, Chain.Type.find_key(plan.type), plan.locked, plans.size()])
			var spots: Array = plan.hooks.duplicate()
			spots.sort()
			var all_different := spots.size() == 4
			for i in range(1, spots.size()):
				all_different = all_different and spots[i] != spots[i - 1]
			_expect(failures, all_different and spots[0] >= 0 and spots[-1] < spot_count, "seed %d room %d: hook spots %s" % [chain_seed, plan.index, plan.hooks])
			for spot: int in plan.hooks:
				spot_use[spot] += 1
			var outlines: Array = plan.outlines.duplicate()
			var paintings: Array = plan.paintings.duplicate()
			outlines.sort()
			paintings.sort()
			_expect(failures, outlines == [0, 1, 2, 3] and paintings == [0, 1, 2, 3], "seed %d room %d: outlines %s, paintings %s" % [chain_seed, plan.index, plan.outlines, plan.paintings])
			for i in 4:
				_expect(failures, plan.paintings[i] != plan.outlines[i], "seed %d room %d: the painting on hook %d starts in its own outline" % [chain_seed, plan.index, i])
			var shift: int = plan.outlines.find(plan.paintings[0])
			cycles[shift] = cycles.get(shift, 0) + 1
			if failures.size() > 8:
				return failures
	var share := float(galleries) / maxi(open_long, 1)
	_expect(failures, share > 0.45 and share < 0.55, "%d galleries in %d open long rooms (%.1f %%), expected about half" % [galleries, open_long, share * 100.0])
	for spot in spot_count:
		var use := float(spot_use[spot]) / maxi(galleries, 1)
		_expect(failures, absf(use - 4.0 / 6.0) < 0.05, "hook spot %d is used by %.1f %% of the galleries, expected about 67 %%" % [spot, use * 100.0])
	_note("seeds 1-%d to goal room %d: %d open long rooms, %d of them galleries (%.1f %%); each hook spot used by %s of the galleries; shifts of the paintings against the outlines %s; none starts solved" % [GALLERY_SEEDS, GOAL_ROOM, open_long, galleries, share * 100.0, spot_use.map(func(n: int) -> String: return "%.0f %%" % (100.0 * n / maxi(galleries, 1))), cycles])
	return failures

## No hook's Reach overlaps a prop's Area3D (a container's or a hiding place's Reach, a hazard's box), at any hook spot and any prop
## spot of the long room, and no prop stands in front of a hook where its painting hangs: F at a hook never also opens a container,
## and no painting hangs behind furniture.
func test_hooks_clear_of_props(step: String) -> Array[String]:
	var failures: Array[String] = []
	var room := (load("res://steps/%s/room_long.tscn" % step) as PackedScene).instantiate() as Node3D
	var hook := (load("res://steps/%s/hook.tscn" % step) as PackedScene).instantiate() as Area3D
	var reach_shape := hook.find_children("*", "CollisionShape3D", false, false)[0] as CollisionShape3D
	var reach_box := reach_shape.transform * AABB(-(reach_shape.shape as BoxShape3D).size / 2.0, (reach_shape.shape as BoxShape3D).size)
	var picture := AABB(Vector3(-0.55, -0.55, -0.35), Vector3(1.1, 1.1, 0.35)) ## Room for the largest painting and its frame, in front of the wall.
	var hook_spots := room.get_node("HookSpots").get_children()
	var prop_spots := room.get_node("PropSpots").get_children()
	var scenes: Array = _prop_sets(step)[Chain.Type.LONG].scenes
	var pairs := 0
	for prop_scene: PackedScene in scenes:
		var prop := prop_scene.instantiate() as Node3D
		var areas: Array[AABB] = []
		var area_nodes := prop.find_children("*", "Area3D", true, false)
		if prop is Area3D:
			area_nodes.append(prop)
		for area: Area3D in area_nodes:
			for shape: CollisionShape3D in area.find_children("*", "CollisionShape3D", false, false):
				if shape.shape is BoxShape3D:
					var size := (shape.shape as BoxShape3D).size
					areas.append(_relative_transform(prop, shape) * AABB(-size / 2.0, size))
		var body := _visual_bounds(prop)
		for prop_spot: Marker3D in prop_spots:
			for hook_spot: Marker3D in hook_spots:
				pairs += 1
				var hook_reach := hook_spot.transform * reach_box
				var hook_picture := hook_spot.transform * picture
				for area in areas:
					_expect(failures, not hook_reach.intersects(prop_spot.transform * area), "%s: the Reach of a hook on %s overlaps an area of %s on %s" % [step, hook_spot.name, prop_scene.resource_path.get_file(), prop_spot.name])
				_expect(failures, not hook_picture.intersects(prop_spot.transform * body), "%s: %s on %s stands in front of the painting on %s" % [step, prop_scene.resource_path.get_file(), prop_spot.name, hook_spot.name])
		prop.free()
	_note("%s: %d props of the long room's set on %d prop spots against %d hook spots (%d pairs): no area overlaps a hook's Reach, no prop stands in front of a painting" % [step, scenes.size(), prop_spots.size(), hook_spots.size(), pairs])
	hook.free()
	room.free()
	return failures

#endregion

#region Harness

func _run(test_name: String, test: Callable) -> void:
	if not _selected(test_name):
		return
	await process_frame # the engine empties its message queue between tests: the chain tests build thousands of room scenes
	_notes.clear()
	_skipped_whole = false
	var failures: Array[String] = await test.call()
	_report(test_name, failures)

## `--only=a,b` runs the tests whose name contains a or b.
func _selected(test_name: String) -> bool:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--only="):
			return Array(argument.trim_prefix("--only=").split(",")).any(func(text: String) -> bool: return test_name.contains(text))
	return true

func _report(test_name: String, failures: Array[String]) -> void:
	var script_errors := _script_errors.count - _script_errors_reported
	_script_errors_reported = _script_errors.count
	if script_errors > 0: # the test stopped at the failing line and the engine returned an empty array, which would read as a pass
		failures.insert(0, "the test stopped with a script error: see the log")
	if failures.is_empty() and _skipped_whole:
		return
	if failures.is_empty():
		_passed += 1
		print("PASS  ", test_name)
		for note in _notes:
			print("        ", note)
		return
	_failed += 1
	print("FAIL  ", test_name)
	for message: String in failures.slice(0, 8):
		print("        ", message)
	if failures.size() > 8:
		print("        ... and %d more" % (failures.size() - 8))
	for note in _notes:
		print("        (measured) ", note)

## whole: the test stops here, so it is neither a pass nor a fail; false: the rest of the test ran and passes.
func _skip(test_name: String, reason: String, whole := true) -> void:
	_skipped += 1
	_skipped_whole = _skipped_whole or whole
	print("SKIP  ", test_name)
	print("        ", reason)

func _expect(failures: Array[String], condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

## A figure the running test measured: printed under its PASS line, for the plan's "Measured" and the voice.
func _note(text: String) -> void:
	_notes.append(text)

## Instances a step's main scene. By default it waits until the CSG shapes have built their collision.
## props are set on the Level before it enters the tree (goal_room, seed_text, lock_chance ...; "chain_seed" is the
## text of the seed's digits). "settings_path" is the file of the settings box.
## Every level gets a fresh temporary save file unless props bring one, and so does the settings box.
func _load_step(step: String, settle := true, props := {}) -> Node:
	var scene: PackedScene = load("res://steps/%s/main.tscn" % step)
	var main := scene.instantiate()
	var level := main.get_node("Level")
	if not props.has("save_path"):
		level.set("save_path", _fresh_save_path())
	for key: String in props:
		if key == "settings_path":
			continue
		if key == "chain_seed":
			level.set("seed_text", str(props[key]))
		else:
			level.set(key, props[key])
	var menu := main.get_node_or_null("HUD/Settings")
	if menu != null: # the settings box reads and writes a file of its own
		menu.set("save_path", props.get("settings_path", _fresh_settings_path()))
	root.add_child(main)
	if settle:
		await _wait_physics(10)
	return main

func _unload(main: Node) -> void:
	for action: String in ["move_forward", "move_back", "move_left", "move_right", "look_left", "look_right", "look_up", "look_down", "jump", "walk"]:
		Input.action_release(action)
	for sound: Node in main.find_children("*", "AudioStreamPlayer", true, false) + main.find_children("*", "AudioStreamPlayer3D", true, false):
		sound.call("stop") # a sound that still plays when its player is freed is reported as leaked at exit (Godot issue 76745)
	root.remove_child(main)
	main.free()
	await process_frame

## A path in the temporary test folder that no file exists at.
func _fresh_save_path() -> String:
	_save_counter += 1
	DirAccess.make_dir_recursive_absolute(_save_dir)
	return _save_dir.path_join("best_times_%d.json" % _save_counter)

func _fresh_settings_path() -> String:
	_save_counter += 1
	DirAccess.make_dir_recursive_absolute(_save_dir)
	return _save_dir.path_join("settings_%d.json" % _save_counter)

func _wipe_save_dir() -> void:
	if not DirAccess.dir_exists_absolute(_save_dir):
		return
	for file in DirAccess.get_files_at(_save_dir):
		DirAccess.remove_absolute(_save_dir.path_join(file))
	DirAccess.remove_absolute(_save_dir)

## Runs the simulation faster than real time with the same 1/60 s steps: the engine ticks
## SPEED_UP times as often and hands out SPEED_UP times the delta of each (smaller) tick.
func _fast_forward(on: bool) -> void:
	Engine.physics_ticks_per_second = 60 * (SPEED_UP if on else 1)
	Engine.time_scale = float(SPEED_UP) if on else 1.0

func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame

## Presses an action once, as a key would, and lets it go again.
func _action(action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await process_frame
	Input.action_release(action)

## The names of an action's keyboard keys ("F3"), by physical key.
func _physical_keys(action: StringName) -> Array[String]:
	var keys: Array[String] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			keys.append(OS.get_keycode_string((event as InputEventKey).physical_keycode))
	return keys

#endregion
