extends Node3D
# Android test build: city layout, NPC map markers, army command map and Dena visual refinements.

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const VEHICLE_SYSTEMS_SCRIPT = preload("res://scripts/vehicle_interaction.gd")
const VEHICLE_MODEL_FACTORY_SCRIPT = preload("res://scripts/vehicle_model_factory.gd")
const ARMY_COMMAND_SCRIPT = preload("res://scripts/army_command.gd")
const CITY_MAP_SCRIPT = preload("res://scripts/city_command_map.gd")
const ECONOMY_SCRIPT = preload("res://scripts/economy_system.gd")
const CITIZEN_REGISTRY_SCRIPT = preload("res://scripts/citizen_registry.gd")
const OWNERSHIP_REGISTRY_SCRIPT = preload("res://scripts/ownership_registry.gd")
const CITY_SERVICES_SCRIPT = preload("res://scripts/city_services.gd")
const MOBILE_JOYSTICK_SCRIPT = preload("res://scripts/mobile_joystick.gd")
const OPENCITY_CITY_SCRIPT = preload("res://scripts/opencity_city.gd")
const OPENCITY_TRAFFIC_SCRIPT = preload("res://scripts/opencity_traffic.gd")
const BUILDING_INTERACTION_SCRIPT = preload("res://scripts/building_interaction.gd")
const INDUSTRY_SYSTEM_SCRIPT = preload("res://scripts/industry_system.gd")
const MULTIPLAYER_ROOM_SCRIPT = preload("res://scripts/multiplayer_room.gd")
const CREATOR_PANEL_SCRIPT = preload("res://scripts/creator_panel.gd")
const UI_HUB_SCRIPT = preload("res://scripts/ui_hub.gd")
var player: CharacterBody3D
var vehicles: Array[Node3D] = []
var current_vehicle: Node3D = null
var vehicle_entry_button: Button
var vehicle_camera_button: Button
var phone_hud_button: Button

const VEHICLE_PRICES := [1250000, 950000, 4800000, 3600000, 18000000, 22000000, 420000, 480000, 350000]
const VEHICLES := [
	{"name":"DENA PLUS","kind":"sedan","transmission":"manual","length":4.6,"width":1.78,"height":1.48,"color":Color(0.12,0.22,0.34),"max_speed_kmh":185.0,"acceleration_mps2":4.4,"brake_mps2":9.2,"lateral_grip":6.4,"wheelbase_m":2.67,"max_reverse_kmh":28.0,"max_steering_angle_deg":33.0},
	{"name":"PEUGEOT 207","kind":"hatchback","transmission":"manual","length":4.0,"width":1.75,"height":1.48,"color":Color(0.72,0.12,0.10),"max_speed_kmh":190.0,"acceleration_mps2":4.6,"brake_mps2":9.5,"lateral_grip":7.0,"wheelbase_m":2.54,"max_reverse_kmh":28.0,"max_steering_angle_deg":34.0,"asset_path":"res://assets/vehicles/2010_peugeot_207_rc_s1.glb"},
	{"name":"LAND CRUISER V8 2022","kind":"suv","transmission":"automatic","length":4.95,"width":1.98,"height":1.9,"color":Color(0.18,0.2,0.17),"max_speed_kmh":175.0,"acceleration_mps2":4.0,"brake_mps2":10.0,"lateral_grip":5.2,"wheelbase_m":2.85,"max_reverse_kmh":25.0,"max_steering_angle_deg":30.0,"asset_path":"res://assets/vehicles/toyota_landcruiser_v8_2022.glb"},
	{"name":"LEXUS RX 350 2022","kind":"crossover","transmission":"automatic","length":4.7,"width":1.85,"height":1.72,"color":Color(0.76,0.72,0.58),"max_speed_kmh":200.0,"acceleration_mps2":4.4,"brake_mps2":9.8,"lateral_grip":6.2,"wheelbase_m":2.79,"max_reverse_kmh":27.0,"max_steering_angle_deg":31.0,"asset_path":"res://assets/vehicles/2022_lexus_rx_350.glb"},
	{"name":"FERRARI SF90 STRADALE","kind":"sports","transmission":"automatic","length":4.5,"width":1.95,"height":1.2,"color":Color(0.82,0.035,0.025),"max_speed_kmh":340.0,"acceleration_mps2":8.0,"brake_mps2":12.0,"lateral_grip":8.5,"wheelbase_m":2.65,"max_reverse_kmh":35.0,"max_steering_angle_deg":29.0,"asset_path":"res://assets/vehicles/2020_ferrari_sf90_stradale.glb"},
	{"name":"LAMBORGHINI AVENTADOR","kind":"supercar","transmission":"automatic","length":4.55,"width":2.0,"height":1.16,"color":Color(0.88,0.68,0.025),"max_speed_kmh":350.0,"acceleration_mps2":8.4,"brake_mps2":12.5,"lateral_grip":8.8,"wheelbase_m":2.7,"max_reverse_kmh":35.0,"max_steering_angle_deg":28.0,"asset_path":"res://assets/vehicles/lamborghini_aventador.glb"},
	{"name":"TIBA","kind":"tiba","transmission":"manual","length":3.9,"width":1.64,"height":1.45,"color":Color(0.68,0.7,0.72),"max_speed_kmh":170.0,"acceleration_mps2":3.8,"brake_mps2":8.5,"lateral_grip":6.0,"wheelbase_m":2.37,"max_reverse_kmh":27.0,"max_steering_angle_deg":34.0},
	{"name":"TIBA 2","kind":"tiba2","transmission":"manual","length":4.0,"width":1.66,"height":1.48,"color":Color(0.12,0.35,0.62),"max_speed_kmh":180.0,"acceleration_mps2":4.0,"brake_mps2":8.7,"lateral_grip":6.1,"wheelbase_m":2.45,"max_reverse_kmh":27.0,"max_steering_angle_deg":34.0},
	{"name":"PRIDE 131","kind":"pride","transmission":"manual","length":3.75,"width":1.6,"height":1.42,"color":Color(0.78,0.78,0.74),"max_speed_kmh":160.0,"acceleration_mps2":3.6,"brake_mps2":8.2,"lateral_grip":5.8,"wheelbase_m":2.34,"max_reverse_kmh":26.0,"max_steering_angle_deg":34.0}
]

