extends Node2D

@onready var crosshair = $crosshair
@onready var levellabel = $HUD/Control/Levellabel

#level markers
@onready var level1marker = $Levels/Level1/level1marker
@onready var level2marker = $Levels/Level2/level2marker
@onready var level3marker = $Levels/Level3/level3marker

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	crosshair.global_position = level1marker.global_position #sets the crosshair on level1
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if crosshair.global_position == level1marker.global_position: #If the crosshair is on level1
		levellabel.text = "Level 1: Blossom Plains" #The level's name
		if Input.is_action_just_pressed("interact"):
			get_tree().change_scene_to_file("res://scenes/level1.tscn")
		if Input.is_action_just_pressed("jump"):
			crosshair.global_position = level2marker.global_position #Jump the crosshair to level2
	if crosshair.global_position == level2marker.global_position: #If the crosshair is on level2
		levellabel.text = "Level 2: Rainy Heights" #The level's name
		if Input.is_action_just_pressed("interact"):
			get_tree().change_scene_to_file("res://scenes/level2.tscn")
		if Input.is_action_just_pressed("down"):
			crosshair.global_position = level1marker.global_position #Jump the crosshair to level1
		if Input.is_action_just_pressed("right"):
			crosshair.global_position = level3marker.global_position #Jump the crosshair to level3
	if crosshair.global_position == level3marker.global_position: #If the crosshair is on level2
		levellabel.text = "Level 3: Stalactite Caves" #The level's name
		if Input.is_action_just_pressed("interact"):
			get_tree().change_scene_to_file("res://scenes/level3.tscn")
		if Input.is_action_just_pressed("left"):
			crosshair.global_position = level2marker.global_position #Jump the crosshair to level1
