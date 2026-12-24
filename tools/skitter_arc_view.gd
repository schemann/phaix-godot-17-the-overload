extends Node3D
## Production only (a take helper like autopilot.gd and look_stills.gd): draws the jump of Skitter into the 3D scene, for the slow-motion
## game take of step 3's `_arc`. It is not part of any step, the voice never names it, and it is OFF by default: no scene and no script of the game creates it, only a
## take or still tool does, by `show_jump` (`test_skitter_arc_view` checks that no step file mentions it).
##
## What it draws, all unlit, no text and no straight line from the start to the target:
##  - (all of them drawn on top of the room, the spider and the player: the start lies inside the drawer and the target inside the player's head)
##  - three spheres about 3 cm across, one colour each: `home` (where the spider sits in the drawer), `bend` (`from.lerp(to, 0.5) + UP * ARC_HEIGHT`, the point the path leans
##    towards and never reaches) and `face` (the target in front of the eyes);
##  - DOTS + 1 = 21 small white dots, the path of `_arc` at t = 0, 0.05 ... 1 (equal steps of t). The dots are not computed again here: the view asks the spider's own `_arc`
##    for each t and reads where it put itself, then puts the spider back, so the dots are the path the spider takes, whatever its code says. The middle dot (t = 0.5) lies
##    half of ARC_HEIGHT below `bend`.
## The view is added to the scene first (`level.add_child(view)`), then `show_jump` makes its nodes once, in world space (`top_level`); they go with the view.

const Skitter := preload("res://steps/step_03_hide_or_die/skitter.gd")

const DOTS := 20 ## Steps of t; the path has DOTS + 1 dots.
const POINT_RADIUS := 0.015 ## The three spheres are 3 cm across.
const DOT_RADIUS := 0.009 ## A dot is 1.8 cm across.
const HOME_COLOR := Color(0.25, 0.95, 0.35)
const BEND_COLOR := Color(1.0, 0.8, 0.1)
const FACE_COLOR := Color(1.0, 0.25, 0.25)
const DOT_COLOR := Color(1.0, 1.0, 1.0)

var home := Vector3.ZERO
var bend := Vector3.ZERO
var face := Vector3.ZERO
var dots: Array[Vector3] = []

func _init() -> void:
	top_level = true

## Builds the view for the jump `skitter.jump(player)` is about to make: the same start (where the spider sits now) and the same target (30 cm in front of the eyes, 10 cm below).
func show_jump(skitter: Node3D, player: Node3D) -> void:
	var eyes := player.get_node("Head/Camera3D") as Node3D
	home = skitter.global_position
	face = eyes.global_position - eyes.global_basis.z * Skitter.FACE_DISTANCE + Vector3.DOWN * 0.1
	bend = home.lerp(face, 0.5) + Vector3.UP * Skitter.ARC_HEIGHT
	dots.clear()
	for i in DOTS + 1:
		skitter.call("_arc", float(i) / DOTS, home, face)
		dots.append(skitter.global_position)
	skitter.global_position = home
	_sphere(home, POINT_RADIUS, HOME_COLOR)
	_sphere(bend, POINT_RADIUS, BEND_COLOR)
	_sphere(face, POINT_RADIUS, FACE_COLOR)
	for point in dots:
		_sphere(point, DOT_RADIUS, DOT_COLOR)

## The height of the middle dot (t = 0.5) below `bend`, in metres.
func middle_below_bend() -> float:
	return bend.y - dots[roundi(DOTS * 0.5)].y

func _sphere(at: Vector3, radius: float, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.no_depth_test = true # the markers stand on top: the start sits inside the drawer and the target inside the player's head, and both stay visible
	if radius == POINT_RADIUS:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA # drawn after the dots: a dot at the start or the target never covers its sphere
		material.render_priority = 1
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.global_position = at
