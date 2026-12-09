extends Node2D
var coinimg = 0
var active = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	$TextureRect.texture.region = Rect2(coinimg * 32,0,32,32)
	coinimg += 1
	if coinimg > 7:
		coinimg = 0

	


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Global.coins += 1
		if active == true:
			$AnimationPlayer.play("collect")
			$GPUParticles2D.emitting=true
		active = false
	
