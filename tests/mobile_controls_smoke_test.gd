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
	var ownership := game.get_node_or_null("OwnershipRegistry")
	var ui_hub := game.get_node_or_null("UIHub")
	if player == null or economy == null or registry == null or services == null or industry == null or building_interaction == null or ownership == null or ui_hub == null:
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

	var army_height := float(army_hq.get_meta("building_height"))
	var army_depth := float(army_hq.get_meta("building_depth"))
	var approach_position := army_hq.to_global(Vector3(0.0, -army_height * 0.5 + 1.0, army_depth * 0.5 + 3.0))
	player.global_position = approach_position
	building_interaction._process(0.016)
	if building_interaction.get("_door_building") != army_hq or not bool(army_hq.get_meta("door_is_open", false)):
		_fail("Automatic entrance door did not open when the player approached")
		return
	player.global_position = army_hq.to_global(Vector3(0.0, -army_height * 0.5 + 1.0, army_depth * 0.5 - 0.5))
	building_interaction._process(0.016)
	if building_interaction.active_building != army_hq:
		_fail("Player could not enter the building by walking through its entrance")
		return
	if army_hq.get_node_or_null("StairRamp_0") == null or army_hq.get_node_or_null("StairTread_0_0") == null:
		_fail("Army HQ stairs are missing")
		return
	player.global_position = approach_position
	building_interaction._process(0.016)
	if building_interaction.active_building != null:
		_fail("Player could not leave the building by walking back through the entrance")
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
	if not industry.buy_factory("clothing","PLAYER-001","1234"):
		_fail("Factory purchase did not complete")
		return
	var factory_deed_id := String(industry.get_factory_report("clothing").get("ownership_deed_id",""))
	if factory_deed_id.is_empty():
		_fail("Factory ownership deed was not issued")
		return
	registry.update_citizen_field("NPC-001","job","کارگر کارخانه")
	if not industry.assign_factory_employee("clothing","NPC-001","PLAYER-001"):
		_fail("Factory employee assignment failed")
		return
	if not industry.get_factory_report("clothing").get("employees",[]).has("NPC-001"):
		_fail("Factory employee was not added to the roster")
		return
	var factory_offer: String = ownership.propose_transfer(factory_deed_id,"PLAYER-001","NPC-001")
	if factory_offer.is_empty() or not ownership.accept_transfer(factory_offer,"NPC-001"):
		_fail("Factory ownership certificate transfer failed")
		return
	if String(industry.get_factory_report("clothing").get("owner","")) != "NPC-001":
		_fail("Factory owner did not follow its ownership deed")
		return
	if not industry.buy_raw_materials("clothing",5,"PLAYER-001","1234"):
		_fail("Factory raw material purchase failed")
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
	if services._role_picker.item_count > 0:
		services._role_picker.select(0)
	services._assign_role()
	if not services.has_role("NPC-001", services._role_picker.get_item_text(services._role_picker.selected)):
		_fail("Creator could not assign a management role to an NPC")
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


	if not industry.has_stock_for_shop_item("تی‌شرت","پوشاک"):
		_fail("Produced factory stock was not exposed to the clothing shop")
		return
	var stock_before_sale := int(industry.get_factory_report("clothing").get("stock",0))
	if not industry.consume_shop_stock("تی‌شرت","پوشاک","PLAYER-001",1000):
		_fail("Shop could not consume real factory stock")
		return
	if int(industry.get_factory_report("clothing").get("stock",0)) != stock_before_sale - 1:
		_fail("Shop stock was not reduced after sale")
		return

	var share_deeds: Array = ownership.get_deeds_for_owner("PLAYER-001")
	var share_deed_id := ""
	for deed in share_deeds:
		if String(deed.get("kind","")) == "share" and not bool(deed.get("void",false)):
			share_deed_id = String(deed.get("id",""))
			break
	if share_deed_id.is_empty():
		_fail("Share purchase did not create an ownership certificate")
		return
	var share_offer: String = ownership.propose_transfer(share_deed_id,"PLAYER-001","NPC-001")
	if share_offer.is_empty() or not ownership.accept_transfer(share_offer,"NPC-001"):
		_fail("Two-party share certificate transfer failed")
		return
	if int(industry.get_factory_report("clothing").get("investment_shares",{}).get("NPC-001",0)) != 1:
		_fail("Shareholder ledger did not follow transferred share certificate")
		return


	var management_deed_id := ""
	for deed in ownership.get_deeds_for_owner("PLAYER-001"):
		var description: Dictionary = deed.get("description",{})
		if String(deed.get("kind","")) == "share" and String(description.get("share_type","")) == "management" and not bool(deed.get("void",false)):
			management_deed_id = String(deed.get("id",""))
			break
	if management_deed_id.is_empty() or not ownership.set_deed_locked(management_deed_id,true,"PLAYER-001","آزمون محدودیت فروش"):
		_fail("Management share deed could not be locked")
		return
	if industry.sell_shares("clothing","management",1,"PLAYER-001","1234"):
		_fail("Locked share certificate was sold")
		return
	if not ownership.set_deed_locked(management_deed_id,false,"PLAYER-001","پایان آزمون"):
		_fail("Management share deed could not be unlocked")
		return
	if not industry.sell_shares("clothing","management",1,"PLAYER-001","1234"):
		_fail("Unlocked management share could not be sold")
		return

	var maintenance_text := "خرابی چراغ خیابان مرکزی"
	services._target.text = maintenance_text
	services._report_city_issue()
	if services._maintenance_requests.is_empty():
		_fail("City hall maintenance report was not created")
		return
	var maintenance_id := String(services._maintenance_requests[services._maintenance_requests.size()-1].get("id",""))
	services._target.text = maintenance_id
	services._resolve_city_issue()
	if String(services._maintenance_requests[services._maintenance_requests.size()-1].get("status","")) != "تعمیر شد":
		_fail("City hall could not close a maintenance request")
		return
	services._target.text = "خرابی مسیر پیاده‌رو"
	services._report_city_issue()
	var guard_issue_id := String(services._maintenance_requests[services._maintenance_requests.size()-1].get("id",""))
	services._target.text = guard_issue_id
	services._dispatch_civic_guard()
	if String(services._maintenance_requests[services._maintenance_requests.size()-1].get("status","")) != "گارد ملی برای پشتیبانی شهری اعزام شد":
		_fail("Civic guard support request was not recorded")
		return

	var property_check_account: String = economy.open_account("TEST-PROPERTY-CHECK","1234")
	if property_check_account.is_empty() or not economy.central_bank_adjust_balance(property_check_account,1000,"آزمون مصادره خرید چکی"):
		_fail("Property cheque test account could not be prepared")
		return
	var property_check: String = String(economy.issue_check(property_check_account,550000,"1234",1,"خانه اقتصادی"))
	if property_check.is_empty():
		_fail("Property cheque could not be issued")
		return
	services._payment_mode.select(1)
	services._check_code.text = property_check
	services._catalog.select(0)
	var property_count_before: int = services._properties.size()
	services._buy_property()
	if services._properties.size() != property_count_before + 1:
		_fail("Property purchase with cheque did not complete")
		return
	economy.advance_game_day()
	await process_frame
	if services._properties.size() != property_count_before:
		_fail("Property purchased with a returned cheque was not confiscated")
		return
	services._payment_mode.select(0)

	var loan_id: String = economy.request_loan("PLAYER-001",1000,"1234",7)
	if loan_id.is_empty() or not economy.approve_loan(loan_id,"PLAYER-001"):
		_fail("Bank loan request and approval flow failed")
		return
	if not economy.repay_loan(loan_id,"PLAYER-001","1234"):
		_fail("Bank loan repayment failed")
		return

	var test_account: String = economy.open_account("TEST-CITIZEN","1234")
	if test_account.is_empty():
		_fail("Test account creation failed")
		return
	if not economy.central_bank_adjust_balance(test_account,1000,"آزمون چک برگشتی"):
		_fail("Central bank could not fund test account")
		return
	var bad_check: String = String(economy.issue_check(test_account,11000,"1234",1,"کالای آزمایشی"))
	if bad_check.is_empty() or not economy.use_check(bad_check,10000,"کالای آزمایشی"):
		_fail("Test cheque purchase failed")
		return
	economy.advance_game_day()
	var returned := false
	for check in economy.get_check_list():
		if String(check.get("id","")) == bad_check and String(check.get("status","")) == "برگشتی":
			returned = true
	if not returned or economy.issue_check(test_account,1000,"1234",1,"چک جدید") != "":
		_fail("Returned cheque did not block new cheque issuance")
		return
	registry.register_citizen("TEST-CITIZEN","TEST-CITIZEN","NPC","شهروند",test_account)
	registry._show_details("TEST-CITIZEN")
	if not registry._details.text.contains(bad_check) or not registry._details.text.contains("برگشتی"):
		_fail("Ministry citizen record did not show cheque status and usage")
		return
	if not economy.grant_check_exception(test_account,"PLAYER-001","آزمون مجوز بانک مرکزی"):
		_fail("Central bank cheque exception could not be granted")
		return
	if economy.issue_check(test_account,1000,"1234",1,"چک پس از استثنا").is_empty():
		_fail("Granted cheque exception did not allow one new cheque")
		return
	var bail_deed: String = ownership.register_deed("home","TEST-CITIZEN",{"name":"وثیقه آزمایشی","price":100000})
	if not economy.post_bail_bond(test_account,bail_deed):
		_fail("Property deed bail bond failed")
		return
	if not bool(ownership.get_deed(bail_deed).get("locked",false)):
		_fail("Bail deed was not locked")
		return
	economy.advance_game_day()
	if bool(ownership.get_deed(bail_deed).get("locked",true)):
		_fail("Bail deed was not released after the bond period")
		return

	services._pin.text = "1234"
	services._buy_sim()
	services._amount.text = "7"
	services._buy_data()
	if not services._has_active_data():
		_fail("SIM data package was not activated")
		return
	services._service.select(services._service.item_count - 1)
	services._place_order()
	if services._orders.is_empty():
		_fail("Internet order was not recorded")
		return
	economy.advance_game_day()
	await process_frame
	if String(services._orders[services._orders.size()-1].get("status","")) != "تحویل‌شده":
		_fail("Internet order was not delivered on the next game day")
		return
	services._buy_sim()
	var second_account: String = economy.open_account("بازیکن","1234")
	if second_account.is_empty():
		_fail("Second bank account was not linked to the second SIM")
		return

	services._job_picker.select(0)
	services._target.text = "PLAYER-001"
	services._apply_job()
	services._approve_job()
	if String(registry.get_profile("PLAYER-001").get("job","")) != "کارگر کارخانه":
		_fail("Job application approval did not update citizen employment")
		return

	services._target.text = "NPC-001"
	services._role_picker.select(0)
	services._assign_role()
	if not services.has_permission("NPC-001","citizen.read"):
		_fail("Role assignment did not grant its documented permission")
		return
	services._revoke_role()
	if services.has_permission("NPC-001","citizen.read"):
		_fail("Role revocation did not remove the permission")
		return

	services._target.text = "NPC-001"
	services._register_marriage()
	if String(registry.get_profile("PLAYER-001").get("marital_status","")) != "متأهل" or String(registry.get_profile("NPC-001").get("marital_status","")) != "متأهل":
		_fail("Marriage did not update both citizen records")
		return
	services._event_picker.select(0)
	services._amount.text = "1"
	services._target.text = "NPC-001"
	services._book_hall_event()
	if services._events.is_empty():
		_fail("Wedding hall booking was not recorded")
		return
	economy.advance_game_day()
	await process_frame
	if String(services._events[services._events.size()-1].get("status","")) != "در حال برگزاری":
		_fail("Wedding hall event did not start on its booked day")
		return
	economy.advance_game_day()
	await process_frame
	if String(services._events[services._events.size()-1].get("status","")) != "پایان‌یافته":
		_fail("Wedding hall event did not finish")
		return

	if game.get_node_or_null("CreatorPanel") == null:
		_fail("Creator-only control panel did not initialize")
		return
	if game.get_node_or_null("MultiplayerRoom") == null:
		_fail("Same-Wi-Fi multiplayer room system did not initialize")
		return

	var map_system := game.get_node_or_null("CityCommandMap")
	if map_system == null:
		_fail("City map and search system did not initialize")
		return
	map_system.call("_search_address", "بانک مرکزی")
	if not bool(map_system.get("_has_destination")):
		_fail("City map search could not find the Central Bank")
		return
	var map_button := map_system.get_node_or_null("CityCommandMapUI/OpenMapButton") as Button
	if map_button == null or map_button.offset_left < 0.0 or map_button.offset_right > 190.0:
		_fail("City map launcher is missing or outside its reserved mobile header area")
		return
	var army_launcher := game.get_node_or_null("ArmyCommandSystem/ArmyCommandUI/OpenArmyButton") as Button
	var creator_launcher := game.get_node_or_null("CreatorPanel").get("_open_button") as Button
	var camera_launcher := game.get("vehicle_camera_button") as Button
	if army_launcher == null or army_launcher.offset_left < 0.0 or army_launcher.offset_top < 60.0 or army_launcher.offset_top > 100.0 or army_launcher.offset_right > 190.0:
		_fail("Army launcher is missing or outside its reserved mobile header area")
		return
	if creator_launcher == null or creator_launcher.anchor_left != 0.0 or creator_launcher.offset_left < 190.0:
		_fail("Creator launcher overlaps the map or army controls")
		return
	if camera_launcher == null or camera_launcher.offset_left < 190.0:
		_fail("Driving camera control overlaps the creator or map controls")
		return
	var legacy_phone_button := game.get("phone_hud_button") as Button
	if legacy_phone_button == null or legacy_phone_button.visible:
		_fail("Duplicate phone button is still visible on the mobile HUD")
		return
	ui_hub.toggle_phone()
	if not bool(ui_hub.get("_phone_panel").visible):
		_fail("Phone button did not open the citizen phone")
		return
	ui_hub.call("_open_internet_bank")
	if not bool(economy.get("_panel").visible):
		_fail("Phone internet-banking action did not open the bank panel")
		return
	var creator_panel := game.get_node_or_null("CreatorPanel")
	creator_panel.call("_open_central_bank")
	await process_frame
	if not bool(economy.get("_panel").visible) or economy.call("_find_action_button", economy.get("_panel"), "فهرست حساب‌های بانک مرکزی") == null:
		_fail("Creator Central Bank button did not route to its matching section")
		return
	creator_panel.call("_open_role_assignment")
	await process_frame
	if not bool(services.get("_panel").visible) or services.call("_find_action_button", services.get("_panel"), "انتصاب نقش به شهروند") == null:
		_fail("Creator role assignment button did not route to its matching section")
		return

	print("LIFE_CITY_BUILDINGS_ECONOMY_INDUSTRY_ROLE_SMOKE_TEST_PASS")
	game.queue_free()
	quit(0)
