extends CharacterBody2D
@onready var animatedsprite2d = $AnimatedSprite2D
@onready var shakeanimation = $shakeanimation
@onready var collision = $CollisionShape2D
@onready var particlesanimation = $particlesanimation
@onready var respawnanimation = $RespawnAnimation
@onready var breaking: bool = false



func _ready() -> void:
	pass


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("spikeball") and breaking == false:
		breaking = true
		particlesanimation.play("particles")
		collision.set_deferred("disabled" , true)
		animatedsprite2d.set_deferred("visible" , false)
