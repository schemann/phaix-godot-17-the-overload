extends Node3D

const CameraFeel := preload("camera_feel.gd")
const Health := preload("health.gd")
const Player := preload("player.gd")

const DAMAGE := 10
const JUMP_TIME := 0.35
const BITE_TIME := 0.15
const RETURN_TIME := 0.5
const ARC_HEIGHT := 0.4
const FACE_DISTANCE := 0.3

func jump(player: Player) -> void:
	var health := player.get_node("Health") as Health
	var eyes := player.get_node("Head/Camera3D") as CameraFeel
	var home := global_position
	var face := eyes.global_position - eyes.global_basis.z * FACE_DISTANCE + Vector3.DOWN * 0.1
	look_at(face)
	var tween := create_tween()
	tween.tween_method(_arc.bind(home, face), 0.0, 1.0, JUMP_TIME)
	tween.tween_callback(_bite.bind(health, eyes))
	tween.tween_interval(BITE_TIME)
	tween.tween_callback(look_at.bind(home))
	tween.tween_method(_arc.bind(face, home), 0.0, 1.0, RETURN_TIME)

func _arc(t: float, from: Vector3, to: Vector3) -> void:
	var bend := from.lerp(to, 0.5) + Vector3.UP * ARC_HEIGHT
	global_position = from.lerp(bend, t).lerp(bend.lerp(to, t), t)

func _bite(health: Health, eyes: CameraFeel) -> void:
	health.hurt(DAMAGE, "Skitter")
	eyes.kick()
