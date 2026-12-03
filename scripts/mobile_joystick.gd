extends Control
signal vector_changed(value: Vector2)

var _active := false
var _vector := Vector2.ZERO
var _finger_index := -1

func _ready() -> void:
	custom_minimum_size = Vector2(154, 154)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_active = true
			_finger_index = event.index
			_update_vector(event.position)
		else:
			if event.index == _finger_index:
				_active = false
				_finger_index = -1
				_set_vector(Vector2.ZERO)
			accept_event()
	elif event is InputEventScreenDrag and _active and event.index == _finger_index:
		_update_vector(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_active = event.pressed
		if _active:
			_update_vector(event.position)
		else:
			_set_vector(Vector2.ZERO)
		accept_event()
	elif event is InputEventMouseMotion and _active:
		_update_vector(event.position)
		accept_event()

func _update_vector(point: Vector2) -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.36
	var offset := point - center
	if offset.length() > radius:
		offset = offset.normalized() * radius
	_set_vector(Vector2(offset.x / radius, -offset.y / radius))

func _set_vector(value: Vector2) -> void:
	_vector = value.limit_length(1.0)
	vector_changed.emit(_vector)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.36
	draw_circle(center, radius + 12.0, Color(0.02, 0.03, 0.05, 0.48))
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.8, 0.85, 0.9, 0.7), 3.0, true)
	draw_circle(center + Vector2(_vector.x, -_vector.y) * radius, radius * 0.43, Color(0.18, 0.38, 0.68, 0.92))