func _process(_delta: float) -> void:
	if is_instance_valid(current_vehicle) and is_instance_valid(player):
		player.global_position = current_vehicle.global_position + current_vehicle.global_transform.basis * Vector3(0.0, 0.18, 0.08)
		player.global_rotation.y = current_vehicle.global_rotation.y
	if is_instance_valid(vehicle_entry_button) and is_instance_valid(player):
		if is_instance_valid(current_vehicle):
			vehicle_entry_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			vehicle_entry_button.offset_left = -190.0
			vehicle_entry_button.offset_top = 82.0
			vehicle_entry_button.offset_right = -18.0
			vehicle_entry_button.offset_bottom = 132.0
			vehicle_entry_button.visible = true
			vehicle_entry_button.text = "پیاده شدن"
		else:
			vehicle_entry_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			vehicle_entry_button.offset_left = -176.0
			vehicle_entry_button.offset_top = -154.0
			vehicle_entry_button.offset_right = -20.0
			vehicle_entry_button.offset_bottom = -94.0
			var nearest_distance := 10.0
			for car in vehicles:
				if is_instance_valid(car):
					nearest_distance = minf(nearest_distance, player.global_position.distance_to(car.global_position))
			vehicle_entry_button.visible = nearest_distance < 10.0
			vehicle_entry_button.text = "سوار خودرو"
	if is_instance_valid(vehicle_camera_button):
		vehicle_camera_button.visible = is_instance_valid(current_vehicle)
	if is_instance_valid(phone_hud_button):
		# The visible phone launcher belongs to UIHub; suppress this legacy duplicate.
		phone_hud_button.visible = false

func _ready() -> void:
	if OS.has_feature("mobile"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_build_opencity_world()
	_build_player()
	_build_economy_system()
	_build_citizen_registry()
	_build_ownership_registry()
	_build_vehicle_showroom()
	_restore_vehicle_ownership()
	_build_city_services()
	_build_industry_system()
	_build_building_interaction()
	_build_npcs()
	_build_mobile_controls()
	_build_army_command()
	_build_city_command_map()
	_build_multiplayer_room()
	_build_creator_panel()
	_build_ui_hub()


func _build_opencity_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.39, 0.68)
	sky_material.sky_horizon_color = Color(0.68, 0.78, 0.88)
	sky_material.ground_bottom_color = Color(0.12, 0.16, 0.19)
	sky_material.ground_horizon_color = Color(0.45, 0.52, 0.55)
	var sky := Sky.new()
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.67, 0.73, 0.82)
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.66, 0.73, 0.8)
	env.fog_density = 0.00055
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 180.0
	add_child(sun)

	var city := Node3D.new()
	city.name = "OpenCityBase"
	city.set_script(OPENCITY_CITY_SCRIPT)
	add_child(city)

	var traffic := Node3D.new()
	traffic.name = "AmbientTraffic"
	traffic.set_script(OPENCITY_TRAFFIC_SCRIPT)
	add_child(traffic)

	# Central 5x5 civic and industrial district: every building named in the master spec has a physical address.
	var civic_buildings := [
		["بانک مرکزی", Vector3(-92, 4, -92), Color(0.72, 0.61, 0.25), 20.0, 8.0, 15.0],
		["بانک شهر", Vector3(-46, 4, -92), Color(0.2, 0.48, 0.76), 18.0, 8.0, 14.0],
		["نمایشگاه خودرو", Vector3(0, 4, -92), Color(0.2, 0.62, 0.48), 19.0, 8.0, 15.0],
		["ساختمان دولت", Vector3(46, 4, -92), Color(0.36, 0.4, 0.52), 20.0, 10.0, 15.0],
		["ستاد ارتش", Vector3(92, 17, -92), Color(0.28, 0.38, 0.32), 22.0, 34.0, 20.0],
		["وزارت اطلاعات", Vector3(-92, 4, -46), Color(0.28, 0.32, 0.46), 20.0, 8.0, 15.0],
		["بیمارستان", Vector3(-46, 5, -46), Color(0.72, 0.78, 0.82), 21.0, 10.0, 16.0],
		["شهرداری", Vector3(0, 4, -46), Color(0.58, 0.54, 0.36), 19.0, 8.0, 15.0],
		["وزارت کار", Vector3(46, 4, -46), Color(0.42, 0.56, 0.48), 18.0, 8.0, 14.0],
		["زندان", Vector3(92, 4, -46), Color(0.38, 0.4, 0.43), 20.0, 8.0, 16.0],
		["مخابرات", Vector3(-92, 4, 0), Color(0.2, 0.48, 0.62), 18.0, 8.0, 14.0],
		["دفترخانه", Vector3(-46, 4, 0), Color(0.52, 0.43, 0.32), 17.0, 8.0, 13.0],
		["بنگاه املاک", Vector3(0, 4, 0), Color(0.36, 0.56, 0.42), 18.0, 8.0, 14.0],
		["تالار عروسی", Vector3(46, 4, 0), Color(0.64, 0.45, 0.55), 21.0, 9.0, 17.0],
		["کاخ ریاست‌جمهوری", Vector3(92, 6, 0), Color(0.72, 0.68, 0.52), 24.0, 12.0, 22.0],
		["فروشگاه اصلی شهر", Vector3(-92, 4, 46), Color(0.54, 0.48, 0.37), 20.0, 8.0, 16.0],
		["کارخانه پوشاک", Vector3(-46, 4.5, 46), Color(0.48, 0.37, 0.58), 22.0, 9.0, 18.0],
		["کارخانه مواد غذایی", Vector3(0, 4.5, 46), Color(0.52, 0.62, 0.36), 22.0, 9.0, 18.0],
		["کارخانه لوازم خانگی", Vector3(46, 4.5, 46), Color(0.32, 0.55, 0.62), 22.0, 9.0, 18.0],
		["کارخانه دیجیتال", Vector3(92, 4.5, 46), Color(0.24, 0.43, 0.66), 22.0, 9.0, 18.0],
		["کارخانه مصالح ساختمانی", Vector3(-92, 4.5, 92), Color(0.54, 0.48, 0.39), 22.0, 9.0, 18.0],
		["کارخانه ساخت‌وساز", Vector3(-46, 4.5, 92), Color(0.62, 0.45, 0.3), 22.0, 9.0, 18.0],
		["کارخانه خودروسازی", Vector3(0, 4.5, 92), Color(0.3, 0.46, 0.55), 22.0, 9.0, 18.0],
		["کارخانه صنایع دفاعی", Vector3(46, 4.5, 92), Color(0.34, 0.42, 0.36), 22.0, 9.0, 18.0],
		["مرکز خرید و فروشگاه اینترنتی", Vector3(92, 4, 92), Color(0.56, 0.4, 0.48), 22.0, 9.0, 18.0]
	]
	for spec in civic_buildings:
		_add_service(String(spec[0]), spec[1], spec[2], float(spec[3]), float(spec[4]), float(spec[5]))

func _build_army_command() -> void:
	var command := Node3D.new()
	command.name = "ArmyCommandSystem"
	command.set_script(ARMY_COMMAND_SCRIPT)
	add_child(command)

