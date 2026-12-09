extends CharacterBody3D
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
@export_range(60.0, 400.0, 1.0) var max_speed_kmh: float = 180.0
@export_range(2.0, 12.0, 0.1) var acceleration_mps2: float = 4.2
@export_range(5.0, 16.0, 0.1) var brake_mps2: float = 9.0
@export_range(2.0, 12.0, 0.1) var lateral_grip: float = 6.5
@export_range(2.0, 4.0, 0.05) var wheelbase_m: float = 2.6
@export_range(20.0, 42.0, 1.0) var max_steering_angle_deg: float = 33.0
@export_range(15.0, 45.0, 1.0) var max_reverse_kmh: float = 28.0
var vehicle_health: float = 100.0
var _physics_body: CharacterBody3D
var _health_label: Label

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
	_physics_body = self as CharacterBody3D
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
	if not engine_running and vehicle_health <= 0.0:
		return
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

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_physics_body):
		return
	var vertical_speed := _physics_body.velocity.y
	if _physics_body.is_on_floor():
		vertical_speed = -0.1
	else:
		vertical_speed -= float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)) * delta
	var forward := -global_transform.basis.z.normalized()
	var right := global_transform.basis.x.normalized()
	var planar_velocity := Vector3(_physics_body.velocity.x, 0.0, _physics_body.velocity.z)
	var forward_speed := planar_velocity.dot(forward)
	var lateral_speed := planar_velocity.dot(right)
	var target_speed := 0.0
	if _driver_active and engine_running and vehicle_health > 0.0 and _throttle:
		if transmission_mode == "automatic":
			if _gear == 1:
				target_speed = max_speed_kmh / 3.6
			elif _gear == -1:
				target_speed = -max_reverse_kmh / 3.6
		elif not _clutch_pressed:
			if _gear > 0:
				var gear_ratios := [0.0, 0.24, 0.42, 0.62, 0.82, 1.0]
				target_speed = (max_speed_kmh / 3.6) * float(gear_ratios[clampi(_gear, 1, 5)])
			elif _gear == -1:
				target_speed = -max_reverse_kmh / 3.6
	if _brake:
		forward_speed = move_toward(forward_speed, 0.0, brake_mps2 * delta)
	elif _parking_brake:
		forward_speed = move_toward(forward_speed, 0.0, brake_mps2 * 1.7 * delta)
	else:
		var rate := acceleration_mps2 if absf(target_speed) > absf(forward_speed) else 0.85
		forward_speed = move_toward(forward_speed, target_speed, rate * delta)
	var speed_ratio := clampf(absf(forward_speed) / maxf(max_speed_kmh / 3.6, 1.0), 0.0, 1.0)
	lateral_speed = move_toward(lateral_speed, 0.0, lateral_grip * (0.55 + speed_ratio * 0.45) * delta)
	if _driver_active and absf(forward_speed) > 0.35:
		var steer_angle := deg_to_rad(max_steering_angle_deg) * _steer
		var yaw_rate := forward_speed * tan(steer_angle) / maxf(wheelbase_m, 1.5)
		_physics_body.rotate_y(-yaw_rate * delta)
		forward = -global_transform.basis.z.normalized()
		right = global_transform.basis.x.normalized()
	_physics_body.velocity = forward * forward_speed + right * lateral_speed + Vector3.UP * vertical_speed
	var impact_speed_before := planar_velocity.length()
	_physics_body.move_and_slide()
	_vehicle_speed = _physics_body.velocity.dot(-global_transform.basis.z.normalized())
	if _driver_active and impact_speed_before > 9.0 and _physics_body.get_slide_collision_count() > 0:
		for collision_index in range(_physics_body.get_slide_collision_count()):
			var collision := _physics_body.get_slide_collision(collision_index)
			if collision.get_normal().y < 0.55:
				var impact_loss := impact_speed_before - Vector2(_physics_body.velocity.x, _physics_body.velocity.z).length()
				if impact_loss > 2.0:
					apply_damage(minf(35.0, impact_loss * 1.4))
				break

func _process(delta: float) -> void:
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

