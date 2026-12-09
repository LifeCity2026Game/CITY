extends SceneTree

func _fail(message: String) -> void:
	push_error("LIFE_CITY_VEHICLE_TEST_FAIL: " + message)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("Main scene did not load")
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if not game.has_method("_toggle_vehicle_entry"):
		_fail("Vehicle entry controller is missing")
		return
	var vehicle_list: Array = game.get("vehicles")
	if vehicle_list.size() != 9:
		_fail("Expected nine showroom vehicles, found %d" % vehicle_list.size())
		return
	for index in [0, 6, 7, 8]:
		if bool(vehicle_list[index].get_meta("can_purchase_vehicle", true)):
			_fail("A vehicle without its requested model file was incorrectly enabled for purchase")
			return
	var purchase_car: Node3D = vehicle_list[1]
	if bool(purchase_car.get_meta("can_purchase_vehicle", false)):
		if not bool(game.call("purchase_vehicle", purchase_car, "1234")):
			_fail("Vehicle purchase and deed registration failed")
			return
		var ownership := game.get_node_or_null("OwnershipRegistry")
		var purchase_deed: Dictionary = ownership.get_deed(String(purchase_car.get_meta("vehicle_deed_id", "")))
		if String(purchase_deed.get("kind", "")) != "vehicle" or String(purchase_deed.get("owner", "")) != "PLAYER-001":
			_fail("Vehicle ownership deed was not recorded")
			return
		var player_for_spawn := game.get_node_or_null("Player") as CharacterBody3D
		player_for_spawn.global_position = Vector3.ZERO
		if not bool(game.call("spawn_owned_vehicle", purchase_car)):
			_fail("Owned vehicle could not be spawned from the garage")
			return
	else:
		if bool(game.call("purchase_vehicle", purchase_car, "1234")):
			_fail("A procedural placeholder was sold as a supplied GLB vehicle")
			return
	var car: LifeCityVehicleSystems = vehicle_list[0] as LifeCityVehicleSystems
	if not car.has_method("set_driver_mode") or not car.has_method("set_steering"):
		_fail("Vehicle interaction controller is not attached")
		return
	if car.get("steering_wheel") == null or car.get("wheel_nodes").is_empty():
		_fail("Cockpit steering wheel or wheel pivots are missing")
		return
	if car.get("_steering_control") == null:
		_fail("Touch steering wheel UI was not created")
		return
	car.set_driver_mode(true)
	car.toggle_engine()
	car.set_gear(1)
	car.toggle_clutch()
	car.set_throttle(true)
	car.set_steering(0.75)
	await create_timer(0.65).timeout
	if float(car.get("_vehicle_speed")) <= 0.1:
		_fail("Accelerator did not move the vehicle")
		return
	if absf((car.get("steering_wheel") as Node3D).rotation.z) < 0.05:
		_fail("Steering input did not rotate the cockpit wheel")
		return
	car.set_throttle(false)
	car.set_brake(true)
	await create_timer(0.5).timeout
	if float(car.get("_vehicle_speed")) > 2.0:
		_fail("Brake did not reduce vehicle speed")
		return
	car.set_brake(false)
	car.toggle_clutch()
	if not car.set_gear(-1):
		_fail("Manual gearbox refused reverse selection with clutch engaged")
		return
	car.toggle_clutch()
	car.set_throttle(true)
	await create_timer(0.5).timeout
	if float(car.get("_vehicle_speed")) >= 0.0:
		_fail("Manual reverse gear did not produce reverse movement")
		return
	car.set_throttle(false)
	car.set_driver_mode(false)
	car.apply_damage(25.0)
	if float(car.get("vehicle_health")) >= 100.0:
		_fail("Vehicle damage system did not reduce health")
		return
	car.repair_vehicle()
	if int(car.get("vehicle_health")) != 100:
		_fail("Vehicle repair did not restore full health")
		return
	var player := game.get_node_or_null("Player") as CharacterBody3D
	player.global_position = car.global_position + Vector3(0, 0, 3)
	game.call("_toggle_vehicle_entry")
	if game.get("current_vehicle") != car or not bool(player.get("is_driving")):
		_fail("Player could not board a nearby vehicle")
		return
	player.call("toggle_vehicle_camera")
	if not bool(player.get("vehicle_first_person")):
		_fail("First-person driving camera did not activate")
		return
	game.call("_toggle_vehicle_entry")
	if game.get("current_vehicle") != null or bool(player.get("is_driving")):
		_fail("Player could not exit the vehicle")
		return
	print("LIFE_CITY_VEHICLE_DRIVING_SMOKE_TEST_PASS")
	game.queue_free()
	quit(0)