func _build_city_command_map() -> void:
	var city_map := Node3D.new()
	city_map.name = "CityCommandMap"
	city_map.set_script(CITY_MAP_SCRIPT)
	add_child(city_map)
	var army := get_node_or_null("ArmyCommandSystem")
	if army != null and city_map.has_signal("destination_selected"):
		city_map.destination_selected.connect(army.set_map_destination)

func _build_ownership_registry() -> void:
	var ownership := Node.new()
	ownership.name = "OwnershipRegistry"
	ownership.set_script(OWNERSHIP_REGISTRY_SCRIPT)
	add_child(ownership)

func _build_city_services() -> void:
	var services := Node.new()
	services.name = "CityServices"
	services.set_script(CITY_SERVICES_SCRIPT)
	add_child(services)

func _build_industry_system() -> void:
	var industry := Node.new()
	industry.name = "IndustrySystem"
	industry.set_script(INDUSTRY_SYSTEM_SCRIPT)
	add_child(industry)
	industry.set_creator_authorized(true)

func _build_creator_panel() -> void:
	var creator_panel := Node.new()
	creator_panel.name = "CreatorPanel"
	creator_panel.set_script(CREATOR_PANEL_SCRIPT)
	add_child(creator_panel)

func _build_multiplayer_room() -> void:
	var room := Node.new()
	room.name = "MultiplayerRoom"
	room.set_script(MULTIPLAYER_ROOM_SCRIPT)
	add_child(room)

func _build_ui_hub() -> void:
	var ui_hub := Node.new()
	ui_hub.name = "UIHub"
	ui_hub.set_script(UI_HUB_SCRIPT)
	add_child(ui_hub)

func _build_building_interaction() -> void:
	var interaction := Node.new()
	interaction.name = "BuildingInteraction"
	interaction.set_script(BUILDING_INTERACTION_SCRIPT)
	interaction.set("player", player)
	add_child(interaction)

func _build_citizen_registry() -> void:
	var registry := Node.new()
	registry.name = "CitizenRegistry"
	registry.set_script(CITIZEN_REGISTRY_SCRIPT)
	add_child(registry)
	registry.register_citizen("PLAYER-001", "بازیکن", "بازیکن محلی", "شهروند", "PLAYER-001")

func _build_economy_system() -> void:
	var economy := Node.new()
	economy.name = "EconomySystem"
	economy.set_script(ECONOMY_SCRIPT)
	add_child(economy)

func _material(color: Color, metallic: float = 0.0, roughness: float = 0.72) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material

func _add_box(parent: Node3D, title: String, pos: Vector3, size: Vector3, material_or_color: Variant, solid: bool = true) -> void:
	var body := StaticBody3D.new() if solid else Node3D.new()
	body.name = title
	body.position = pos
	parent.add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	if material_or_color is Material:
		mesh_instance.material_override = material_or_color
	elif material_or_color is Color:
		mesh_instance.material_override = _material(material_or_color)
	else:
		push_error("Unsupported _add_box material for %s" % title)
	body.add_child(mesh_instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.16, 0.38, 0.68)
	sky_material.sky_horizon_color = Color(0.62, 0.76, 0.88)
	sky_material.ground_bottom_color = Color(0.12, 0.16, 0.19)
	sky_material.ground_horizon_color = Color(0.42, 0.48, 0.5)
	var sky := Sky.new()
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.69, 0.8)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.7, 0.78)
	env.fog_density = 0.0007
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 100.0
	add_child(sun)

	_add_box(self, "City Ground", Vector3(0, -0.3, 0), Vector3(230, 0.5, 230), Color(0.22, 0.34, 0.25))
	# A proper street grid: roads every 42 metres, with sidewalks and marked crossings.
	var road_lines := [-84.0, -42.0, 0.0, 42.0, 84.0]
	for road_coord in road_lines:
		_add_box(self, "Road_V_%d" % int(road_coord), Vector3(road_coord, 0.0, 0.0), Vector3(12.0, 0.08, 230.0), Color(0.075, 0.085, 0.1), false)
		_add_box(self, "Road_H_%d" % int(road_coord), Vector3(0.0, 0.01, road_coord), Vector3(230.0, 0.08, 12.0), Color(0.075, 0.085, 0.1), false)
		for side in [-1.0, 1.0]:
			_add_box(self, "Sidewalk_V_%d_%d" % [int(road_coord), int(side)], Vector3(road_coord + side * 8.0, 0.055, 0.0), Vector3(3.0, 0.12, 230.0), Color(0.48, 0.49, 0.46), false)
			_add_box(self, "Sidewalk_H_%d_%d" % [int(road_coord), int(side)], Vector3(0.0, 0.06, road_coord + side * 8.0), Vector3(230.0, 0.12, 3.0), Color(0.48, 0.49, 0.46), false)
	# Dashed lane markings keep the road grid readable from the driving camera.
	for road_coord in road_lines:
		for mark in range(-108, 109, 12):
			_add_box(self, "Lane_V_%d_%d" % [int(road_coord), mark], Vector3(road_coord, 0.075, float(mark)), Vector3(0.16, 0.025, 4.0), Color(0.92, 0.88, 0.62), false)
			_add_box(self, "Lane_H_%d_%d" % [int(road_coord), mark], Vector3(float(mark), 0.075, road_coord), Vector3(4.0, 0.025, 0.16), Color(0.92, 0.88, 0.62), false)

	var lot_centres := [-63.0, -21.0, 21.0, 63.0]
	var service_lots := {
		Vector2i(-21, 21): ["BANK CENTRAL", Color(0.72, 0.61, 0.25)],
		Vector2i(21, 21): ["CITY BANK", Color(0.2, 0.48, 0.76)],
		Vector2i(63, 21): ["CAR DEALERSHIP", Color(0.2, 0.62, 0.48)],
		Vector2i(63, -21): ["GOVERNMENT", Color(0.36, 0.4, 0.52)],
		Vector2i(21, -21): ["ستاد ارتش", Color(0.28, 0.38, 0.32)],
		Vector2i(-21, -21): ["وزارت اطلاعات", Color(0.28, 0.32, 0.46)],
		Vector2i(-63, 21): ["بیمارستان", Color(0.72, 0.78, 0.82)],
		Vector2i(-63, -21): ["شهرداری", Color(0.58, 0.54, 0.36)],
		Vector2i(-63, 63): ["وزارت کار", Color(0.42, 0.56, 0.48)]
	}
	var colors := [Color(0.55, 0.61, 0.68), Color(0.68, 0.58, 0.48), Color(0.46, 0.57, 0.65), Color(0.64, 0.67, 0.58)]
	for x in lot_centres:
		for z in lot_centres:
			var lot_key := Vector2i(int(x), int(z))
			# Every building occupies a lot between streets; none is placed on the road surface.
			_add_box(self, "Paved_Lot_%d_%d" % [int(x), int(z)], Vector3(x, 0.035, z), Vector3(30.0, 0.08, 30.0), Color(0.34, 0.36, 0.34), false)
			_add_box(self, "Building_Walkway_%d_%d" % [int(x), int(z)], Vector3(x, 0.09, z + 8.0), Vector3(2.6, 0.12, 11.0), Color(0.58, 0.57, 0.52), false)
			if service_lots.has(lot_key):
				var service_data: Array = service_lots[lot_key]
				_add_service(String(service_data[0]), Vector3(x, 4.0, z), service_data[1])
				continue
			var height := float(9 + ((abs(int(x) * 7 + int(z) * 11) * 13) % 20))
			var width := 10.0 + float((abs(int(x + z)) % 3) * 1.5)
			var color: Color = colors[abs(int(x) * 3 + int(z) * 5) % colors.size()]
			var building := StaticBody3D.new()
			building.name = "Building_%d_%d" % [int(x), int(z)]
			building.position = Vector3(x, height / 2.0, z)
			building.add_to_group("city_buildings")
			building.set_meta("map_label", "ساختمان مسکونی")
			add_child(building)
			_build_residential_shell(building, width, height, 11.0, color)
			var building_label := Label3D.new()
			building_label.text = "ساختمان مسکونی"
			building_label.position = Vector3(0, height * 0.5 + 1.1, 0)
			building_label.font_size = 22
			building_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			building_label.modulate = Color(1.0, 0.94, 0.72)
			building.add_child(building_label)