func set_gear(value: int) -> bool:
	if transmission_mode == "automatic":
		if [-1, 0, 1, 2].has(value):
			_gear = value
			return true
		return false
	if not _clutch_pressed or absf(_vehicle_speed) > 2.0:
		return false
	_gear = clampi(value, -1, 5)
	return true

func set_clutch_pressed(value: bool) -> void:
	_clutch_pressed = value

func apply_damage(amount: float) -> void:
	vehicle_health = clampf(vehicle_health - maxf(amount, 0.0), 0.0, 100.0)
	if vehicle_health <= 0.0:
		engine_running = false
		_throttle = false
	if is_instance_valid(_health_label):
		_health_label.text = "سلامت خودرو: %d%%" % int(vehicle_health)

func repair_vehicle() -> void:
	vehicle_health = 100.0
	if is_instance_valid(_health_label):
		_health_label.text = "سلامت خودرو: 100%%"

func _create_touch_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "VehicleTouchControls"
	add_child(layer)
	var panel := PanelContainer.new()
	_service_panel = panel
	panel.visible = false
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.offset_left = -360.0
	panel.offset_top = -430.0
	panel.offset_right = -14.0
	panel.offset_bottom = -14.0
	layer.add_child(panel)
	var service_scroll := ScrollContainer.new()
	service_scroll.custom_minimum_size = Vector2(330.0, 400.0)
	panel.add_child(service_scroll)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	service_scroll.add_child(column)
	var heading := Label.new()
	heading.text = "کنترل خودرو"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	_service_status = Label.new()
	_service_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_service_status.text = "قیمت: %s | سلامت: %d%%" % [str(get_meta("vehicle_price", 0)), int(vehicle_health)]
	column.add_child(_service_status)
	_purchase_pin = LineEdit.new()
	_purchase_pin.placeholder_text = "PIN بانکی برای خرید یا تعمیر"
	_purchase_pin.max_length = 8
	column.add_child(_purchase_pin)
	if bool(get_meta("can_purchase_vehicle", false)):
		var buy_button := Button.new()
		buy_button.text = "خرید خودرو و صدور سند"
		buy_button.pressed.connect(_request_purchase)
		column.add_child(buy_button)
	var repair_button := Button.new()
	repair_button.text = "تعمیر کامل خودرو"
	repair_button.pressed.connect(_request_repair)
	column.add_child(repair_button)
	_health_label = Label.new()
	_health_label.text = "سلامت خودرو: %d%%" % int(vehicle_health)
	column.add_child(_health_label)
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
	_drive_panel.offset_left = -360.0
	_drive_panel.offset_top = -300.0
	_drive_panel.offset_right = -14.0
	_drive_panel.offset_bottom = -14.0
	_drive_panel.visible = false
	layer.add_child(_drive_panel)
	var drive_scroll := ScrollContainer.new()
	drive_scroll.custom_minimum_size = Vector2(330.0, 270.0)
	_drive_panel.add_child(drive_scroll)
	var drive_column := VBoxContainer.new()
	drive_column.add_theme_constant_override("separation", 4)
	drive_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drive_scroll.add_child(drive_column)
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
	gear_select.item_selected.connect(func(index: int):
		if not set_gear(gear_select.get_item_id(index)):
			for option_index in range(gear_select.item_count):
				if gear_select.get_item_id(option_index) == _gear:
					gear_select.select(option_index)
					break
	)
	gear_row.add_child(gear_select)
	var clutch_button := Button.new()
	clutch_button.text = "کلاچ"
	clutch_button.toggle_mode = true
	clutch_button.button_pressed = true
	clutch_button.visible = transmission_mode == "manual"
	clutch_button.toggled.connect(func(pressed: bool): set_clutch_pressed(pressed))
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

func _request_repair() -> void:
	var game_root := get_parent()
	if game_root == null:
		return
	var success := bool(game_root.call("repair_vehicle", self, _purchase_pin.text))
	_service_status.text = "تعمیر کامل انجام شد." if success else "تعمیر انجام نشد؛ PIN، موجودی یا سلامت خودرو را بررسی کن."
	if success:
		_purchase_pin.clear()
