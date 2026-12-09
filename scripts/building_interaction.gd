extends Node
class_name LifeCityBuildingInteraction

var player: CharacterBody3D
var nearby_building: Node3D
var active_building: Node3D
var _door_building: Node3D
var _panel: PanelContainer
var _hint: Label
var _layer: CanvasLayer

func _ready() -> void:
	_build_ui()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	if is_instance_valid(active_building) and _is_player_inside(active_building):
		nearby_building = active_building
		_panel.visible = true
		_hint.text = "داخل %s | از راه‌پله برای رفتن بین طبقات استفاده کن." % String(active_building.get_meta("map_label", active_building.name))
		return

	if is_instance_valid(active_building):
		active_building = null

	nearby_building = _find_nearby_building()
	if is_instance_valid(nearby_building):
		if is_instance_valid(_door_building) and _door_building != nearby_building:
			_set_door(_door_building, false)
		_door_building = nearby_building
		_set_door(_door_building, true)
		_panel.visible = true
		_hint.text = "درِ %s خودکار باز شد؛ از ورودی عبور کن." % String(nearby_building.get_meta("map_label", nearby_building.name))
		if _is_player_inside(nearby_building):
			active_building = nearby_building
			_hint.text = "داخل %s | راه‌پله در داخل ساختمان قرار دارد." % String(active_building.get_meta("map_label", active_building.name))
			_open_service_panel(active_building)
	else:
		_panel.visible = false
		if is_instance_valid(_door_building):
			_set_door(_door_building, false)
		_door_building = null

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "BuildingInteractionUI"
	_layer.layer = 18
	add_child(_layer)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -300
	_panel.offset_right = -14
	_panel.offset_top = 16
	_panel.offset_bottom = 94
	_panel.visible = false
	_layer.add_child(_panel)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.text = "برای ورود، به درِ ساختمان نزدیک شو."
	_panel.add_child(_hint)

func _find_nearby_building() -> Node3D:
	var nearest: Node3D
	var best := 4.2
	for node in get_tree().get_nodes_in_group("city_buildings"):
		if not node is Node3D:
			continue
		var building := node as Node3D
		if not building.has_meta("building_height"):
			continue
		var entrance_local := Vector3(0, -float(building.get_meta("building_height")) * 0.5 + 1.0, float(building.get_meta("building_depth")) * 0.5 + 1.4)
		var entrance := building.to_global(entrance_local)
		var distance := player.global_position.distance_to(entrance)
		if distance < best:
			best = distance
			nearest = building
	return nearest

func _is_player_inside(building: Node3D) -> bool:
	var local := building.to_local(player.global_position)
	var width := float(building.get_meta("building_width", 16.0))
	var depth := float(building.get_meta("building_depth", 12.0))
	var height := float(building.get_meta("building_height", 8.0))
	return absf(local.x) < width * 0.5 and local.z < depth * 0.5 and local.z > -depth * 0.5 and local.y > -height * 0.5 and local.y < height * 0.5 + 2.0

func _set_door(building: Node3D, opened: bool) -> void:
	if not is_instance_valid(building):
		return
	if bool(building.get_meta("door_is_open", false)) == opened:
		return
	building.set_meta("door_is_open", opened)
	var pivot := building.get_node_or_null("DoorPivot") as Node3D
	if pivot == null:
		return
	var target := -PI * 0.48 if opened else 0.0
	var tween := create_tween()
	tween.tween_property(pivot, "rotation:y", target, 0.32)

func _open_service_panel(building: Node3D) -> void:
	var label := String(building.get_meta("map_label", building.name))
	var root := get_parent()
	if label == "وزارت اطلاعات":
		var ministry := root.get_node_or_null("CitizenRegistry")
		if ministry != null:
			ministry.open_panel()
	elif label == "ستاد ارتش":
		var army := root.get_node_or_null("ArmyCommandSystem")
		if army != null:
			army.open_panel()
	elif label == "زندان":
		var economy := root.get_node_or_null("EconomySystem")
		if economy != null:
			economy.open_panel()
			economy._show_prison()
	elif label.contains("کارخانه") or label.contains("شهرک صنعتی"):
		var industry := root.get_node_or_null("IndustrySystem")
		if industry != null:
			industry.open_panel()
	elif label.contains("بانک"):
		var economy := root.get_node_or_null("EconomySystem")
		if economy != null:
			economy.open_panel()
	else:
		var services := root.get_node_or_null("CityServices")
		if services != null:
			services.open_panel()
