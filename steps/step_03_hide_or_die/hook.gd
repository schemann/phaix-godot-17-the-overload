extends Area3D

const Painting := preload("painting.gd")

signal changed

@export var outline: Painting.Shape

var painting: Painting
var fixed := false

@onready var view: Marker3D = $View
@onready var outlines: Node3D = $Outlines

func _ready() -> void:
	(outlines.get_child(outline) as Node3D).visible = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	var hands := body.get_node_or_null("Hands")
	if hands != null:
		hands.came_near(self)

func _on_body_exited(body: Node3D) -> void:
	var hands := body.get_node_or_null("Hands")
	if hands != null:
		hands.went_away(self)

func hang(new_painting: Painting) -> void:
	painting = new_painting
	if painting != null:
		painting.move_to(view)
	changed.emit()

func is_right() -> bool:
	return painting != null and painting.shape == outline
