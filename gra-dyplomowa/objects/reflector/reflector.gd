@tool
extends Node2D
@export var color = Color(1.0, 1.0, 1.0, 1.0)
@export var side := 0
@export var rotationn := 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Sprite2D.rotation_degrees = rotationn
	$Sprite2D2.rotation_degrees = rotationn
	$PointLight2D.rotation_degrees = rotationn +90 - 180
	$PointLight2D.color = color
	$Sprite2D.modulate = color
	$Sprite2D3.rotation_degrees = 90 *side
