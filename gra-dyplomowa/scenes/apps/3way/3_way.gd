extends Node2D

var cards = ["-8o","<3", "<3-"]
var turns = 10
var turn = 1
var positions = []
var cardorder = [0,1,2]
var done = false
var guess = null
var uncovered = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for n in %cards.get_children():
		var val = randi_range(0,cards.size()-1)
		n.number = cards[val]
		n.update()
		cards.remove_at(val)
		positions.append(n.position)
	$Timer.start()

func endgame():
	if guess.number == "<3":
		$CanvasLayer/title.text = "you won! you got +5 health"
		Global.playervars["health"] += 5
	else:
		$CanvasLayer/title.text = "wrong card someones blind :(( cry about it. -5 health"
		
		Global.playervars["health"] -= 5
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if done == true:
		for n in %cards.get_children():
			if n.get_node("Button").is_pressed():
				if uncovered == false:
					uncovered = true
					for i in %cards.get_children():
						i.uncover()
					guess = n
					endgame()


func _on_timer_timeout() -> void:
	for n in %cards.get_children():
		
		n.cover()
	$starttimer.start()


func _on_starttimer_timeout() -> void:
	print("hi")
	$turntimer.start()


func _on_turntimer_timeout() -> void:
	if turn > turns:
		done = true
		return
	var tween = get_tree().create_tween()
	var tween2 = get_tree().create_tween()
	
	var selectedcard = randi_range(0,2)
	var targetcard = -1
	while targetcard == -1 or targetcard == selectedcard:
		targetcard = randi_range(0,2)

	print(cardorder)


	tween.tween_property(%cards.get_node("card" + str(cardorder[selectedcard])), "position", positions[targetcard], 0.3).set_trans(Tween.TRANS_SINE)

	
	tween2.tween_property(%cards.get_node("card" + str(cardorder[targetcard])), "position", positions[selectedcard], 0.3).set_trans(Tween.TRANS_SINE)
	
	
	var s = cardorder[selectedcard]
	var t = cardorder[targetcard]
	cardorder[selectedcard] = t
	cardorder[targetcard] = s
	$turntimer.start()
	turn += 1

	
