extends Node
class_name LifeCityCityServices

## Playable local prototype for property, shops, jobs, telecom, marriage and civic roles.
## Online persistence and trusted role checks require a server backend.
const SAVE_PATH := "user://lifecity_services.cfg"
const PROPERTY_CATALOG := [
	{"name":"خانه اقتصادی","price":500000,"address":"جنوب شهر، خیابان بهار","area_m2":70},
	{"name":"آپارتمان جنوب شهر","price":800000,"address":"جنوب شهر، بلوار فرهنگ","area_m2":90},
	{"name":"آپارتمان معمولی","price":1200000,"address":"مرکز شهر، خیابان آزادی","area_m2":110},
	{"name":"آپارتمان شمال شهر","price":2500000,"address":"شمال شهر، بلوار سرو","area_m2":140},
	{"name":"ویلای شمال شهر","price":5000000,"address":"شمال شهر، خیابان سرو","area_m2":240},
	{"name":"پنت‌هاوس","price":8000000,"address":"مرکز شهر، برج آسمان","area_m2":210},
	{"name":"عمارت لوکس","price":15000000,"address":"شمال شهر، بلوار قصر","area_m2":480},
	{"name":"پارکینگ اختصاصی","price":100000,"address":"مرکز شهر، پارکینگ مرکزی","area_m2":18}
]
const SHOP_CATALOG := [
	{"name":"یخچال معمولی","price":30000,"category":"لوازم خانگی"},
	{"name":"یخچال سایدبای‌ساید","price":70000,"category":"لوازم خانگی"},
	{"name":"ماشین لباسشویی","price":35000,"category":"لوازم خانگی"},
	{"name":"ماشین ظرفشویی","price":38000,"category":"لوازم خانگی"},
	{"name":"اجاق گاز","price":15000,"category":"لوازم خانگی"},
	{"name":"فر","price":25000,"category":"لوازم خانگی"},
	{"name":"مایکروویو","price":12000,"category":"لوازم خانگی"},
	{"name":"کولر آبی","price":18000,"category":"لوازم خانگی"},
	{"name":"کولر گازی","price":35000,"category":"لوازم خانگی"},
	{"name":"بخاری","price":8000,"category":"لوازم خانگی"},
	{"name":"پکیج","price":25000,"category":"لوازم خانگی"},
	{"name":"تلویزیون معمولی","price":25000,"category":"لوازم خانگی"},
	{"name":"تلویزیون بزرگ","price":55000,"category":"لوازم خانگی"},
	{"name":"مبل راحتی","price":28000,"category":"لوازم خانگی"},
	{"name":"تخت خواب","price":18000,"category":"لوازم خانگی"},
	{"name":"میز ناهارخوری","price":12000,"category":"لوازم خانگی"},
	{"name":"کمد لباس","price":9000,"category":"لوازم خانگی"},
	{"name":"فرش","price":8000,"category":"لوازم خانگی"},
	{"name":"پرده","price":3000,"category":"لوازم خانگی"},
	{"name":"لوستر","price":5000,"category":"لوازم خانگی"},
	{"name":"گوشی اقتصادی","price":15000,"category":"لوازم دیجیتال"},
	{"name":"گوشی میان‌رده","price":35000,"category":"لوازم دیجیتال"},
	{"name":"گوشی پرچم‌دار","price":70000,"category":"لوازم دیجیتال"},
	{"name":"لپ‌تاپ معمولی","price":45000,"category":"لوازم دیجیتال"},
	{"name":"لپ‌تاپ حرفه‌ای","price":90000,"category":"لوازم دیجیتال"},
	{"name":"کامپیوتر اداری","price":50000,"category":"لوازم دیجیتال"},
	{"name":"کامپیوتر گیمینگ","price":120000,"category":"لوازم دیجیتال"},
	{"name":"مانیتور","price":20000,"category":"لوازم دیجیتال"},
	{"name":"کنسول بازی","price":55000,"category":"لوازم دیجیتال"},
	{"name":"هدفون","price":5000,"category":"لوازم دیجیتال"},
	{"name":"اسپیکر","price":8000,"category":"لوازم دیجیتال"},
	{"name":"کیبورد و موس","price":4000,"category":"لوازم دیجیتال"},
	{"name":"تی‌شرت","price":1000,"category":"پوشاک"},
	{"name":"شلوار","price":2000,"category":"پوشاک"},
	{"name":"کفش","price":3500,"category":"پوشاک"},
	{"name":"کت و شلوار","price":8000,"category":"پوشاک"},
	{"name":"لباس رسمی","price":5000,"category":"پوشاک"},
	{"name":"لباس ورزشی","price":3000,"category":"پوشاک"},
	{"name":"کلاه","price":1000,"category":"پوشاک"},
	{"name":"کیف","price":3000,"category":"پوشاک"},
	{"name":"ساعت معمولی","price":4000,"category":"طلا و وسایل شخصی"},
	{"name":"ساعت لوکس","price":30000,"category":"طلا و وسایل شخصی"},
	{"name":"انگشتر طلا","price":12000,"category":"طلا و وسایل شخصی"},
	{"name":"گردنبند طلا","price":20000,"category":"طلا و وسایل شخصی"},
	{"name":"دستبند طلا","price":15000,"category":"طلا و وسایل شخصی"},
	{"name":"سیم‌کارت معمولی","price":500,"category":"مخابرات"},
	{"name":"سیم‌کارت ویژه","price":2000,"category":"مخابرات"}
]
const JOB_WAGES := {
	"کارگر کارخانه":20000,"کارمند فروشگاه":21000,"کارمند مخابرات":21000,"فروشنده خودرو":23000,
	"مشاور املاک":23000,"کارمند بیمارستان":22000,"پرستار":24000,"کارمند بانک":25000,
	"سردفتر":22000,"کارمند وزارت کار":24000,"کارمند شهرداری":25000,"کارمند دولت":27000,
	"کارمند وزارت اطلاعات":28000,"کارمند بانک مرکزی":30000,"پزشک":35000,"سرباز":20000,
	"افسر":28000,"فرمانده شاخه ارتش":40000,"فرمانده ارتش":50000,"زندانبان":22000,
	"رئیس زندان":35000,"مدیر شعبه بانک":35000,"مدیر بانک مرکزی":50000,"شهردار":50000,
	"وزیر اطلاعات":55000,"رئیس دولت":70000,"مدیر کارخانه":35000,"مدیر شرکت":45000
}
const JOBS := ["کارگر کارخانه","کارمند فروشگاه","کارمند مخابرات","فروشنده خودرو","مشاور املاک","کارمند بیمارستان","پرستار","کارمند بانک","سردفتر","کارمند وزارت کار","کارمند شهرداری","کارمند دولت","کارمند وزارت اطلاعات","کارمند بانک مرکزی","پزشک","سرباز","افسر","فرمانده شاخه ارتش","فرمانده ارتش","زندانبان","رئیس زندان","مدیر شعبه بانک","مدیر بانک مرکزی","شهردار","وزیر اطلاعات","رئیس دولت","مدیر کارخانه","مدیر شرکت"]
const ARMY_BRANCHES := ["نیروی زمینی","نیروی هوایی","نیروی دریایی","نیروی فضایی","گارد ملی","گارد ساحلی","تفنگداران دریایی"]
const ROLE_PERMISSIONS := {"وزیر اطلاعات":["citizen.read"],"مدیر بانک مرکزی":["bank.central","prison.pardon"],"مدیر بانک":["bank.manage"],"شهردار":["city.maintenance","city.services"],"رئیس زندان":["prison.manage"],"وزیر کار":["jobs.review"],"فرمانده ارتش":["army.command"],"فرمانده نیروی زمینی":["army.ground"],"فرمانده نیروی هوایی":["army.air"],"فرمانده نیروی دریایی":["army.naval","army.marines"],"فرمانده نیروی فضایی":["army.space"],"فرمانده گارد ملی":["army.national_guard"],"فرمانده گارد ساحلی":["army.coast_guard"],"فرمانده تفنگداران دریایی":["army.marines"]}
const ROLE_LIST := ["وزیر اطلاعات","مدیر بانک مرکزی","مدیر بانک","شهردار","رئیس زندان","وزیر کار","فرمانده ارتش","فرمانده نیروی زمینی","فرمانده نیروی هوایی","فرمانده نیروی دریایی","فرمانده نیروی فضایی","فرمانده گارد ملی","فرمانده گارد ساحلی","فرمانده تفنگداران دریایی"]