func _build_residential_shell(building: StaticBody3D, width: float, height: float, depth: float, color: Color) -> void:
	# Lightweight residential geometry keeps Android startup responsive.
	var shell := MeshInstance3D.new()
	shell.name = "ResidentialShell"
	var shell_mesh := BoxMesh.new()
	shell_mesh.size = Vector3(width, height, depth)
	shell.mesh = shell_mesh
	shell.material_override = _material(color, 0.08, 0.82)
	building.add_child(shell)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, height, depth)
	collision.shape = shape
	building.add_child(collision)

	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.16, 0.38, 0.52, 0.82)
	glass.metallic = 0.18
	glass.roughness = 0.24
	for floor_index in range(maxi(1, int(floor(height / 3.2)))):
		var y := -height * 0.5 + 1.8 + float(floor_index) * 3.2
		for side in [-1.0, 1.0]:
			var window := MeshInstance3D.new()
			window.name = "Window_%d_%s" % [floor_index, "L" if side < 0.0 else "R"]
			var window_mesh := BoxMesh.new()
			window_mesh.size = Vector3(width * 0.24, 1.05, 0.055)
			window.mesh = window_mesh
			window.material_override = glass
			window.position = Vector3(side * width * 0.25, y, depth * 0.5 + 0.035)
			building.add_child(window)

	var roof_trim := MeshInstance3D.new()
	roof_trim.name = "RoofTrim"
	var trim_mesh := BoxMesh.new()
	trim_mesh.size = Vector3(width + 0.35, 0.22, depth + 0.35)
	roof_trim.mesh = trim_mesh
	roof_trim.material_override = _material(color.darkened(0.28), 0.12, 0.65)
	roof_trim.position.y = height * 0.5 + 0.1
	building.add_child(roof_trim)

func _add_service(label_text: String, pos: Vector3, color: Color, width: float = 17.0, height: float = 8.0, depth: float = 13.0) -> void:
	var service := StaticBody3D.new()
	service.name = label_text
	service.position = pos
	service.add_to_group("city_buildings")
	service.set_meta("map_label", label_text)
	service.set_meta("building_width", width)
	service.set_meta("building_height", height)
	service.set_meta("building_depth", depth)
	service.set_meta("building_floors", maxi(1, int(floor(height / 3.4))))
	add_child(service)
	_build_interior_building(service, width, height, depth, color)
	var label := Label3D.new()
	label.text = label_text
	label.position = pos + Vector3(0, height * 0.5 + 1.2, depth * 0.5 + 0.2)
	label.font_size = 32
	label.modulate = Color.WHITE
	add_child(label)

