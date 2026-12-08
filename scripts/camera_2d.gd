extends Camera2D
var PANNING_SPEED = 90
var direction

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	direction = Input.get_axis("left", "right")
	if direction == -1:
		offset.x = move_toward(offset.x, -90, delta * PANNING_SPEED)
	if direction == 1:
		offset.x = move_toward(offset.x, +90, delta * PANNING_SPEED)


	
func _screenshake() -> void:
	offset.y = randf_range(-4 , 4)
	await get_tree().create_timer(0.1).timeout
	offset.y = randf_range(-4 , 4)
	await get_tree().create_timer(0.1).timeout
	offset.y = randf_range(-4 , 4)
	await get_tree().create_timer(0.1).timeout
	offset.y = randf_range(-4 , 4)
	await get_tree().create_timer(0.1).timeout
	offset.y = randf_range(-4 , 4)
	await get_tree().create_timer(0.1).timeout
	offset.y = 0
