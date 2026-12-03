extends Node3D
# Android test build: city layout, NPC map markers, army command map and Dena visual refinements.

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const VEHICLE_SYSTEMS_SCRIPT = preload("res://scripts/vehicle_interaction.gd")
const ARMY_COMMAND_SCRIPT = preload("res://scripts/army_command.gd")
const CITY_MAP_SCRIPT = preload("res://scripts/city_command_map.gd")
const ECONOMY_SCRIPT = preload("res://scripts/economy_system.gd")
const CITIZEN_REGISTRY_SCRIPT = preload("res://scripts/citizen_registry.gd")
const CITY_SERVICES_SCRIPT = preload("res://scripts/city_services.gd")
const MOBILE_JOYSTICK_SCRIPT = preload("res://scripts/mobile_joystick.gd")
var player: CharacterBody3D
var vehicles: Array[Node3D] = []
var current_vehicle: Node3D = null

const VEHICLES := [
	{"name":"DENA","length":4.6,"width":1.78,"height":1.48,"color":Color(0.12,0.22,0.34)},
	{"name":"PEUGEOT 207","length":4.0,"width":1.75,"height":1.48,"color":Color(0.72,0.12,0.10)},
	{"name":"LAND CRUISER","length":4.95,"width":1.98,"height":1.9,"color":Color(0.18,0.2,0.17)},
	{"name":"VXR","length":4.7,"width":1.85,"height":1.42,"color":Color(0.76,0.72,0.58)},
	{"name":"FERRARI","length":4.5,"width":1.95,"height":1.2,"color":Color(0.82,0.035,0.025)},
	{"name":"LAMBORGHINI","length":4.55,"width":2.0,"height":1.16,"color":Color(0.88,0.68,0.025)},
	{"name":"TIBA","length":3.9,"width":1.64,"height":1.45,"color":Color(0.68,0.7,0.72)},
	{"name":"TIBA 2","length":4.0,"width":1.66,"height":1.48,"color":Color(0.12,0.35,0.62)},
	{"name":"PRIDE","length":3.75,"width":1.6,"height":1.42,"color":Color(0.78,0.78,0.74)}
]

func _process(_delta: float) -> void:
	if is_instance_valid(current_vehicle) and is_instance_valid(player):
		player.global_position = current_vehicle.global_position + current_vehicle.global_transform.basis * Vector3(0.0, 0.2, 2.3)

func _ready() -> void:
	_build_world()
	_build_player()
	_build_vehicle_showroom()
	_build_economy_system()
	_build_citizen_registry()
	_build_city_services()
	_build_npcs()
	_build_mobile_controls()
	_build_army_command()
	_build_city_command_map()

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

func _build_city_services() -> void:
	var services := Node.new()
	services.name = "CityServices"
	services.set_script(CITY_SERVICES_SCRIPT)
	add_child(services)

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

