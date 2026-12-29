extends CharacterBody2D

@export var SPEED: float = 160.0
@export var JUMP_VELOCITY: float = -320
@export var jumping = false
var can_dash: bool = true
var dash_cooldown_done: bool = true
@export var friction: float = 22.5
var direction2 := Input.get_axis("left", "right")
var dash_count = 0
var can_jump: bool = true
var dashing: bool = false
var running: bool = false
var direction
@export var health: int = 3
var KNOCKBACK_VELOCITY = 0.0


var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var attacking = false
@onready var animation_player = $AnimationPlayer
@onready var sprite = $Sprite2D
@onready var debuglabel2 = $debuglabel2
@onready var collisionshape = $collisionshape
@onready var levellabel = $HUD/Control/Levellabel
@onready var icetint = $HUD/Control/icetint
@onready var hurtsound = $hurtsound
@onready var whooshsound = $whooshsound
@onready var freezetimer = $freezetimer
@onready var flipattackareasplayer = $flipattackareasplayer
@onready var animation_player4 = $AnimationPlayer4
@onready var dmgtintanimation = $HUD/Dmgtintanimation
@onready var combotimer = $combotimer
@onready var finishertimer = $finishertimer
@onready var animation_player5 = $AnimationPlayer5
@onready var comboing: bool = false
@onready var combostep1: bool = false
@onready var animation_player6 = $AnimationPlayer6
@onready var finishcombo: bool = false
@onready var combocooldowntimer = $combocooldowntimer
@onready var can_combo: bool = true
@onready var hitstoptimer = $hitstoptimer
@onready var ShakeAnimation = $ShakeAnimation
@onready var camera = $Camera2D
@onready var JumpAttackPlayer = $JumpAttackPlayer
@onready var walljumpraycastright = $WallJumpRaycastRight
@onready var walljumpraycastleft = $WallJumpRaycastLeft
@onready var coyotetimer = $coyotetimer
@onready var can_wall_jump: bool = true
@onready var wall_jumping: bool = false
@onready var wall_jump_velocity
@onready var hpbarfill = $HUD/Control/HPBarFill
@onready var stopwatch = $HUD/Control/stopwatch
@onready var time: int = 0
@onready var stopwatchstopped: bool = false
@onready var EnemiesKilled = 0
@onready var ScoreLabel = $HUD/Control/ResultsScreenOverlay/ScoreLabel
@onready var timelabel = $HUD/Control/ResultsScreenOverlay/TimeLabel
@onready var HPremaininglabel = $HUD/Control/ResultsScreenOverlay/HealthRemainingLabel
@onready var enemiesslainlabel = $HUD/Control/ResultsScreenOverlay/EnemiesSlainLabel
@onready var ResultsScreenOverlay = $HUD/Control/ResultsScreenOverlay
@onready var can_parry: bool = true
@onready var hitbox = $playerhitbox/CollisionShape2D
@onready var parrying: bool = false
@onready var ParryArea = $parryarea/parrycollision
@onready var hitimmunityplayer = $hitimmunityplayer
@onready var EnemyParried: bool = false
@onready var parrylag: bool = false
@onready var ComboLabel = $HUD/Control/ComboLabel
@onready var ComboCounter: int = 0
@onready var ComboCounterTimer = $ComboCounterTimer
@onready var CounterShakeAnimation = $HUD/CounterShakeAnimation
@onready var ParryTintAnimation = $HUD/Parrytintanimation



func _ready() -> void:
	animation_player.play("RESET")
	CounterShakeAnimation.play("RESET")
	flipattackareasplayer.play("RESET")
	animation_player5.play("RESET")
	dmgtintanimation.play("RESET")
	levellabel.position.y = 1
	levellabel.text = "Level 1"
	ScoreLabel.text = ""
	ResultsScreenOverlay.visible = false
	if get_tree().current_scene.name == "level1":
		levellabel.text = "Level 1"
		levellabel.position.x = 125
	if get_tree().current_scene.name == "level2":
		levellabel.text = "Level 2"
		levellabel.position.x = 125
	if get_tree().current_scene.name == "level3":
		levellabel.text = "Level 3"
		levellabel.position.x = 125
	_startstopwatch()



