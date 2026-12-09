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
	_load_state()
	for factory in FACTORIES:
		var id := String(factory.id)
		if not _factories.has(id):
			_factories[id] = {"stock":0,"production_enabled":false,"manager":"","owner":"","produced_total":0,"purchase_date":""}
		if not _holdings.has(id):
			_holdings[id] = {"investment":{},"management":{}}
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

func _save_state() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("industry","factories",_factories)
	cfg.set_value("industry","holdings",_holdings)
	cfg.set_value("industry","last_day",_last_day)
	cfg.save(SAVE_PATH)

func _produce_for_day(day_number: int) -> void:
	for factory in FACTORIES:
		var id := String(factory.id)
		var state: Dictionary = _factories[id]
		if bool(state.get("production_enabled",false)):
			state["stock"] = int(state.get("stock",0)) + 50
			state["produced_total"] = int(state.get("produced_total",0)) + 50
			_factories[id] = state
	_save_state()
	_refresh_status("تولید روز %d ثبت شد." % day_number)

func buy_shares(factory_id: String, share_type: String, quantity: int, buyer_id: String, pin: String) -> bool:
	var factory := _find_factory(factory_id)
	if factory.is_empty() or not ["investment","management"].has(share_type) or quantity <= 0:
		return false
	var price := int(factory.investment_price) if share_type == "investment" else int(factory.management_price)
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
	_save_state()
	_refresh_status("خرید %d سهم %s از کارخانه %s ثبت شد." % [quantity,share_type,String(factory.name)])
	return true

func sell_shares(factory_id: String, share_type: String, quantity: int, seller_id: String, pin: String) -> bool:
	var factory := _find_factory(factory_id)
	if factory.is_empty() or not ["investment","management"].has(share_type) or quantity <= 0:
		return false
	var holdings: Dictionary = _holdings[factory_id]
	var category: Dictionary = holdings[share_type]
	var owned := int(category.get(seller_id,0))
	if quantity > owned:
		return false
	var unit_price := int(factory.investment_price) if share_type == "investment" else int(factory.management_price)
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
	_save_state()
	_refresh_status("فروش %d سهم %s از %s به مبلغ %d سکه ثبت شد." % [quantity,share_type,String(factory.name),proceeds])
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
		"production_enabled":bool(state.get("production_enabled",false)),
		"produced_total":int(state.get("produced_total",0)),
		"manager":String(state.get("manager","")),
		"owner":String(state.get("owner","")),
		"purchase_date":String(state.get("purchase_date","")),
		"investment_shares":holdings.get("investment",{}).duplicate(true),
		"management_shares":holdings.get("management",{}).duplicate(true),
		"investment_price":int(factory.investment_price),
		"management_price":int(factory.management_price),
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
	_add_button(row_buy,"خرید مالکیت کارخانه",_buy_selected_factory)
	var row_c := HBoxContainer.new()
	root.add_child(row_c)
	_add_button(row_c,"تعیین مدیر کارخانه",_assign_selected_manager)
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

func _buy_selected_factory() -> void:
	if not buy_factory(_selected_factory_id(),"PLAYER-001",_pin.text):
		_refresh_status("خرید کارخانه ناموفق بود؛ ممکن است قبلاً مالک داشته باشد یا موجودی کافی نباشد.")

func _assign_selected_manager() -> void:
	if not assign_factory_manager(_selected_factory_id(),_manager_id.text.strip_edges()):
		_refresh_status("تعیین مدیر فقط با مجوز سازنده انجام می‌شود.")

func _show_selected_report() -> void:
	var report := get_factory_report(_selected_factory_id())
	if report.is_empty():
		return
	var investment: Dictionary = report.investment_shares
	var management: Dictionary = report.management_shares
	_refresh_status("%s\nمحصول: %s\nموجودی انبار: %d\nتولید تجمعی: %d\nوضعیت تولید: %s\nمدیر: %s\nسهم سرمایه‌گذاری: %d سکه | سهم مدیریتی: %d سکه (۱۰۰ برابر)\nسهام مدیریتی فروخته‌شده: %.1f%% | باقی‌مانده: %.1f%%\nقیمت خرید کارخانه: %d | سود هدف روزانه: %d\nسهام سرمایه‌گذاری: %s\nسهام مدیریتی: %s" % [
		String(report.name),String(report.product),int(report.stock),int(report.produced_total),
		"فعال" if bool(report.production_enabled) else "متوقف",String(report.manager),
		int(report.investment_price),int(report.management_price),float(report.management_total_percent),float(report.management_remaining_percent),
		int(report.purchase_price),int(report.target_daily_profit),str(investment),str(management)
	])

func _refresh_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message
