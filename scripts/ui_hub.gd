extends Node
class_name LifeCityUIHub

var _layer: CanvasLayer
var _phone_panel: PanelContainer
var _public_panel: PanelContainer
var _status: Label
var _economy: Node
var _services: Node
var _creator: Node

func _ready() -> void:
	_economy = get_parent().get_node_or_null("EconomySystem")
	_services = get_parent().get_node_or_null("CityServices")
	_creator = get_parent().get_node_or_null("CreatorPanel")
	_build_interface()

func _build_interface() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "LIFE_CITY_PublicUILayer"
	_layer.layer = 35
	add_child(_layer)

	var screen := Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(screen)

	var menu_button := Button.new()
	menu_button.text = "همه‌چیز"
	menu_button.custom_minimum_size = Vector2(112, 48)
	menu_button.anchor_left = 1.0
	menu_button.anchor_top = 1.0
	menu_button.anchor_right = 1.0
	menu_button.anchor_bottom = 1.0
	menu_button.offset_left = -246
	menu_button.offset_top = -68
	menu_button.offset_right = -130
	menu_button.offset_bottom = -16
	menu_button.pressed.connect(toggle_public_menu)
	screen.add_child(menu_button)

	var phone_button := Button.new()
	phone_button.text = "گوشی"
	phone_button.custom_minimum_size = Vector2(112, 48)
	phone_button.anchor_left = 1.0
	phone_button.anchor_top = 1.0
	phone_button.anchor_right = 1.0
	phone_button.anchor_bottom = 1.0
	phone_button.offset_left = -122
	phone_button.offset_top = -68
	phone_button.offset_right = -6
	phone_button.offset_bottom = -16
	phone_button.pressed.connect(toggle_phone)
	screen.add_child(phone_button)

	_public_panel = _make_panel(screen, Vector2(-190, -270), Vector2(190, 250))
	_build_public_menu()

	_phone_panel = _make_panel(screen, Vector2(-190, -300), Vector2(190, 280))
	_build_phone()

func _make_panel(parent: Control, top_left: Vector2, bottom_right: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = top_left.x
	panel.offset_top = top_left.y
	panel.offset_right = bottom_right.x
	panel.offset_bottom = bottom_right.y
	panel.visible = false
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(panel)
	return panel

func _build_public_menu() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_public_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "منوی عمومی LIFE CITY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "×"
	close.pressed.connect(func(): _public_panel.hide())
	header.add_child(close)
	_add_menu_button(column, "دارایی‌ها و اسناد مالکیت", _open_assets)
	_add_menu_button(column, "خدمات شهروندی", _open_citizen_services)
	_add_menu_button(column, "باز کردن گوشی", toggle_phone)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "موجودی حساب در این منو نمایش داده نمی‌شود."
	column.add_child(_status)

func _build_phone() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_phone_panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "گوشی شهروندی"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "×"
	close.pressed.connect(close_phone)
	header.add_child(close)
	var subtitle := Label.new()
	subtitle.text = "برنامه‌ها و خدمات سیم‌کارت"
	subtitle.modulate = Color(0.45, 0.86, 0.88, 1.0)
	column.add_child(subtitle)
	_add_menu_button(column, "اینترنت‌بانک", _open_internet_bank)
	_add_menu_button(column, "فروشگاه اینترنتی", _open_online_store)
	_add_menu_button(column, "مخابرات و بسته اینترنت", _open_telecom)
	var note := Label.new()
	note.text = "وزارت اطلاعات، فرماندهی و مدیریت شهر در گوشی عمومی قرار ندارند."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 13)
	column.add_child(note)

func _add_menu_button(parent: VBoxContainer, label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)

func toggle_phone() -> void:
	if is_instance_valid(_phone_panel):
		_phone_panel.visible = not _phone_panel.visible
		if _phone_panel.visible:
			_public_panel.hide()

func close_phone() -> void:
	if is_instance_valid(_phone_panel):
		_phone_panel.hide()

func toggle_public_menu() -> void:
	if is_instance_valid(_public_panel):
		_public_panel.visible = not _public_panel.visible
		if _public_panel.visible:
			_phone_panel.hide()

func _open_internet_bank() -> void:
	close_phone()
	if _economy != null and _economy.has_method("open_panel"):
		_economy.call("open_panel")
		_set_status("اینترنت‌بانک باز شد.")
	else:
		_set_status("سامانه اینترنت‌بانک در دسترس نیست.")

func _open_online_store() -> void:
	_open_services("فروشگاه اینترنتی", "سفارش اینترنتی")

func _open_telecom() -> void:
	_open_services("مخابرات و بسته اینترنت", "وضعیت مخابرات و سیم‌کارت‌ها")

func _open_assets() -> void:
	_open_services("دارایی‌ها و اسناد مالکیت", "دارایی‌های من")

func _open_citizen_services() -> void:
	_open_services("خدمات شهروندی", "درخواست شغل")

func _open_services(label_text: String, action_label: String = "") -> void:
	close_phone()
	_public_panel.hide()
	if _services != null:
		if not action_label.is_empty() and _services.has_method("open_panel_to_action"):
			_services.call("open_panel_to_action", action_label)
		elif _services.has_method("open_panel"):
			_services.call("open_panel")
		else:
			_set_status("پنل خدمات شهروندی هنوز در دسترس نیست.")
			return
		_set_status("%s: بخش مربوط باز شد." % label_text)
	else:
		_set_status("پنل خدمات شهروندی هنوز در دسترس نیست.")

func _set_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message
