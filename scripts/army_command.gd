extends Node3D
class_name LifeCityArmyCommand

# Gameplay-only, non-combat command layer. Branches are restricted to their
# world domains; no real-world tactical or weapons simulation is implemented.
const BRANCHES := {
	"زمینی": {"role":"فرمانده نیروی زمینی", "domain":"land", "color":Color(0.25,0.58,0.34)},
	"هوایی": {"role":"فرمانده نیروی هوایی", "domain":"air", "color":Color(0.25,0.65,0.9)},
	"دریایی": {"role":"فرمانده نیروی دریایی", "domain":"water", "color":Color(0.12,0.42,0.78)},
	"فضایی": {"role":"فرمانده نیروی فضایی", "domain":"orbital", "color":Color(0.48,0.42,0.78)},
	"گارد ملی": {"role":"فرمانده گارد ملی", "domain":"land", "color":Color(0.78,0.62,0.22)},
	"گارد ساحلی": {"role":"فرمانده گارد ساحلی", "domain":"coast", "color":Color(0.18,0.72,0.76)},
	"تفنگداران دریایی": {"role":"فرمانده تفنگداران دریایی", "domain":"coastal", "color":Color(0.62,0.48,0.32)}
}
const TARGETS := {
	"ستاد ارتش": {"position":Vector3(0,0,-50), "domain":"land"},
	"مرکز شهر": {"position":Vector3(0,0,0), "domain":"land"},
	"منطقه شمالی": {"position":Vector3(72,0,-72), "domain":"land"},
	"منطقه صنعتی": {"position":Vector3(-72,0,72), "domain":"land"},
	"پایگاه شرقی": {"position":Vector3(72,0,48), "domain":"land"}
}
const MISSIONS := ["گشت شهری", "امداد و نجات", "ترابری و پشتیبانی", "تخلیه اضطراری", "حفاظت از زیرساخت", "رژه"]
const UNIT_SPEED := 7.0

var _branch_picker: OptionButton
var _target_picker: OptionButton
var _mission_picker: OptionButton
var _dispatch_button: Button
var _status: Label
var _panel: PanelContainer
var _units: Dictionary = {}
var _active_branch := ""
var _active_target := Vector3.ZERO
var _active_mission := ""
var _active_target_name := ""
var _mission_active := false
var _map_destinations: Dictionary = {}

func _ready() -> void:
	_create_branch_units()
	_build_panel()

func _has_role(role_name: String) -> bool:
	var services := get_parent().get_node_or_null("CityServices")
	if services == null:
		return false
	return services.has_permission("PLAYER-001", "army.command") or services.has_role("PLAYER-001", "فرمانده ارتش") or services.has_role("PLAYER-001", role_name)

func _has_any_command_access() -> bool:
	if _has_role("فرمانده ارتش"):
		return true
	for branch_name in BRANCHES:
		if _has_role(String(BRANCHES[branch_name]["role"])):
			return true
	return false

func open_panel() -> void:
	if not _has_any_command_access():
		_status.text = "دسترسی فرماندهی برای این حساب ثبت نشده است."
		return
	_panel.visible = true
	_update_status("مرکز فرماندهی آماده است.")

func _toggle_panel() -> void:
	if _panel.visible:
		_panel.visible = false
	else:
		open_panel()

func _create_branch_units() -> void:
	for branch_name in BRANCHES:
		var unit := Node3D.new()
		unit.name = "ArmyUnit_" + branch_name
		unit.position = Vector3(-8, 0, -50) + Vector3(_units.size() * 2.0, 0, 0)
		unit.add_to_group("army_units")
		unit.set_meta("branch", branch_name)
		unit.set_meta("domain", BRANCHES[branch_name]["domain"])
		unit.set_meta("unit_info", "آماده در ستاد")
		add_child(unit)
		var mesh_instance := MeshInstance3D.new()
		var mesh := CapsuleMesh.new()
		mesh.radius = 0.42
		mesh.height = 1.15
		mesh_instance.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = BRANCHES[branch_name]["color"]
		material.roughness = 0.8
		mesh_instance.material_override = material
		unit.add_child(mesh_instance)
		var label := Label3D.new()
		label.text = branch_name
		label.position.y = 1.25
		label.font_size = 16
		unit.add_child(label)
		_units[branch_name] = {"node":unit, "home":unit.position, "route":PackedVector3Array()}

