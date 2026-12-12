extends CharacterBody2D
@onready var animatedsprite2d = $AnimatedSprite2D
@onready var shakeanimation = $shakeanimation
@onready var collision = $CollisionShape2D
@onready var particlesanimation = $particlesanimation
@onready var falling: bool = false

func _ready() -> void:
	animatedsprite2d.play("default")
	shakeanimation.play("RESET")
	particlesanimation.play("RESET")
	collision.disabled = false
	animatedsprite2d.visible = true

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent().name == "player" and falling == false:
		shakeanimation.play("shake")
		await get_tree().create_timer(0.1).timeout
		falling = true
		await get_tree().create_timer(5).timeout
		queue_free()

func _physics_process(delta: float) -> void:
	if falling == true:
		velocity += get_gravity() * delta
	move_and_slide()
