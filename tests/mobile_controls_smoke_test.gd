extends SceneTree

func _fail(message: String) -> void:
	push_error("LIFE_CITY_SYSTEMS_SMOKE_TEST_FAIL: " + message)
	quit(1)

func _initialize() -> void:
	call_deferred("_run_checks")

func _run_checks() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	if scene == null:
		_fail("Main game scene could not be loaded")
		return
	var game := scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var player := game.get_node_or_null("Player") as CharacterBody3D
	var economy := game.get_node_or_null("EconomySystem")
	var registry := game.get_node_or_null("CitizenRegistry")
	var services := game.get_node_or_null("CityServices")
	var industry := game.get_node_or_null("IndustrySystem")
	var building_interaction := game.get_node_or_null("BuildingInteraction")
	if player == null or economy == null or registry == null or services == null or industry == null or building_interaction == null:
		_fail("One or more core LIFE CITY systems did not initialize")
		return

	var service_buildings := get_nodes_in_group("city_buildings")
	if service_buildings.size() < 25:
		_fail("Expected all 25 documented civic, commercial and industrial buildings")
		return
	var army_hq: Node3D
	for building in service_buildings:
		if String(building.get_meta("map_label", "")) == "ستاد ارتش":
			army_hq = building
			break
	if army_hq == null:
		_fail("Army HQ is missing from the city")
		return
	if int(army_hq.get_meta("building_floors", 0)) != 10:
		_fail("Army HQ must expose ten floors")
		return
	if army_hq.get_node_or_null("DoorPivot") == null:
		_fail("Army HQ entrance door is missing")
		return

	building_interaction._enter_building(army_hq)
	if not building_interaction._is_player_inside(army_hq):
		_fail("Player could not enter Army HQ")
		return
	building_interaction._go_to_floor(9)
	if not building_interaction._is_player_inside(army_hq):
		_fail("Player could not access the tenth floor")
		return
	building_interaction._exit_building()
	if building_interaction.active_building != null:
		_fail("Player could not exit the building")
		return

	var check_id: String = String(economy.issue_check("PLAYER-001", 1000, "1234", 1, "آزمون خرید"))
	if check_id.is_empty():
		_fail("Cheque issuance failed")
		return
	if not economy.use_check(check_id, 300, "خرید اول") or not economy.use_check(check_id, 300, "خرید دوم"):
		_fail("Reusable partial cheque payment failed")
		return
	economy.advance_game_day()
	var check_found := false
	for check in economy.get_check_list():
		if String(check.get("id","")) == check_id and String(check.get("status","")) == "پاس‌شده":
			check_found = true
	if not check_found:
		_fail("Cheque did not clear at its due date")
		return

	if not industry.buy_shares("clothing","investment",1,"PLAYER-001","1234"):
		_fail("Investment share purchase failed")
		return
	if not industry.buy_shares("clothing","management",1,"PLAYER-001","1234"):
		_fail("Management share purchase failed")
		return
	if not industry.set_production("clothing",true,"PLAYER-001"):
		_fail("Management shareholder could not enable factory production")
		return
	var day_before := int(economy.game_day)
	economy.advance_game_day()
	await process_frame
	var report: Dictionary = industry.get_factory_report("clothing")
	if int(report.get("stock",0)) < 50 or int(economy.game_day) <= day_before:
		_fail("Factory daily production did not update inventory")
		return

	services._target.text = "NPC-001"
	services._assign_role()
	if not services.has_role("NPC-001", services._role_picker.get_item_text(services._role_picker.selected)):
		_fail("Creator could not assign a management role to an NPC")
		return

	var ownership := game.get_node_or_null("OwnershipRegistry")
	if ownership == null:
		_fail("Persistent ownership registry did not initialize")
		return
	var deed_id: String = ownership.register_deed("home", "PLAYER-001", {"name":"آزمون ملک","address":"نشانی آزمایشی"})
	if deed_id.is_empty():
		_fail("Deed registration failed")
		return
	var transfer_id: String = ownership.propose_transfer(deed_id, "PLAYER-001", "NPC-001")
	if transfer_id.is_empty():
		_fail("Two-party deed transfer proposal failed")
		return
	if ownership.accept_transfer(transfer_id, "PLAYER-002"):
		_fail("Unintended recipient accepted a deed transfer")
		return
	if not ownership.accept_transfer(transfer_id, "NPC-001"):
		_fail("Intended recipient could not accept a deed transfer")
		return
	if String(ownership.get_deed(deed_id).get("owner", "")) != "NPC-001":
		_fail("Deed owner did not update after accepted transfer")
		return
	if not ownership.set_deed_locked(deed_id, true, "PLAYER-001", "آزمون وثیقه"):
		_fail("Deed lock failed")
		return
	if not ownership.propose_transfer(deed_id, "NPC-001", "PLAYER-001").is_empty():
		_fail("Locked deed was incorrectly transferable")
		return

	print("LIFE_CITY_BUILDINGS_ECONOMY_INDUSTRY_ROLE_SMOKE_TEST_PASS")
	game.queue_free()
	quit(0)
