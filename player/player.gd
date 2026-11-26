extends Camera2D

const SPEED := 10
const ZOOM_RANGE := Vector2(5.0, 0.5)
const ZOOM_VALUE := 0.2

var start_mouse_position := Vector2.ZERO

func _physics_process(_delta: float):
	var direction := Input.get_vector("left", "right", "up", "down")
	if direction:
		self.global_position += direction * SPEED
	
	if Input.is_action_pressed("middle_click"):
		if Input.is_action_just_pressed("middle_click"):
			start_mouse_position = get_global_mouse_position()
		var difference = get_global_mouse_position() - start_mouse_position
		self.global_position = self.global_position - difference
	
	if Input.is_action_just_pressed("scroll_up") and (zoom.x < ZOOM_RANGE.x):
		zoom += Vector2(ZOOM_VALUE, ZOOM_VALUE)
	elif Input.is_action_just_pressed("scroll_down") and (zoom.x > ZOOM_RANGE.y):
		zoom -= Vector2(ZOOM_VALUE, ZOOM_VALUE)
	
	if Input.is_action_just_pressed("pause"):
		get_tree().quit()