func _add_box(parent: Node3D, title: String, pos: Vector3, size: Vector3, color: Color, solid: bool = true) -> void:
	var body := StaticBody3D.new() if solid else Node3D.new()
	body.name = title
	body.position = pos
	parent.add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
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
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.69, 0.8)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.7, 0.78)
	env.fog_density = 0.0018
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 100.0
	add_child(sun)

	_add_box(self, "City Ground", Vector3(0, -0.3, 0), Vector3(230, 0.5, 230), Color(0.22, 0.34, 0.25))
	_add_box(self, "Main Road", Vector3(0, 0.0, 0), Vector3(18, 0.08, 230), Color(0.075, 0.085, 0.1), false)
	_add_box(self, "Cross Road", Vector3(0, 0.01, 0), Vector3(230, 0.08, 18), Color(0.075, 0.085, 0.1), false)
	for i in range(-96, 97, 12):
		_add_box(self, "Road Marking", Vector3(0, 0.06, i), Vector3(0.18, 0.025, 4.5), Color(0.92, 0.88, 0.62), false)
		_add_box(self, "Road Marking", Vector3(i, 0.06, 0), Vector3(4.5, 0.025, 0.18), Color(0.92, 0.88, 0.62), false)

	var colors := [Color(0.55, 0.61, 0.68), Color(0.68, 0.58, 0.48), Color(0.46, 0.57, 0.65), Color(0.64, 0.67, 0.58)]
	for x in range(-4, 5):
		for z in range(-4, 5):
			if (abs(x) <= 2 and abs(z) <= 2) or (x <= -2 and x >= -3 and z >= 2 and z <= 3):
				continue
			var px := float(x) * 24.0
			var pz := float(z) * 24.0
			var height := float(9 + ((abs(x * 7 + z * 11) * 13) % 20))
			var width := 10.0 + float((abs(x + z) % 3) * 1.5)
			var color: Color = colors[abs(x * 3 + z * 5) % colors.size()]
			var building := StaticBody3D.new()
			building.name = "Building_%d_%d" % [x, z]
			building.position = Vector3(px, height / 2.0, pz)
			building.add_to_group("city_buildings")
			building.set_meta("map_label", "ساختمان مسکونی")
			add_child(building)
			_build_interior_building(building, width, height, 11.0, color)
			var building_label := Label3D.new()
			building_label.text = "ساختمان مسکونی"
			building_label.position = Vector3(0, height * 0.5 + 1.1, 0)
			building_label.font_size = 22
			building_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			building_label.modulate = Color(1.0, 0.94, 0.72)
			building.add_child(building_label)

	_add_service("BANK CENTRAL", Vector3(-29, 4, 28), Color(0.72, 0.61, 0.25))
	_add_service("CITY BANK", Vector3(29, 4, 28), Color(0.2, 0.48, 0.76))
	_add_service("CAR DEALERSHIP", Vector3(30, 4, 52), Color(0.2, 0.62, 0.48))
	_add_service("GOVERNMENT", Vector3(30, 4, -52), Color(0.36, 0.4, 0.52))
	_add_service("ستاد ارتش", Vector3(30, 4, -28), Color(0.28, 0.38, 0.32))
	_add_service("وزارت اطلاعات", Vector3(-30, 4, -28), Color(0.28, 0.32, 0.46))
	_add_service("بیمارستان", Vector3(-54, 4, 0), Color(0.72, 0.78, 0.82))
	_add_service("شهرداری", Vector3(54, 4, 0), Color(0.58, 0.54, 0.36))
	_add_service("وزارت کار", Vector3(-54, 4, -28), Color(0.42, 0.56, 0.48))

func _add_service(label_text: String, pos: Vector3, color: Color) -> void:
	var service := StaticBody3D.new()
	service.name = label_text
	service.position = pos
	service.add_to_group("city_buildings")
	service.set_meta("map_label", label_text)
	add_child(service)
	_build_interior_building(service, 17.0, 8.0, 13.0, color)
	var label := Label3D.new()
	label.text = label_text
	label.position = pos + Vector3(0, 5.2, 6.7)
	label.font_size = 32
	label.modulate = Color.WHITE
	add_child(label)

func _build_interior_building(building: Node3D, width: float, height: float, depth: float, wall_color: Color) -> void:
	# The front is deliberately glazed and the interior is built as real 3D geometry.
	var floors := maxi(1, int(floor(height / 3.4)))
	var wall := _material(wall_color.darkened(0.18), 0.05, 0.82)
	var floor_mat := _material(Color(0.48, 0.47, 0.43), 0.0, 0.9)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.22, 0.55, 0.72, 0.22)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	var frame := _material(Color(0.16, 0.19, 0.22), 0.55, 0.35)
	# Rear and side walls leave the front open behind transparent glazing.
	_add_box(building, "Rear wall", Vector3(0, 0, -depth * 0.5), Vector3(width, height, 0.28), wall, true)
	_add_box(building, "Left wall", Vector3(-width * 0.5, 0, 0), Vector3(0.28, height, depth), wall, true)
	_add_box(building, "Right wall", Vector3(width * 0.5, 0, 0), Vector3(0.28, height, depth), wall, true)
	_add_box(building, "Roof", Vector3(0, height * 0.5, 0), Vector3(width, 0.28, depth), wall, true)
	_add_box(building, "Foundation", Vector3(0, -height * 0.5, 0), Vector3(width, 0.3, depth), wall, true)
	# Floor slabs and visible furniture on every level.
	for level in range(floors):
		var y := -height * 0.5 + 0.22 + float(level) * (height / float(floors))
		_add_box(building, "Interior floor %d" % level, Vector3(0, y, 0), Vector3(width - 0.5, 0.12, depth - 0.5), floor_mat, false)
		var desk_color := _material(Color(0.32, 0.19, 0.11), 0.0, 0.72)
		var desk_y := y + 0.48
		_add_box(building, "Interior desk %d" % level, Vector3(-width * 0.2, desk_y, -0.15), Vector3(minf(2.2, width * 0.25), 0.12, 0.85), desk_color, false)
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
			_add_box(building, "Partition %d" % level, Vector3(0, y + 1.1, -depth * 0.18), Vector3(width * 0.48, 2.2, 0.12), wall, false)
	# Transparent front facade: rooms and furniture remain visible from outside.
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
		var yline := -height * 0.5 + float(level) * (height / float(floors))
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
		npc.set_meta("citizen_info", "شناسه: NPC-%03d | شغل: شهروند | وضعیت: فعال" % (i + 1))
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
		var car := Node3D.new()
		car.name = String(data.name).replace(" ","_")
		car.position = Vector3(-5.0, 0.0, 8.0) if i == 0 else Vector3(-68.0 + float(i % 3) * 12.0, 0.0, 56.0 + float(i / 3) * 8.0)
		car.set_script(VEHICLE_SYSTEMS_SCRIPT)
		_build_car_model(car, data)
		_setup_vehicle_interactions(car, data, i == 0)
		add_child(car)
		vehicles.append(car)
		var label := Label3D.new()
		label.text = "%s  |  %s" % [data.name, _format_price(i)]
		label.position = Vector3(0, float(data.height) + 1.0, 0)
		label.font_size = 22
		label.modulate = Color.WHITE
		car.add_child(label)