var _economy: Node
var _registry: Node
var _ownership: Node
var _properties: Array = []
var _furnishings: Dictionary = {}
var _job_applications: Array = []
var _assigned_roles: Dictionary = {}
var _sim_active := false
var _data_days := 0
var _sim_cards: Array = []
var _data_packages: Dictionary = {}
var _sim_picker: OptionButton
var _last_telecom_day := 1
var _marriage_records: Array = []
var _property_transfers: Array = []
var _orders: Array = []
var _maintenance_requests: Array = []
var _events: Array = []
var _event_picker: OptionButton
var _check_purchases: Array = []
var _payment_mode: OptionButton
var _check_code: LineEdit
var _active_check_id := ""
var _panel: PanelContainer
var _panel_scroll: ScrollContainer
var _status: Label
var _pin: LineEdit
var _amount: LineEdit
var _target: LineEdit
var _citizen_picker: OptionButton
var _catalog: OptionButton
var _service: OptionButton
var _job_picker: OptionButton
var _property_picker: OptionButton
var _deed_picker: OptionButton
var _role_picker: OptionButton
var _delivered_inventory: Array = []
var _purchased_inventory: Array = []
var _owner_id := "PLAYER-001"

func _ready() -> void:
	_economy = get_parent().get_node_or_null("EconomySystem")
	_registry = get_parent().get_node_or_null("CitizenRegistry")
	_ownership = get_parent().get_node_or_null("OwnershipRegistry")
	_load_state()
	if _economy != null and _economy.has_signal("check_status_changed"):
		_economy.check_status_changed.connect(_on_check_status_changed)
	_build_ui()
	_last_payroll_day = maxi(_last_payroll_day, int(_economy.game_day) if _economy != null else 1)

func _process(delta: float) -> void:
	# Game day is 24 real minutes, matching the economy clock.
	if _economy == null:
		return
	while _last_telecom_day < int(_economy.game_day):
		_last_telecom_day += 1
		for sim_number in _data_packages:
			_data_packages[sim_number] = maxi(0, int(_data_packages[sim_number]) - 1)
		_data_days = int(_data_packages.get(_selected_sim_number(), 0))
		_refresh_sim_picker()
		_save_state()
	while _last_payroll_day < int(_economy.game_day):
		_last_payroll_day += 1
		_pay_daily_wages(_last_payroll_day)
	var changed := false
	for event_index in range(_events.size()):
		var event: Dictionary = _events[event_index]
		if String(event.get("status","")) == "رزرو شده" and int(event.get("event_day",0)) <= int(_economy.game_day):
			event["status"] = "در حال برگزاری"
			_events[event_index] = event
			changed = true
		elif String(event.get("status","")) == "در حال برگزاری" and int(event.get("event_day",0)) < int(_economy.game_day):
			event["status"] = "پایان‌یافته"
			_events[event_index] = event
			changed = true
	for i in range(_orders.size()):
		var order: Dictionary = _orders[i]
		if String(order.get("status", "در انتظار تحویل")) == "در انتظار تحویل" and int(order.get("delivery_day", 0)) <= int(_economy.game_day):
			order["status"] = "تحویل‌شده"
			_delivered_inventory.append({"order_id":String(order.get("id","")),"item":String(order.get("item", "سفارش")),"category":String(order.get("category","")),"day":int(_economy.game_day)})
			_orders[i] = order
			changed = true
	if changed:
		_save_state()

var _day_timer := 0.0
var _last_payroll_day := 1

func _load_state() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		_properties = cfg.get_value("city", "properties", [])
		_furnishings = cfg.get_value("city", "furnishings", {})
		_job_applications = cfg.get_value("city", "jobs", [])
		_assigned_roles = cfg.get_value("city", "roles", {})
		_sim_active = bool(cfg.get_value("city", "sim", false))
		_data_days = int(cfg.get_value("city", "data_days", 0))
		_sim_cards = cfg.get_value("city", "sim_cards", [])
		_data_packages = cfg.get_value("city", "data_packages", {})
		_last_telecom_day = int(cfg.get_value("city", "last_telecom_day", 1))
		if _sim_cards.is_empty() and _sim_active:
			_sim_cards.append({"number":"09000000001","type":"معمولی","active":true})
			_data_packages["09000000001"] = _data_days
		_marriage_records = cfg.get_value("city", "marriages", [])
		_property_transfers = cfg.get_value("city", "property_transfers", [])
		_orders = cfg.get_value("city", "orders", [])
		_maintenance_requests = cfg.get_value("city", "maintenance_requests", [])
		_events = cfg.get_value("city", "events", [])
		_check_purchases = cfg.get_value("city", "check_purchases", [])
		_delivered_inventory = cfg.get_value("city", "delivered_inventory", [])
		_purchased_inventory = cfg.get_value("city", "purchased_inventory", [])
		_last_payroll_day = int(cfg.get_value("city", "last_payroll_day", 1))

func _save_state() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("city", "properties", _properties)
	cfg.set_value("city", "furnishings", _furnishings)
	cfg.set_value("city", "jobs", _job_applications)
	cfg.set_value("city", "roles", _assigned_roles)
	cfg.set_value("city", "sim", _sim_active)
	cfg.set_value("city", "data_days", _data_days)
	cfg.set_value("city", "sim_cards", _sim_cards)
	cfg.set_value("city", "data_packages", _data_packages)
	cfg.set_value("city", "last_telecom_day", _last_telecom_day)
	cfg.set_value("city", "marriages", _marriage_records)
	cfg.set_value("city", "property_transfers", _property_transfers)
	cfg.set_value("city", "orders", _orders)
	cfg.set_value("city", "maintenance_requests", _maintenance_requests)
	cfg.set_value("city", "events", _events)
	cfg.set_value("city", "check_purchases", _check_purchases)
	cfg.set_value("city", "delivered_inventory", _delivered_inventory)
	cfg.set_value("city", "purchased_inventory", _purchased_inventory)
	cfg.set_value("city", "last_payroll_day", _last_payroll_day)
	cfg.save(SAVE_PATH)

func open_panel() -> void:
	_panel.visible = true
	_refresh_citizen_picker()
	_refresh_deed_picker()
	_refresh_status()