func _build_interior_building(building: Node3D, width: float, height: float, depth: float, wall_color: Color) -> void:
	# Real walkable interior with a stairwell, visible stair treads and a continuous ramp collider.
	var floors := maxi(1, int(floor(height / 3.4)))
	var floor_height := height / float(floors)
	var wall := _material(wall_color.darkened(0.18), 0.05, 0.82)
	var floor_mat := _material(Color(0.48, 0.47, 0.43), 0.0, 0.9)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.22, 0.55, 0.72, 0.22)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	var frame := _material(Color(0.16, 0.19, 0.22), 0.55, 0.35)

	_add_box(building, "Rear wall", Vector3(0, 0, -depth * 0.5), Vector3(width, height, 0.28), wall, true)
	_add_box(building, "Left wall", Vector3(-width * 0.5, 0, 0), Vector3(0.28, height, depth), wall, true)
	_add_box(building, "Right wall", Vector3(width * 0.5, 0, 0), Vector3(0.28, height, depth), wall, true)
	_add_box(building, "Roof", Vector3(0, height * 0.5, 0), Vector3(width, 0.28, depth), wall, true)
	_add_box(building, "Foundation", Vector3(0, -height * 0.5, 0), Vector3(width, 0.3, depth), wall, true)

	var stair_x := -width * 0.32
	var stair_width := 2.35
	var stair_half_clearance := 1.48
	var stair_run := minf(depth - 1.8, 6.2)
	var stair_count := 0

	for level in range(floors):
		var y := -height * 0.5 + 0.22 + float(level) * floor_height
		if level == 0:
			_add_box(building, "Interior floor %d" % level, Vector3(0, y, 0), Vector3(width - 0.5, 0.12, depth - 0.5), floor_mat, true)
		else:
			# Leave a full-height stairwell opening so the upper flight meets the landing.
			var left_edge := -width * 0.5 + 0.25
			var right_edge := width * 0.5 - 0.25
			var left_end := stair_x - stair_half_clearance
			var right_start := stair_x + stair_half_clearance
			var left_width := left_end - left_edge
			var right_width := right_edge - right_start
			if left_width > 0.35:
				_add_box(building, "Interior floor %d left" % level, Vector3((left_edge + left_end) * 0.5, y, 0), Vector3(left_width, 0.12, depth - 0.5), floor_mat, true)
			if right_width > 0.35:
				_add_box(building, "Interior floor %d right" % level, Vector3((right_start + right_edge) * 0.5, y, 0), Vector3(right_width, 0.12, depth - 0.5), floor_mat, true)

		var desk_color := _material(Color(0.32, 0.19, 0.11), 0.0, 0.72)
		var desk_y := y + 0.48
		_add_box(building, "Interior desk %d" % level, Vector3(width * 0.12, desk_y, -0.15), Vector3(minf(2.2, width * 0.22), 0.12, 0.85), desk_color, false)
		_add_box(building, "Interior counter %d" % level, Vector3(width * 0.22, desk_y, -0.8), Vector3(minf(1.7, width * 0.2), 0.85, 0.12), wall, false)
		_add_box(building, "Interior cabinet %d" % level, Vector3(width * 0.28, y + 0.75, depth * 0.22), Vector3(0.55, 1.0, 0.42), frame, false)
		var lamp := OmniLight3D.new()
		lamp.name = "InteriorLight_%d" % level
		lamp.position = Vector3(0, y + 2.4, 0)
		lamp.light_color = Color(1.0, 0.82, 0.62)
		lamp.light_energy = 0.45
		lamp.omni_range = 7.0
		lamp.shadow_enabled = false
		building.add_child(lamp)
		if level > 0:
			_add_box(building, "Partition %d" % level, Vector3(width * 0.12, y + 1.1, -depth * 0.18), Vector3(width * 0.3, 2.2, 0.12), wall, false)

	# Alternate the stair direction on each storey, creating connected switchback flights.
	for level in range(floors - 1):
		var base_y := -height * 0.5 + 0.28 + float(level) * floor_height
		var rise := floor_height
		var count := maxi(16, ceili(rise / 0.18))
		stair_count += count
		var tread := stair_run / float(count)
		var direction := 1.0 if level % 2 == 0 else -1.0
		var start_z := -stair_run * 0.5 if direction > 0.0 else stair_run * 0.5
		var slope := atan(rise / stair_run)
		var ramp := StaticBody3D.new()
		ramp.name = "StairRamp_%d" % level
		ramp.position = Vector3(stair_x, base_y + rise * 0.5, 0)
		ramp.rotation.x = -slope if direction > 0.0 else slope
		building.add_child(ramp)
		var ramp_collision := CollisionShape3D.new()
		var ramp_shape := BoxShape3D.new()
		ramp_shape.size = Vector3(stair_width, 0.22, stair_run + 0.12)
		ramp_collision.shape = ramp_shape
		ramp.add_child(ramp_collision)

		for step_index in range(count):
			var step := MeshInstance3D.new()
			step.name = "StairTread_%d_%d" % [level, step_index]
			var step_mesh := BoxMesh.new()
			step_mesh.size = Vector3(stair_width, 0.13, tread + 0.035)
			step.mesh = step_mesh
			step.material_override = frame
			var step_y := base_y + rise * float(step_index + 1) / float(count) - 0.065
			var step_z := start_z + direction * (float(step_index) + 0.5) * tread
			step.position = Vector3(stair_x, step_y, step_z)
			building.add_child(step)

	# Hinged entrance door; proximity to the entrance opens it automatically.
	var door_pivot := Node3D.new()
	door_pivot.name = "DoorPivot"
	door_pivot.position = Vector3(-1.05, -height * 0.5 + 1.35, depth * 0.5 - 0.12)
	building.add_child(door_pivot)
	var door_body := AnimatableBody3D.new()
	door_body.name = "DoorBody"
	door_body.position.x = 1.05
	door_body.sync_to_physics = true
	door_pivot.add_child(door_body)
	var door_mesh := MeshInstance3D.new()
	var door_box := BoxMesh.new()
	door_box.size = Vector3(2.1, 2.7, 0.14)
	door_mesh.mesh = door_box
	door_mesh.material_override = _material(Color(0.24, 0.16, 0.1), 0.12, 0.5)
	door_body.add_child(door_mesh)
	var door_collision := CollisionShape3D.new()
	var door_shape := BoxShape3D.new()
	door_shape.size = Vector3(2.1, 2.7, 0.14)
	door_collision.shape = door_shape
	door_body.add_child(door_collision)

	var canopy := MeshInstance3D.new()
	var canopy_mesh := BoxMesh.new()
	canopy_mesh.size = Vector3(4.0, 0.22, 1.4)
	canopy.mesh = canopy_mesh
	canopy.material_override = frame
	canopy.position = Vector3(0, -height * 0.5 + 2.85, depth * 0.5 + 0.35)
	building.add_child(canopy)

	if building.name == "ستاد ارتش":
		var branch_names := ["فرماندهی کل", "نیروی زمینی", "نیروی هوایی", "نیروی دریایی", "نیروی فضایی", "گارد ملی", "گارد ساحلی", "تفنگداران دریایی"]
		for branch_index in range(branch_names.size()):
			var branch_label := Label3D.new()
			branch_label.name = "ArmyBranch_%d" % branch_index
			branch_label.text = branch_names[branch_index]
			branch_label.font_size = 24
			branch_label.modulate = Color(0.95, 0.9, 0.62)
			branch_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			var branch_floor := mini(branch_index, floors - 1)
			branch_label.position = Vector3(width * 0.12, -height * 0.5 + 0.28 + float(branch_floor) * floor_height + 2.4, -depth * 0.12)
			building.add_child(branch_label)

	var front := MeshInstance3D.new()
	front.name = "TransparentFrontFacade"
	var front_mesh := BoxMesh.new()
	front_mesh.size = Vector3(width - 0.25, height - 0.35, 0.07)
	front.mesh = front_mesh
	front.material_override = glass
	front.position = Vector3(0, 0, depth * 0.5 - 0.04)
	building.add_child(front)
	for x in [-width * 0.5 + 0.16, 0.0, width * 0.5 - 0.16]:
		_add_box(building, "Facade frame", Vector3(x, 0, depth * 0.5 + 0.02), Vector3(0.12, height, 0.16), frame, false)
	for level in range(floors + 1):
		var yline := -height * 0.5 + float(level) * floor_height
		_add_box(building, "Facade floor mullion", Vector3(0, yline, depth * 0.5 + 0.025), Vector3(width, 0.10, 0.16), frame, false)
	_add_box(building, "Roof trim", Vector3(0, height * 0.5 + 0.12, 0), Vector3(width + 0.3, 0.22, depth + 0.3), frame, false)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 12)
	add_child(player)

