extends Node3D

const Hook := preload("hook.gd")

signal solved

var hooks: Array[Hook] = []
var is_solved := false

func add_hook(hook: Hook) -> void:
	add_child(hook)
	hooks.append(hook)
	hook.changed.connect(_check)

func _check() -> void:
	if is_solved:
		return
	for hook in hooks:
		if not hook.is_right():
			return
	is_solved = true
	for hook in hooks:
		hook.fixed = true
	solved.emit()
