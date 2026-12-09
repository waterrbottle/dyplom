extends CharacterBody2D

@export var desktop = false
@export_category("speed and acc")

@export_range(0, 100) var accel = 18.0
@export_range(0, 5000) var maxSpeed = 1000.0
@export_range(0, 50) var drag = 10.0
@export_range(0, 1) var dirSwitchDrag = 0.25
@export_category("jumping")
@export_range(-5000, -100) var jumpVel = -1000.0
@export_range(0, 1) var airJumpTime = 0.1
@export var maxJumpPower = 100
@export var jumpstrengthovertime : CurveTexture
var jumppower = 0
var airjump = 0
var velocityhist := 0.0
var jumping = false
var active = true
var particlescene = load("res://objects/player/playerspawnpart.tscn")
var push_force = 200
#fighting vars
var fight = false
var fightdir = 0
var fightdirmem = 0

var startpos := Vector2(0,0)
var scalemodifier = Vector2(1,1)

# abs i mean abilities lollllll
var sneak = false
var wallfever = false
################################ 

var floordash = 0
var touchdown = 0
var walktimer = [0, true]
@onready var curve = jumpstrengthovertime.curve
func _ready() -> void:
	
	# so the cam on desktop is static
	if desktop==true:
		$Camera2D.enabled=false
	
	startpos=position
	
	# adds item on new player instance
	if Global.item != "":
		add_item(Global.item)

func add_item(id):
	$Itemhold.itemid = id
	$Itemhold.load_item()

func _process(delta: float) -> void:
	
	
	$Itemhold.hide()
	if active == false:
		set_collision_layer_value(1,false)
		set_collision_mask_value(3,false)
		return
	set_collision_mask_value(3,true)
	set_collision_layer_value(1,true)
	$Itemhold.show()
	scale = scalemodifier + (Global.playervars["scale"] - Vector2(1,1))
	if desktop == true:
		if position.x<0:
			die()

		if position.x > get_viewport_rect().size.x:
			die()
		if position.y > get_viewport_rect().size.y:
			die()
		if position.y < 0:
			die()
	
	var canfight = true
	
	if Input.is_action_pressed("fight"):
		if Global.item != "":
			Global.item = ""
			canfight=true
			if get_parent() != null:
				
				var i = $Itemhold.get_node("item").get_child(0).duplicate()
				if i.has_node("Itemmaster"):
					if i.get_node("Itemmaster").canThrow == true:
						i.position = global_position + Vector2(0,-30)# + Vector2(0,50)
						#i.display = false
				
				
						i.get_node("Itemmaster").spawn(Vector2(velocity.x * 2,velocity.y -300))
						Global.add_item("")
						$Itemhold.get_node("item").get_child(0).queue_free()
				
						if get_parent().has_node("objects"):
							get_parent().get_node("objects").add_child(i)
						else:
							get_parent().add_child(i)
							print("no object node to add the object to!")
				else:
					Global.bug("Looks like itemmaster isnt attched to the item. Attach it first.")
				


		if canfight == true:
				
			if %fistobject.active == false:
				$punch.play()
				$fight.show()
				%fistobject.active = true
				%fistobject.dir = fightdir
				%fistobject.bodyvel = velocity
				$fight.rotation_degrees = 90 * fightdir - 90
				$fight/fight_anim.play("fight")
	
	for n in $dasparticles.get_children():
		if n.emitting == false:
			
			n.queue_free()
	
	if abs(velocity.x) > 30:
		if is_on_floor():
			if $walk.playing == false:
				if walktimer[0] <= 0:
					if sneak == false:
						$walk.playing=true
					walktimer[0] = 1/abs(velocity.x)*10.0
			walktimer[0] -= delta
	
	fight_direction_handler()



func dashdownlogic():
			if Input.is_action_just_released("down"):
				floordash = 0
			if Input.is_action_pressed("down"):
				if sneak == false:
					if not is_on_floor():
						touchdown = 1
						velocity.y+=100
						velocity.x/=1.5
						floordash = 1
						if not $fall.playing:
							$fall.play()
					if is_on_floor():
						if touchdown == 1:
							$land.play()
							touchdown = 0
			if floordash == 1:
				if is_on_floor():
					$land.play()
					floordasparticle()
					floordash=0

			if is_on_floor():
				$fall.stop()
