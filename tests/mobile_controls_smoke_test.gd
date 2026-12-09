extends SceneTree

func _initialize() -> void:
	call_deferred("_run_checks")

func _fail(message: String) -> void:
	push_error("MOBILE_CONTROLS_SMOKE_TEST_FAIL: " + message)
	quit(1)

func _run_checks() -> void:
	var player_script := load("res://scripts/player.gd")
	var player: Variant = CharacterBody3D.new()
	player.set_script(player_script)
	root.add_child(player)
	await process_frame

	var camera_pivot := player.get("camera_pivot") as Node3D
	if camera_pivot == null:
		_fail("Player camera pivot was not created")
		return

	# A touch that starts over the left joystick must not rotate the camera,
	# even if the finger later crosses the screen.
	var left_touch := InputEventScreenTouch.new()
	left_touch.pressed = true
	left_touch.index = 1
	left_touch.position = Vector2(100, 400)
	player._unhandled_input(left_touch)
	var left_drag := InputEventScreenDrag.new()
	left_drag.index = 1
	left_drag.position = Vector2(900, 400)
	left_drag.relative = Vector2(18, 0)
	player._unhandled_input(left_drag)
	if absf(camera_pivot.rotation.y) > 0.0001:
		_fail("Joystick finger incorrectly rotated the camera")
		return

	# A new gesture that begins on the right side should rotate smoothly.
	var right_touch := InputEventScreenTouch.new()
	right_touch.pressed = true
	right_touch.index = 2
	right_touch.position = Vector2(900, 400)
	player._unhandled_input(right_touch)
	var right_drag := InputEventScreenDrag.new()
	right_drag.index = 2
	right_drag.position = Vector2(914, 404)
	right_drag.relative = Vector2(14, 4)
	player._unhandled_input(right_drag)
	if absf(player.camera_pivot.rotation.y) < 0.001:
		_fail("Right-side camera gesture did not rotate the view")
		return
	if absf(player.camera_pivot.rotation.y) > 0.1:
		_fail("Camera sensitivity is still too high")
		return

	var vehicle: Variant = Node3D.new()
	vehicle.set_script(load("res://scripts/vehicle_interaction.gd"))
	vehicle.set("show_touch_panel", true)
	vehicle.set("transmission_mode", "manual")
	root.add_child(vehicle)
	await process_frame
	vehicle.set_driver_mode(true)
	if vehicle._drive_panel == null or not vehicle._drive_panel.visible:
		_fail("Driving panel did not open when entering a vehicle")
		return
	if vehicle._service_toggle_button == null or not vehicle._service_toggle_button.visible:
		_fail("Vehicle service-panel toggle is not visible while driving")
		return
	vehicle._service_toggle_button.pressed.emit()
	if vehicle._service_panel == null or not vehicle._service_panel.visible:
		_fail("Vehicle service panel did not open")
		return
	if vehicle._drive_panel.visible:
		_fail("Driving and service panels should not overlap")
		return

	var required_buttons := ["کولر", "بخاری", "در جلو چپ", "در جلو راست", "گاز", "ترمز", "فرمان چپ", "فرمان راست", "کلاچ"]
	var found := {}
	for item in vehicle.find_children("*", "Button", true, false):
		var button := item as Button
		if button != null:
			found[button.text] = true
	for caption in required_buttons:
		if not found.has(caption):
			_fail("Missing vehicle control: " + caption)
			return

	# Build the actual Dena Plus model and assert its dedicated visual components exist.
	var dena_root := Node3D.new()
	root.add_child(dena_root)
	var model_factory := load("res://scripts/vehicle_model_factory.gd")
	model_factory.build(dena_root, {
		"name": "DENA PLUS",
		"kind": "sedan",
		"length": 4.6,
		"width": 1.78,
		"height": 1.48,
		"color": Color(0.12, 0.22, 0.34)
	})
	for required_part in [
		"Dena_Grille_Recess",
		"Dena_Headlamp_Outer_-1.0",
		"Dena_Infotainment_Screen",
		"Dena_Steering_Hub",
		"Dena_Instrument_Display",
		"Dena_Accelerator_Pedal",
		"Dena_Seat_Headrest_-0.16_-1.0",
		"Dena_Door_Card_-1.0",
		"Dena_Rear_Air_Vents",
		"Wheel_Front_Left",
		"Wheel_Rear_Right"
	]:
		if dena_root.find_child(required_part, true, false) == null:
			_fail("Dena Plus model is missing required part: " + required_part)
			return

	print("MOBILE_CONTROLS_AND_DENA_MODEL_SMOKE_TEST_PASS")
	quit(0)
