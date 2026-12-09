extends Node3D
class_name LifeCityCommandMap

signal destination_selected(destination_name: String, world_position: Vector3)

const WORLD_LIMIT := 115.0
const ROAD_GRID := [-84.0, -42.0, 0.0, 42.0, 84.0]
var _world: Node3D
var _map_panel: PanelContainer
var _map_canvas: Control
var _info_label: Label
var _search_input: LineEdit
var _selected_destination_name := ""
var _selected_destination := Vector3.ZERO
var _has_destination := false
var _route_points := PackedVector3Array()

func _ready() -> void:
	_world = get_parent() as Node3D
	_build_map_ui()

func _build_map_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CityCommandMapUI"
	add_child(layer)
	var open_button := Button.new()
	open_button.name = "OpenMapButton"
	open_button.text = "نقشه شهر"
	open_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	open_button.offset_left = 18.0
	open_button.offset_top = 18.0
	open_button.offset_right = 190.0
	open_button.offset_bottom = 66.0
	open_button.custom_minimum_size = Vector2(172, 48)
	layer.add_child(open_button)

	_map_panel = PanelContainer.new()
	_map_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_panel.offset_left = 20
	_map_panel.offset_top = 72
	_map_panel.offset_right = -20
	_map_panel.offset_bottom = -20
	_map_panel.visible = false
	layer.add_child(_map_panel)

	var column := VBoxContainer.new()
	_map_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "نقشه شهر و مسیریابی"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_button := Button.new()
	close_button.text = "بستن"
	close_button.pressed.connect(func(): _map_panel.visible = false)
	header.add_child(close_button)

	var search_row := HBoxContainer.new()
	column.add_child(search_row)
	_search_input = LineEdit.new()
	_search_input.placeholder_text = "جست‌وجوی نام ساختمان، خیابان یا آدرس ثبت‌شده..."
	_search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_input.text_submitted.connect(_search_address)
	search_row.add_child(_search_input)
	var search_button := Button.new()
	search_button.text = "جست‌وجو"
	search_button.pressed.connect(func(): _search_address(_search_input.text))
	search_row.add_child(search_button)

	_map_canvas = Control.new()
	_map_canvas.custom_minimum_size = Vector2(500, 360)
	_map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_canvas.draw.connect(_draw_map)
	_map_canvas.gui_input.connect(_on_map_input)
	column.add_child(_map_canvas)

	_info_label = Label.new()
	_info_label.text = "آدرس یا نام یک ساختمان ثبت‌شده را جست‌وجو کن یا روی نقشه مقصد را انتخاب کن."
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_info_label)
	var go_button := Button.new()
	go_button.text = "انتخاب مقصد برای حرکت بازیکن"
	go_button.pressed.connect(_confirm_destination)
	column.add_child(go_button)
	open_button.pressed.connect(func():
		_map_panel.visible = not _map_panel.visible
		if _map_panel.visible:
			_map_canvas.queue_redraw()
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
	for road_coord in ROAD_GRID:
		var top := _world_to_map(Vector3(road_coord, 0, -WORLD_LIMIT), rect)
		var bottom := _world_to_map(Vector3(road_coord, 0, WORLD_LIMIT), rect)
		var left := _world_to_map(Vector3(-WORLD_LIMIT, 0, road_coord), rect)
		var right := _world_to_map(Vector3(WORLD_LIMIT, 0, road_coord), rect)
		_map_canvas.draw_line(top, bottom, Color(0.28, 0.32, 0.35), 8.0)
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
			_map_canvas.draw_circle(_world_to_map((node as Node3D).global_position, rect), 4.0, Color(0.25, 0.82, 0.52))
	for node in get_tree().get_nodes_in_group("army_units"):
		if node is Node3D:
			var unit := node as Node3D
			var route: PackedVector3Array = unit.get_meta("route_points", PackedVector3Array())
			if route.size() > 1:
				for route_index in range(route.size() - 1):
					_map_canvas.draw_line(_world_to_map(route[route_index], rect), _world_to_map(route[route_index + 1], rect), Color(0.35, 0.72, 1.0), 2.5)
			_map_canvas.draw_circle(_world_to_map(unit.global_position, rect), 6.0, Color(0.25, 0.65, 1.0))
	var player_node := _world.get_node_or_null("Player")
	if player_node is Node3D:
		_map_canvas.draw_circle(_world_to_map((player_node as Node3D).global_position, rect), 7.0, Color(1.0, 0.28, 0.22))
	if _has_destination:
		var dest := _world_to_map(_selected_destination, rect)
		_map_canvas.draw_circle(dest, 8.0, Color(1.0, 0.82, 0.15))
		_map_canvas.draw_arc(dest, 13.0, 0.0, TAU, 28, Color(1.0, 0.82, 0.15), 2.0)
		if _route_points.size() > 1:
			for i in range(_route_points.size() - 1):
				_map_canvas.draw_line(_world_to_map(_route_points[i], rect), _world_to_map(_route_points[i + 1], rect), Color(0.95, 0.78, 0.2), 3.0)

func _search_address(raw_query: String) -> void:
	var query := raw_query.strip_edges().to_lower()
	if query.is_empty():
		_info_label.text = "ابتدا نام یا آدرس را وارد کن."
		return
	var matches: Array[Node3D] = []
	for node in get_tree().get_nodes_in_group("city_buildings"):
		if node is Node3D:
			var label := String(node.get_meta("map_label", node.name)).to_lower()
			var node_name := String(node.name).to_lower()
			if label.contains(query) or node_name.contains(query):
				matches.append(node)
	if matches.is_empty():
		_info_label.text = "مکانی با این عبارت در داده‌های فعلی شهر پیدا نشد. جست‌وجو فعلاً بین مکان‌های ثبت‌شده بازی انجام می‌شود."
		return
	var result := matches[0]
	_set_destination(String(result.get_meta("map_label", result.name)), result.global_position)
	_info_label.text = "مکان پیدا شد: %s\nمختصات داخل بازی: %s\nبرای حرکت، دکمه انتخاب مقصد را بزن." % [_selected_destination_name, str(_selected_destination)]
	_map_canvas.queue_redraw()

func _set_destination(destination_name: String, world_position: Vector3) -> void:
	_selected_destination_name = destination_name
	_selected_destination = world_position
	_has_destination = true
	_build_route_preview()
	destination_selected.emit(destination_name, world_position)

func _build_route_preview() -> void:
	_route_points.clear()
	var player_node := _world.get_node_or_null("Player") if is_instance_valid(_world) else null
	if not player_node is Node3D:
		_route_points.append(_selected_destination)
		return
	var start := (player_node as Node3D).global_position
	_route_points.append(start)
	# Preview follows the existing street-grid axes. It is not yet a road-graph
	# pathfinder and should not be presented as turn-by-turn navigation.
	var start_road_x := ROAD_GRID[0]
	var start_road_z := ROAD_GRID[0]
	var destination_road_x := ROAD_GRID[0]
	var destination_road_z := ROAD_GRID[0]
	for value in ROAD_GRID:
		if absf(value - start.x) < absf(start_road_x - start.x):
			start_road_x = value
		if absf(value - start.z) < absf(start_road_z - start.z):
			start_road_z = value
		if absf(value - _selected_destination.x) < absf(destination_road_x - _selected_destination.x):
			destination_road_x = value
		if absf(value - _selected_destination.z) < absf(destination_road_z - _selected_destination.z):
			destination_road_z = value
	_route_points.append(Vector3(start_road_x, 0, start.z))
	_route_points.append(Vector3(start_road_x, 0, destination_road_z))
	_route_points.append(Vector3(destination_road_x, 0, destination_road_z))
	_route_points.append(Vector3(_selected_destination.x, 0, destination_road_z))
	_route_points.append(_selected_destination)

func _confirm_destination() -> void:
	if not _has_destination:
		_info_label.text = "هنوز مقصدی انتخاب نشده است."
		return
	_info_label.text = "مقصد «%s» برای سیستم‌های متصل به نقشه انتخاب شد. حرکت خودکار بازیکن هنوز به مسیریاب و کنترل حرکت متصل نشده است." % _selected_destination_name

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
	for item in get_tree().get_nodes_in_group("city_buildings"):
		if not item is Node3D:
			continue
		var node := item as Node3D
		var distance := _world_to_map(node.global_position, rect).distance_to(selected_position)
		if distance < nearest_distance:
			nearest = node
			nearest_distance = distance
	if nearest != null:
		var name := String(nearest.get_meta("map_label", nearest.name))
		_set_destination(name, nearest.global_position)
		_info_label.text = "مقصد انتخاب شد: %s\nمختصات داخل بازی: %s" % [name, str(nearest.global_position)]
	else:
		var point := _map_to_world(selected_position, rect)
		_set_destination("نقطه انتخابی نقشه", point)
		_info_label.text = "نقطه انتخاب شد: %s" % str(point)
	_map_canvas.queue_redraw()