func open_panel_to_action(action_label: String) -> void:
	open_panel()
	call_deferred("_scroll_to_action", action_label)

func _scroll_to_action(action_label: String) -> void:
	if not is_instance_valid(_panel_scroll):
		return
	var target := _find_action_button(_panel, action_label)
	if target != null:
		_panel_scroll.ensure_control_visible(target)

func _find_action_button(root: Node, action_label: String) -> Button:
	for child in root.get_children():
		if child is Button and (child as Button).text == action_label:
			return child as Button
		var nested := _find_action_button(child, action_label)
		if nested != null:
			return nested
	return null

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CityServicesUI"
	layer.layer = 13
	add_child(layer)
	var open := Button.new()
	open.text = "خدمات شهر"
	open.position = Vector2(18, 184)
	open.custom_minimum_size = Vector2(150, 44)
	open.visible = false
	layer.add_child(open)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 40
	_panel.offset_top = 34
	_panel.offset_right = -40
	_panel.offset_bottom = -34
	_panel.visible = false
	layer.add_child(_panel)
	_panel_scroll = ScrollContainer.new()
	_panel_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel_scroll.offset_left = 10
	_panel_scroll.offset_top = 10
	_panel_scroll.offset_right = -10
	_panel_scroll.offset_bottom = -10
	_panel.add_child(_panel_scroll)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	_panel_scroll.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "خدمات شهروندی LIFE CITY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "بستن"
	close.pressed.connect(func(): _panel.visible = false)
	header.add_child(close)
	var inputs := HBoxContainer.new()
	root.add_child(inputs)
	_amount = LineEdit.new()
	_amount.placeholder_text = "مبلغ / تعداد"
	_amount.custom_minimum_size.x = 130
	inputs.add_child(_amount)
	_pin = LineEdit.new()
	_pin.placeholder_text = "رمز حساب"
	_pin.secret = true
	_pin.max_length = 4
	_pin.custom_minimum_size.x = 110
	inputs.add_child(_pin)
	_target = LineEdit.new()
	_target.placeholder_text = "شناسه شهروند / کد انتقال"
	_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inputs.add_child(_target)
	_payment_mode = OptionButton.new()
	_payment_mode.add_item("پرداخت نقدی")
	_payment_mode.add_item("پرداخت با چک")
	_payment_mode.select(0)
	root.add_child(_payment_mode)
	_check_code = LineEdit.new()
	_check_code.placeholder_text = "کد چک بانکی (برای پرداخت چکی)"
	root.add_child(_check_code)
	_citizen_picker = OptionButton.new()
	_citizen_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_citizen_picker.item_selected.connect(func(index: int): _target.text = String(_citizen_picker.get_item_metadata(index)))
	root.add_child(_citizen_picker)
	_refresh_citizen_picker()
	_catalog = OptionButton.new()
	root.add_child(_catalog)
	_service = OptionButton.new()
	root.add_child(_service)
	_job_picker = OptionButton.new()
	for job in JOBS: _job_picker.add_item(job)
	root.add_child(_job_picker)
	_role_picker = OptionButton.new()
	for role_name in ROLE_LIST:
		_role_picker.add_item(role_name)
	root.add_child(_role_picker)
	_sim_picker = OptionButton.new()
	_sim_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(_sim_picker)
	_refresh_sim_picker()

	_property_picker = OptionButton.new()
	_property_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(_property_picker)
	_refresh_property_picker()
	_deed_picker = OptionButton.new()
	_deed_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(_deed_picker)
	_refresh_deed_picker()
	_event_picker = OptionButton.new()
	_event_picker.add_item("مراسم ازدواج")
	_event_picker.add_item("جشن تولد")
	root.add_child(_event_picker)
	var rows := [
		[["خرید ملک", _buy_property],["دارایی‌های من", _show_properties]],
		[["خرید کالا از فروشگاه", _buy_shop_item],["وسایل خانه من", _show_furnishings]],
		[["نمایش دارایی‌های خریداری‌شده", _show_purchased_inventory],["فهرست محصولات فروشگاه", func(): _set_status("تعداد کالاهای قابل خرید: %d" % SHOP_CATALOG.size())]],
		[["موجودی سفارش‌های تحویل‌شده", _show_delivered_inventory],["به‌روزرسانی فهرست خانه‌ها", _refresh_property_picker]],
		[["درخواست شغل", _apply_job],["تأیید درخواست (وزارت کار)", _approve_job]],
		[["رد درخواست شغل", _reject_job],["وضعیت درخواست‌ها", _show_jobs]],
		[["پرداخت حقوق روزانه", func(): _pay_daily_wages(int(_economy.game_day) if _economy != null else 1)],["سوابق ازدواج", _show_marriages]],
		[["دریافت سیم‌کارت", _buy_sim],["خرید بسته اینترنت", _buy_data]],
		[["وضعیت مخابرات و سیم‌کارت‌ها", _show_telecom],["اسناد مالکیت", _show_documents]],
		[["ثبت خرابی شهری", _report_city_issue],["گزارش خرابی‌ها", _show_city_issues]],
		[["ثبت تعمیر انجام‌شده", _resolve_city_issue],["اعزام گارد ملی (مدیریت شهری)", _dispatch_civic_guard]],
		[["ثبت ازدواج", _register_marriage],["سوابق ازدواج", _show_marriages]],
		[["رزرو تالار عروسی/تولد", _book_hall_event],["فهرست مراسم‌ها", _show_hall_events]],
		[["پنل نقش‌های مدیریتی", _show_roles],["انتصاب نقش به شهروند", _assign_role]],
		[["لغو نقش انتخاب‌شده", _revoke_role],["گزارش مجوزها", _show_permissions]],
		[["پیشنهاد انتقال سند", _request_transfer],["تأیید انتقال با کد", _accept_transfer_offer]],
		[["رد انتقال با کد", _reject_transfer_offer],["گزارش دارایی‌ها", _show_properties]],
		[["سفارش اینترنتی", _place_order],["پیگیری سفارش", _show_orders]]
	]
	for row_data in rows:
		var row := HBoxContainer.new()
		root.add_child(row)
		for action in row_data:
			var b := Button.new()
			b.text = String(action[0])
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 38
			b.pressed.connect(action[1])
			row.add_child(b)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_status)
	_catalog.clear()
	for p in PROPERTY_CATALOG:
		_catalog.add_item("%s | %s سکه" % [p.name, p.price])
	_service.clear()
	for item in SHOP_CATALOG:
		_service.add_item("%s | %s سکه" % [item.name, item.price])
	open.pressed.connect(func():
		_panel.visible = not _panel.visible
		_refresh_citizen_picker()
		_refresh_deed_picker()
		_refresh_property_picker()
		_refresh_sim_picker()
		_refresh_status()
	)

func _refresh_citizen_picker() -> void:
	if not is_instance_valid(_citizen_picker) or _registry == null:
		return
	_citizen_picker.clear()
	for profile in _registry.get_all_profiles():
		var citizen_id := String(profile.get("id",""))
		var display_name := String(profile.get("name",citizen_id))
		var kind := String(profile.get("kind","شهروند"))
		var index := _citizen_picker.item_count
		_citizen_picker.add_item("%s | %s | %s" % [display_name,kind,citizen_id])
		_citizen_picker.set_item_metadata(index,citizen_id)

