extends Control
var color = 1
var number = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update()

func cover():
	$SubViewport2/Card/AnimationPlayer.play_backwards("card_turn")
func uncover():
	$SubViewport2/Card/AnimationPlayer.play("card_turn")
func update() -> void:
	$SubViewport2/Card/Label3D.text = str(number)
	var alb = $SubViewport2/Card/MeshInstance3D.mesh.material
	match color:
		0:
			alb.albedo_color = Color(0.32, 1.0, 0.365, 1.0)
		1:
			alb.albedo_color = Color(1.0, 0.988, 0.25, 1.0)
		2:
			alb.albedo_color = Color(1.0, 0.21, 0.21, 1.0)
		3:
			alb.albedo_color = Color(0.24, 0.835, 1.0, 1.0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
