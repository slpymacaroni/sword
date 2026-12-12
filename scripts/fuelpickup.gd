extends CharacterBody2D

@onready var audio = $AudioStreamPlayer2D


func _on_character_body_2d_area_entered(area: Area2D) -> void:
	if area.name == "playerhitbox":
		audio.pitch_scale = randf_range(0.8 , 1.2)
		audio.playing = true
		await get_tree().create_timer(0.09).timeout
		queue_free()

func  _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
