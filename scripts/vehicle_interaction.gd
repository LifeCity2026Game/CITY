extends Node3D
class_name LifeCityVehicleSystems
## Reusable interactive controls for LIFE CITY vehicles.

signal door_state_changed(door_name: String, is_open: bool)
signal climate_changed(is_on: bool, mode: String, temperature_c: float, fan_level: int)
signal window_state_changed(window_name: String, is_open: bool)
signal engine_state_changed(is_running: bool)
signal headlights_state_changed(is_on: bool)

@export var door_pivots: Dictionary = {}
@export var hood_pivot: Node3D
@export var trunk_pivot: Node3D
@export var window_nodes: Dictionary = {}
@export var headlight_nodes: Array[SpotLight3D] = []
@export var cabin_fan: Node3D
@export var show_touch_panel: bool = false

@export_range(16.0, 30.0, 0.5) var temperature_c: float = 22.0
@export_range(0, 5, 1) var fan_level: int = 0
@export_enum("off", "cool", "heat", "vent") var climate_mode: String = "off"

var engine_running := false
var headlights_on := false
var cabin_temperature_c := 24.0
var _door_open: Dictionary = {}
var _window_open: Dictionary = {}
var _hood_open := false
var _trunk_open := false
var _fan_spin := 0.0
var _climate_label: Label

const DOOR_OPEN_ANGLE := deg_to_rad(62.0)
const PANEL_TWEEN_TIME := 0.35
const AMBIENT_CABIN_TEMPERATURE := 24.0

func _ready() -> void:
	for key in door_pivots.keys():
		_door_open[String(key)] = false
	for key in window_nodes.keys():
		_window_open[String(key)] = false
	for light in headlight_nodes:
		if is_instance_valid(light):
			light.visible = false
	if show_touch_panel:
		_create_touch_panel()
	_emit_climate()

func toggle_engine() -> void:
	engine_running = not engine_running
	if not engine_running:
		climate_mode = "off"
		fan_level = 0
	engine_state_changed.emit(engine_running)
	_emit_climate()

func toggle_headlights() -> void:
	headlights_on = not headlights_on
	for light in headlight_nodes:
		if is_instance_valid(light):
			light.visible = headlights_on
	headlights_state_changed.emit(headlights_on)
	_emit_climate()

func toggle_door(door_name: String) -> void:
	var pivot := door_pivots.get(door_name) as Node3D
	if pivot == null:
		push_warning("Door pivot not assigned: " + door_name)
		return
	var opening := not bool(_door_open.get(door_name, false))
	_door_open[door_name] = opening
	var side_angle := DOOR_OPEN_ANGLE if door_name.ends_with("L") else -DOOR_OPEN_ANGLE
	_animate_rotation(pivot, Vector3(0.0, side_angle if opening else 0.0, 0.0))
	door_state_changed.emit(door_name, opening)

func toggle_hood() -> void:
	if hood_pivot == null:
		return
	_hood_open = not _hood_open
	_animate_rotation(hood_pivot, Vector3(deg_to_rad(-55.0) if _hood_open else 0.0, 0.0, 0.0))

func toggle_trunk() -> void:
	if trunk_pivot == null:
		return
	_trunk_open = not _trunk_open
	_animate_rotation(trunk_pivot, Vector3(deg_to_rad(48.0) if _trunk_open else 0.0, 0.0, 0.0))

func toggle_window(window_name: String) -> void:
	var pane := window_nodes.get(window_name) as Node3D
	if pane == null:
		push_warning("Window node not assigned: " + window_name)
		return
	var opening := not bool(_window_open.get(window_name, false))
	_window_open[window_name] = opening
	var target := pane.position
	target.y += -0.22 if opening else 0.22
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(pane, "position", target, PANEL_TWEEN_TIME)
	window_state_changed.emit(window_name, opening)

func set_climate(mode: String) -> void:
	if not ["off", "cool", "heat", "vent"].has(mode):
		return
	if mode != "off" and not engine_running:
		return
	climate_mode = mode
	_emit_climate()

