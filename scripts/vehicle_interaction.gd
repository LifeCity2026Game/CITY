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
@export var wiper_nodes: Array[Node3D] = []
@export var cabin_fan: Node3D
@export var steering_wheel: Node3D
@export var driver_arm_left: Node3D
@export var driver_arm_right: Node3D
@export var wheel_nodes: Array[Node3D] = []
@export var show_touch_panel: bool = false
@export_enum("manual", "automatic") var transmission_mode: String = "manual"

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
var _speed_label: Label
var _steering_control: Control
var _service_panel: PanelContainer
var _drive_panel: PanelContainer
var _service_toggle_button: Button
var _purchase_pin: LineEdit
var _service_status: Label
var _driver_active := false
var _throttle := false
var _brake := false
var _parking_brake := false
var _wipers_on := false
var _wiper_phase := 0.0
var _steer := 0.0
var _clutch_pressed := true
var _gear := 1
var _vehicle_speed := 0.0

const DOOR_OPEN_ANGLE := deg_to_rad(62.0)
const PANEL_TWEEN_TIME := 0.35
const AMBIENT_CABIN_TEMPERATURE := 24.0
const STEERING_CONTROL_SCRIPT = preload("res://scripts/vehicle_steering_control.gd")

func _ready() -> void:
	if transmission_mode == "automatic":
		_gear = 0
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

func toggle_wipers() -> void:
	_wipers_on = not _wipers_on
	if not _wipers_on:
		for wiper in wiper_nodes:
			if is_instance_valid(wiper):
				var tween := create_tween()
				tween.tween_property(wiper, "rotation:z", 0.0, 0.2)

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
	if _driver_active:
		var target_speed := 0.0
		if transmission_mode == "automatic":
			if engine_running and _throttle and _gear == 1:
				target_speed = 13.0
			elif engine_running and _throttle and _gear == -1:
				target_speed = -4.5
		else:
			var drive_allowed := not _clutch_pressed and engine_running
			if drive_allowed and _throttle:
				if _gear > 0:
					target_speed = 11.0 * float(_gear) / 5.0
				elif _gear == -1:
					target_speed = -3.5
		if _brake or _parking_brake:
			target_speed = 0.0
		var deceleration := 9.0 if _brake or _parking_brake else 2.2
		_vehicle_speed = move_toward(_vehicle_speed, target_speed, delta * deceleration)
	if is_instance_valid(steering_wheel):
		steering_wheel.rotation.z = lerpf(steering_wheel.rotation.z, -_steer * 0.72, delta * 7.5)
	if is_instance_valid(driver_arm_left):
		driver_arm_left.rotation.z = lerpf(driver_arm_left.rotation.z, -_steer * 0.28, delta * 7.5)
	if is_instance_valid(driver_arm_right):
		driver_arm_right.rotation.z = lerpf(driver_arm_right.rotation.z, -_steer * 0.28, delta * 7.5)
	for wheel in wheel_nodes:
		if not is_instance_valid(wheel):
			continue
		var wheel_name := String(wheel.name).to_lower()
		var is_front_wheel := wheel_name.begins_with("wheel_front") or wheel_name.contains("front") or wheel_name.ends_with("_fl") or wheel_name.ends_with("_fr")
		var steering_target := _steer * 0.34 if _driver_active and is_front_wheel else 0.0
		wheel.rotation.y = lerpf(wheel.rotation.y, steering_target, delta * 8.0)
		if _driver_active and absf(_vehicle_speed) > 0.05:
			var wheel_radius := float(wheel.get_meta("wheel_radius", 0.34))
			wheel.rotation.x += _vehicle_speed * delta / maxf(wheel_radius, 0.1)
	if _driver_active and absf(_vehicle_speed) > 0.05:
		rotate_y(-_steer * delta * 0.75 * clampf(absf(_vehicle_speed) / 5.0, 0.25, 1.0) * signf(_vehicle_speed))
		translate_object_local(Vector3(0.0, 0.0, -_vehicle_speed * delta))
	if _wipers_on:
		_wiper_phase += delta * 4.0
		for index in range(wiper_nodes.size()):
			var wiper := wiper_nodes[index]
			if is_instance_valid(wiper):
				wiper.rotation.z = sin(_wiper_phase + float(index) * 0.12) * 0.48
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
	if is_instance_valid(_speed_label):
		_speed_label.text = "سرعت: %d km/h" % int(absf(_vehicle_speed) * 3.6)