func _process(delta: float):
	move_and_slide()
	ComboLabel.text = str(ComboCounter)
	hpbarfill.size.y = health / 4.65
	stopwatch.text = str(time)
	if ComboCounter == 0:
		ComboLabel.set_deferred("visible", false)
	elif ComboCounter > 0:
		ComboLabel.set_deferred("visible", true)
	if Input.is_action_pressed("sword") and attacking == false and is_on_floor() and parrying == false and parrylag == false:
		attack()
		if comboing == false:
			combotimer.start()
	elif Input.is_action_pressed("sword") and attacking == false and is_on_floor() == false and parrying == false and parrylag == false:
		jumpattack()
	if Input.is_action_just_pressed("sword") and combotimer.time_left > 0 and combotimer.time_left != 0.3 and is_on_floor() and parrying == false and parrylag == false:
		combo()
	if Input.is_action_just_pressed("sword") and finishertimer.time_left > 0 and finishertimer.time_left != 0.4 and parrying == false and parrylag == false:
		finisher()
		attacking = false
		SPEED = 140
	if direction == 0 and Input.is_action_just_released("right") or Input.is_action_just_released("left"):
		running = false
	if Input.is_action_just_pressed("parry") and can_parry == true:
		_ParryCooldown()
		parrying = true
		parrylag = true
		ParryArea.set_deferred("disabled" , false)
		await get_tree().create_timer(0.3).timeout
		parrying = false
		ParryArea.set_deferred("disabled" , true)
		await get_tree().create_timer(0.7).timeout
		parrylag = false
	if health <= 0:
		Engine.time_scale = 0.5 
		collisionshape.set_deferred("disabled" , true)
		hitbox.set_deferred("disabled" , true)
		await get_tree().create_timer(1).timeout
		Engine.time_scale = 1
		get_tree().change_scene_to_file("res://scenes/worldmap.tscn")
	if direction == 1:
		flipattackareasplayer.play("swordareaflipright")
	elif direction == -1:
		flipattackareasplayer.play("swordareaflipleft")


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("left") :
		sprite.scale.x = abs(sprite.scale.x) * -1
	if Input.is_action_just_pressed("right"):
		sprite.scale.x = abs(sprite.scale.x)
	if can_jump == false and is_on_floor():
		can_jump = true

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		if jumping == false:
			pass
	else:
		dash_count = 0
	# Handle jump.
	if Input.is_action_just_pressed("jump") and can_jump == true:
		velocity.y = JUMP_VELOCITY
		jumping = true
		can_jump = false
		animated_sprite_2d.play("jump")
	if not is_on_floor() and coyotetimer.time_left == 0:
		coyotetimer.start()
	if Input.is_action_just_released("jump"):
		$jumptimer.start()
		pass
	if Input.is_action_just_released("jump"):
		PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY, 2500)
		await get_tree().create_timer(0.1).timeout
		PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY, 980)
	if Input.is_action_just_pressed("jump"):
		PhysicsServer2D.area_set_param(get_viewport().find_world_2d().space, PhysicsServer2D.AREA_PARAM_GRAVITY, 980)

	# Handle wall jump.
	if not is_on_floor() and walljumpraycastleft.is_colliding() or walljumpraycastright.is_colliding():
		if Input.is_action_just_pressed("jump") and wall_jumping == false:
			velocity.y = JUMP_VELOCITY + -50
			wall_jumping = true
			animated_sprite_2d.play("walljump")
			await get_tree().create_timer(1).timeout
			wall_jumping = false

	# Go through semisolids
	if Input.is_action_just_pressed("down"):
		position.y += 2

	# Get the input direction: -1, 0, 1
	direction = Input.get_axis("left", "right")

	# Flips the sprite
	if direction > 0:
		animated_sprite_2d.flip_h = false
	elif direction < 0:
		animated_sprite_2d.flip_h = true

	# Play animations
	if Input.is_action_pressed("sword") and parrying == false and EnemyParried == false and parrylag == false:
		if is_on_floor() == false:
			animated_sprite_2d.play("sword_up")
		if comboing == false and is_on_floor():
			animated_sprite_2d.play("sword1")
		if comboing == true:
			animated_sprite_2d.play("sword2")
		if finishcombo == true:
			animated_sprite_2d.play("sword3")
	else:
		if direction == 0 and is_on_floor() and attacking == false and comboing == false and finishcombo == false and EnemyParried == false and parrylag == false:
			animated_sprite_2d.play("idle")
		elif is_on_floor() and dashing == false and attacking == false:
			if Input.is_action_pressed("left") or Input.is_action_pressed("right"):
					animated_sprite_2d.play("run")
		if Input.is_action_just_pressed("jump"):
			animated_sprite_2d.play("jump")
		if Input.is_action_just_pressed("dash") and can_dash == true and not direction == 0 :
			animated_sprite_2d.play("dash")
	if parrying == true:
		animated_sprite_2d.play("parry")
	if parrylag == true and parrying == false and EnemyParried == false:
		animated_sprite_2d.play("idle")
	if EnemyParried == true:
		animated_sprite_2d.play("sword2")



