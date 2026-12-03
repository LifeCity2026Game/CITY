extends Node3D
class_name LifeCityArmyCommand
## Fictional, high-level mission dispatch for LIFE CITY. No real-world tactics.

const BASE_POSITION := Vector3(0.0, 0.15, -50.0)
const TARGETS := {
	"مرکز شهر": Vector3(0.0, 0.15, 0.0),
	"منطقه شمالی": Vector3(0.0, 0.15, -88.0),
	"منطقه صنعتی": Vector3(72.0, 0.15, 36.0)
}
const UNIT_SPEED := 7.0

var _unit: Node3D
var _target_position := Vector3.ZERO
var _mission_active := false
var _status: Label
var _target_picker: OptionButton
var _mission_picker: OptionButton
var _dispatch_button: Button

func _ready() -> void:
	_build_unit()
	_build_panel()

func _build_unit() -> void:
	_unit = Node3D.new()
	_unit.name = "StoryMissionUnit"
	_unit.position = BASE_POSITION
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
	label.text = "یگان مأموریت داستانی"
	label.position.y = 1.25
	label.font_size = 18
	_unit.add_child(label)

func _build_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ArmyCommandUI"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -300.0
	panel.offset_top = 14.0
	panel.offset_right = -14.0
	panel.offset_bottom = 240.0
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "فرماندهی مأموریت‌های داستانی"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	_target_picker = OptionButton.new()
	for target_name in TARGETS.keys():
		_target_picker.add_item(target_name)
	column.add_child(_target_picker)
	_mission_picker = OptionButton.new()
	_mission_picker.add_item("گشت")
	_mission_picker.add_item("دفاع")
	_mission_picker.add_item("عملیات داستانی")
	column.add_child(_mission_picker)
	_dispatch_button = Button.new()
	_dispatch_button.text = "اعزام یگان"
	_dispatch_button.pressed.connect(_dispatch_mission)
	column.add_child(_dispatch_button)
	_status = Label.new()
	_status.text = "وضعیت: آماده در ستاد"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)

func _dispatch_mission() -> void:
	if _mission_active:
		_status.text = "وضعیت: مأموریت قبلی هنوز در حال اجراست."
		return
	var target_name := _target_picker.get_item_text(_target_picker.selected)
	_target_position = TARGETS[target_name]
	_mission_active = true
	_dispatch_button.disabled = true
	var mission_name := _mission_picker.get_item_text(_mission_picker.selected)
	_status.text = "وضعیت: مأموریت «%s» به مقصد «%s» اعزام شد." % [mission_name, target_name]

func _process(delta: float) -> void:
	if not _mission_active or not is_instance_valid(_unit):
		return
	var current := _unit.position
	var next := current.move_toward(_target_position, UNIT_SPEED * delta)
	_unit.position = next
	if current.distance_to(_target_position) <= UNIT_SPEED * delta + 0.05:
		_unit.position = _target_position
		_mission_active = false
		_dispatch_button.disabled = false
		_status.text = "وضعیت: مأموریت در مقصد ثبت و تکمیل شد."
