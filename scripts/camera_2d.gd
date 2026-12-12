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
	offset.y = randf_range(-3 , 3)
	await get_tree().create_timer(0.2).timeout
	offset.y = randf_range(-3 , 3)
	await get_tree().create_timer(0.2).timeout

	offset.y = 0

func _zoomout():
	zoom = zoom / 1.017

func _zoomin():
	zoom = zoom * 1.017

func _resetzoom():
	zoom = Vector2(1 , 1)