func get_sim_count(owner: String) -> int:
	if owner == "بازیکن" or owner == _owner_id:
		return _sim_cards.size()
	return 0

func _checkout(amount: int, item_name: String) -> bool:
	_active_check_id = ""
	if _payment_mode == null or _payment_mode.selected == 0:
		return _purchase(amount, item_name)
	if _check_code.text.strip_edges().is_empty() or _economy == null:
		return false
	var check_id := _check_code.text.strip_edges()
	if not _economy.use_check(check_id, amount, item_name):
		return false
	_active_check_id = check_id
	return true

func _track_check_purchase(kind: String, metadata: Dictionary) -> void:
	if _active_check_id.is_empty():
		return
	_check_purchases.append({"check_id":_active_check_id,"kind":kind,"metadata":metadata.duplicate(true),"status":"در انتظار وصول"})
	_save_state()

func _on_check_status_changed(check_id: String, status: String) -> void:
	if status == "برگشتی":
		_confiscate_check_purchases(check_id)
		return
	for i in range(_check_purchases.size()):
		var record: Dictionary = _check_purchases[i]
		if String(record.get("check_id","")) == check_id and String(record.get("status","")) == "در انتظار وصول":
			record["status"] = status
			_check_purchases[i] = record
	_save_state()

func _confiscate_check_purchases(check_id: String) -> void:
	var industry := get_parent().get_node_or_null("IndustrySystem")
	for i in range(_check_purchases.size()):
		var record: Dictionary = _check_purchases[i]
		if String(record.get("check_id","")) != check_id or String(record.get("status","")) != "در انتظار وصول":
			continue
		var metadata: Dictionary = record.get("metadata",{})
		match String(record.get("kind","")):
			"property":
				var deed_id := String(metadata.get("deed_id",""))
				for property_index in range(_properties.size()-1,-1,-1):
					var property: Dictionary = _properties[property_index]
					if String(property.get("ledger_deed_id","")) == deed_id:
						if _ownership != null:
							var deed: Dictionary = _ownership.get_deed(deed_id)
							_ownership.void_deed(deed_id,String(deed.get("owner",_owner_id)),"مصادره به علت چک برگشتی")
						_properties.remove_at(property_index)
			"shop":
				var item_name := String(metadata.get("item",""))
				var category := String(metadata.get("category",""))
				var address := String(metadata.get("address",""))
				if category == "لوازم خانگی" and _furnishings.has(address):
					var furniture: Array = _furnishings[address]
					furniture.erase(item_name)
					_furnishings[address] = furniture
				else:
					for inventory_index in range(_purchased_inventory.size()-1,-1,-1):
						if String(_purchased_inventory[inventory_index].get("name","")) == item_name:
							_purchased_inventory.remove_at(inventory_index)
							break
				if industry != null:
					industry.return_shop_stock(item_name,category)
			"order":
				var order_id := String(metadata.get("order_id",""))
				for order_index in range(_orders.size()):
					if String(_orders[order_index].get("id","")) == order_id:
						_orders[order_index]["status"] = "مصادره‌شده به علت چک برگشتی"
				for inventory_index in range(_delivered_inventory.size()-1,-1,-1):
					if String(_delivered_inventory[inventory_index].get("order_id","")) == order_id:
						_delivered_inventory.remove_at(inventory_index)
						break
				if industry != null:
					industry.return_shop_stock(String(metadata.get("item","")),String(metadata.get("category","")))
			"sim":
				var sim_number := String(metadata.get("number",""))
				for sim_index in range(_sim_cards.size()-1,-1,-1):
					if String(_sim_cards[sim_index].get("number","")) == sim_number:
						_sim_cards.remove_at(sim_index)
				_data_packages.erase(sim_number)
				if _registry != null:
					var profile: Dictionary = _registry.get_profile(_owner_id)
					var phone_numbers: Array = profile.get("phone_numbers",[])
					phone_numbers.erase(sim_number)
					_registry.update_citizen_field(_owner_id,"phone_numbers",phone_numbers)
			"data":
				var sim_number := String(metadata.get("number",""))
				_data_packages[sim_number] = maxi(0,int(_data_packages.get(sim_number,0))-int(metadata.get("days",0)))
			"event":
				var event_id := String(metadata.get("event_id",""))
				for event_index in range(_events.size()):
					if String(_events[event_index].get("id","")) == event_id:
						_events[event_index]["status"] = "لغوشده به علت چک برگشتی"
		record["status"] = "مصادره‌شده"
		_check_purchases[i] = record
	_sync_property_profiles()
	_save_state()
	_refresh_property_picker()
	_refresh_deed_picker()
	_refresh_sim_picker()
	_set_status("چک %s برگشت خورد؛ دارایی‌ها و خدمات خریداری‌شده با آن طبق سابقه مصادره شدند." % check_id)

func _active_account() -> String:
	return String(_economy.get_active_account_id()) if _economy != null else "PLAYER-001"

func _purchase(amount: int, item_name: String) -> bool:
	if _economy == null:
		return false
	return _economy.purchase(_active_account(), amount, _pin.text, item_name)

func _buy_property() -> void:
	var p: Dictionary = PROPERTY_CATALOG[_catalog.selected]
	if _checkout(int(p.price), String(p.name)):
		var certificate_id := "DEED-%06d" % (int(Time.get_unix_time_from_system()) % 1000000)
		var deed_id := ""
		if _ownership != null:
			deed_id = _ownership.register_deed("home", _owner_id, {"name":String(p.name),"address":String(p.address),"area_m2":int(p.get("area_m2",0)),"price":int(p.price)})
		_properties.append({"name":p.name,"address":p.address,"area_m2":int(p.get("area_m2",0)),"price":int(p.price),"purchase_date":Time.get_datetime_string_from_system(),"purchase_day":int(_economy.game_day) if _economy != null else 1,"owner":_owner_id,"furnished":false,"certificate_id":certificate_id,"ledger_deed_id":deed_id,"history":[{"day":int(_economy.game_day) if _economy != null else 1,"owner":_owner_id,"action":"صدور سند اولیه"}]})
		_track_check_purchase("property",{"deed_id":deed_id,"address":String(p.address)})
		if _registry != null:
			_registry.update_citizen_field(_owner_id, "homes", _owned_home_names())
			_registry.update_citizen_field(_owner_id, "home_addresses", _owned_home_addresses())
		_save_state()
		_refresh_property_picker()
		_refresh_deed_picker()
		_set_status("ملک خریداری شد و خالی است: %s. برای چیدمان، ابتدا همان خانه را از فهرست انتخاب کن." % p.address)
	else:
		_set_status("خرید ملک انجام نشد؛ رمز یا موجودی حساب را بررسی کن.")

func _owned_home_names() -> Array:
	var out: Array = []
	for p in _properties:
		if String(p.get("owner","")) == _owner_id: out.append(p.get("name",""))
	return out

func _owned_home_addresses() -> Array:
	var out: Array = []
	for p in _properties:
		if String(p.get("owner","")) == _owner_id: out.append(p.get("address",""))
	return out

