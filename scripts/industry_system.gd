extends Node
class_name LifeCityIndustrySystem

const SAVE_PATH := "user://lifecity_industries.cfg"
const TOTAL_SHARES := 1000
const FACTORIES := [
	{"id":"clothing","name":"پوشاک","product":"لباس","investment_price":1000,"management_price":100000,"purchase_price":2000000,"target_daily_profit":800},
	{"id":"food","name":"مواد غذایی","product":"مواد غذایی و کشاورزی","investment_price":1500,"management_price":150000,"purchase_price":3000000,"target_daily_profit":1000},
	{"id":"appliances","name":"لوازم خانگی","product":"لوازم خانگی","investment_price":2000,"management_price":200000,"purchase_price":4000000,"target_daily_profit":1500},
	{"id":"digital","name":"دیجیتال","product":"کالای دیجیتال","investment_price":3000,"management_price":300000,"purchase_price":6000000,"target_daily_profit":2000},
	{"id":"construction","name":"ساختمان و مصالح","product":"مصالح و خدمات ساخت‌وساز","investment_price":4000,"management_price":400000,"purchase_price":3500000,"target_daily_profit":0},
	{"id":"automotive","name":"خودروسازی","product":"قطعات خودرو","investment_price":6000,"management_price":600000,"purchase_price":12000000,"target_daily_profit":3000},
	{"id":"defense","name":"صنایع دفاعی","product":"تجهیزات پشتیبانی خیالی","investment_price":7000,"management_price":700000,"purchase_price":15000000,"target_daily_profit":0}
]

var _economy: Node
var _registry: Node
var _ownership: Node
var _share_deeds: Dictionary = {}
var _factories: Dictionary = {}
var _holdings: Dictionary = {}
var _last_day := 1
var _creator_authorized := false
var _panel: PanelContainer
var _factory_picker: OptionButton
var _share_quantity: LineEdit
var _pin: LineEdit
var _manager_id: LineEdit
var _status: Label

func _ready() -> void:
	_economy = get_parent().get_node_or_null("EconomySystem")
	_registry = get_parent().get_node_or_null("CitizenRegistry")
	_ownership = get_parent().get_node_or_null("OwnershipRegistry")
	_load_state()
	if _ownership != null:
		_ownership.transfer_completed.connect(_on_deed_transfer_completed)
	for factory in FACTORIES:
		var id := String(factory.id)
		if not _factories.has(id):
			_factories[id] = {"stock":0,"raw_materials":0,"production_enabled":false,"manager":"","owner":"","produced_total":0,"units_sold":0,"purchase_date":"","investment_price_current":int(factory.investment_price),"price_history":[{"day":1,"investment":int(factory.investment_price),"management":int(factory.management_price)}]}
		if not _holdings.has(id):
			_holdings[id] = {"investment":{},"management":{}}
		if not _share_deeds.has(id):
			_share_deeds[id] = {"investment":{},"management":{}}
		var state: Dictionary = _factories[id]
		state["warehouse_capacity"] = int(state.get("warehouse_capacity",1000))
		state["employees"] = state.get("employees",[])
		state["raw_materials"] = int(state.get("raw_materials",0))
		state["units_sold"] = int(state.get("units_sold",0))
		state["investment_price_current"] = int(state.get("investment_price_current",factory.investment_price))
		state["price_history"] = state.get("price_history", [{"day":1,"investment":int(factory.investment_price),"management":int(factory.management_price)}])
		_factories[id] = state
	_last_day = int(_economy.game_day) if _economy != null else 1
	_build_ui()
	_save_state()

func _process(_delta: float) -> void:
	if _economy == null:
		return
	var current_day := int(_economy.game_day)
	while _last_day < current_day:
		_last_day += 1
		_produce_for_day(_last_day)

func _load_state() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		_factories = cfg.get_value("industry","factories",{})
		_holdings = cfg.get_value("industry","holdings",{})
		_last_day = int(cfg.get_value("industry","last_day",1))
		_share_deeds = cfg.get_value("industry","share_deeds",{})

func _save_state() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("industry","factories",_factories)
	cfg.set_value("industry","holdings",_holdings)
	cfg.set_value("industry","last_day",_last_day)
	cfg.set_value("industry","share_deeds",_share_deeds)
	cfg.save(SAVE_PATH)

