extends Node
class_name LifeCityBuildingInteraction

var player: CharacterBody3D
var nearby_building: Node3D
var active_building: Node3D
var _button: Button
var _panel: PanelContainer
var _floors: OptionButton
var _hint: Label
var _layer: CanvasLayer
var _last_floor := -1

func _ready() -> void:
	_build_ui()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	if is_instance_valid(active_building):
		var inside := _is_player_inside(active_building)
		if not inside:
			active_building = null
			_floors.visible = false
			_button.text = "ورود به ساختمان"
			nearby_building = _find_nearby_building()
			_panel.visible = is_instance_valid(nearby_building)
			_update_hint()
			return
		nearby_building = active_building
		_panel.visible = true
		_button.text = "خروج از ساختمان"
		_floors.visible = int(active_building.get_meta("building_floors", 1)) > 1
		_update_hint()
		return
	nearby_building = _find_nearby_building()
	_panel.visible = is_instance_valid(nearby_building)
	_button.visible = is_instance_valid(nearby_building)
	_floors.visible = false
	_update_hint()

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "BuildingInteractionUI"
	_layer.layer = 18
	add_child(_layer)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -250
	_panel.offset_right = -14
	_panel.offset_top = 16
	_panel.offset_bottom = 154
	_panel.visible = false
	_layer.add_child(_panel)
	var row := VBoxContainer.new()
	_panel.add_child(row)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.text = "برای ورود به ساختمان به ورودی نزدیک شو."
	row.add_child(_hint)
	_button = Button.new()
	_button.text = "ورود به ساختمان"
	_button.custom_minimum_size = Vector2(0, 46)
	_button.visible = false
	_button.pressed.connect(_interact)
	row.add_child(_button)
	_floors = OptionButton.new()
	_floors.visible = false
	_floors.item_selected.connect(_go_to_floor)
	row.add_child(_floors)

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

func _interact() -> void:
	if is_instance_valid(active_building):
		_exit_building()
	elif is_instance_valid(nearby_building):
		_enter_building(nearby_building)

func _enter_building(building: Node3D) -> void:
	active_building = building
	_set_door(building, true)
	var floors := int(building.get_meta("building_floors", 1))
	var height := float(building.get_meta("building_height", 8.0))
	var depth := float(building.get_meta("building_depth", 12.0))
	var floor_height := height / float(maxi(1, floors))
	_last_floor = 0
	player.global_position = building.to_global(Vector3(0, -height * 0.5 + 0.28 + 0.93, depth * 0.5 - 2.1))
	player.velocity = Vector3.ZERO
	_floors.clear()
	for i in range(floors):
		_floors.add_item("طبقه %d" % (i + 1))
	_floors.select(0)
	_button.text = "خروج از ساختمان"
	_floors.visible = floors > 1
	_hint.text = "داخل %s" % String(building.get_meta("map_label", building.name))
	_open_service_panel(building)

func _exit_building() -> void:
	var building := active_building
	if not is_instance_valid(building):
		return
	_set_door(building, false)
	var height := float(building.get_meta("building_height", 8.0))
	var depth := float(building.get_meta("building_depth", 12.0))
	player.global_position = building.to_global(Vector3(0, -height * 0.5 + 1.0, depth * 0.5 + 2.1))
	player.velocity = Vector3.ZERO
	active_building = null
	_floors.visible = false
	_button.text = "ورود به ساختمان"

func _go_to_floor(index: int) -> void:
	if not is_instance_valid(active_building) or not is_instance_valid(player):
		return
	var floors := int(active_building.get_meta("building_floors", 1))
	var height := float(active_building.get_meta("building_height", 8.0))
	var depth := float(active_building.get_meta("building_depth", 12.0))
	var floor_height := height / float(maxi(1, floors))
	_last_floor = index
	player.global_position = active_building.to_global(Vector3(0, -height * 0.5 + 0.28 + floor_height * float(index) + 0.93, depth * 0.5 - 2.1))
	player.velocity = Vector3.ZERO
	_hint.text = "%s | طبقه %d از %d" % [String(active_building.get_meta("map_label", active_building.name)), index + 1, floors]

func _set_door(building: Node3D, opened: bool) -> void:
	var pivot := building.get_node_or_null("DoorPivot") as Node3D
	if pivot == null:
		return
	var target := -PI * 0.48 if opened else 0.0
	var tween := create_tween()
	tween.tween_property(pivot, "rotation:y", target, 0.32)

func _update_hint() -> void:
	if is_instance_valid(active_building):
		return
	if is_instance_valid(nearby_building):
		_hint.text = "ورودی: %s" % String(nearby_building.get_meta("map_label", nearby_building.name))
	else:
		_hint.text = "برای ورود به ساختمان به ورودی نزدیک شو."

func _open_service_panel(building: Node3D) -> void:
	var label := String(building.get_meta("map_label",building.name))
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
