extends Node
class_name LifeCityUIHub

var _layer: CanvasLayer
var _panel: PanelContainer
var _status: Label
var _economy: Node
var _registry: Node
var _services: Node
var _industry: Node
var _army: Node
var _creator: Node

func _ready() -> void:
	_economy = get_parent().get_node_or_null("EconomySystem")
	_registry = get_parent().get_node_or_null("CitizenRegistry")
	_services = get_parent().get_node_or_null("CityServices")
	_industry = get_parent().get_node_or_null("IndustrySystem")
	_army = get_parent().get_node_or_null("ArmyCommandSystem")
	_creator = get_parent().get_node_or_null("CreatorPanel")
	_build_phone()

func _build_phone() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "LIFE_CITY_PhoneLayer"
	_layer.layer = 35
	add_child(_layer)
	var screen := Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(screen)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_panel.offset_left = -390.0
	_panel.offset_top = -590.0
	_panel.offset_right = -18.0
	_panel.offset_bottom = -104.0
	_panel.custom_minimum_size = Vector2(350.0, 470.0)
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	screen.add_child(_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_panel.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "LIFE CITY  |  گوشی هوشمند"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	header.add_child(title)
	var close := Button.new()
	close.text = "×"
	close.custom_minimum_size = Vector2(44.0, 42.0)
	close.pressed.connect(close_phone)
	header.add_child(close)

	var subtitle := Label.new()
	subtitle.text = "خدمات و برنامه‌های شهروندی"
	subtitle.modulate = Color(0.55, 0.82, 0.86, 1.0)
	column.add_child(subtitle)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(grid)
	_add_app(grid, "بانک و اینترنت‌بانک", "EconomySystem", "open_panel")
	_add_app(grid, "خدمات شهر و فروشگاه", "CityServices", "open_panel")
	_add_app(grid, "وزارت اطلاعات", "CitizenRegistry", "open_panel")
	_add_app(grid, "صنایع و بورس", "IndustrySystem", "open_panel")
	_add_app(grid, "فرماندهی", "ArmyCommandSystem", "open_panel")
	_add_app(grid, "پنل سازنده", "CreatorPanel", "open_panel")

	_status = Label.new()
	_status.text = "برنامه‌ها با سامانه‌های بازی متصل می‌شوند."
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_status)

func _add_app(grid: GridContainer, label_text: String, node_name: String, method_name: String) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0.0, 68.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_launch_app.bind(node_name, method_name))
	grid.add_child(button)

func toggle_phone() -> void:
	if not is_instance_valid(_panel):
		return
	_panel.visible = not _panel.visible

func close_phone() -> void:
	if is_instance_valid(_panel):
		_panel.visible = false

func _launch_app(node_name: String, method_name: String) -> void:
	var target := get_parent().get_node_or_null(node_name)
	if target == null or not target.has_method(method_name):
		_status.text = "این برنامه هنوز به سامانه مربوط متصل نشده است."
		return
	if node_name == "CreatorPanel" and (not target.has_method("is_creator_accessible") or not target.is_creator_accessible()):
		_status.text = "این برنامه فقط برای حساب سازنده در دسترس است."
		return
	close_phone()
	target.call(method_name)