func _on_deed_transfer_completed(_transfer_id: String, deed_id: String, from_id: String, to_id: String) -> void:
	if _ownership == null:
		return
	var deed: Dictionary = _ownership.get_deed(deed_id)
	if String(deed.get("kind","")) != "share":
		return
	var description: Dictionary = deed.get("description",{})
	var factory_id := String(description.get("factory_id",""))
	if String(description.get("asset_type","")) == "factory" and _factories.has(factory_id):
		var factory_state: Dictionary = _factories[factory_id]
		if String(factory_state.get("owner","")) == from_id:
			factory_state["owner"] = to_id
			_factories[factory_id] = factory_state
			_save_state()
			_refresh_status("مالکیت کارخانه %s به %s منتقل شد." % [factory_id,to_id])
		return
	var share_type := String(description.get("share_type",""))
	var quantity := int(description.get("quantity",0))
	if not _holdings.has(factory_id) or not ["investment","management"].has(share_type) or quantity <= 0:
		return
	var holdings: Dictionary = _holdings[factory_id]
	var category: Dictionary = holdings[share_type]
	var from_quantity := int(category.get(from_id,0))
	if from_quantity < quantity:
		push_error("Share registry mismatch")
		return
	if from_quantity == quantity:
		category.erase(from_id)
	else:
		category[from_id] = from_quantity - quantity
	category[to_id] = int(category.get(to_id,0)) + quantity
	holdings[share_type] = category
	_holdings[factory_id] = holdings
	var by_type: Dictionary = _share_deeds[factory_id]
	var old_entries: Array = by_type[share_type].get(from_id, [])
	var kept: Array = []
	for entry in old_entries:
		if String(entry.get("id","")) != deed_id:
			kept.append(entry)
	if kept.is_empty():
		by_type[share_type].erase(from_id)
	else:
		by_type[share_type][from_id] = kept
	var new_entries: Array = by_type[share_type].get(to_id, [])
	new_entries.append({"id":deed_id,"quantity":quantity})
	by_type[share_type][to_id] = new_entries
	_share_deeds[factory_id] = by_type
	_sync_share_profile(from_id)
	_sync_share_profile(to_id)
	_save_state()
	_refresh_status("انتقال سهم در دفتر بورس ثبت شد.")

func _produce_for_day(day_number: int) -> void:
	for factory in FACTORIES:
		var id := String(factory.id)
		var state: Dictionary = _factories[id]
		if bool(state.get("production_enabled",false)):
			var available_materials := int(state.get("raw_materials",0))
			var output := mini(mini(50, available_materials * 10), maxi(0, int(state.get("warehouse_capacity",1000)) - int(state.get("stock",0))))
			if output > 0:
				state["raw_materials"] = available_materials - int(ceil(float(output) / 10.0))
				state["stock"] = int(state.get("stock",0)) + output
				state["produced_total"] = int(state.get("produced_total",0)) + output
			_factories[id] = state
	_update_all_share_prices(day_number)
	_save_state()
	_refresh_status("تولید روز %d ثبت شد؛ مواد اولیه و ظرفیت انبار محاسبه شدند." % day_number)

func buy_raw_materials(factory_id: String, quantity: int, buyer_id: String, pin: String) -> bool:
	if not _factories.has(factory_id) or quantity <= 0 or quantity > 5000 or _economy == null:
		return false
	var state: Dictionary = _factories[factory_id]
	var manager_shares: Dictionary = _holdings[factory_id]["management"]
	var permitted := _creator_authorized or String(state.get("owner","")) == buyer_id or String(state.get("manager","")) == buyer_id or int(manager_shares.get(buyer_id,0)) > int(TOTAL_SHARES / 2)
	if not permitted:
		return false
	var unit_cost := 25
	var factory := _find_factory(factory_id)
	if factory_id == "automotive" or factory_id == "defense":
		unit_cost = 80
	elif factory_id == "construction":
		unit_cost = 45
	var total := unit_cost * quantity
	if not _economy.purchase(buyer_id, total, pin, "خرید مواد اولیه کارخانه %s" % String(factory.name)):
		return false
	state["raw_materials"] = int(state.get("raw_materials",0)) + quantity
	_factories[factory_id] = state
	_save_state()
	_refresh_status("%d واحد مواد اولیه برای %s تأمین شد." % [quantity, String(factory.name)])
	return true

