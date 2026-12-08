extends Node2D

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var completed: bool = false


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.name == "playerhitbox":
		animated_sprite_2d.play("collect")
		await animated_sprite_2d.animation_finished
		animated_sprite_2d.play("collected_idle")
		completed = true


func _process(delta: float) -> void:
	if completed == true:
		if Input.is_action_just_pressed("interact"):
			get_tree().change_scene_to_file("res://scenes/worldmap.tscn")