func jumplogic(delta):
	if is_on_floor():
		jumping = false
		jumppower = maxJumpPower
		airjump = airJumpTime
	else:
		airjump -= delta

	if Input.is_action_pressed("jump") and airjump > 0:
		if jumppower > 0:
			airjump = 0
			jumping = true
			$jump.play()
			
			
		
	if jumping == true:
		if Input.is_action_pressed("jump"):
			if jumppower > 0:
				var value = curve.sample(1 - (1.0 * jumppower  / maxJumpPower))

				velocity.y += jumpVel * value
		if Input.is_action_just_released("jump"):
			jumppower = 0
		jumppower -= 1
	
func fight_direction_handler():
	if not is_on_floor() and velocity.y < 0:
		fightdir = 0
	if not is_on_floor() and velocity.y > 0:
		fightdir = 2
	if is_on_floor():
		fightdir=fightdirmem
func movementlogic():
	var direction := Input.get_axis("left", "right")
	if not direction == 0: # setting fight dir
		fightdir = direction
		fightdirmem = fightdir
	
	# this cancels out velofity when running in a dir and then changing it
	if sneak == false:

		if Input.is_action_pressed("left"):
			if wallfever == false:
				if velocity.x > 0:
						
					velocity.x = move_toward(velocity.x, 0, abs(velocity.x*dirSwitchDrag))

		if Input.is_action_pressed("right"):
			if wallfever == false:
				if velocity.x < 0:
						
					velocity.x = move_toward(velocity.x, 0, abs(velocity.x*dirSwitchDrag))
	if direction:
		if abs(velocity.x) < maxSpeed:
			if wallfever == false:
				velocity.x += direction * accel
			


	else:

		if !Input.is_key_pressed(KEY_SPACE) and wallfever == true:
			velocity.x = move_toward(velocity.x, 0, accel*3)
		if wallfever == false:
			if sneak == false:
				if not Input.is_action_pressed("left"):
					if not Input.is_action_pressed("right"):
						velocity.x = move_toward(velocity.x, 0, accel*drag)
	velocityhist = velocity.x


	

func _physics_process(delta: float) -> void:
	#Global.playervars["scale"] = Vector2(2,2)
	if active == true:
	#	original_size = modsize * Global.playervars["scale"] * 1
		#detection_range = Global.playervars["scale"].x
		Global.playervars["position"] = global_position
		
		
		
	#---------> MOVEMENT <------------------------------------------------------#

	if active == true:
		if Global.lockinput==false:
			dashdownlogic()
			jumplogic(delta)
			movementlogic()
	
	# Add the gravity.
		if not is_on_floor():
			velocity += get_gravity() * delta * 4
	
	#---------> MOVEMENT END <------------------------------------------------------#

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	
	$sprintparticle.emitting=false
	if is_on_floor():
		if abs(velocity.x) > 20:
			$sprintparticle.emitting=true

	
	if active == true:
		move_and_slide()
		$SubViewport/Node3D.show()
		$fight.show()
	else:
		$fight.hide()
		$SubViewport/Node3D.hide()
	

	
	$AnimationTree.set("parameters/blend_position", velocity.x)
	$AnimationTree.set("parameters/BlendSpace1D/blend_position", velocity.x)
	
	for i in get_slide_collision_count():
		var c = get_slide_collision(i)
		if c.get_collider() is RigidBody2D:
			c.get_collider().apply_central_impulse(-c.get_normal() * push_force)




func floordasparticle():
	var i = $dashparticle.duplicate()
	i.emitting = true
	i.visible = true
	$dasparticles.add_child(i)
	print("DASHEMD")
	

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	
	if anim_name == "run":
		
		if abs(velocity.x) < 1:
			pass
	
	

func die():
	var inst = particlescene.instantiate()
	inst.emitting = true
	inst.position = global_position
	inst.top_level=true
	add_child(inst)
	$abilities/Wallfever/GPUParticles2D.emitting=false
	wallfever = false
	#$AnimationPlayer.play("despawn")
	call_deferred("set_position", startpos)
	#target_scale = Vector2(1,1)
 
func despawn():
	active = false
	
	$AnimationPlayer.play("despawn")
	wallfever = false
	$abilities/Wallfever/GPUParticles2D.emitting=false
	var inst = particlescene.instantiate()
	inst.emitting = true
	add_child(inst)
	
func spawn():
	if active == false:
		$AnimationPlayer.play_backwards("despawn")
		var inst = particlescene.instantiate()
		inst.emitting = true
	active = true
	$dmg.play("RESET")
	#add_child(inst)

func damage(amount: int, kb: Vector2):
	$dmg.stop()
	$dmg.play("dmg")
	$ouch.play()
	velocity.x = kb.x
	velocity.y = kb.y
	Global.playervars["health"] -= amount


func _on_fight_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fight":
		fight = false
		$fight.hide()

		
