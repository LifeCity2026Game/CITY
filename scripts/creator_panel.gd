extends Node
class_name LifeCityCreatorPanel

var _player: CharacterBody3D
var _economy: Node
var _registry: Node
var _services: Node
var _army: Node
var _building_picker: OptionButton
var _status: Label
var _panel: PanelContainer
var _open_button: Button

func _ready() -> void:
	_player = get_parent().get_node_or_null("Player") as CharacterBody3D
	_economy = get_parent().get_node_or_null("EconomySystem")
	_registry = get_parent().get_node_or_null("CitizenRegistry")
	_services = get_parent().get_node_or_null("CityServices")
	_army = get_parent().get_node_or_null("ArmyCommandSystem")
	_build_ui()

func _is_creator() -> bool:
	return _economy != null and _economy.is_creator_account()

func is_creator_accessible() -> bool:
	return _is_creator()

func open_panel() -> void:
	_open_panel()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CreatorPanelUI"
	layer.layer = 40
	add_child(layer)
	_open_button = Button.new()
	_open_button.text = "پنل سازنده"
	_open_button.custom_minimum_size = Vector2(150, 48)
	_open_button.anchor_left = 1.0
	_open_button.anchor_top = 0.0
	_open_button.anchor_right = 1.0
	_open_button.anchor_bottom = 0.0
	_open_button.offset_left = -166
	_open_button.offset_top = 16
	_open_button.offset_right = -16
	_open_button.offset_bottom = 64
	_open_button.visible = _is_creator()
	_open_button.pressed.connect(_open_panel)
	layer.add_child(_open_button)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 18
	_panel.offset_top = 74
	_panel.offset_right = -18
	_panel.offset_bottom = -18
	_panel.visible = false
	layer.add_child(_panel)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 9)
	scroll.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "مرکز مدیریت سازنده"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "بستن"
	close.pressed.connect(func(): _panel.hide())
	header.add_child(close)
	var notice := Label.new()
	notice.text = "دسترسی محدود به حساب سازنده | تمام عملیات باید در سوابق ثبت شوند."
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(notice)

	_add_section_title(column, "مدیریت و نظارت")
	_add_action(column, "وزارت اطلاعات", _open_ministry)
	_add_action(column, "پنل بانک", _open_bank)
	_add_action(column, "پنل بانک مرکزی", _open_central_bank)
	_add_action(column, "فرماندهی ارتش", _open_army)
	_add_action(column, "اعطای مقام به NPC یا بازیکن آنلاین", _open_role_assignment)
	_add_action(column, "پنل زندان", _open_prison)
	_add_action(column, "پنل شهرداری", _open_city_hall)

	_add_section_title(column, "انتقال در شهر")
	_building_picker = OptionButton.new()
	_building_picker.custom_minimum_size.y = 46
	column.add_child(_building_picker)
	_add_action(column, "تلپورت به ساختمان انتخاب‌شده", _teleport_to_building)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	_refresh_buildings()
	if not _is_creator():
		_open_button.hide()
		_status.text = "دسترسی رد شد: این پنل فقط برای حساب سازنده است."

func _add_section_title(parent: VBoxContainer, text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 19)
	label.modulate = Color(0.42, 0.88, 0.88, 1.0)
	parent.add_child(label)

func _add_action(parent: VBoxContainer, label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)

func _open_panel() -> void:
	if not _is_creator():
		return
	_panel.show()
	_refresh_buildings()
	_set_status("دسترسی سازنده تأیید شد. این نسخه از پنل هنوز نمونه محلی است.")

func _refresh_buildings() -> void:
	if not is_instance_valid(_building_picker):
		return
	_building_picker.clear()
	var buildings := get_tree().get_nodes_in_group("city_buildings")
	buildings.sort_custom(func(a: Node, b: Node) -> bool:
		return String(a.get_meta("map_label", a.name)) < String(b.get_meta("map_label", b.name))
	)
	for building in buildings:
		if not building is Node3D:
			continue
		var node := building as Node3D
		var index := _building_picker.item_count
		_building_picker.add_item(String(node.get_meta("map_label", node.name)))
		_building_picker.set_item_metadata(index, node.get_path())
	if _building_picker.item_count > 0:
		_building_picker.select(0)
	_set_status("ساختمان‌های قابل انتخاب برای تلپورت: %d" % _building_picker.item_count)

func _teleport_to_building() -> void:
	if not _is_creator() or not is_instance_valid(_player) or _building_picker.item_count == 0:
		_set_status("تلپورت انجام نشد؛ دسترسی، بازیکن یا ساختمان معتبر نیست.")
		return
	var path: NodePath = _building_picker.get_item_metadata(_building_picker.selected)
	var building := get_node_or_null(path) as Node3D
	if building == null:
		_set_status("ساختمان انتخاب‌شده در شهر پیدا نشد.")
		return
	var depth := float(building.get_meta("building_depth", 12.0))
	_player.global_position = building.to_global(Vector3(0, 0, depth * 0.5 + 3.0))
	_player.velocity = Vector3.ZERO
	_set_status("به نزدیکی «%s» منتقل شدی." % String(building.get_meta("map_label", building.name)))

func _open_ministry() -> void:
	if _is_creator() and _registry != null:
		_registry.open_panel()
		_set_status("پنل وزارت اطلاعات باز شد.")

func _open_bank() -> void:
	if _is_creator() and _economy != null:
		if _economy.has_method("open_panel_to_action"):
			_economy.open_panel_to_action("موجودی")
		else:
			_economy.open_panel()
		_set_status("بخش عملیات حساب بانکی باز شد.")

func _open_central_bank() -> void:
	if _is_creator() and _economy != null:
		if _economy.has_method("open_panel_to_action"):
			_economy.open_panel_to_action("فهرست حساب‌های بانک مرکزی")
		else:
			_economy.open_panel()
		_set_status("بخش عملیات بانک مرکزی باز شد.")

func _open_army() -> void:
	if _is_creator() and _army != null:
		_army.open_panel()
		_set_status("فرماندهی و مأموریت‌های پشتیبانی باز شد.")

func _open_role_assignment() -> void:
	if _is_creator() and _services != null:
		if _services.has_method("open_panel_to_action"):
			_services.open_panel_to_action("انتصاب نقش به شهروند")
		else:
			_services.open_panel()
		_set_status("بخش انتصاب نقش به شهروند باز شد.")

func _open_prison() -> void:
	if _is_creator() and _economy != null:
		if _economy.has_method("open_panel_to_action"):
			_economy.open_panel_to_action("سوابق زندان")
		else:
			_economy.open_panel()
		_set_status("بخش سوابق و مدیریت احکام زندان باز شد.")

func _open_city_hall() -> void:
	if _is_creator() and _services != null:
		if _services.has_method("open_panel_to_action"):
			_services.open_panel_to_action("ثبت خرابی شهری")
		else:
			_services.open_panel()
		_set_status("بخش شهرداری و گزارش‌های شهری باز شد.")

func _set_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message