func _build_npcs() -> void:
	var positions := [Vector3(-13,0,13),Vector3(13,0,13),Vector3(-24,0,30),Vector3(24,0,30),Vector3(-13,0,36),Vector3(13,0,-22)]
	for i in range(positions.size()):
		var npc := Node3D.new()
		npc.name = "NPC_%02d" % i
		npc.position = positions[i]
		add_child(npc)
		npc.add_to_group("citizens")
		var skin_colors := [Color(0.72,0.49,0.34),Color(0.88,0.68,0.52),Color(0.48,0.31,0.22)]
		var skin := _material(skin_colors[i % skin_colors.size()])
		var clothes := _material([Color(0.16,0.32,0.55),Color(0.35,0.22,0.16),Color(0.12,0.42,0.28)][i % 3])
		var pants := _material(Color(0.12,0.14,0.19))
		_add_npc_capsule(npc,"Torso",0.25,0.68,Vector3(0,1.05,0),clothes)
		_add_npc_sphere(npc,"Head",0.17,Vector3(0,1.62,0),skin)
		for side in [-1.0,1.0]:
			_add_npc_capsule(npc,"Arm",0.085,0.58,Vector3(side*0.31,1.06,0),clothes)
			_add_npc_capsule(npc,"Leg",0.105,0.68,Vector3(side*0.13,0.42,0),pants)
			_add_box(npc,"Shoe",Vector3(side*0.13,0.08,-0.04),Vector3(0.18,0.12,0.28),Color(0.035,0.035,0.04),false)
		var label := Label3D.new()
		label.text = ["Reza","Sara","Arman","Nika","Farhad","Mina"][i]
		npc.set_meta("citizen_info", "شناسه: NPC-%03d | نام: %s | شغل: شهروند | وضعیت: فعال" % [i + 1, label.text])
		var economy_node := get_node_or_null("EconomySystem")
		if economy_node != null:
			var npc_account: String = economy_node.register_npc_account(label.text, i + 1)
			var registry := get_node_or_null("CitizenRegistry")
			if registry != null:
				registry.register_citizen("NPC-%03d" % (i + 1), label.text, "NPC", "شهروند", npc_account)
		label.position = Vector3(0,2.05,0)
		label.font_size = 20
		label.modulate = Color(1,1,1)
		npc.add_child(label)

func _add_npc_capsule(parent: Node3D, label: String, radius: float, height: float, pos: Vector3, mat: Material) -> void:
	var mesh := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = radius
	shape.height = height
	mesh.mesh = shape
	mesh.material_override = mat
	mesh.position = pos
	parent.add_child(mesh)

func _add_npc_sphere(parent: Node3D, label: String, radius: float, pos: Vector3, mat: Material) -> void:
	var mesh := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = radius * 2.0
	mesh.mesh = shape
	mesh.material_override = mat
	mesh.position = pos
	parent.add_child(mesh)

func _build_vehicle_showroom() -> void:
	for i in range(VEHICLES.size()):
		var data: Dictionary = VEHICLES[i]
		var car := CharacterBody3D.new()
		car.name = String(data.name).replace(" ","_")
		car.set_meta("vehicle_price", VEHICLE_PRICES[i])
		car.set_meta("vehicle_asset_path", String(data.get("asset_path", "")))
		car.set_meta("can_purchase_vehicle", not String(data.get("asset_path", "")).is_empty() and ResourceLoader.exists(String(data.get("asset_path", ""))))
		car.position = Vector3(-16.0 + float(i % 3) * 8.0, 0.02, -72.0 + float(i / 3) * 7.0)
		car.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
		car.floor_snap_length = 0.3
		car.safe_margin = 0.04
		var vehicle_collision := CollisionShape3D.new()
		vehicle_collision.name = "VehicleCollision"
		var vehicle_shape := BoxShape3D.new()
		vehicle_shape.size = Vector3(float(data.width) * 0.88, 1.08, float(data.length) * 0.86)
		vehicle_collision.shape = vehicle_shape
		vehicle_collision.position.y = 0.56
		car.add_child(vehicle_collision)
		car.set_script(VEHICLE_SYSTEMS_SCRIPT)
		_build_car_model(car, data)
		_setup_vehicle_interactions(car, data, true)
		add_child(car)
		vehicles.append(car)
		var label := Label3D.new()
		label.name = "VehicleLabel"
		label.text = "%s  |  %s" % [data.name, _format_price(i)]
		label.position = Vector3(0, float(data.height) + 1.0, 0)
		label.font_size = 22
		label.modulate = Color.WHITE
		car.add_child(label)