func _animate_rotation(part: Node3D, target_rotation: Vector3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(part, "rotation", target_rotation, PANEL_TWEEN_TIME)

func set_driver_mode(enabled: bool) -> void:
	_driver_active = enabled
	if is_instance_valid(_drive_panel):
		_drive_panel.visible = enabled
	if is_instance_valid(_service_panel):
		_service_panel.visible = false
	if is_instance_valid(_service_toggle_button):
		_service_toggle_button.visible = enabled
	_vehicle_speed = 0.0
	if not enabled:
		_throttle = false
		_brake = false
		_parking_brake = false
		_steer = 0.0

func set_throttle(value: bool) -> void:
	_throttle = value

func set_brake(value: bool) -> void:
	_brake = value

func set_parking_brake(value: bool) -> void:
	_parking_brake = value

func set_steering(value: float) -> void:
	_steer = clampf(value, -1.0, 1.0)

func toggle_clutch() -> void:
	_clutch_pressed = not _clutch_pressed

func set_gear(value: int) -> void:
	if transmission_mode == "automatic":
		if [-1, 0, 1, 2].has(value):
			_gear = value
	else:
		_gear = clampi(value, -1, 5)

func _create_touch_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "VehicleTouchControls"
	add_child(layer)
	var panel := PanelContainer.new()
	_service_panel = panel
	panel.visible = false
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
	_service_status = Label.new()
	_service_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_service_status.text = "قیمت: %s سکه" % str(get_meta("vehicle_price", 0))
	column.add_child(_service_status)
	if bool(get_meta("can_purchase_vehicle", false)):
		_purchase_pin = LineEdit.new()
		_purchase_pin.placeholder_text = "PIN بازی"
		_purchase_pin.max_length = 8
		column.add_child(_purchase_pin)
		var buy_button := Button.new()
		buy_button.text = "خرید خودرو و صدور سند"
		buy_button.pressed.connect(_request_purchase)
		column.add_child(buy_button)
	var spawn_button := Button.new()
	spawn_button.text = "احضار خودروی خریداری‌شده"
	spawn_button.pressed.connect(_request_spawn)
	column.add_child(spawn_button)
	_climate_label = Label.new()
	_climate_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_climate_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_climate_label)
	_add_button_row(column, [
		["استارت / خاموش", func(): toggle_engine()],
		["چراغ جلو", func(): toggle_headlights()],
		["برف‌پاک‌کن", func(): toggle_wipers()]
	])
	_add_button_row(column, [
		["در جلو چپ", func(): toggle_door("frontL")],
		["در جلو راست", func(): toggle_door("frontR")]
	])
	if door_pivots.has("rearL") and door_pivots.has("rearR"):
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
	var service_toggle := Button.new()
	_service_toggle_button = service_toggle
	service_toggle.text = "خدمات خودرو"
	service_toggle.set_anchors_preset(Control.PRESET_TOP_LEFT)
	service_toggle.position = Vector2(18, 18)
	service_toggle.size = Vector2(144, 46)
	service_toggle.visible = false
	service_toggle.pressed.connect(func():
		_service_panel.visible = not _service_panel.visible
		if _service_panel.visible:
			_drive_panel.visible = false
	)
	layer.add_child(service_toggle)
	_drive_panel = PanelContainer.new()
	_drive_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_drive_panel.offset_left = -330.0
	_drive_panel.offset_top = -190.0
	_drive_panel.offset_right = -14.0
	_drive_panel.offset_bottom = -14.0
	_drive_panel.visible = false
	layer.add_child(_drive_panel)
	var drive_column := VBoxContainer.new()
	drive_column.add_theme_constant_override("separation", 4)
	_drive_panel.add_child(drive_column)
	var drive_title := Label.new()
	drive_title.text = "رانندگی | فرمان، کلاچ، دنده و پدال‌ها"
	drive_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	drive_column.add_child(drive_title)
	var gear_row := HBoxContainer.new()
	drive_column.add_child(gear_row)
	var gear_select := OptionButton.new()
	if transmission_mode == "automatic":
		gear_select.add_item("P", 0)
		gear_select.add_item("R", -1)
		gear_select.add_item("N", 2)
		gear_select.add_item("D", 1)
		gear_select.select(0)
	else:
		gear_select.add_item("عقب", -1)
		gear_select.add_item("خلاص", 0)
		for gear in range(1, 6):
			gear_select.add_item("دنده %d" % gear, gear)
		gear_select.select(2)
	gear_select.item_selected.connect(func(index: int): set_gear(gear_select.get_item_id(index)))
	gear_row.add_child(gear_select)
	var clutch_button := Button.new()
	clutch_button.text = "کلاچ"
	clutch_button.toggle_mode = true
	clutch_button.button_pressed = true
	clutch_button.visible = transmission_mode == "manual"
	clutch_button.toggled.connect(func(_pressed: bool): toggle_clutch())
	gear_row.add_child(clutch_button)
	_speed_label = Label.new()
	_speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speed_label.text = "سرعت: ۰ km/h"
	drive_column.add_child(_speed_label)
	_add_button_row(drive_column, [
		["استارت / خاموش", func(): toggle_engine()],
		["ترمز دستی", func(): set_parking_brake(not _parking_brake)]
	])
	var pedal_row := HBoxContainer.new()
	drive_column.add_child(pedal_row)
	_add_hold_button(pedal_row, "گاز", func(v: bool): set_throttle(v))
	_add_hold_button(pedal_row, "ترمز", func(v: bool): set_brake(v))
	var steer_title := Label.new()
	steer_title.text = "فرمان لمسی | با رها کردن خودکار به مرکز برمی‌گردد"
	steer_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	drive_column.add_child(steer_title)
	_steering_control = Control.new()
	_steering_control.set_script(STEERING_CONTROL_SCRIPT)
	_steering_control.custom_minimum_size = Vector2(116.0, 116.0)
	_steering_control.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_steering_control.connect("steering_changed", func(value: float): set_steering(value))
	drive_column.add_child(_steering_control)
	_emit_climate()

func _add_hold_button(parent: HBoxContainer, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 38)
	button.button_down.connect(func(): callback.call(true))
	button.button_up.connect(func(): callback.call(false))
	parent.add_child(button)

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
func _request_purchase() -> void:
	var game_root := get_parent()
	if game_root == null:
		return
	var success := bool(game_root.call("purchase_vehicle", self, _purchase_pin.text))
	_service_status.text = "خرید انجام شد و سند صادر شد." if success else "خرید انجام نشد؛ PIN یا موجودی را بررسی کن."
	if success:
		_purchase_pin.clear()

func _request_spawn() -> void:
	var game_root := get_parent()
	if game_root == null:
		return
	var success := bool(game_root.call("spawn_owned_vehicle", self))
	_service_status.text = "خودرو احضار شد." if success else "خودرو متعلق به تو نیست یا سند آن قفل است."