func _factory_for_category(category: String) -> String:
	match category:
		"لوازم خانگی": return "appliances"
		"لوازم دیجیتال": return "digital"
		"پوشاک": return "clothing"
		"مواد غذایی": return "food"
		"مصالح ساختمانی": return "construction"
	return ""

func has_stock_for_shop_item(item_name: String, category: String) -> bool:
	var factory_id := _factory_for_category(category)
	if factory_id.is_empty():
		return true
	if not _factories.has(factory_id):
		return false
	return int(_factories[factory_id].get("stock",0)) > 0

func return_shop_stock(item_name: String, category: String) -> void:
	var factory_id := _factory_for_category(category)
	if factory_id.is_empty() or not _factories.has(factory_id):
		return
	var state: Dictionary = _factories[factory_id]
	state["stock"] = mini(int(state.get("warehouse_capacity",1000)),int(state.get("stock",0))+1)
	_factories[factory_id] = state
	_save_state()

func consume_shop_stock(item_name: String, category: String, buyer_id: String, sale_price: int) -> bool:
	var factory_id := _factory_for_category(category)
	if factory_id.is_empty():
		return true
	if not has_stock_for_shop_item(item_name, category):
		return false
	var state: Dictionary = _factories[factory_id]
	state["stock"] = int(state.get("stock",0)) - 1
	state["units_sold"] = int(state.get("units_sold",0)) + 1
	_factories[factory_id] = state
	var owner_id := String(state.get("owner", ""))
	if not owner_id.is_empty() and _economy != null and _economy.get_account_ids().has(owner_id):
		_economy.record_business_revenue(owner_id, maxi(1, sale_price), "فروش محصول کارخانه %s به %s" % [factory_id, buyer_id])
	_save_state()
	return true

func _update_all_share_prices(day_number: int) -> void:
	for factory in FACTORIES:
		var id := String(factory.id)
		var state: Dictionary = _factories[id]
		var base := int(factory.investment_price)
		var produced := int(state.get("produced_total",0))
		var sold := int(state.get("units_sold",0))
		var stock := int(state.get("stock",0))
		var demand_factor := 1.0 + clampf(float(sold - stock) / float(maxi(100, produced + 100)), -0.15, 0.25)
		var performance_factor := 1.0 + clampf(float(sold) / float(maxi(200, produced + 200)), 0.0, 0.20)
		var current := maxi(1, int(round(float(base) * demand_factor * performance_factor)))
		state["investment_price_current"] = current
		var history: Array = state.get("price_history", [])
		history.append({"day":day_number,"investment":current,"management":current * 100})
		if history.size() > 60:
			history.pop_front()
		state["price_history"] = history
		_factories[id] = state


func buy_shares(factory_id: String, share_type: String, quantity: int, buyer_id: String, pin: String) -> bool:
	var factory := _find_factory(factory_id)
	if factory.is_empty() or not ["investment","management"].has(share_type) or quantity <= 0:
		return false
	var current_investment_price := int(_factories[factory_id].get("investment_price_current", factory.investment_price))
	var price := current_investment_price if share_type == "investment" else current_investment_price * 100
	var cost := price * quantity
	var holdings: Dictionary = _holdings[factory_id]
	var category: Dictionary = holdings[share_type]
	var owned := int(category.get(buyer_id,0))
	if owned + quantity > TOTAL_SHARES:
		return false
	if share_type == "management":
		var total_management := 0
		for holder_id in category:
			total_management += int(category[holder_id])
		if total_management + quantity > TOTAL_SHARES:
			return false
	if _economy == null or not _economy.purchase(buyer_id,cost,pin,"خرید سهام %s (%s)" % [String(factory.name),share_type]):
		return false
	category[buyer_id] = owned + quantity
	holdings[share_type] = category
	_holdings[factory_id] = holdings
	if _ownership != null:
		var deed_id: String = _ownership.register_deed("share", buyer_id, {"company":String(factory.name),"factory_id":factory_id,"share_type":share_type,"quantity":quantity,"purchase_day":int(_economy.game_day)})
		if not deed_id.is_empty():
			var by_type: Dictionary = _share_deeds[factory_id]
			var holder_deeds: Array = by_type[share_type].get(buyer_id, [])
			holder_deeds.append({"id":deed_id,"quantity":quantity})
			by_type[share_type][buyer_id] = holder_deeds
			_share_deeds[factory_id] = by_type
		_sync_share_profile(buyer_id)
	_save_state()
	_refresh_status("خرید %d سهم %s از کارخانه %s ثبت شد." % [quantity,share_type,String(factory.name)])
	return true