func _show_properties() -> void:
	var lines := ["املاک ثبت‌شده:"]
	for p in _properties:
		if String(p.get("owner","")) == _owner_id:
			lines.append("%s | %s | %d متر | خرید: %s | سند %s | %s | تاریخچه: %s" % [String(p.get("name","")),String(p.get("address","")),int(p.get("area_m2",0)),String(p.get("purchase_date","ثبت‌نشده")),String(p.get("certificate_id","ثبت‌نشده")),"مبله" if p.get("furnished",false) else "خالی",str(p.get("history",[]))])
	_set_status("\n".join(lines))

func _refresh_property_picker() -> void:
	if not is_instance_valid(_property_picker):
		return
	_property_picker.clear()
	for property in _properties:
		if String(property.get("owner", "")) != _owner_id:
			continue
		var index := _property_picker.item_count
		_property_picker.add_item("%s | %s" % [String(property.get("name", "ملک")), String(property.get("address", ""))])
		_property_picker.set_item_metadata(index, String(property.get("address", "")))

func _refresh_deed_picker() -> void:
	if not is_instance_valid(_deed_picker) or _ownership == null:
		return
	_deed_picker.clear()
	for deed in _ownership.get_deeds_for_owner(_owner_id):
		if bool(deed.get("void",false)):
			continue
		var deed_id := String(deed.get("id",""))
		var index := _deed_picker.item_count
		_deed_picker.add_item("%s | %s" % [String(deed.get("kind","")),deed_id])
		_deed_picker.set_item_metadata(index,deed_id)

func _selected_owned_property_index() -> int:
	if not is_instance_valid(_property_picker) or _property_picker.item_count == 0:
		return -1
	var address := String(_property_picker.get_item_metadata(_property_picker.selected))
	for i in range(_properties.size()):
		if String(_properties[i].get("owner", "")) == _owner_id and String(_properties[i].get("address", "")) == address:
			return i
	return -1

func _buy_shop_item() -> void:
	if _service.selected < 0 or _service.selected >= SHOP_CATALOG.size():
		_set_status("ابتدا کالا را انتخاب کن.")
		return
	var item: Dictionary = SHOP_CATALOG[_service.selected]
	var industry := get_parent().get_node_or_null("IndustrySystem")
	if industry != null and not industry.has_stock_for_shop_item(String(item.name), String(item.category)):
		_set_status("موجودی واقعی کارخانه برای این دسته تمام شده است؛ تولید باید فعال و مواد اولیه تأمین شود.")
		return
	if not _checkout(int(item.price), String(item.name)):
		_set_status("خرید ناموفق؛ رمز یا موجودی را بررسی کن.")
		return
	if industry != null:
		industry.consume_shop_stock(String(item.name), String(item.category), _owner_id, int(item.price))
	var furnishing_address := ""
	if String(item.category) == "لوازم خانگی":
		var property_index := _selected_owned_property_index()
		if property_index < 0:
			_set_status("خرید انجام شد، اما برای ثبت وسیله در خانه باید ملک خودت را انتخاب کنی.")
			_purchased_inventory.append({"name":String(item.name),"category":String(item.category),"day":int(_economy.game_day)})
		else:
			var key := String(_properties[property_index].get("address", ""))
			furnishing_address = key
			if not _furnishings.has(key):
				_furnishings[key] = []
			_furnishings[key].append(item.name)
			_properties[property_index]["furnished"] = true
	else:
		_purchased_inventory.append({"name":String(item.name),"category":String(item.category),"day":int(_economy.game_day)})
	_track_check_purchase("shop",{"item":String(item.name),"category":String(item.category),"address":furnishing_address if String(item.category) == "لوازم خانگی" else ""})
	_save_state()
	_set_status("خرید %s با موفقیت ثبت شد." % String(item.name))

func _show_purchased_inventory() -> void:
	_set_status("دارایی‌های خریداری‌شده:\\n%s" % str(_purchased_inventory))

func _show_furnishings() -> void:
	var lines := ["وسایل خانه‌های متعلق به تو:"]
	for property in _properties:
		if String(property.get("owner", "")) != _owner_id:
			continue
		var address := String(property.get("address", ""))
		var items: Array = _furnishings.get(address, [])
		var item_names := PackedStringArray()
		for item in items:
			item_names.append(String(item))
		lines.append("%s: %s" % [address, ", ".join(item_names) if not item_names.is_empty() else "هنوز وسیله‌ای ندارد"])
	_set_status("\n".join(lines))

func _apply_job() -> void:
	var job: String = JOBS[_job_picker.selected]
	for entry in _job_applications:
		if String(entry.get("citizen","")) == _owner_id and String(entry.get("job","")) == job and String(entry.get("status","")) in ["در انتظار بررسی","فعال"]:
			_set_status("برای این شغل درخواست فعال یا در انتظار بررسی داری.")
			return
	var entry := {"citizen":_owner_id,"job":job,"status":"در انتظار بررسی","applied_day":int(_economy.game_day) if _economy != null else 1}
	_job_applications.append(entry)
	_save_state()
	_set_status("درخواست شغل «%s» برای بررسی وزارت کار ثبت شد." % job)

func _approve_job() -> void:
	if _owner_id != "PLAYER-001" and not has_permission(_owner_id, "jobs.review"):
		_set_status("دسترسی رد شد: فقط سازنده یا وزیر کار می‌تواند درخواست را بررسی کند.")
		return
	var citizen_id := _target.text.strip_edges()
	var job := String(JOBS[_job_picker.selected])
	if citizen_id.is_empty() or _registry == null or _registry.get_profile(citizen_id).is_empty():
		_set_status("شناسه شهروند معتبر نیست.")
		return
	var pending_index := -1
	for i in range(_job_applications.size()):
		var application: Dictionary = _job_applications[i]
		if String(application.get("citizen","")) == citizen_id and String(application.get("job","")) == job and String(application.get("status","")) == "در انتظار بررسی":
			pending_index = i
			break
	if pending_index < 0:
		_set_status("درخواست در انتظار بررسی برای این شهروند و شغل پیدا نشد.")
		return
	for i in range(_job_applications.size()):
		var existing: Dictionary = _job_applications[i]
		if String(existing.get("citizen","")) == citizen_id and String(existing.get("status","")) == "فعال":
			existing["status"] = "جایگزین‌شده"
			_job_applications[i] = existing
	var approved: Dictionary = _job_applications[pending_index]
	approved["status"] = "فعال"
	approved["salary"] = int(JOB_WAGES[job])
	approved["started_day"] = int(_economy.game_day) if _economy != null else 1
	_job_applications[pending_index] = approved
	_registry.update_citizen_field(citizen_id,"job",job)
	_save_state()
	_set_status("درخواست پذیرفته شد: %s | %s | حقوق روزانه %s سکه." % [citizen_id,job,_format_money(int(JOB_WAGES[job]))])

func _reject_job() -> void:
	if _owner_id != "PLAYER-001" and not has_permission(_owner_id, "jobs.review"):
		_set_status("رد درخواست فقط با مجوز وزارت کار انجام می‌شود.")
		return
	var citizen_id := _target.text.strip_edges()
	var job := String(JOBS[_job_picker.selected])
	for i in range(_job_applications.size()):
		var application: Dictionary = _job_applications[i]
		if String(application.get("citizen","")) == citizen_id and String(application.get("job","")) == job and String(application.get("status","")) == "در انتظار بررسی":
			application["status"] = "ردشده"
			_job_applications[i] = application
			_save_state()
			_set_status("درخواست شغل %s برای %s رد شد." % [job,citizen_id])
			return
	_set_status("درخواست در انتظار بررسی پیدا نشد.")