func toggle_ac() -> void:
	if not engine_running:
		return
	climate_mode = "off" if climate_mode == "cool" else "cool"
	if climate_mode != "off" and fan_level == 0:
		fan_level = 2
	_emit_climate()

func toggle_heater() -> void:
	if not engine_running:
		return
	climate_mode = "off" if climate_mode == "heat" else "heat"
	if climate_mode != "off" and fan_level == 0:
		fan_level = 2
	_emit_climate()

func set_temperature(value: float) -> void:
	temperature_c = clampf(value, 16.0, 30.0)
	_emit_climate()

func set_fan_level(value: int) -> void:
	if not engine_running:
		return
	fan_level = clampi(value, 0, 5)
	if fan_level > 0 and climate_mode == "off":
		climate_mode = "vent"
	if fan_level == 0 and climate_mode == "vent":
		climate_mode = "off"
	_emit_climate()

func _emit_climate() -> void:
	if climate_mode == "off":
		fan_level = 0
	climate_changed.emit(climate_mode != "off", climate_mode, temperature_c, fan_level)
	if is_instance_valid(_climate_label):
		_climate_label.text = "موتور: %s | چراغ: %s\nتهویه: %s | کابین: %.1f°C | هدف: %.1f°C | فن: %d/5" % [
			"روشن" if engine_running else "خاموش",
			"روشن" if headlights_on else "خاموش",
			climate_mode, cabin_temperature_c, temperature_c, fan_level
		]

func _process(delta: float) -> void:
	var target_temperature := AMBIENT_CABIN_TEMPERATURE
	if engine_running and climate_mode in ["cool", "heat"] and fan_level > 0:
		target_temperature = temperature_c
	elif engine_running and climate_mode == "vent":
		target_temperature = AMBIENT_CABIN_TEMPERATURE
	var cooling_rate := 0.012 * float(maxi(fan_level, 1))
	cabin_temperature_c = move_toward(cabin_temperature_c, target_temperature, delta * cooling_rate)
	if cabin_fan != null and engine_running and climate_mode != "off" and fan_level > 0:
		_fan_spin += delta * float(fan_level) * 5.0
		cabin_fan.rotation.y = _fan_spin
	if is_instance_valid(_climate_label):
		_emit_climate()

func _animate_rotation(part: Node3D, target_rotation: Vector3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(part, "rotation", target_rotation, PANEL_TWEEN_TIME)

func _create_touch_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "VehicleTouchControls"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.offset_left = -330.0
	panel.offset_top = -355.0
	panel.offset_right = -14.0
	panel.offset_bottom = -14.0
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "کنترل خودرو"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	_climate_label = Label.new()
	_climate_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_climate_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_climate_label)
	_add_button_row(column, [
		["استارت / خاموش", func(): toggle_engine()],
		["چراغ جلو", func(): toggle_headlights()]
	])
	_add_button_row(column, [
		["در جلو چپ", func(): toggle_door("frontL")],
		["در جلو راست", func(): toggle_door("frontR")]
	])
	_add_button_row(column, [
		["در عقب چپ", func(): toggle_door("rearL")],
		["در عقب راست", func(): toggle_door("rearR")]
	])
	_add_button_row(column, [
		["کاپوت", func(): toggle_hood()],
		["صندوق", func(): toggle_trunk()]
	])
	_add_button_row(column, [
		["شیشه چپ", func(): toggle_window("left")],
		["شیشه راست", func(): toggle_window("right")]
	])
	_add_button_row(column, [
		["کولر", func(): toggle_ac()],
		["بخاری", func(): toggle_heater()]
	])
	_add_button_row(column, [
		["دما −", func(): set_temperature(temperature_c - 0.5)],
		["دما +", func(): set_temperature(temperature_c + 0.5)],
		["فن −", func(): set_fan_level(fan_level - 1)],
		["فن +", func(): set_fan_level(fan_level + 1)]
	])
	_emit_climate()

func _add_button_row(parent: VBoxContainer, entries: Array) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	for entry in entries:
		var button := Button.new()
		button.text = String(entry[0])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 38)
		button.pressed.connect(entry[1])
		row.add_child(button)
