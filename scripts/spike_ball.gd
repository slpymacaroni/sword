extends RigidBody2D

@onready var SpikeBall = $"."
@onready var DetectionRange = $DetectionRange

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SpikeBall.set_deferred("freeze" , true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_detection_range_area_entered(area: Area2D) -> void:
	if area.name == "playerhitbox":
		SpikeBall.set_deferred("freeze" , false)