func _can_sell_share_quantity(factory_id: String, share_type: String, citizen_id: String, quantity: int) -> bool:
	if not _share_deeds.has(factory_id):
		return true
	var by_type: Dictionary = _share_deeds[factory_id]
	var deeds: Array = by_type[share_type].get(citizen_id, [])
	var available := 0
	for entry in deeds:
		var deed_id := String(entry.get("id",""))
		var deed: Dictionary = _ownership.get_deed(deed_id) if _ownership != null else {}
		if not bool(deed.get("locked",false)) and not bool(deed.get("void",false)):
			available += int(entry.get("quantity",0))
	return available >= quantity

func sell_shares(factory_id: String, share_type: String, quantity: int, seller_id: String, pin: String) -> bool:
	var factory := _find_factory(factory_id)
	if factory.is_empty() or not ["investment","management"].has(share_type) or quantity <= 0:
		return false
	var holdings: Dictionary = _holdings[factory_id]
	var category: Dictionary = holdings[share_type]
	var owned := int(category.get(seller_id,0))
	if quantity > owned or not _can_sell_share_quantity(factory_id, share_type, seller_id, quantity):
		return false
	var current_investment_price := int(_factories[factory_id].get("investment_price_current", factory.investment_price))
	var unit_price := current_investment_price if share_type == "investment" else current_investment_price * 100
	var proceeds := unit_price * quantity
	if _economy == null or not _economy.deposit(seller_id,proceeds,pin):
		return false
	var remaining := owned - quantity
	if remaining == 0:
		category.erase(seller_id)
	else:
		category[seller_id] = remaining
	holdings[share_type] = category
	_holdings[factory_id] = holdings
	_consume_share_deeds(factory_id, share_type, seller_id, quantity)
	_sync_share_profile(seller_id)
	_save_state()
	_refresh_status("فروش %d سهم %s از %s به مبلغ %d سکه ثبت شد." % [quantity,share_type,String(factory.name),proceeds])
	return true

func _consume_share_deeds(factory_id: String, share_type: String, citizen_id: String, quantity: int) -> void:
	if _ownership == null or not _share_deeds.has(factory_id):
		return
	var by_type: Dictionary = _share_deeds[factory_id]
	var deeds: Array = by_type[share_type].get(citizen_id, [])
	var remaining := quantity
	var kept: Array = []
	for entry in deeds:
		var deed_entry: Dictionary = entry
		var deed_id := String(deed_entry.get("id",""))
		var deed_quantity := int(deed_entry.get("quantity",0))
		if remaining <= 0:
			kept.append(deed_entry)
			continue
		var consumed := mini(remaining, deed_quantity)
		remaining -= consumed
		var left := deed_quantity - consumed
		if left > 0:
			var deed: Dictionary = _ownership.get_deed(deed_id)
			var description: Dictionary = deed.get("description", {})
			description["quantity"] = left
			_ownership.update_deed_description(deed_id, citizen_id, description, "کاهش تعداد سهم پس از فروش")
			kept.append({"id":deed_id,"quantity":left})
		else:
			_ownership.void_deed(deed_id, citizen_id, "فروش کامل سهم")
	if kept.is_empty():
		by_type[share_type].erase(citizen_id)
	else:
		by_type[share_type][citizen_id] = kept
	_share_deeds[factory_id] = by_type

func _sync_share_profile(citizen_id: String) -> void:
	if _registry == null:
		return
	var summary: Array = []
	for factory_id in _holdings:
		var factory := _find_factory(String(factory_id))
		var holdings: Dictionary = _holdings[factory_id]
		for share_type in ["investment","management"]:
			var count := int(holdings[share_type].get(citizen_id,0))
			if count > 0:
				summary.append({"company":String(factory.get("name","")),"type":share_type,"quantity":count})
	_registry.update_citizen_field(citizen_id, "shares", summary)