func _setup_vehicle_interactions(car: Node3D, data: Dictionary, show_controls: bool) -> void:
	var width: float = data.width
	var length: float = data.length
	var paint: Color = data.color
	var doors := {}
	for side in [-1.0, 1.0]:
		var suffix := "L" if side < 0.0 else "R"
		for row in ["front", "rear"]:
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

	var windows := {}
	for side in [-1.0, 1.0]:
		var suffix := "left" if side < 0.0 else "right"
		var pane := MeshInstance3D.new()
		pane.name = suffix.capitalize() + "WindowPane"
		var pane_mesh := BoxMesh.new()
		pane_mesh.size = Vector3(0.025, 0.29, length * 0.34)
		pane.mesh = pane_mesh
		pane.material_override = _material(Color(0.055, 0.12, 0.17), 0.25, 0.12)
		pane.position = Vector3(side * width * 0.397, 1.02, -0.12)
		car.add_child(pane)
		windows[suffix] = pane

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
	car.set("steering_wheel", car.get_node_or_null("SteeringWheel"))
	car.set("hood_pivot", hood)
	car.set("trunk_pivot", trunk)
	car.set("show_touch_panel", show_controls)

func _format_price(index: int) -> String:
	var prices := ["1,250,000","950,000","4,800,000","3,600,000","18,000,000","22,000,000","420,000","480,000","350,000"]
	return prices[index] + " $"

