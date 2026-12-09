extends Node
class_name LifeCityCitizenRegistry

## Local citizen directory. Online records must be supplied by an authenticated backend.
const SAVE_PATH := "user://lifecity_citizens.cfg"

var _profiles: Dictionary = {}
var _economy: Node
var _panel: PanelContainer
var _list: VBoxContainer
var _details: Label
var _search: LineEdit
var _selected_id := ""

func _ready() -> void:
	_load_profiles()
	_economy = get_parent().get_node_or_null("EconomySystem")
	if _economy != null:
		if _economy.has_signal("balance_changed"):
			_economy.balance_changed.connect(_on_balance_changed)
		if _economy.has_signal("transaction_recorded"):
			_economy.transaction_recorded.connect(_on_transaction_recorded)
	_build_ui()
	_refresh_list()

func register_citizen(citizen_id: String, display_name: String, kind: String, job: String = "شهروند", account_id: String = "") -> void:
	if citizen_id.is_empty():
		return
	var profile: Dictionary = _profiles.get(citizen_id, {})
	profile["id"] = citizen_id
	profile["name"] = display_name
	profile["kind"] = kind
	profile["job"] = job
	profile["account_id"] = account_id
	profile["marital_status"] = String(profile.get("marital_status", "ثبت‌نشده"))
	profile["homes"] = profile.get("homes", [])
	profile["cars"] = profile.get("cars", [])
	profile["home_addresses"] = profile.get("home_addresses", [])
	profile["roles"] = profile.get("roles", [])
	_profiles[citizen_id] = profile
	_save_profiles()
	_refresh_list()

func get_profile(citizen_id: String) -> Dictionary:
	return _profiles.get(citizen_id, {}).duplicate(true)

func register_online_player(player_id: String, display_name: String, job: String = "شهروند", account_id: String = "") -> void:
	## Call only after the online identity has been verified by the game server.
	register_citizen(player_id, display_name, "بازیکن آنلاین", job, account_id)

func update_citizen_field(citizen_id: String, field_name: String, value: Variant) -> bool:
	if not _profiles.has(citizen_id):
		return false
	if not ["job", "marital_status", "homes", "cars", "home_addresses", "roles"].has(field_name):
		return false
	_profiles[citizen_id][field_name] = value
	_save_profiles()
	_refresh_list()
	return true

func _on_balance_changed(account_id: String, _balance: int) -> void:
	_refresh_list()
	if _selected_id != "":
		_show_details(_selected_id)

func _on_transaction_recorded(_record: Dictionary) -> void:
	_refresh_list()
	if _selected_id != "":
		_show_details(_selected_id)

func _save_profiles() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("citizens", "profiles", _profiles)
	cfg.save(SAVE_PATH)

func _load_profiles() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		_profiles = cfg.get_value("citizens", "profiles", {})

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CitizenRegistryUI"
	layer.layer = 12
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 48
	_panel.offset_top = 38
	_panel.offset_right = -48
	_panel.offset_bottom = -38
	_panel.visible = false
	layer.add_child(_panel)
	var open_button := Button.new()
	open_button.text = "وزارت اطلاعات"
	open_button.position = Vector2(18, 290)
	open_button.custom_minimum_size = Vector2(160, 44)
	layer.add_child(open_button)
	open_button.pressed.connect(toggle_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	_panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "وزارت اطلاعات | پرونده شهروندان"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "بستن"
	close.pressed.connect(func(): _panel.visible = false)
	header.add_child(close)
	_search = LineEdit.new()
	_search.placeholder_text = "جست‌وجوی نام یا شناسه شهروند"
	_search.text_changed.connect(func(_value: String): _refresh_list())
	root.add_child(_search)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = 280
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var detail_scroll := ScrollContainer.new()
	detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(detail_scroll)
	_details = Label.new()
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.add_child(_details)

func open_panel() -> void:
	_panel.visible = true
	_refresh_list()

func toggle_panel() -> void:
	_panel.visible = not _panel.visible
	if _panel.visible:
		_refresh_list()

func _refresh_list() -> void:
	if not is_instance_valid(_list):
		return
	for child in _list.get_children():
		child.queue_free()
	var query := _search.text.strip_edges().to_lower() if is_instance_valid(_search) else ""
	var ids := _profiles.keys()
	ids.sort()
	for citizen_id in ids:
		var p: Dictionary = _profiles[citizen_id]
		var searchable := (String(p.get("name", "")) + " " + String(citizen_id)).to_lower()
		if not query.is_empty() and not searchable.contains(query):
			continue
		var button := Button.new()
		button.text = "%s\n%s | %s" % [String(p.get("name", citizen_id)), String(citizen_id), String(p.get("kind", "شهروند"))]
		button.custom_minimum_size.y = 56
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_show_details.bind(String(citizen_id)))
		_list.add_child(button)

func _show_details(citizen_id: String) -> void:
	_selected_id = citizen_id
	if not _profiles.has(citizen_id):
		_details.text = "پرونده پیدا نشد."
		return
	var p: Dictionary = _profiles[citizen_id]
	var account_id := String(p.get("account_id", ""))
	var balance_text := "حساب ثبت نشده"
	var transactions_text := "گردش حساب ثبت نشده"
	if _economy != null and not account_id.is_empty():
		balance_text = "%s سکه" % _economy.get_balance(account_id)
		var statement: Array = _economy.get_statement(account_id)
		var rows: Array[String] = []
		for row in statement:
			rows.append("روز %s | %s | %s | %s" % [str(row.get("day", "?")), String(row.get("type", "")), str(row.get("amount", 0)), String(row.get("details", ""))])
		transactions_text = "\n".join(rows) if not rows.is_empty() else "تراکنشی ثبت نشده"
	_details.text = "شناسه: %s\nنام: %s\nنوع شهروند: %s\nشغل: %s\nوضعیت تأهل: %s\nحساب بانکی: %s\nموجودی: %s\nنقش‌ها: %s\n\nخانه‌ها: %s\nنشانی خانه‌ها: %s\nخودروها: %s\n\nگردش حساب:\n%s" % [
		citizen_id, String(p.get("name", "")), String(p.get("kind", "")), String(p.get("job", "")),
		String(p.get("marital_status", "ثبت‌نشده")), account_id if not account_id.is_empty() else "ندارد",
		balance_text, str(p.get("roles", [])), str(p.get("homes", [])), str(p.get("home_addresses", [])), str(p.get("cars", [])), transactions_text
	]