func assign_factory_employee(factory_id: String, citizen_id: String, actor_id: String) -> bool:
	if not _factories.has(factory_id) or _registry == null:
		return false
	var state: Dictionary = _factories[factory_id]
	var manager_shares: Dictionary = _holdings[factory_id]["management"]
	var permitted := _creator_authorized or String(state.get("owner","")) == actor_id or String(state.get("manager","")) == actor_id or int(manager_shares.get(actor_id,0)) > int(TOTAL_SHARES / 2)
	if not permitted:
		return false
	var profile: Dictionary = _registry.get_profile(citizen_id)
	if profile.is_empty() or String(profile.get("job","")) not in ["کارگر کارخانه","مدیر کارخانه"]:
		return false
	var employees: Array = state.get("employees",[])
	if not employees.has(citizen_id):
		employees.append(citizen_id)
	state["employees"] = employees
	_factories[factory_id] = state
	_save_state()
	_refresh_status("شهروند %s به کارکنان کارخانه افزوده شد." % citizen_id)
	return true

func remove_factory_employee(factory_id: String, citizen_id: String, actor_id: String) -> bool:
	if not _factories.has(factory_id):
		return false
	var state: Dictionary = _factories[factory_id]
	var permitted := _creator_authorized or String(state.get("owner","")) == actor_id or String(state.get("manager","")) == actor_id
	if not permitted:
		return false
	var employees: Array = state.get("employees",[])
	if not employees.has(citizen_id):
		return false
	employees.erase(citizen_id)
	state["employees"] = employees
	_factories[factory_id] = state
	_save_state()
	return true

func buy_factory(factory_id: String, buyer_id: String, pin: String) -> bool:
	var factory := _find_factory(factory_id)
	if factory.is_empty() or not _factories.has(factory_id) or buyer_id.is_empty():
		return false
	var state: Dictionary = _factories[factory_id]
	if not String(state.get("owner","")).is_empty():
		return false
	var price := int(factory.get("purchase_price",0))
	if price <= 0 or _economy == null or not _economy.purchase(buyer_id,price,pin,"خرید مالکیت %s" % String(factory.name)):
		return false
	state["owner"] = buyer_id
	state["purchase_date"] = Time.get_datetime_string_from_system()
	if _ownership != null:
		state["ownership_deed_id"] = _ownership.register_deed("share", buyer_id, {"asset_type":"factory","factory_id":factory_id,"company":String(factory.name),"purchase_day":int(_economy.game_day)})
	_factories[factory_id] = state
	_save_state()
	_refresh_status("مالکیت %s با قیمت %d سکه به %s واگذار شد." % [String(factory.name),price,buyer_id])
	return true

func assign_factory_manager(factory_id: String, citizen_id: String) -> bool:
	if not _creator_authorized or not _factories.has(factory_id) or citizen_id.is_empty():
		return false
	var state: Dictionary = _factories[factory_id]
	state["manager"] = citizen_id
	_factories[factory_id] = state
	_save_state()
	_refresh_status("مدیر کارخانه به %s تغییر کرد." % citizen_id)
	return true

func set_production(factory_id: String, enabled: bool, citizen_id: String) -> bool:
	if not _factories.has(factory_id):
		return false
	var state: Dictionary = _factories[factory_id]
	var manager_shares: Dictionary = _holdings[factory_id]["management"]
	var permitted := _creator_authorized or String(state.get("owner","")) == citizen_id or String(state.get("manager","")) == citizen_id or int(manager_shares.get(citizen_id,0)) > int(TOTAL_SHARES / 2)
	if not permitted:
		return false
	state["production_enabled"] = enabled
	_factories[factory_id] = state
	_save_state()
	_refresh_status("خط تولید %s شد." % ("روشن" if enabled else "خاموش"))
	return true