#TO DO: make it so that the player cannot combo while running


	# Apply movement
	if direction and parrylag == false:
		velocity.x = direction * SPEED + KNOCKBACK_VELOCITY
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED) 


	# Apply dash
	if Input.is_action_just_pressed("dash") and can_dash == true and dash_cooldown_done == true and dash_count < 1:
		SPEED = 450
		dashing = true
		await get_tree().create_timer(0.1).timeout
		SPEED = 140
		dash_count = 1
		can_dash = false
		dash_cooldown_done = false
		$dashcooldowntimer.start()
		await get_tree().create_timer(0.1).timeout
		dashing = false


func attack():
	attacking = true
	animation_player4.play("sword1")
	await animation_player4.animation_finished
	attacking = false

func jumpattack():
	attacking = true
	JumpAttackPlayer.play("Jumpattack")
	await JumpAttackPlayer.animation_finished
	attacking = false


func combo():
	if finishertimer.time_left == 0:
		finishertimer.start()
	comboing = true
	animation_player5.play("sword2")
	await animation_player5.animation_finished
	comboing = false

func finisher():
	finishcombo = true
	animation_player6.play("finisher")
	await animation_player6.animation_finished
	finishcombo = false


func _on_jumptimer_timeout():
	jumping = false

func _on_dashcooldowntimer_timeout() -> void:
	dash_cooldown_done = true
	can_dash = true