func _pay_daily_wages(day_number: int) -> void:
	if _economy == null or _registry == null:
		return
	var paid := 0
	for entry in _job_applications:
		if String(entry.get("status","")) != "فعال":
			continue
		var citizen_id := String(entry.get("citizen",""))
		var profile: Dictionary = _registry.get_profile(citizen_id)
		var account_id := String(profile.get("account_id",""))
		var salary := int(entry.get("salary",JOB_WAGES.get(String(entry.get("job","")),0)))
		if account_id.is_empty() or salary <= 0:
			continue
		if _economy.pay_salary(account_id,salary,"حقوق روز %d | %s" % [day_number,String(entry.get("job",""))]):
			paid += 1
	if paid > 0:
		_set_status("حقوق روز %d برای %d شهروند پرداخت شد." % [day_number,paid])
	_save_state()

func _format_money(value: int) -> String:
	return str(value)

func _show_jobs() -> void:
	var lines := ["درخواست‌های شغلی:"]
	for j in _job_applications:
		lines.append("%s | %s | %s | حقوق روزانه %s | روز درخواست %s" % [String(j.get("citizen","")),String(j.get("job","")),String(j.get("status","")),str(j.get("salary",JOB_WAGES.get(String(j.get("job","")),0))),str(j.get("applied_day",j.get("started_day","-")))])
	_set_status("\n".join(lines))

func _selected_sim_number() -> String:
	if not is_instance_valid(_sim_picker) or _sim_picker.item_count == 0:
		return ""
	return String(_sim_picker.get_item_metadata(_sim_picker.selected))

func _refresh_sim_picker() -> void:
	if not is_instance_valid(_sim_picker):
		return
	_sim_picker.clear()
	for sim in _sim_cards:
		var number := String(sim.get("number",""))
		var index := _sim_picker.item_count
		_sim_picker.add_item("%s | %s روز اینترنت" % [number,int(_data_packages.get(number,0))])
		_sim_picker.set_item_metadata(index,number)
	if _sim_picker.item_count > 0:
		_sim_picker.select(_sim_picker.item_count - 1)

func _has_active_data() -> bool:
	var number := _selected_sim_number()
	return not number.is_empty() and int(_data_packages.get(number,0)) > 0

func _has_city_management_access() -> bool:
	return _owner_id == "PLAYER-001" or has_permission(_owner_id, "city.maintenance")

func _report_city_issue() -> void:
	var description := _target.text.strip_edges()
	if description.is_empty():
		_set_status("شرح خرابی و محل آن را در کادر شناسه/توضیحات وارد کن.")
		return
	var issue_id := "CITY-%05d" % (_maintenance_requests.size() + 1)
	_maintenance_requests.append({"id":issue_id,"reporter":_owner_id,"description":description,"reported_day":int(_economy.game_day) if _economy != null else 1,"status":"در انتظار تعمیر"})
	_save_state()
	_set_status("گزارش خرابی %s برای شهرداری ثبت شد." % issue_id)

func _show_city_issues() -> void:
	var lines := ["گزارش‌های خرابی و تعمیرات شهری:"]
	for issue in _maintenance_requests:
		lines.append("%s | %s | %s | %s" % [String(issue.get("id","")),String(issue.get("description","")),String(issue.get("status","")),str(issue.get("reported_day",0))])
	_set_status("\n".join(lines))

func _resolve_city_issue() -> void:
	if not _has_city_management_access():
		_set_status("ثبت تعمیر فقط برای سازنده یا شهردار مجاز است.")
		return
	var issue_id := _target.text.strip_edges()
	for i in range(_maintenance_requests.size()):
		var issue: Dictionary = _maintenance_requests[i]
		if String(issue.get("id","")) != issue_id or String(issue.get("status","")) != "در انتظار تعمیر":
			continue
		issue["status"] = "تعمیر شد"
		issue["resolved_by"] = _owner_id
		issue["resolved_day"] = int(_economy.game_day) if _economy != null else 1
		_maintenance_requests[i] = issue
		_save_state()
		_set_status("گزارش %s به‌عنوان تعمیرشده ثبت شد." % issue_id)
		return
	_set_status("گزارش باز با این شناسه پیدا نشد.")

func _dispatch_civic_guard() -> void:
	if not _has_city_management_access():
		_set_status("اعزام گارد ملی فقط با مجوز مدیریت شهری انجام می‌شود.")
		return
	var issue_id := _target.text.strip_edges()
	for i in range(_maintenance_requests.size()):
		var issue: Dictionary = _maintenance_requests[i]
		if String(issue.get("id","")) != issue_id or String(issue.get("status","")) != "در انتظار تعمیر":
			continue
		issue["status"] = "گارد ملی برای پشتیبانی شهری اعزام شد"
		issue["guard_dispatched_by"] = _owner_id
		issue["guard_dispatch_day"] = int(_economy.game_day) if _economy != null else 1
		_maintenance_requests[i] = issue
		_save_state()
		_set_status("گارد ملی برای پشتیبانی و ایمن‌سازی غیررزمی محل گزارش‌شده ثبت شد.")
		return
	_set_status("گزارش باز با این شناسه پیدا نشد.")

func _show_telecom() -> void:
	var lines := ["مخابرات | سیم‌کارت‌های ثبت‌شده:"]
	for sim in _sim_cards:
		var number := String(sim.get("number",""))
		lines.append("%s | %s | بسته اینترنت: %d روز" % [number,String(sim.get("type","معمولی")),int(_data_packages.get(number,0))])
	if _sim_cards.is_empty():
		lines.append("هنوز سیم‌کارتی خریداری نشده است.")
	_set_status("\n".join(lines))

func _show_documents() -> void:
	if _ownership == null:
		_set_status("دفتر اسناد در دسترس نیست.")
		return
	var lines := ["اسناد رسمی دارایی‌های شهروند:"]
	for deed in _ownership.get_deeds_for_owner(_owner_id):
		var description: Dictionary = deed.get("description",{})
		lines.append("%s | %s | %s | %s" % [String(deed.get("id","")),String(deed.get("kind","")),str(description), "در وثیقه" if bool(deed.get("locked",false)) else "آزاد"])
	_set_status("\n".join(lines))

func _buy_sim() -> void:
	if _sim_cards.size() >= 6:
		_set_status("سقف شش سیم‌کارت برای این شهروند تکمیل شده است.")
		return
	if not _checkout(500, "سیم‌کارت معمولی"):
		_set_status("خرید سیم‌کارت ناموفق؛ رمز یا موجودی را بررسی کن.")
		return
	var number := "09%09d" % (randi() % 1000000000)
	while _data_packages.has(number):
		number = "09%09d" % (randi() % 1000000000)
	_sim_cards.append({"number":number,"type":"معمولی","active":true,"owner":_owner_id})
	_track_check_purchase("sim",{"number":number})
	_data_packages[number] = 0
	_sim_active = true
	if _registry != null:
		var profile: Dictionary = _registry.get_profile(_owner_id)
		var phone_numbers: Array = profile.get("phone_numbers", [])
		phone_numbers.append(number)
		_registry.update_citizen_field(_owner_id, "phone_numbers", phone_numbers)
	_save_state()
	_refresh_sim_picker()
	_set_status("سیم‌کارت %s فعال شد. سقف مجاز این شهروند شش سیم‌کارت است." % number)