func get_factory_report(factory_id: String) -> Dictionary:
	var factory := _find_factory(factory_id)
	if factory.is_empty():
		return {}
	var state: Dictionary = _factories.get(factory_id,{})
	var holdings: Dictionary = _holdings.get(factory_id,{})
	return {
		"name":factory.name,
		"product":factory.product,
		"stock":int(state.get("stock",0)),
		"raw_materials":int(state.get("raw_materials",0)),
		"employees":state.get("employees",[]).duplicate(true),
		"ownership_deed_id":String(state.get("ownership_deed_id","")),
		"warehouse_capacity":int(state.get("warehouse_capacity",1000)),
		"units_sold":int(state.get("units_sold",0)),
		"price_history":state.get("price_history",[]).duplicate(true),
		"production_enabled":bool(state.get("production_enabled",false)),
		"produced_total":int(state.get("produced_total",0)),
		"manager":String(state.get("manager","")),
		"owner":String(state.get("owner","")),
		"purchase_date":String(state.get("purchase_date","")),
		"investment_shares":holdings.get("investment",{}).duplicate(true),
		"management_shares":holdings.get("management",{}).duplicate(true),
		"investment_price":int(state.get("investment_price_current",factory.investment_price)),
		"management_price":int(state.get("investment_price_current",factory.investment_price)) * 100,
		"management_total_percent":_management_percent(factory_id),
		"management_remaining_percent":100.0 - _management_percent(factory_id),
		"purchase_price":int(factory.get("purchase_price",0)),
		"target_daily_profit":int(factory.get("target_daily_profit",0))
	}

func _management_percent(factory_id: String) -> float:
	var holdings: Dictionary = _holdings.get(factory_id,{})
	var managers: Dictionary = holdings.get("management",{})
	var total := 0
	for holder_id in managers:
		total += int(managers[holder_id])
	return 100.0 * float(total) / float(TOTAL_SHARES)

func set_creator_authorized(value: bool) -> void:
	_creator_authorized = value

func _find_factory(factory_id: String) -> Dictionary:
	for factory in FACTORIES:
		if String(factory.id) == factory_id:
			return factory
	return {}

func open_panel() -> void:
	_panel.visible = true
	_show_selected_report()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "IndustryUI"
	layer.layer = 15
	add_child(layer)
	var open := Button.new()
	open.text = "صنایع و بورس"
	open.position = Vector2(18, 238)
	open.custom_minimum_size = Vector2(160,44)
	layer.add_child(open)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 28
	_panel.offset_top = 34
	_panel.offset_right = -28
	_panel.offset_bottom = -34
	_panel.visible = false
	layer.add_child(_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation",6)
	_panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "صنایع، کارخانه‌ها و بورس سهام"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "بستن"
	close.pressed.connect(func(): _panel.visible = false)
	header.add_child(close)
	_factory_picker = OptionButton.new()
	for factory in FACTORIES:
		_factory_picker.add_item(String(factory.name))
		_factory_picker.set_item_metadata(_factory_picker.item_count-1,String(factory.id))
	root.add_child(_factory_picker)
	_share_quantity = LineEdit.new()
	_share_quantity.placeholder_text = "تعداد سهم"
	_share_quantity.text = "1"
	root.add_child(_share_quantity)
	_pin = LineEdit.new()
	_pin.placeholder_text = "رمز چهاررقمی حساب"
	_pin.secret = true
	_pin.max_length = 4
	root.add_child(_pin)
	_manager_id = LineEdit.new()
	_manager_id.placeholder_text = "شناسه شهروند برای انتصاب مدیر (سازنده)"
	root.add_child(_manager_id)
	var row_a := HBoxContainer.new()
	root.add_child(row_a)
	_add_button(row_a,"خرید سهم سرمایه‌گذاری",func(): _buy_selected("investment"))
	_add_button(row_a,"خرید سهم مدیریتی",func(): _buy_selected("management"))
	var row_sell := HBoxContainer.new()
	root.add_child(row_sell)
	_add_button(row_sell,"فروش سهم سرمایه‌گذاری",func(): _sell_selected("investment"))
	_add_button(row_sell,"فروش سهم مدیریتی",func(): _sell_selected("management"))
	var row_b := HBoxContainer.new()
	root.add_child(row_b)
	_add_button(row_b,"روشن‌کردن تولید",func(): _set_selected_production(true))
	_add_button(row_b,"توقف تولید",func(): _set_selected_production(false))
	var row_buy := HBoxContainer.new()
	root.add_child(row_buy)
	_add_button(row_buy,"خرید مواد اولیه",_buy_selected_materials)
	_add_button(row_buy,"خرید مالکیت کارخانه",_buy_selected_factory)
	var row_c := HBoxContainer.new()
	root.add_child(row_c)
	_add_button(row_c,"تعیین مدیر کارخانه",_assign_selected_manager)
	_add_button(row_c,"استخدام کارمند",_assign_selected_employee)
	_add_button(row_c,"گزارش کارخانه",_show_selected_report)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_status)
	open.pressed.connect(func():
		_panel.visible = not _panel.visible
		_show_selected_report()
	)

