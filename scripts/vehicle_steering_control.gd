extends Control
## Touch steering wheel with smooth spring-to-center behavior.
signal steering_changed(value: float)

var _dragging := false
var _wheel_angle := 0.0
const MAX_ANGLE := deg_to_rad(105.0)

func _ready() -> void:
	custom_minimum_size = Vector2(116.0, 116.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_dragging = event.pressed
		if _dragging:
			_update_from_position(event.position)
		else:
			steering_changed.emit(0.0)
		accept_event()
	elif event is InputEventScreenDrag and _dragging:
		_update_from_position(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			_update_from_position(event.position)
		else:
			steering_changed.emit(0.0)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_update_from_position(event.position)
		accept_event()

func _update_from_position(point: Vector2) -> void:
	var half_width := maxf(size.x * 0.44, 1.0)
	var normalized := clampf((point.x - size.x * 0.5) / half_width, -1.0, 1.0)
	_wheel_angle = normalized * MAX_ANGLE
	steering_changed.emit(normalized)
	queue_redraw()

func _process(delta: float) -> void:
	if not _dragging:
		var previous := _wheel_angle
		_wheel_angle = move_toward(_wheel_angle, 0.0, delta * 3.2)
		if absf(previous - _wheel_angle) > 0.001:
			steering_changed.emit(clampf(_wheel_angle / MAX_ANGLE, -1.0, 1.0))
			queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.40
	var rim := Color(0.10, 0.13, 0.17, 1.0)
	var highlight := Color(0.35, 0.78, 0.82, 1.0)
	draw_arc(center, radius, 0.0, TAU, 56, rim, 9.0, true)
	draw_arc(center, radius, -PI * 0.86, -PI * 0.14, 28, highlight, 3.0, true)
	var top_spoke := Vector2(0.0, -radius * 0.88).rotated(_wheel_angle)
	var left_spoke := Vector2(-radius * 0.68, radius * 0.42).rotated(_wheel_angle)
	var right_spoke := Vector2(radius * 0.68, radius * 0.42).rotated(_wheel_angle)
	draw_line(center, center + top_spoke, rim, 8.0, true)
	draw_line(center, center + left_spoke, rim, 7.0, true)
	draw_line(center, center + right_spoke, rim, 7.0, true)
	draw_circle(center, radius * 0.20, Color(0.16, 0.21, 0.25, 1.0))
	draw_circle(center, radius * 0.11, highlight)
