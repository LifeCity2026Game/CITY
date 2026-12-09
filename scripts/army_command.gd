extends Node3D
class_name LifeCityArmyCommand

const TARGETS := {
	"ستاد ارتش": Vector3(0, 0, -50),
	"مرکز شهر": Vector3(0, 0, 0),
	"منطقه شمالی": Vector3(72, 0, -72),
	"منطقه صنعتی": Vector3(-72, 0, 72),
	"پایگاه شرقی": Vector3(72, 0, 48)
}
const BRANCHES := ["زمینی", "هوایی", "دریایی", "فضایی", "گارد ملی", "گارد ساحلی", "تفنگداران دریایی"]
const BRANCH_ROLE_MAP := {"زمینی":"فرمانده نیروی زمینی","هوایی":"فرمانده نیروی هوایی","دریایی":"فرمانده نیروی دریایی","فضایی":"فرمانده نیروی فضایی","گارد ملی":"فرمانده گارد ملی","گارد ساحلی":"فرمانده گارد ساحلی","تفنگداران دریایی":"فرمانده تفنگداران دریایی"}
const UNIT_SPEED := 7.0

var _target_picker: OptionButton
var _mission_picker: OptionButton
var _branch_picker: OptionButton
var _dispatch_button: Button
var _status: Label
var _panel: PanelContainer
var _unit: Node3D
var _target_position := Vector3.ZERO
var _mission_active := false
var _mission_name := ""
var _branch_name := ""
var _route_points := PackedVector3Array()
var _map_destinations: Dictionary = {}

func _ready() -> void:
	_create_unit()
	_build_panel()

func _has_command_access() -> bool:
	var services := get_parent().get_node_or_null("CityServices")
	if services == null:
		return false
	if services.has_permission("PLAYER-001", "army.command") or services.has_role("PLAYER-001", "فرمانده ارتش"):
		return true
	for branch_name in BRANCHES:
		if services.has_role("PLAYER-001", String(BRANCH_ROLE_MAP[branch_name])):
			return true
	return false

func _has_selected_branch_access() -> bool:
	var services := get_parent().get_node_or_null("CityServices")
	if services == null:
		return false
	if services.has_permission("PLAYER-001", "army.command") or services.has_role("PLAYER-001", "فرمانده ارتش"):
		return true
	var selected_branch := _branch_picker.get_item_text(_branch_picker.selected)
	return services.has_role("PLAYER-001", String(BRANCH_ROLE_MAP.get(selected_branch, "")))

func open_panel() -> void:
	if not _has_command_access():
		_status.text = "دسترسی فرماندهی ارتش فقط برای سازنده یا فرمانده منصوب‌شده است."
		return
	_panel.visible = true
	_update_unit_info("مرکز فرماندهی ارتش")

func _toggle_panel() -> void:
	if _panel.visible:
		_panel.visible = false
	else:
		open_panel()

func _create_unit() -> void:
	_unit = Node3D.new()
	_unit.name = "ArmyUnit_Ground_01"
	_unit.position = Vector3(-8, 0, -50)
	_unit.add_to_group("army_units")
	add_child(_unit)
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.48
	mesh.height = 1.25
	body.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.34, 0.72)
	material.roughness = 0.82
	body.material_override = material
	_unit.add_child(body)
	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.18
	marker_mesh.height = 0.36
	marker.mesh = marker_mesh
	marker.position.y = 0.82
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(0.95, 0.78, 0.18)
	marker.material_override = marker_material
	_unit.add_child(marker)
	var label := Label3D.new()
	label.text = "یگان آزمایشی"
	label.position.y = 1.25
	label.font_size = 18
	_unit.add_child(label)
	_update_unit_info("آماده در ستاد")

