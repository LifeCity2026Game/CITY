extends Node3D
class_name LifeCityCommandMap

signal destination_selected(destination_name: String, world_position: Vector3)

const WORLD_LIMIT := 115.0
var _world: Node3D
var _map_panel: PanelContainer
var _map_canvas: Control
var _info_label: Label

func _ready() -> void:
	_world = get_parent() as Node3D
	_build_map_ui()

func _build_map_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CityCommandMapUI"
	add_child(layer)
	var open_button := Button.new()
	open_button.text = "نقشه شهر"
	open_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	open_button.position = Vector2(-190, 18)
	open_button.custom_minimum_size = Vector2(172, 48)
	layer.add_child(open_button)

	_map_panel = PanelContainer.new()
	_map_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_panel.offset_left = 28
	_map_panel.offset_top = 76
	_map_panel.offset_right = -28
	_map_panel.offset_bottom = -28
	_map_panel.visible = false
	layer.add_child(_map_panel)

	var column := VBoxContainer.new()
	_map_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "نقشه شهر و موقعیت‌ها"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_button := Button.new()
	close_button.text = "بستن"
	close_button.pressed.connect(func(): _map_panel.visible = false)
	header.add_child(close_button)

	_map_canvas = Control.new()
	_map_canvas.custom_minimum_size = Vector2(500, 360)
	_map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_canvas.draw.connect(_draw_map)
	_map_canvas.gui_input.connect(_on_map_input)
	column.add_child(_map_canvas)

	_info_label = Label.new()
	_info_label.text = "برای مشاهده اطلاعات، نشانگر NPC یا یگان را انتخاب کنید."
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_info_label)
	open_button.pressed.connect(func():
		_map_panel.visible = not _map_panel.visible
	)

func _process(_delta: float) -> void:
	if is_instance_valid(_map_canvas) and _map_panel.visible:
		_map_canvas.queue_redraw()

func _world_to_map(pos: Vector3, rect: Rect2) -> Vector2:
	var x := remap(pos.x, -WORLD_LIMIT, WORLD_LIMIT, rect.position.x + 14.0, rect.end.x - 14.0)
	var y := remap(pos.z, -WORLD_LIMIT, WORLD_LIMIT, rect.position.y + 14.0, rect.end.y - 14.0)
	return Vector2(x, y)

func _map_to_world(point: Vector2, rect: Rect2) -> Vector3:
	var x := remap(point.x, rect.position.x + 14.0, rect.end.x - 14.0, -WORLD_LIMIT, WORLD_LIMIT)
	var z := remap(point.y, rect.position.y + 14.0, rect.end.y - 14.0, -WORLD_LIMIT, WORLD_LIMIT)
	return Vector3(x, 0.0, z)

func _draw_map() -> void:
	if not is_instance_valid(_map_canvas):
		return
	var rect := _map_canvas.get_rect()
	_map_canvas.draw_rect(rect, Color(0.055, 0.075, 0.095), true)
	# Match the five-by-five road grid used by the 3D city.
	for road_coord in [-84.0, -42.0, 0.0, 42.0, 84.0]:
		var top := _world_to_map(Vector3(road_coord, 0, -WORLD_LIMIT), rect)
		var bottom := _world_to_map(Vector3(road_coord, 0, WORLD_LIMIT), rect)
		_map_canvas.draw_line(top, bottom, Color(0.28, 0.32, 0.35), 8.0)
		var left := _world_to_map(Vector3(-WORLD_LIMIT, 0, road_coord), rect)
		var right := _world_to_map(Vector3(WORLD_LIMIT, 0, road_coord), rect)
		_map_canvas.draw_line(left, right, Color(0.28, 0.32, 0.35), 8.0)

	if not is_instance_valid(_world):
		return
	for node in get_tree().get_nodes_in_group("city_buildings"):
		if node is Node3D:
			var p := _world_to_map((node as Node3D).global_position, rect)
			_map_canvas.draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), Color(0.9, 0.66, 0.22), true)
			var building_name := String(node.get_meta("map_label", node.name))
			_map_canvas.draw_string(ThemeDB.fallback_font, p + Vector2(7, -5), building_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.93, 0.72))
	for node in get_tree().get_nodes_in_group("citizens"):
		if node is Node3D:
			var p := _world_to_map((node as Node3D).global_position, rect)
			_map_canvas.draw_circle(p, 4.0, Color(0.25, 0.82, 0.52))
	for node in get_tree().get_nodes_in_group("army_units"):
		if node is Node3D:
			var unit := node as Node3D
			var route: PackedVector3Array = unit.get_meta("route_points", PackedVector3Array())
			if route.size() > 1:
				for route_index in range(route.size() - 1):
					_map_canvas.draw_line(_world_to_map(route[route_index], rect), _world_to_map(route[route_index + 1], rect), Color(0.35, 0.72, 1.0), 2.5)
			var p := _world_to_map(unit.global_position, rect)
			_map_canvas.draw_circle(p, 6.0, Color(0.25, 0.65, 1.0))
			_map_canvas.draw_arc(p, 9.0, 0.0, TAU, 24, Color(0.65, 0.82, 1.0), 1.5)

	var player_node := _world.get_node_or_null("Player")
	if player_node is Node3D:
		var player_point := _world_to_map((player_node as Node3D).global_position, rect)
		_map_canvas.draw_circle(player_point, 7.0, Color(1.0, 0.28, 0.22))
		_map_canvas.draw_arc(player_point, 11.0, 0.0, TAU, 28, Color(1.0, 0.86, 0.35), 2.0)

func _on_map_input(event: InputEvent) -> void:
	var selected_position := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected_position = event.position
	elif event is InputEventScreenTouch and event.pressed:
		selected_position = event.position
	else:
		return
	var rect := _map_canvas.get_rect()
	var nearest: Node3D
	var nearest_distance := 18.0
	var nearest_group := ""
	for group_name in ["citizens", "army_units", "city_buildings"]:
		for item in get_tree().get_nodes_in_group(group_name):
			if not item is Node3D:
				continue
			var node := item as Node3D
			var distance := _world_to_map(node.global_position, rect).distance_to(selected_position)
			if distance < nearest_distance:
				nearest = node
				nearest_distance = distance
				nearest_group = group_name
	if nearest == null:
		var free_destination := _map_to_world(selected_position, rect)
		_info_label.text = "مقصد انتخاب‌شده روی نقشه: %s" % str(free_destination)
		destination_selected.emit("نقطه انتخابی نقشه", free_destination)
	elif nearest_group == "citizens":
		_info_label.text = "شهروند: %s\n%s" % [nearest.name, str(nearest.get_meta("citizen_info", "اطلاعات ثبت نشده"))]
	elif nearest_group == "army_units":
		_info_label.text = "یگان: %s\n%s" % [nearest.name, str(nearest.get_meta("unit_info", "وضعیت ثبت نشده"))]
	else:
		var destination_name := String(nearest.get_meta("map_label", nearest.name))
		_info_label.text = "ساختمان: %s\nبرای تعیین مقصد مأموریت ارتش، همین نقطه را انتخاب کن." % destination_name
		destination_selected.emit(destination_name, nearest.global_position)