func _setup_vehicle_interactions(car: Node3D, data: Dictionary, show_controls: bool) -> void:
	var width: float = data.width
	var length: float = data.length
	var paint: Color = data.color
	car.set("max_speed_kmh", float(data.get("max_speed_kmh", 180.0)))
	car.set("acceleration_mps2", float(data.get("acceleration_mps2", 4.2)))
	car.set("brake_mps2", float(data.get("brake_mps2", 9.0)))
	car.set("lateral_grip", float(data.get("lateral_grip", 6.5)))
	car.set("wheelbase_m", float(data.get("wheelbase_m", 2.6)))
	car.set("max_reverse_kmh", float(data.get("max_reverse_kmh", 28.0)))
	car.set("max_steering_angle_deg", float(data.get("max_steering_angle_deg", 33.0)))
	var doors := {}
	for side in [-1.0, 1.0]:
		var suffix := "L" if side < 0.0 else "R"
		for row in (["front"] if String(data.get("kind", "")) in ["sports", "supercar"] else ["front", "rear"]):
			var pivot := Node3D.new()
			pivot.name = row + suffix + "DoorPivot"
			var z_pos := -length * 0.19 if row == "front" else length * 0.19
			pivot.position = Vector3(side * width * 0.395, 0.68, z_pos)
			car.add_child(pivot)
			var panel := MeshInstance3D.new()
			var panel_mesh := BoxMesh.new()
			panel_mesh.size = Vector3(0.055, 0.43, length * 0.19)
			panel.mesh = panel_mesh
			panel.material_override = _material(paint, 0.55, 0.28)
			panel.position = Vector3(side * 0.025, 0.0, length * 0.055 if row == "front" else -length * 0.055)
			pivot.add_child(panel)
			doors[row + suffix] = pivot

	var windows := {
		"left": car.get_node_or_null("LeftWindowGroup"),
		"right": car.get_node_or_null("RightWindowGroup")
	}
	var imported_root := car.get_node_or_null("ImportedVehicleAsset")
	if imported_root != null:
		var imported_left_door := _find_vehicle_part(imported_root, ["door_l", "doorleft"])
		var imported_right_door := _find_vehicle_part(imported_root, ["door_r", "doorright"])
		if imported_left_door != null:
			doors["frontL"] = imported_left_door
		if imported_right_door != null:
			doors["frontR"] = imported_right_door
		var imported_left_window := _find_vehicle_part(imported_root, ["window_l", "leftwindow"])
		var imported_right_window := _find_vehicle_part(imported_root, ["window_r", "rightwindow"])
		if imported_left_window != null:
			windows["left"] = imported_left_window
		if imported_right_window != null:
			windows["right"] = imported_right_window

	var hood := Node3D.new()
	hood.name = "HoodPivot"
	hood.position = Vector3(0.0, 0.91, -length * 0.39)
	car.add_child(hood)
	var hood_mesh := MeshInstance3D.new()
	var hood_shape := BoxMesh.new()
	hood_shape.size = Vector3(width * 0.72, 0.045, length * 0.19)
	hood_mesh.mesh = hood_shape
	hood_mesh.material_override = _material(paint, 0.55, 0.28)
	hood_mesh.position.z = -length * 0.085
	hood.add_child(hood_mesh)

	var trunk := Node3D.new()
	trunk.name = "TrunkPivot"
	trunk.position = Vector3(0.0, 0.91, length * 0.39)
	car.add_child(trunk)
	var trunk_mesh := MeshInstance3D.new()
	var trunk_shape := BoxMesh.new()
	trunk_shape.size = Vector3(width * 0.72, 0.045, length * 0.16)
	trunk_mesh.mesh = trunk_shape
	trunk_mesh.material_override = _material(paint, 0.55, 0.28)
	trunk_mesh.position.z = length * 0.065
	trunk.add_child(trunk_mesh)

	car.set("door_pivots", doors)
	car.set("window_nodes", windows)
	var headlights: Array[SpotLight3D] = []
	for side in [-1.0, 1.0]:
		var headlight := SpotLight3D.new()
		headlight.name = "HeadlightBeam_%s" % ("L" if side < 0.0 else "R")
		headlight.position = Vector3(side * width * 0.34, 0.76, -length * 0.49)
		headlight.rotation = Vector3(0.0, PI, 0.0)
		headlight.light_energy = 2.2
		headlight.spot_range = 22.0
		headlight.spot_angle = 38.0
		headlight.shadow_enabled = false
		headlight.visible = false
		car.add_child(headlight)
		headlights.append(headlight)
	car.set("headlight_nodes", headlights)
	var wipers: Array[Node3D] = []
	for wiper_index in range(2):
		var wiper := Node3D.new()
		wiper.name = "WindshieldWiper_%d" % wiper_index
		wiper.position = Vector3((float(wiper_index) - 0.5) * width * 0.22, 1.17, -length * 0.235)
		car.add_child(wiper)
		var blade := MeshInstance3D.new()
		var blade_mesh := BoxMesh.new()
		blade_mesh.size = Vector3(width * 0.28, 0.018, 0.025)
		blade.mesh = blade_mesh
		blade.material_override = _material(Color(0.025, 0.03, 0.035), 0.2, 0.5)
		blade.position.x = width * 0.10
		wiper.add_child(blade)
		wipers.append(wiper)
	car.set("wiper_nodes", wipers)
	var steering_node := car.get_node_or_null("SteeringWheel")
	if steering_node == null:
		steering_node = _find_vehicle_part(car, ["steer_hr", "steeringwheel", "steering_wheel"])
	if steering_node == null:
		var fallback_steering := MeshInstance3D.new()
		fallback_steering.name = "SteeringWheelFallback"
		var fallback_mesh := TorusMesh.new()
		fallback_mesh.inner_radius = 0.105
		fallback_mesh.outer_radius = 0.135
		fallback_steering.mesh = fallback_mesh
		fallback_steering.material_override = _material(Color(0.08, 0.09, 0.10), 0.2, 0.55)
		fallback_steering.position = Vector3(-width * 0.22, 1.13, -length * 0.19)
		fallback_steering.rotation.x = PI * 0.5
		car.add_child(fallback_steering)
		steering_node = fallback_steering
	car.set("steering_wheel", steering_node)
	for side in [-1.0, 1.0]:
		var arm_name := "DriverArmLeft" if side < 0.0 else "DriverArmRight"
		if car.get_node_or_null(arm_name) == null:
			var arm_root := Node3D.new()
			arm_root.name = arm_name
			arm_root.position = Vector3(side * width * 0.18, 1.10, -length * 0.17)
			car.add_child(arm_root)
			var sleeve := MeshInstance3D.new()
			var sleeve_mesh := CapsuleMesh.new()
			sleeve_mesh.radius = 0.035
			sleeve_mesh.height = 0.36
			sleeve.mesh = sleeve_mesh
			sleeve.material_override = _material(Color(0.08, 0.10, 0.13), 0.0, 0.88)
			sleeve.position = Vector3(-side * 0.055, -0.045, -0.015)
			sleeve.rotation.z = side * deg_to_rad(38.0)
			arm_root.add_child(sleeve)
			var hand := MeshInstance3D.new()
			var hand_mesh := SphereMesh.new()
			hand_mesh.radius = 0.052
			hand_mesh.height = 0.10
			hand.mesh = hand_mesh
			hand.material_override = _material(Color(0.73, 0.53, 0.39), 0.0, 0.82)
			hand.position = Vector3(-side * 0.11, 0.055, -0.035)
			arm_root.add_child(hand)
	car.set("driver_arm_left", car.get_node_or_null("DriverArmLeft"))
	car.set("driver_arm_right", car.get_node_or_null("DriverArmRight"))
	car.set("cabin_fan", car.get_node_or_null("CabinVentFan"))
	car.set("transmission_mode", String(data.get("transmission", "manual")))
	var wheel_nodes: Array[Node3D] = []
	_collect_vehicle_wheels(car, wheel_nodes)
	car.set("wheel_nodes", wheel_nodes)
	car.set("hood_pivot", hood)
	car.set("trunk_pivot", trunk)
	car.set("show_touch_panel", show_controls)

func _format_price(index: int) -> String:
	return String.num_int64(VEHICLE_PRICES[index]) + " سکه"

func _restore_vehicle_ownership() -> void:
	var ownership := get_node_or_null("OwnershipRegistry")
	if ownership == null or not ownership.has_method("get_all_deeds"):
		return
	for deed in ownership.get_all_deeds():
		if String(deed.get("kind", "")) != "vehicle" or bool(deed.get("void", false)):
			continue
		var description: Dictionary = deed.get("description", {})
		var vehicle_name := String(description.get("vehicle_name", ""))
		for car in vehicles:
			if car.name == vehicle_name:
				var deed_owner := String(deed.get("owner", ""))
				car.set_meta("vehicle_deed_id", String(deed.get("id", "")))
				car.set_meta("vehicle_owner_id", deed_owner)
				var vehicle_label := car.get_node_or_null("VehicleLabel") as Label3D
				if vehicle_label != null:
					var status_text := "سنددار" if deed_owner == "PLAYER-001" else "واگذارشده"
					vehicle_label.text = "%s  |  %s" % [car.name.replace("_", " "), status_text]