func _build_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ArmyCommandUI"
	add_child(layer)
	var open_button := Button.new()
	open_button.text = "فرماندهی ارتش"
	open_button.position = Vector2(18, 344)
	open_button.custom_minimum_size = Vector2(170, 44)
	layer.add_child(open_button)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -310.0
	_panel.offset_top = 14.0
	_panel.offset_right = -14.0
	_panel.offset_bottom = 320.0
	_panel.visible = false
	layer.add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var heading := Label.new()
	heading.text = "فرماندهی هفت شاخه ارتش"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(heading)
	var close_button := Button.new()
	close_button.text = "×"
	close_button.pressed.connect(func(): _panel.visible = false)
	header.add_child(close_button)
	open_button.pressed.connect(_toggle_panel)

	_branch_picker = OptionButton.new()
	for branch in BRANCHES:
		_branch_picker.add_item(branch)
	column.add_child(_branch_picker)

	_target_picker = OptionButton.new()
	for target_name in TARGETS.keys():
		_target_picker.add_item(target_name)
	column.add_child(_target_picker)

	_mission_picker = OptionButton.new()
	_mission_picker.add_item("گشت شهری")
	_mission_picker.add_item("امداد و پشتیبانی")
	_mission_picker.add_item("ترابری")
	_mission_picker.add_item("رژه")
	_mission_picker.add_item("هشدار انتزاعی")
	column.add_child(_mission_picker)

	_dispatch_button = Button.new()
	_dispatch_button.text = "اعزام یگان"
	_dispatch_button.pressed.connect(_dispatch_mission)
	column.add_child(_dispatch_button)

	var recall_button := Button.new()
	recall_button.text = "بازگشت به ستاد"
	recall_button.pressed.connect(_recall_unit)
	column.add_child(recall_button)

	_status = Label.new()
	_status.text = "وضعیت: آماده در ستاد"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)

func set_map_destination(destination_name: String, world_position: Vector3) -> void:
	_map_destinations[destination_name] = world_position
	var found := false
	for i in range(_target_picker.item_count):
		if _target_picker.get_item_text(i) == destination_name:
			_target_picker.select(i)
			found = true
			break
	if not found:
		_target_picker.add_item(destination_name)
		_target_picker.select(_target_picker.item_count - 1)
	if is_instance_valid(_status):
		_status.text = "مقصد از نقشه انتخاب شد: %s. اکنون نوع مأموریت را انتخاب و اعزام کن." % destination_name

func _dispatch_mission() -> void:
	if not _has_selected_branch_access():
		_status.text = "برای این شاخه، فرمانده منصوب‌شده یا فرمانده کل لازم است."
		return
	if _mission_active:
		_status.text = "یک مأموریت در حال اجراست."
		return
	_branch_name = _branch_picker.get_item_text(_branch_picker.selected)
	var target_name := _target_picker.get_item_text(_target_picker.selected)
	_target_position = _map_destinations[target_name] if _map_destinations.has(target_name) else TARGETS[target_name]
	_route_points.clear()
	_route_points.append(_unit.global_position)
	_unit.set_meta("route_points", _route_points)
	_mission_name = _mission_picker.get_item_text(_mission_picker.selected)
	_mission_active = true
	_dispatch_button.disabled = true
	_status.text = "یگان %s در مأموریت «%s» به مقصد «%s» اعزام شد." % [_branch_name, _mission_name, target_name]
	_update_unit_info("در حال حرکت به %s | مأموریت: %s | شاخه: %s" % [target_name, _mission_name, _branch_name])

func _recall_unit() -> void:
	if _mission_active:
		_target_position = Vector3(-8, 0, -50)
		_mission_name = "بازگشت به ستاد"
		_status.text = "فرمان بازگشت صادر شد."
		_update_unit_info("در حال بازگشت به ستاد")
	else:
		_status.text = "یگان در حال حاضر در مأموریت نیست."

func _update_unit_info(value: String) -> void:
	if is_instance_valid(_unit):
		_unit.set_meta("unit_info", value)

func _process(delta: float) -> void:
	if not _mission_active or not is_instance_valid(_unit):
		return
	var current := _unit.position
	var next := current.move_toward(_target_position, UNIT_SPEED * delta)
	_unit.position = next
	if _route_points.is_empty() or _route_points[_route_points.size() - 1].distance_to(_unit.global_position) >= 1.5:
		_route_points.append(_unit.global_position)
		_unit.set_meta("route_points", _route_points)
	if current.distance_to(_target_position) <= UNIT_SPEED * delta + 0.05:
		_unit.position = _target_position
		if _route_points.is_empty() or _route_points[_route_points.size() - 1] != _unit.global_position:
			_route_points.append(_unit.global_position)
		_unit.set_meta("route_points", _route_points)
		_mission_active = false
		_dispatch_button.disabled = false
		_status.text = "وضعیت: مأموریت تکمیل شد."
		_update_unit_info("مأموریت تکمیل شد | موقعیت فعلی: %s" % str(_unit.position))
