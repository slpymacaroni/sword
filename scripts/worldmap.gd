extends Node2D

@onready var crosshair = $crosshair
@onready var levellabel = $HUD/Control/Levellabel

#level markers
@onready var level1marker = $Levels/Level1/level1marker
@onready var level2marker = $Levels/Level2/level2marker

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	crosshair.global_position = level1marker.global_position #sets the crosshair on level1
<<<<<<< HEAD
	
=======
>>>>>>> 6a0771c1d32018d44f2d1d8927c7c165c782669a

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if crosshair.global_position == level1marker.global_position: #If the crosshair is on level1
		levellabel.text = "Level 1: Crystal Caves" #The level's name
		if Input.is_action_just_pressed("interact"):
			get_tree().change_scene_to_file("res://scenes/level1.tscn")
		if Input.is_action_just_pressed("jump"):
			crosshair.global_position = level2marker.global_position #Jump the crosshair to level2
	if crosshair.global_position == level2marker.global_position: #If the crosshair is on level2
		levellabel.text = "Level 2: Seedling Heights" #The level's name
		if Input.is_action_just_pressed("interact"):
			get_tree().change_scene_to_file("res://scenes/level2.tscn")
		if Input.is_action_just_pressed("down"):
			crosshair.global_position = level1marker.global_position #Jump the crosshair to level1