func _on_coyotetimer_timeout() -> void:
	can_jump = false
	

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("healthpickup") and health < 100:
		health += 10
		hpbarfill.color = Color(1.0, 1.0, 1.0, 1.0)
		await get_tree().create_timer(0.2).timeout
		hpbarfill.color = Color(0.92, 0.0, 0.322, 1.0)
		await get_tree().create_timer(0.2).timeout
	elif area.name == "crystal":
		levellabel.text = "Level Completed!"
		levellabel.position.x = 77
		_stopstopwatch()
		_score()
	elif area.is_in_group("slime") and not area.is_in_group("ice"):
		dmgtintanimation.play("Dmgtint")
		ShakeAnimation.play("Shake1")
		camera._screenshake()
		hitstoptimer.start()
		Engine.time_scale = 0.01
		health += -10
		hurtsound.play()
		hitimmunityplayer.play("hit_immunity")
		if global_position.x < area.global_position.x: # if the slime is on the right
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(-200.0 , -350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		elif  global_position.x > area.global_position.x: # if the slime is on the left
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(200.0 , 350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		hpbarfill.color = Color(1.0, 1.0, 1.0, 1.0)
		await get_tree().create_timer(0.2).timeout
		hpbarfill.color = Color(0.92, 0.0, 0.322, 1.0)
		await get_tree().create_timer(0.2).timeout
	elif area.is_in_group("ice"):
		hitimmunityplayer.play("hit_immunity")
		dmgtintanimation.play("Dmgtint")
		hurtsound.play()
		ShakeAnimation.play("Shake1")
		camera._screenshake()
		velocity.y = randf_range( -150.0, -200.0 )
		health += -10
		if global_position.x < area.global_position.x: # if the slime is on the right
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(-200.0 , -350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		elif  global_position.x > area.global_position.x: # if the slime is on the left
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(200.0 , 350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		SPEED = 70
		icetint.energy = 0.5
		await get_tree().create_timer(2).timeout
		SPEED = 140
		icetint.energy = 0
		hpbarfill.color = Color(1.0, 1.0, 1.0, 1.0)
		await get_tree().create_timer(0.2).timeout
		hpbarfill.color = Color(0.92, 0.0, 0.322, 1.0)
		await get_tree().create_timer(0.2).timeout
	elif area.is_in_group("seedling") and not area.is_in_group("seedlingcharging"):
		hitimmunityplayer.play("hit_immunity")
		dmgtintanimation.play("Dmgtint")
		ShakeAnimation.play("Shake1")
		camera._screenshake()
		hitstoptimer.start()
		Engine.time_scale = 0.01
		health += -10
		hurtsound.play()
		await get_tree().create_timer(0.2).timeout
		if global_position.x < area.global_position.x: # if the slime is on the right
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(-200.0 , -350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		elif  global_position.x > area.global_position.x: # if the slime is on the left
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(200.0 , 350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		hpbarfill.color = Color(1.0, 1.0, 1.0, 1.0)
		await get_tree().create_timer(0.2).timeout
		hpbarfill.color = Color(0.92, 0.0, 0.322, 1.0)
		await get_tree().create_timer(0.2).timeout
	elif area.is_in_group("seedlingcharging"):
		hitimmunityplayer.play("hit_immunity")
		dmgtintanimation.play("Dmgtint")
		ShakeAnimation.play("Shake1")
		camera._screenshake()
		hitstoptimer.start()
		Engine.time_scale = 0.01
		health += -30
		hurtsound.play()
		if global_position.x < area.global_position.x: # if the slime is on the right
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(-200.0 , -350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		elif  global_position.x > area.global_position.x: # if the slime is on the left
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(200.0 , 350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		hpbarfill.color = Color(1.0, 1.0, 1.0, 1.0)
		await get_tree().create_timer(0.2).timeout
		hpbarfill.color = Color(0.92, 0.0, 0.322, 1.0)
		await get_tree().create_timer(0.2).timeout
	elif area.is_in_group("spikeball"):
		hitimmunityplayer.play("hit_immunity")
		dmgtintanimation.play("Dmgtint")
		ShakeAnimation.play("Shake1")
		camera._screenshake()
		hitstoptimer.start()
		Engine.time_scale = 0.01
		health += -50
		hurtsound.play()
		if global_position.x < area.global_position.x: # if the slime is on the right
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(-200.0 , -350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		elif  global_position.x > area.global_position.x: # if the slime is on the left
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(200.0 , 350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		hpbarfill.color = Color(1.0, 1.0, 1.0, 1.0)
		await get_tree().create_timer(0.2).timeout
		hpbarfill.color = Color(0.92, 0.0, 0.322, 1.0)
		await get_tree().create_timer(0.2).timeout
	elif area.is_in_group("bat"):
		hitimmunityplayer.play("hit_immunity")
		dmgtintanimation.play("Dmgtint")
		ShakeAnimation.play("Shake1")
		camera._screenshake()
		hitstoptimer.start()
		Engine.time_scale = 0.01
		health += -5
		hurtsound.play()
		if global_position.x < area.global_position.x: # if the slime is on the right
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(-200.0 , -350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		elif  global_position.x > area.global_position.x: # if the slime is on the left
			SPEED = 140
			KNOCKBACK_VELOCITY = randf_range(200.0 , 350.0)
			velocity.y = randf_range( -150.0, -200.0 )
			await get_tree().create_timer(0.1).timeout
			KNOCKBACK_VELOCITY = 0
		hpbarfill.color = Color(1.0, 1.0, 1.0, 1.0)
		await get_tree().create_timer(0.2).timeout
		hpbarfill.color = Color(0.92, 0.0, 0.322, 1.0)
		await get_tree().create_timer(0.2).timeout
	
func _on_leveltimer_timeout() -> void:
	levellabel.text = "Time's up!"
	levellabel.position.x = 110
	Engine.time_scale = 0.5 
	collisionshape.disabled = true
	await get_tree().create_timer(1).timeout
	Engine.time_scale = 1
	get_tree().reload_current_scene()

func _on_hitstoptimer_timeout() -> void:
	Engine.time_scale = 1

func _startstopwatch():
	if stopwatchstopped == false:
		await get_tree().create_timer(1).timeout
		time += 1
		_startstopwatch()

func _stopstopwatch():
	stopwatchstopped = true

func _score():
	var timescore: float
	ResultsScreenOverlay.visible = true
	timelabel.text = "Time:" + str(time)
	HPremaininglabel.text = "HP Remaining: " + str(health)
	enemiesslainlabel.text = "Enemies slain: " + str(EnemiesKilled)
	levellabel.visible = false
	if get_tree().current_scene.name == "level1":
		if time < 35:
			timescore = 6
		if time < 45 and time > 35:
			timescore = 5
		if time < 55 and time > 45:
			timescore = 4
		if time < 65 and time > 55:
			timescore = 3
		if time < 75 and time > 65:
			timescore = 2
		if time > 75:
			timescore = 1
		var FinalScore = timescore + EnemiesKilled + health #Max values: 6 + 5 + 100
		if FinalScore == 111:
			ScoreLabel.text = "P"
		if FinalScore == 110:
			ScoreLabel.text = "S"
		if FinalScore < 110 and FinalScore > 108:
			ScoreLabel.text = "A"
		if FinalScore < 108 and FinalScore > 104:
			ScoreLabel.text = "B"
		if FinalScore < 104 and FinalScore > 96:
			ScoreLabel.text = "C"
		if FinalScore < 96 and FinalScore > 80:
			ScoreLabel.text = "D"
		if FinalScore < 80:
			ScoreLabel.text = "F"
	if get_tree().current_scene.name == "level2":
		if time < 55:
			timescore = 6
		if time < 65 and time > 55:
			timescore = 5
		if time < 75 and time > 65:
			timescore = 4
		if time < 85 and time > 75:
			timescore = 3
		if time < 95 and time > 85:
			timescore = 2
		if time > 95:
			timescore = 1
		var FinalScore = timescore + EnemiesKilled + health #Max values: 6 + 26 + 100 = 132
		if FinalScore == 132:
			ScoreLabel.text = "P"
		if FinalScore < 132 and FinalScore > 124:
			ScoreLabel.text = "S"
		if FinalScore < 124 and FinalScore > 112:
			ScoreLabel.text = "A"
		if FinalScore < 112 and FinalScore > 100:
			ScoreLabel.text = "B"
		if FinalScore < 100 and FinalScore > 86:
			ScoreLabel.text = "C"
		if FinalScore < 86 and FinalScore > 70:
			ScoreLabel.text = "D"
		if FinalScore < 70:
			ScoreLabel.text = "F"

func _KilledEnemy():
	EnemiesKilled += 1

func _ParryCooldown():
	can_parry = false
	await get_tree().create_timer(1.5).timeout
	can_parry = true

func _EnemyParried():
	ParryArea.set_deferred("disabled" , true)
	ParryTintAnimation.play("Parrytint")
	parrying = false
	parrylag = false
	EnemyParried = true
	hitstoptimer.start()
	Engine.time_scale = 0.01
	await get_tree().create_timer(0.2).timeout
	EnemyParried = false

func _EnemyHit():
	ComboCounter += 1
	ComboCounterTimer.start()
	CounterShakeAnimation.play("shake")
	if ComboLabel.scale < Vector2(1.5, 1.5):
		ComboLabel.scale += Vector2(0.1 , 0.1)


func _on_combo_counter_timer_timeout() -> void:
	ComboCounter = 0
	ComboLabel.scale = Vector2(1 , 1)