func _buy_data() -> void:
	var number := _selected_sim_number()
	if number.is_empty():
		_set_status("ابتدا سیم‌کارت تهیه و انتخاب کن.")
		return
	var days := int(_amount.text) if _amount.text.is_valid_int() else 1
	var package_price := 0
	match days:
		1: package_price = 100
		7: package_price = 500
		30: package_price = 1500
		_:
			_set_status("مدت بسته باید ۱، ۷ یا ۳۰ روز باشد.")
			return
	if not _checkout(package_price, "بسته اینترنت %d روزه برای %s" % [days,number]):
		_set_status("خرید بسته ناموفق است.")
		return
	_data_packages[number] = int(_data_packages.get(number,0)) + days
	_track_check_purchase("data",{"number":number,"days":days})
	_data_days = int(_data_packages[number])
	_save_state()
	_refresh_sim_picker()
	_set_status("بسته اینترنت %d روزه برای %s خریداری شد. اعتبار فعلی: %d روز." % [days,number,int(_data_packages[number])])

func _book_hall_event() -> void:
	if _registry == null or _event_picker == null:
		return
	var event_type := "ازدواج" if _event_picker.selected == 0 else "تولد"
	var partner_id := _target.text.strip_edges()
	if event_type == "ازدواج":
		var valid_marriage := false
		for marriage in _marriage_records:
			if String(marriage.get("status","")) == "ثبت‌شده" and _owner_id in [String(marriage.get("person_a","")),String(marriage.get("person_b",""))] and partner_id in [String(marriage.get("person_a","")),String(marriage.get("person_b",""))]:
				valid_marriage = true
				break
		if not valid_marriage or partner_id == _owner_id:
			_set_status("برای رزرو تالار عروسی، ازدواج هر دو شهروند باید قبلاً ثبت شده باشد.")
			return
	var days_ahead := int(_amount.text) if _amount.text.is_valid_int() else 1
	days_ahead = clampi(days_ahead,1,30)
	var fee := 5000 if event_type == "ازدواج" else 2000
	if not _checkout(fee,"رزرو تالار "+event_type):
		_set_status("رزرو تالار ناموفق؛ مبلغ، رمز یا کد چک را بررسی کن.")
		return
	var event_id := "EVENT-%05d" % (_events.size()+1)
	_events.append({"id":event_id,"type":event_type,"host":_owner_id,"partner":partner_id if event_type == "ازدواج" else "","event_day":(int(_economy.game_day) if _economy != null else 1)+days_ahead,"status":"رزرو شده","fee":fee})
	_track_check_purchase("event",{"event_id":event_id})
	_save_state()
	_set_status("تالار برای %s در روز %d رزرو شد. کد مراسم: %s" % [event_type,int(_events[_events.size()-1].get("event_day",0)),event_id])

func _show_hall_events() -> void:
	var lines := ["مراسم‌های رزروشده:"]
	for event in _events:
		lines.append("%s | %s | میزبان %s | روز %d | %s" % [String(event.get("id","")),String(event.get("type","")),String(event.get("host","")),int(event.get("event_day",0)),String(event.get("status",""))])
	_set_status("\n".join(lines))

func _register_marriage() -> void:
	var partner := _target.text.strip_edges()
	if partner.is_empty() or partner == _owner_id or _registry == null:
		_set_status("شناسه معتبر شهروند دیگری را وارد کن.")
		return
	var self_profile: Dictionary = _registry.get_profile(_owner_id)
	var partner_profile: Dictionary = _registry.get_profile(partner)
	if self_profile.is_empty() or partner_profile.is_empty():
		_set_status("ثبت ازدواج فقط برای دو شهروند ثبت‌شده در وزارت اطلاعات ممکن است.")
		return
	if String(self_profile.get("marital_status", "ثبت‌نشده")) == "متأهل" or String(partner_profile.get("marital_status", "ثبت‌نشده")) == "متأهل":
		_set_status("حداقل یکی از دو شهروند در حال حاضر متأهل ثبت شده است.")
		return
	_marriage_records.append({"person_a":_owner_id,"person_b":partner,"day":_economy.game_day if _economy != null else 1,"status":"ثبت‌شده"})
	_registry.update_citizen_field(_owner_id,"marital_status","متأهل")
	_registry.update_citizen_field(partner,"marital_status","متأهل")
	_save_state()
	_set_status("ثبت ازدواج با %s انجام شد و پرونده هر دو شهروند به‌روزرسانی شد." % partner)

func _show_marriages() -> void:
	var lines := ["سوابق عقد:"]
	for m in _marriage_records: lines.append("%s + %s | روز %s" % [m.person_a,m.person_b,m.day])
	_set_status("\n".join(lines))

func _assign_role() -> void:
	var citizen_id := _target.text.strip_edges()
	if citizen_id.is_empty() or _role_picker == null:
		_set_status("شناسه شهروند را وارد و یک نقش انتخاب کن.")
		return
	if _owner_id != "PLAYER-001":
		_set_status("دسترسی رد شد: فقط سازنده می‌تواند نقش تعیین کند.")
		return
	if _registry == null or _registry.get_profile(citizen_id).is_empty():
		_set_status("شهروند انتخاب‌شده در وزارت اطلاعات ثبت نشده است.")
		return
	var role_name := _role_picker.get_item_text(_role_picker.selected)
	var stored_roles: Variant = _assigned_roles.get(citizen_id, [])
	var roles: Array = stored_roles if stored_roles is Array else []
	if not roles.has(role_name):
		roles.append(role_name)
	_assigned_roles[citizen_id] = roles
	if _registry != null:
		_registry.update_citizen_field(citizen_id, "roles", roles)
	_save_state()
	_set_status("نقش «%s» به %s افزوده شد. چند نقش برای یک شهروند پشتیبانی می‌شود." % [role_name,citizen_id])

func has_role(citizen_id: String, role_name: String) -> bool:
	var roles: Array = _assigned_roles.get(citizen_id, [])
	return roles.has(role_name)

func has_permission(citizen_id: String, permission: String) -> bool:
	if citizen_id == "PLAYER-001":
		return true
	var roles: Array = _assigned_roles.get(citizen_id, [])
	for role_name in roles:
		var permissions: Array = ROLE_PERMISSIONS.get(String(role_name), [])
		if permissions.has(permission):
			return true
	return false

func get_role_permissions(role_name: String) -> Array:
	return ROLE_PERMISSIONS.get(role_name, []).duplicate()

func _show_roles() -> void:
	var lines := ["نقش‌های مدیریتی ثبت‌شده:"]
	for citizen_id in _assigned_roles:
		var roles: Array = _assigned_roles[citizen_id]
		lines.append("%s: %s" % [String(citizen_id), "، ".join(PackedStringArray(roles))])
	lines.append("شاخه‌های ارتش: " + "، ".join(ARMY_BRANCHES))
	lines.append("داده‌ها در این نمونه محلی‌اند؛ سرور آنلاین باید مجوز نهایی را اعتبارسنجی کند.")
	_set_status("\n".join(lines))

