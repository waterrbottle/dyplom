extends Node2D
var cards = 0
var cardscene = load("res://scenes/apps/crashatro/card.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	if cards < 8:
		var inst = cardscene.instantiate()
		inst.number = randi_range(1,10)
		inst.color = randi_range(0,3)
		$CanvasLayer/ColorRect/HBoxContainer.add_child(inst)
		cards += 1
