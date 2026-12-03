extends Node3D
class_name LifeCityVehicleSystems
## Reusable interaction controller for LIFE CITY vehicles.
## Attach to a vehicle root. Assign door pivots and optional visual nodes in the Inspector.

signal door_state_changed(door_name: String, is_open: bool)
signal climate_changed(is_on: bool, mode: String, temperature_c: float, fan_level: int)
signal window_state_changed(window_name: String, is_open: bool)

@export var door_pivots: Dictionary = {}
@export var hood_pivot: Node3D
@export var trunk_pivot: Node3D
@export var window_nodes: Dictionary = {}
@export var cabin_fan: Node3D
@export var engine_running: bool = false

@export_range(16.0, 30.0, 0.5) var temperature_c: float = 22.0
@export_range(0, 5, 1) var fan_level: int = 0
@export_enum("off", "cool", "heat", "vent") var climate_mode: String = "off"

var _door_open: Dictionary = {}
var _window_open: Dictionary = {}
var _hood_open := false
var _trunk_open := false
var _fan_spin := 0.0

const DOOR_OPEN_ANGLE := deg_to_rad(62.0)
const PANEL_TWEEN_TIME := 0.35

func _ready() -> void:
	for key in door_pivots.keys():
		_door_open[String(key)] = false
	for key in window_nodes.keys():
		_window_open[String(key)] = false

func toggle_door(door_name: String) -> void:
	var pivot: Node3D = door_pivots.get(door_name) as Node3D
	if pivot == null:
		push_warning("Door pivot not assigned: " + door_name)
		return
	var opening := not bool(_door_open.get(door_name, false))
	_door_open[door_name] = opening
	_rotate_part(pivot, Vector3(0.0, DOOR_OPEN_ANGLE if opening else 0.0, 0.0))
	door_state_changed.emit(door_name, opening)

func toggle_hood() -> void:
	if hood_pivot == null:
		return
	_hood_open = not _hood_open
	_rotate_part(hood_pivot, Vector3(deg_to_rad(-55.0) if _hood_open else 0.0, 0.0, 0.0))

func toggle_trunk() -> void:
	if trunk_pivot == null:
		return
	_trunk_open = not _trunk_open
	_rotate_part(trunk_pivot, Vector3(deg_to_rad(48.0) if _trunk_open else 0.0, 0.0, 0.0))

func toggle_window(window_name: String) -> void:
	var pane: Node3D = window_nodes.get(window_name) as Node3D
	if pane == null:
		push_warning("Window node not assigned: " + window_name)
		return
	var opening := not bool(_window_open.get(window_name, false))
	_window_open[window_name] = opening
	var target := pane.position
	target.y += -0.22 if opening else 0.22
	var tween := create_tween()
	tween.tween_property(pane, "position", target, PANEL_TWEEN_TIME)
	window_state_changed.emit(window_name, opening)

func set_climate(mode: String) -> void:
	if not ["off", "cool", "heat", "vent"].has(mode):
		return
	climate_mode = mode
	_emit_climate()

func toggle_ac() -> void:
	climate_mode = "off" if climate_mode == "cool" else "cool"
	_emit_climate()

func toggle_heater() -> void:
	climate_mode = "off" if climate_mode == "heat" else "heat"
	_emit_climate()

func set_temperature(value: float) -> void:
	temperature_c = clampf(value, 16.0, 30.0)
	_emit_climate()

func set_fan_level(value: int) -> void:
	fan_level = clampi(value, 0, 5)
	_emit_climate()

func _emit_climate() -> void:
	if climate_mode == "off":
		fan_level = 0
	climate_changed.emit(climate_mode != "off", climate_mode, temperature_c, fan_level)

func _process(delta: float) -> void:
	if cabin_fan != null and climate_mode != "off" and fan_level > 0:
		_fan_spin += delta * float(fan_level) * 5.0
		cabin_fan.rotation.y = _fan_spin

func _rotate_part(part: Node3D, target_rotation: Vector3) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(part, "rotation", target_rotation, PANEL_TWEEN_TIME)