func _build_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ArmyCommandUI"
	add_child(layer)
	var open_button := Button.new()
	open_button.name = "OpenArmyButton"
	open_button.text = "فرماندهی ارتش"
	open_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	open_button.offset_left = 18.0
	open_button.offset_top = 78.0
	open_button.offset_right = 188.0
	open_button.offset_bottom = 122.0
	open_button.custom_minimum_size = Vector2(170, 44)
	layer.add_child(open_button)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -330.0
	_panel.offset_top = 14.0
	_panel.offset_right = -14.0
	_panel.offset_bottom = 390.0
	_panel.visible = false
	layer.add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var heading := Label.new()
	heading.text = "فرماندهی شاخه‌های ارتش"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(heading)
	var close_button := Button.new()
	close_button.text = "×"
	close_button.pressed.connect(func(): _panel.visible = false)
	header.add_child(close_button)
	open_button.pressed.connect(_toggle_panel)

	_branch_picker = OptionButton.new()
	for branch_name in BRANCHES:
		_branch_picker.add_item(branch_name)
	column.add_child(_branch_picker)
	_target_picker = OptionButton.new()
	for target_name in TARGETS:
		_target_picker.add_item(target_name)
	column.add_child(_target_picker)
	_mission_picker = OptionButton.new()
	for mission in MISSIONS:
		_mission_picker.add_item(mission)
	column.add_child(_mission_picker)
	_dispatch_button = Button.new()
	_dispatch_button.text = "اعزام مأموریت غیررزمی"
	_dispatch_button.pressed.connect(_dispatch_mission)
	column.add_child(_dispatch_button)
	var recall_button := Button.new()
	recall_button.text = "بازگشت به پایگاه"
	recall_button.pressed.connect(_recall_unit)
	column.add_child(recall_button)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	_update_status("آماده. هر شاخه فقط در حوزه جغرافیایی خودش فعالیت می‌کند.")

func _update_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message

func set_map_destination(destination_name: String, world_position: Vector3) -> void:
	_map_destinations[destination_name] = {"position":world_position, "domain":"land"}
	for i in range(_target_picker.item_count):
		if _target_picker.get_item_text(i) == destination_name:
			_target_picker.select(i)
			_update_status("مقصد نقشه انتخاب شد: " + destination_name)
			return
	_target_picker.add_item(destination_name)
	_target_picker.select(_target_picker.item_count - 1)
	_update_status("مقصد نقشه انتخاب شد: " + destination_name)

func _selected_target() -> Dictionary:
	var name := _target_picker.get_item_text(_target_picker.selected)
	if _map_destinations.has(name):
		return _map_destinations[name]
	return TARGETS.get(name, {})

func _dispatch_mission() -> void:
	var branch_name := _branch_picker.get_item_text(_branch_picker.selected)
	var branch: Dictionary = BRANCHES[branch_name]
	if not _has_role(String(branch["role"])):
		_update_status("برای این شاخه مجوز فرماندهی ندارید.")
		return
	if _mission_active:
		_update_status("این سامانه در حال اجرای یک مأموریت است.")
		return
	var target := _selected_target()
	if target.is_empty():
		_update_status("مقصد معتبر نیست.")
		return
	var mission := _mission_picker.get_item_text(_mission_picker.selected)
	var domain := String(branch["domain"])
	var target_domain := String(target.get("domain", "land"))
	if not _is_domain_compatible(domain, target_domain):
		_update_status("اعزام رد شد: حوزه فعالیت شاخه «%s» با محدوده مقصد سازگار نیست." % branch_name)
		return
	if domain in ["water", "coast", "coastal", "air", "orbital"]:
		_update_status("برای این شاخه هنوز محیط جغرافیایی متناظر در نقشه بازی ساخته نشده است؛ مأموریت اجرا نشد.")
		return
	_active_branch = branch_name
	_active_target = target["position"]
	_active_target_name = _target_picker.get_item_text(_target_picker.selected)
	_active_mission = mission
	_mission_active = true
	_dispatch_button.disabled = true
	var unit: Node3D = _units[branch_name]["node"]
	unit.set_meta("unit_info", "در حال اجرای %s به مقصد %s" % [mission, _active_target_name])
	_update_status("یگان %s برای مأموریت «%s» به «%s» حرکت کرد." % [branch_name, mission, _active_target_name])

func _is_domain_compatible(branch_domain: String, target_domain: String) -> bool:
	if branch_domain == "land":
		return target_domain == "land"
	if branch_domain == "water":
		return target_domain == "water"
	if branch_domain == "air":
		return target_domain == "air"
	if branch_domain == "orbital":
		return target_domain == "orbital"
	if branch_domain == "coast":
		return target_domain == "coast" or target_domain == "water"
	if branch_domain == "coastal":
		return target_domain == "coast" or target_domain == "water"
	return false

func _recall_unit() -> void:
	if not _mission_active:
		_update_status("هیچ مأموریتی در حال اجرا نیست.")
		return
	var entry: Dictionary = _units[_active_branch]
	_active_target = entry["home"]
	_active_target_name = "پایگاه"
	_active_mission = "بازگشت به پایگاه"
	_update_status("فرمان بازگشت یگان %s صادر شد." % _active_branch)

func _process(delta: float) -> void:
	if not _mission_active or not _units.has(_active_branch):
		return
	var entry: Dictionary = _units[_active_branch]
	var unit: Node3D = entry["node"]
	var current := unit.position
	unit.position = current.move_toward(_active_target, UNIT_SPEED * delta)
	var route: PackedVector3Array = entry["route"]
	if route.is_empty() or route[route.size() - 1].distance_to(unit.global_position) >= 1.5:
		route.append(unit.global_position)
		entry["route"] = route
		unit.set_meta("route_points", route)
	if unit.position.distance_to(_active_target) <= UNIT_SPEED * delta + 0.05:
		unit.position = _active_target
		unit.set_meta("unit_info", "مأموریت «%s» تکمیل شد؛ موقعیت: %s" % [_active_mission, _active_target_name])
		_mission_active = false
		_dispatch_button.disabled = false
		_update_status("مأموریت %s شاخه %s تکمیل شد." % [_active_mission, _active_branch])
