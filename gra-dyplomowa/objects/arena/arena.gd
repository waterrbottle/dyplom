extends Node2D
var stage = 1
var stages = []
var spawn = 0
var won = false
var particle = load("uid://b05exeujms8ns")
@export var wallnode: Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for n in get_children():
		stages.append(n.duplicate())
		n.queue_free()
	for n in stages[stage-1].get_children():

		var i = particle.instantiate()
		i.position = n.global_position
		add_child(i)
	add_child(stages[stage-1])


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	if get_child_count() > 0:
		if get_child(0).get_child_count() == 0:
			
			if stage < stages.size():

				if spawn == 0:
					for n in get_children():
						n.queue_free()
					print("ADDING")
					spawn = 1
					
					stage += 1
					return
			if stage == stages.size():
				if spawn == 0:
					if won == false:
						Global.addwindow({"scene": "uid://8ogs475b2e7p", "name": "arena", "data":{"text": "arena cleared!", "bug": false, "image": "uid://uklwutx6vvuy"}, "loc": null})
						if wallnode != null:
							wallnode.queue_free()
					won = true
					

				
	if spawn == 1:
		if get_child_count() == 0:
			Global.addwindow({"scene": "uid://8ogs475b2e7p", "name": "arena", "data":{"text": "stage" + str(stage-1) + "/" + str(stages.size()) + " cleared", "bug": false, "image": "uid://uklwutx6vvuy"}, "loc": null})
			call_deferred("add_child", stages[stage-1])
			for n in stages[stage-1].get_children():

				var i = particle.instantiate()
				i.position = n.global_position
				add_child(i)

			spawn = 0
			
