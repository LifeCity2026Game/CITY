extends Node

var _player: CharacterBody3D
var _economy: Node
var _registry: Node
var _services: Node
var _industry: Node
var _army: Node
var _building_picker: OptionButton
var _status: Label
var _panel: PanelContainer

func _ready() -> void:
	_player = get_parent().get_node_or_null("Player") as CharacterBody3D
	_economy = get_parent().get_node_or_null("EconomySystem")
	_registry = get_parent().get_node_or_null("CitizenRegistry")
	_services = get_parent().get_node_or_null("CityServices")
	_industry = get_parent().get_node_or_null("IndustrySystem")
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
	layer.layer = 22
	add_child(layer)
	var open := Button.new()
	open.text = "پنل سازنده"
	open.position = Vector2(18, 452)
	open.custom_minimum_size = Vector2(160, 44)
	open.visible = _is_creator()
	open.pressed.connect(_open_panel)
	layer.add_child(open)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 34
	_panel.offset_top = 34
	_panel.offset_right = -34
	_panel.offset_bottom = -34
	_panel.visible = false
	layer.add_child(_panel)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "پنل مدیریت سازنده LIFE CITY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "بستن"
	close.pressed.connect(func(): _panel.visible = false)
	header.add_child(close)
	_building_picker = OptionButton.new()
	column.add_child(_building_picker)
	var teleport := Button.new()
	teleport.text = "انتقال به ساختمان انتخاب‌شده"
	teleport.pressed.connect(_teleport_to_building)
	column.add_child(teleport)
	var row_a := HBoxContainer.new()
	column.add_child(row_a)
	_add_button(row_a,"وزارت اطلاعات",_open_ministry)
	_add_button(row_a,"بانک و بانک مرکزی",_open_bank)
	var row_b := HBoxContainer.new()
	column.add_child(row_b)
	_add_button(row_b,"فرماندهی ارتش",_open_army)
	_add_button(row_b,"شهرداری و خدمات",_open_city_services)
	var row_c := HBoxContainer.new()
	column.add_child(row_c)
	_add_button(row_c,"صنایع و بورس",_open_industry)
	_add_button(row_c,"به‌روزرسانی فهرست ساختمان‌ها",_refresh_buildings)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	_refresh_buildings()
	if not _is_creator():
		open.disabled = true
		_status.text = "این پنل فقط برای حساب سازنده در دسترس است."

func _add_button(parent: HBoxContainer, label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 44
	button.pressed.connect(callback)
	parent.add_child(button)

func _open_panel() -> void:
	if not _is_creator():
		return
	_panel.visible = true
	_refresh_buildings()
	_set_status("دسترسی سازنده تأیید شد. این نسخه همچنان نمونه محلی است.")

func _refresh_buildings() -> void:
	if not is_instance_valid(_building_picker):
		return
	_building_picker.clear()
	var buildings := get_tree().get_nodes_in_group("city_buildings")
	buildings.sort_custom(func(a: Node, b: Node) -> bool:
		return String(a.get_meta("map_label",a.name)) < String(b.get_meta("map_label",b.name))
	)
	for building in buildings:
		if not building is Node3D:
			continue
		var node := building as Node3D
		var index := _building_picker.item_count
		_building_picker.add_item(String(node.get_meta("map_label",node.name)))
		_building_picker.set_item_metadata(index,node.get_path())
	_set_status("ساختمان‌های قابل انتقال: %d" % _building_picker.item_count)

func _teleport_to_building() -> void:
	if not _is_creator() or not is_instance_valid(_player) or _building_picker.item_count == 0:
		_set_status("انتقال انجام نشد؛ دسترسی یا ساختمان معتبر نیست.")
		return
	var path: NodePath = _building_picker.get_item_metadata(_building_picker.selected)
	var building := get_node_or_null(path) as Node3D
	if building == null:
		_set_status("ساختمان انتخاب‌شده دیگر در شهر وجود ندارد.")
		return
	var depth := float(building.get_meta("building_depth",12.0))
	_player.global_position = building.to_global(Vector3(0,0,depth * 0.5 + 3.0))
	_player.velocity = Vector3.ZERO
	_set_status("به نزدیکی «%s» منتقل شدی." % String(building.get_meta("map_label",building.name)))

func _open_ministry() -> void:
	if _is_creator() and _registry != null:
		_registry.open_panel()
		_set_status("وزارت اطلاعات باز شد.")

func _open_bank() -> void:
	if _is_creator() and _economy != null:
		_economy.open_panel()
		_set_status("پنل بانک و بانک مرکزی باز شد.")

func _open_army() -> void:
	if _is_creator() and _army != null:
		_army.open_panel()
		_set_status("فرماندهی انتزاعی و مأموریت‌های پشتیبانی باز شد.")

func _open_city_services() -> void:
	if _is_creator() and _services != null:
		_services.open_panel()
		_set_status("پنل شهرداری و خدمات شهر باز شد.")

func _open_industry() -> void:
	if _is_creator() and _industry != null:
		_industry.open_panel()
		_set_status("پنل صنایع و بورس باز شد.")

func _set_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message