func _add_button(parent: HBoxContainer, label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 42
	button.pressed.connect(callback)
	parent.add_child(button)

func _selected_factory_id() -> String:
	if _factory_picker.item_count == 0:
		return ""
	return String(_factory_picker.get_item_metadata(_factory_picker.selected))

func _buy_selected(share_type: String) -> void:
	var quantity := int(_share_quantity.text) if _share_quantity.text.is_valid_int() else 0
	if buy_shares(_selected_factory_id(),share_type,quantity,"PLAYER-001",_pin.text):
		return
	_refresh_status("خرید سهم ناموفق بود؛ موجودی، رمز، تعداد سهم یا سقف مالکیت را بررسی کن.")

func _sell_selected(share_type: String) -> void:
	var quantity := int(_share_quantity.text) if _share_quantity.text.is_valid_int() else 0
	if not sell_shares(_selected_factory_id(),share_type,quantity,"PLAYER-001",_pin.text):
		_refresh_status("فروش سهم ناموفق بود؛ مالکیت، تعداد یا رمز حساب را بررسی کن.")

func _set_selected_production(enabled: bool) -> void:
	if not set_production(_selected_factory_id(),enabled,"PLAYER-001"):
		_refresh_status("دسترسی تولید رد شد؛ فقط مدیر کارخانه، دارنده سهم مدیریتی یا سازنده مجاز است.")

func _buy_selected_materials() -> void:
	var quantity := int(_share_quantity.text) if _share_quantity.text.is_valid_int() else 0
	if not buy_raw_materials(_selected_factory_id(), quantity, "PLAYER-001", _pin.text):
		_refresh_status("تأمین مواد اولیه ناموفق بود؛ مالکیت/مدیریت کارخانه، تعداد یا رمز را بررسی کن.")

func _buy_selected_factory() -> void:
	if not buy_factory(_selected_factory_id(),"PLAYER-001",_pin.text):
		_refresh_status("خرید کارخانه ناموفق بود؛ ممکن است قبلاً مالک داشته باشد یا موجودی کافی نباشد.")

func _assign_selected_employee() -> void:
	if not assign_factory_employee(_selected_factory_id(),_manager_id.text.strip_edges(),"PLAYER-001"):
		_refresh_status("استخدام ناموفق؛ شهروند باید در وزارت اطلاعات ثبت شده و شغل کارخانه داشته باشد.")

func _assign_selected_manager() -> void:
	if not assign_factory_manager(_selected_factory_id(),_manager_id.text.strip_edges()):
		_refresh_status("تعیین مدیر فقط با مجوز سازنده انجام می‌شود.")

func _show_selected_report() -> void:
	var report := get_factory_report(_selected_factory_id())
	if report.is_empty():
		return
	var investment: Dictionary = report.investment_shares
	var management: Dictionary = report.management_shares
	_refresh_status("%s\nمحصول: %s\nموجودی انبار: %d | مواد اولیه: %d | فروش: %d\nتولید تجمعی: %d\nوضعیت تولید: %s\nمدیر: %s\nکارکنان: %s\nسهم سرمایه‌گذاری: %d سکه | سهم مدیریتی: %d سکه (۱۰۰ برابر)\nسهام مدیریتی فروخته‌شده: %.1f%% | باقی‌مانده: %.1f%%\nقیمت خرید کارخانه: %d | سود هدف روزانه: %d\nسهام سرمایه‌گذاری: %s\nسهام مدیریتی: %s" % [
		String(report.name),String(report.product),int(report.stock),int(report.raw_materials),int(report.units_sold),int(report.produced_total),
		"فعال" if bool(report.production_enabled) else "متوقف",String(report.manager),str(report.employees),
		int(report.investment_price),int(report.management_price),float(report.management_total_percent),float(report.management_remaining_percent),
		int(report.purchase_price),int(report.target_daily_profit),str(investment),str(management)
	])

func _refresh_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message