func _build_car_model(root: Node3D, data: Dictionary) -> void:
	var length: float = data.length
	var width: float = data.width
	var height: float = data.height
	var paint: Color = data.color
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(width, 0.48, length)
	body.mesh = body_mesh
	body.material_override = _material(paint,0.55,0.28)
	body.position.y = 0.68
	root.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(width*0.78,height*0.48,length*0.48)
	cabin.mesh = cabin_mesh
	cabin.material_override = _material(paint.lightened(0.12),0.35,0.3)
	cabin.position = Vector3(0,0.68+height*0.42,-0.12)
	root.add_child(cabin)
	var glass := _material(Color(0.055,0.12,0.17,0.82),0.25,0.12)
	_add_box(root,"Front windshield",Vector3(0,1.02,-length*0.17),Vector3(width*0.73,0.34,0.045),Color(0.06,0.13,0.18),false)
	_add_box(root,"Rear windshield",Vector3(0,1.02,length*0.2),Vector3(width*0.73,0.32,0.045),Color(0.06,0.13,0.18),false)
	for side in [-1.0,1.0]:
		_add_box(root,"Side glass",Vector3(side*width*0.395,1.02,-0.12),Vector3(0.035,0.34,length*0.42),Color(0.06,0.13,0.18),false)
		for zpos in [-length*0.32,length*0.32]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.34
			wheel_mesh.bottom_radius = 0.34
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.material_override = _material(Color(0.025,0.025,0.03),0.05,0.9)
			wheel.position = Vector3(side*(width*0.5+0.04),0.4,zpos)
			wheel.rotation.z = PI/2.0
			root.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.17
			hub_mesh.bottom_radius = 0.17
			hub_mesh.height = 0.235
			hub.mesh = hub_mesh
			hub.material_override = _material(Color(0.62,0.65,0.68),0.8,0.22)
			hub.position = wheel.position
			hub.rotation.z = PI/2.0
			root.add_child(hub)
	for side in [-1.0,1.0]:
		_add_box(root,"Headlight",Vector3(side*width*0.34,0.72,-length*0.505),Vector3(0.32,0.14,0.045),Color(0.92,0.94,0.82),false)
		_add_box(root,"Tail light",Vector3(side*width*0.34,0.72,length*0.505),Vector3(0.28,0.18,0.045),Color(0.7,0.035,0.02),false)
	_add_box(root,"Front grille",Vector3(0,0.62,-length*0.51),Vector3(width*0.34,0.2,0.04),Color(0.035,0.04,0.045),false)
	# Simplified visible cabin details: seats, dashboard, steering wheel and center console.
	for side in [-1.0,1.0]:
		_add_box(root,"Front seat",Vector3(side*0.25,0.88,-0.2),Vector3(0.34,0.42,0.32),Color(0.12,0.12,0.13),false)
	_add_box(root,"Dashboard",Vector3(0,0.94,-0.68),Vector3(width*0.72,0.16,0.2),Color(0.055,0.06,0.07),false)
	_add_box(root,"Center console",Vector3(0,0.82,-0.08),Vector3(0.18,0.18,0.62),Color(0.09,0.09,0.1),false)
	if String(data.name) == "DENA":
		var dena_trim := _material(Color(0.16, 0.17, 0.18), 0.35, 0.3)
		var chrome := _material(Color(0.72, 0.75, 0.78), 0.82, 0.2)
		for side in [-1.0, 1.0]:
			_add_box(root, "Dena side mirror", Vector3(side * width * 0.49, 1.12, -length * 0.25), Vector3(0.16, 0.12, 0.22), paint, false)
			_add_box(root, "Dena door handle", Vector3(side * width * 0.405, 0.78, -0.02), Vector3(0.035, 0.045, 0.22), Color(0.7, 0.72, 0.74), false)
			_add_box(root, "Dena fog lamp", Vector3(side * width * 0.31, 0.48, -length * 0.505), Vector3(0.18, 0.09, 0.035), Color(0.85, 0.9, 0.82), false)
		_add_box(root, "Dena chrome grille upper", Vector3(0, 0.78, -length * 0.515), Vector3(width * 0.38, 0.045, 0.045), chrome.albedo_color, false)
		_add_box(root, "Dena grille lower", Vector3(0, 0.53, -length * 0.515), Vector3(width * 0.42, 0.055, 0.04), Color(0.025, 0.03, 0.035), false)
		_add_box(root, "Dena instrument cluster", Vector3(0, 1.02, -0.58), Vector3(0.48, 0.11, 0.08), dena_trim.albedo_color, false)
		var steering := MeshInstance3D.new()
		var steering_mesh := TorusMesh.new()
		steering_mesh.inner_radius = 0.105
		steering_mesh.outer_radius = 0.135
		steering.name = "SteeringWheel"
		steering.mesh = steering_mesh
		steering.material_override = dena_trim
		steering.position = Vector3(-0.43, 1.02, -0.53)
		root.add_child(steering)
		_add_box(root, "Dena steering column", Vector3(-0.43, 0.93, -0.5), Vector3(0.07, 0.16, 0.12), dena_trim.albedo_color, false)
		var cabin_fan_node := Node3D.new()
		cabin_fan_node.name = "CabinVentFan"
		cabin_fan_node.position = Vector3(0, 1.0, -0.52)
		root.add_child(cabin_fan_node)
		var fan_blade := MeshInstance3D.new()
		var fan_blade_mesh := BoxMesh.new()
		fan_blade_mesh.size = Vector3(0.22, 0.025, 0.045)
		fan_blade.mesh = fan_blade_mesh
		fan_blade.material_override = dena_trim
		cabin_fan_node.add_child(fan_blade)
		root.set("cabin_fan", cabin_fan_node)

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

	var enter_button := Button.new()
	enter_button.text = "سوار / پیاده شدن"
	enter_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	enter_button.position = Vector2(-190, -74)
	enter_button.size = Vector2(176, 52)
	enter_button.pressed.connect(_toggle_vehicle_entry)
	layer.add_child(enter_button)

	var ministry_button := Button.new()
	ministry_button.text = "وزارت اطلاعات"
	ministry_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ministry_button.position = Vector2(18, 18)
	ministry_button.size = Vector2(150, 44)
	ministry_button.pressed.connect(func():
		var registry := get_node_or_null("CitizenRegistry")
		if registry != null:
			registry.toggle_panel()
	)
	layer.add_child(ministry_button)


func _toggle_vehicle_entry() -> void:
	if is_instance_valid(current_vehicle):
		var old_vehicle := current_vehicle
		if old_vehicle.has_method("set_driver_mode"):
			old_vehicle.set_driver_mode(false)
		player.set_driving(false)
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
	if nearest.has_method("set_driver_mode"):
		nearest.set_driver_mode(true)