func _revoke_role() -> void:
	if _owner_id != "PLAYER-001":
		_set_status("لغو نقش فقط برای سازنده مجاز است.")
		return
	var citizen_id := _target.text.strip_edges()
	var role_name := _role_picker.get_item_text(_role_picker.selected)
	var roles: Array = _assigned_roles.get(citizen_id, [])
	if not roles.has(role_name):
		_set_status("این شهروند چنین نقشی ندارد.")
		return
	roles.erase(role_name)
	if roles.is_empty():
		_assigned_roles.erase(citizen_id)
	else:
		_assigned_roles[citizen_id] = roles
	if _registry != null:
		_registry.update_citizen_field(citizen_id, "roles", roles)
	_save_state()
	_set_status("نقش «%s» از %s لغو شد." % [role_name,citizen_id])

func _show_permissions() -> void:
	var lines := ["جدول مجوزهای نقش:"]
	for role_name in ROLE_LIST:
		lines.append("%s: %s" % [role_name, ", ".join(PackedStringArray(get_role_permissions(role_name)))])
	_set_status("\n".join(lines))


func _request_transfer() -> void:
	var target_id := _target.text.strip_edges()
	if target_id.is_empty() or _registry == null or _registry.get_profile(target_id).is_empty():
		_set_status("شناسه مالک جدید در وزارت اطلاعات پیدا نشد.")
		return
	if _ownership == null or _deed_picker.item_count == 0:
		_set_status("سند قابل انتقالی در فهرست وجود ندارد.")
		return
	var deed_id := String(_deed_picker.get_item_metadata(_deed_picker.selected))
	var deed: Dictionary = _ownership.get_deed(deed_id)
	if deed.is_empty() or String(deed.get("owner","")) != _owner_id or bool(deed.get("locked",false)):
		_set_status("سند انتخاب‌شده متعلق به تو نیست یا در وثیقه است.")
		return
	var transfer_id: String = _ownership.propose_transfer(deed_id, _owner_id, target_id)
	if transfer_id.is_empty():
		_set_status("پیشنهاد انتقال ساخته نشد؛ ممکن است پیشنهاد دیگری باز باشد.")
		return
	_set_status("پیشنهاد انتقال %s برای %s ثبت شد. گیرنده باید کد را تأیید کند." % [transfer_id, target_id])

func _accept_transfer_offer() -> void:
	if _ownership == null:
		_set_status("دفتر مالکیت در دسترس نیست.")
		return
	var transfer_id := _target.text.strip_edges()
	if transfer_id.is_empty() or not _ownership.accept_transfer(transfer_id, _owner_id):
		_set_status("تأیید انتقال ناموفق بود؛ کد پیشنهاد یا هویت گیرنده معتبر نیست.")
		return
	var offer: Dictionary = _ownership.get_transfer(transfer_id)
	var deed_id := String(offer.get("deed_id", ""))
	for i in range(_properties.size()):
		if String(_properties[i].get("ledger_deed_id", "")) == deed_id:
			var property: Dictionary = _properties[i]
			property["owner"] = _owner_id
			var history: Array = property.get("history", [])
			history.append({"day": int(_economy.game_day) if _economy != null else 1, "owner": _owner_id, "previous_owner": String(offer.get("from", "")), "action": "انتقال تأییدشده"})
			property["history"] = history
			_properties[i] = property
			break
	_sync_property_profiles()
	_save_state()
	_refresh_property_picker()
	_refresh_deed_picker()
	_set_status("انتقال سند %s تأیید شد و مالکیت به‌روزرسانی شد." % deed_id)

func _reject_transfer_offer() -> void:
	if _ownership == null:
		_set_status("دفتر مالکیت در دسترس نیست.")
		return
	var transfer_id := _target.text.strip_edges()
	if transfer_id.is_empty() or not _ownership.reject_transfer(transfer_id, _owner_id):
		_set_status("رد پیشنهاد انجام نشد؛ کد یا هویت طرفین معتبر نیست.")
		return
	_set_status("پیشنهاد انتقال %s رد شد و مالکیت تغییر نکرد." % transfer_id)

func _sync_property_profiles() -> void:
	if _registry == null:
		return
	var owner_ids: Array[String] = [_owner_id]
	if _registry != null:
		for profile in _registry.get_all_profiles():
			var profile_id := String(profile.get("id",""))
			if not profile_id.is_empty() and not owner_ids.has(profile_id):
				owner_ids.append(profile_id)
	for property in _properties:
		var owner_id := String(property.get("owner", ""))
		if not owner_id.is_empty() and not owner_ids.has(owner_id):
			owner_ids.append(owner_id)
	for citizen_id in owner_ids:
		var homes: Array = []
		var addresses: Array = []
		for property in _properties:
			if String(property.get("owner", "")) == citizen_id:
				homes.append(String(property.get("name", "")))
				addresses.append(String(property.get("address", "")))
		_registry.update_citizen_field(citizen_id, "homes", homes)
		_registry.update_citizen_field(citizen_id, "home_addresses", addresses)

func _place_order() -> void:
	if not _has_active_data():
		_set_status("برای فروشگاه اینترنتی، سیم‌کارت انتخاب‌شده و بسته اینترنت فعال لازم است.")
		return
	var item: Dictionary = SHOP_CATALOG[_service.selected]
	var industry := get_parent().get_node_or_null("IndustrySystem")
	if industry != null and not industry.has_stock_for_shop_item(String(item.name), String(item.category)):
		_set_status("موجودی واقعی کارخانه برای این کالا کافی نیست.")
		return
	if not _checkout(int(item.price), "سفارش اینترنتی: " + String(item.name)):
		_set_status("سفارش ثبت نشد؛ رمز یا موجودی را بررسی کن.")
		return
	if industry != null:
		industry.consume_shop_stock(String(item.name), String(item.category), _owner_id, int(item.price))
	var order_id := "ORD-%05d" % (_orders.size()+1)
	_orders.append({"id":order_id,"item":item.name,"category":item.category,"account":_active_account(),"placed_day":_economy.game_day if _economy != null else 1,"delivery_day":(_economy.game_day if _economy != null else 1)+1,"status":"در انتظار تحویل"})
	_track_check_purchase("order",{"order_id":order_id,"item":String(item.name),"category":String(item.category)})
	_save_state()
	_set_status("سفارش ثبت شد؛ تحویل یک روز بازی بعد انجام می‌شود.")

func _show_orders() -> void:
	var lines := ["سفارش‌ها:"]
	for o in _orders:
		lines.append("%s | %s | روز تحویل: %s" % [String(o.get("item", "")), String(o.get("status", "در انتظار تحویل")), str(o.get("delivery_day", "?"))])
	_set_status("\n".join(lines))

func _show_delivered_inventory() -> void:
	var lines := ["موجودی سفارش‌های تحویل‌شده:"]
	for item in _delivered_inventory:
		lines.append("%s | تحویل روز %s" % [String(item.get("item","")),str(item.get("day",""))])
	if _delivered_inventory.is_empty():
		lines.append("هنوز سفارشی تحویل نشده است.")
	_set_status("\n".join(lines))



func _refresh_status() -> void:
	_set_status("خدمات محلی فعال‌اند. برای خرید، مبلغ و رمز حساب آزمایشی را وارد کن. رمز حساب اولیه فعلاً 1234 است.")

func _set_status(message: String) -> void:
	if is_instance_valid(_status): _status.text = message
