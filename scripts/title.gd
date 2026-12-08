extends Node2D

@onready var startareahovering: bool = false
@onready var quitareahovering: bool = false
@onready var animationplayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animationplayer.play_backwards("default")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if startareahovering == true and Input.is_action_just_pressed("click"):
		get_tree().change_scene_to_file("res://scenes/worldmap.tscn")
	if quitareahovering == true and Input.is_action_just_pressed("click"):
		get_tree().quit()

func _on_start_area_2d_mouse_entered() -> void:
	startareahovering = true


func _on_start_area_2d_mouse_exited() -> void:
	startareahovering = false


func _on_quit_area_2d_mouse_entered() -> void:
	quitareahovering = true


func _on_quit_area_2d_mouse_exited() -> void:
	quitareahovering = false