func purchase_vehicle(car: Node3D, pin: String) -> bool:
	if not is_instance_valid(car) or not bool(car.get_meta("can_purchase_vehicle", false)):
		return false
	if not String(car.get_meta("vehicle_deed_id", "")).is_empty():
		return false
	var economy := get_node_or_null("EconomySystem")
	var ownership := get_node_or_null("OwnershipRegistry")
	if economy == null or ownership == null:
		return false
	var account_id := String(economy.get_active_account_id())
	var price := int(car.get_meta("vehicle_price", 0))
	if account_id.is_empty() or price <= 0:
		return false
	if not economy.purchase(account_id, price, pin, "خرید خودرو " + car.name):
		return false
	var deed_id := String(ownership.register_deed("vehicle", "PLAYER-001", {
		"vehicle_name": car.name,
		"name": car.name,
		"price": price,
		"model_asset": String(car.get_meta("vehicle_asset_path", ""))
	}))
	if deed_id.is_empty():
		return false
	car.set_meta("vehicle_deed_id", deed_id)
	car.set_meta("vehicle_owner_id", "PLAYER-001")
	var vehicle_label := car.get_node_or_null("VehicleLabel") as Label3D
	if vehicle_label != null:
		vehicle_label.text = "%s  |  سنددار" % car.name.replace("_", " ")
	return true

func repair_vehicle(car: Node3D, pin: String) -> bool:
	if not is_instance_valid(car) or not car.has_method("repair_vehicle"):
		return false
	var health := float(car.get("vehicle_health"))
	if health >= 100.0:
		return false
	var economy := get_node_or_null("EconomySystem")
	if economy == null:
		return false
	var account_id := String(economy.get_active_account_id())
	var repair_cost := maxi(1000, int(ceil((100.0 - health) * 300.0)))
	if not economy.purchase(account_id, repair_cost, pin, "تعمیر خودرو " + car.name):
		return false
	car.call("repair_vehicle")
	return true

func spawn_owned_vehicle(car: Node3D) -> bool:
	if not is_instance_valid(car) or not is_instance_valid(player) or is_instance_valid(current_vehicle):
		return false
	var ownership := get_node_or_null("OwnershipRegistry")
	var deed_id := String(car.get_meta("vehicle_deed_id", ""))
	if ownership == null or deed_id.is_empty():
		return false
	var deed: Dictionary = ownership.get_deed(deed_id)
	if deed.is_empty() or bool(deed.get("void", false)) or bool(deed.get("locked", false)) or String(deed.get("owner", "")) != "PLAYER-001":
		return false
	car.global_position = player.global_position + player.global_transform.basis * Vector3(0.0, 0.0, -6.0)
	car.global_position.y = 0.02
	car.global_rotation.y = player.global_rotation.y
	return true

func _build_car_model(root: Node3D, data: Dictionary) -> void:
	var asset_path := String(data.get("asset_path", ""))
	if not asset_path.is_empty() and ResourceLoader.exists(asset_path):
		var packed := load(asset_path) as PackedScene
		if packed != null:
			var imported := packed.instantiate() as Node3D
			if imported != null:
				imported.name = "ImportedVehicleAsset"
				root.add_child(imported)
				root.set_meta("vehicle_model_source", asset_path)
				return
	VEHICLE_MODEL_FACTORY_SCRIPT.build(root, data)

func _find_vehicle_part(parent: Node, name_tokens: Array) -> Node3D:
	for child in parent.get_children():
		if child is Node3D:
			var normalized := String(child.name).to_lower().replace("_", "").replace(" ", "")
			for token in name_tokens:
				if normalized.contains(String(token).to_lower().replace("_", "").replace(" ", "")):
					return child as Node3D
			var nested := _find_vehicle_part(child, name_tokens)
			if nested != null:
				return nested
	return null

func _collect_vehicle_wheels(parent: Node, output: Array[Node3D]) -> void:
	for child in parent.get_children():
		if child is Node3D:
			var normalized := String(child.name).to_lower()
			if normalized.begins_with("wheel_") or normalized.contains("3dwheelfront") or normalized.contains("wheelfl") or normalized.contains("wheel_fr"):
				output.append(child as Node3D)
			else:
				_collect_vehicle_wheels(child, output)

func _build_mobile_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileHUD"
	add_child(layer)
	var joystick := Control.new()
	joystick.set_script(MOBILE_JOYSTICK_SCRIPT)
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(22, -178)
	joystick.custom_minimum_size = Vector2(154, 154)
	layer.add_child(joystick)
	joystick.connect("vector_changed", func(value: Vector2): player.set_mobile_direction(value))

	phone_hud_button = Button.new()
	phone_hud_button.text = "گوشی"
	phone_hud_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	phone_hud_button.offset_left = -176.0
	phone_hud_button.offset_top = -82.0
	phone_hud_button.offset_right = -20.0
	phone_hud_button.offset_bottom = -22.0
	phone_hud_button.custom_minimum_size = Vector2(156.0, 60.0)
	phone_hud_button.pressed.connect(func():
		var ui_hub := get_node_or_null("UIHub")
		if ui_hub != null:
			ui_hub.toggle_phone()
	)
	layer.add_child(phone_hud_button)
	# UIHub owns the visible phone button; keep this legacy duplicate hidden.
	phone_hud_button.visible = false

	vehicle_entry_button = Button.new()
	vehicle_entry_button.text = "سوار خودرو"
	vehicle_entry_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	vehicle_entry_button.offset_left = -176.0
	vehicle_entry_button.offset_top = -154.0
	vehicle_entry_button.offset_right = -20.0
	vehicle_entry_button.offset_bottom = -94.0
	vehicle_entry_button.custom_minimum_size = Vector2(156.0, 60.0)
	vehicle_entry_button.visible = false
	vehicle_entry_button.pressed.connect(_toggle_vehicle_entry)
	layer.add_child(vehicle_entry_button)

	vehicle_camera_button = Button.new()
	vehicle_camera_button.text = "تغییر نمای دوربین"
	vehicle_camera_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	vehicle_camera_button.offset_left = -190.0
	vehicle_camera_button.offset_top = 18.0
	vehicle_camera_button.offset_right = -18.0
	vehicle_camera_button.offset_bottom = 68.0
	vehicle_camera_button.visible = false
	vehicle_camera_button.pressed.connect(func():
		if is_instance_valid(player):
			player.toggle_vehicle_camera()
	)
	layer.add_child(vehicle_camera_button)


func _toggle_vehicle_entry() -> void:
	if is_instance_valid(current_vehicle):
		var old_vehicle := current_vehicle
		if old_vehicle.has_method("set_driver_mode"):
			old_vehicle.set_driver_mode(false)
		player.set_driving(false)
		player.set_vehicle_camera(false)
		player.global_position = old_vehicle.global_position + old_vehicle.global_transform.basis * Vector3(2.2, 0.0, 0.0)
		current_vehicle = null
		return
	var nearest: Node3D = null
	var nearest_distance := 9.0
	for car in vehicles:
		if not is_instance_valid(car):
			continue
		var distance := player.global_position.distance_to(car.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = car
	if nearest == null:
		return
	current_vehicle = nearest
	player.set_driving(true)
	player.set_vehicle_camera(false)
	if nearest.has_method("set_driver_mode"):
		nearest.set_driver_mode(true)
