extends RefCounted
class_name LifeCityVehicleModelFactory
## Procedural, original low-poly vehicle bodies for the nine LIFE CITY showroom vehicles.
## All dimensions are metres; front of each vehicle faces local -Z.

static func build(root: Node3D, data: Dictionary) -> void:
	var kind := String(data.get("kind", "sedan"))
	var length := float(data.get("length", 4.2))
	var width := float(data.get("width", 1.75))
	var height := float(data.get("height", 1.48))
	var paint_color: Color = data.get("color", Color(0.55, 0.58, 0.62))
	var profile := _profile(kind, height)
	var paint := _material(paint_color, 0.62, 0.26)
	var dark := _material(Color(0.025, 0.032, 0.04), 0.08, 0.82)
	var glass := _material(Color(0.035, 0.105, 0.15, 0.78), 0.24, 0.14, true)
	var chrome := _material(Color(0.68, 0.72, 0.76), 0.86, 0.2)
	var lamp := _material(Color(0.92, 0.94, 0.84), 0.2, 0.22)
	var red_lamp := _material(Color(0.72, 0.025, 0.018), 0.18, 0.25)
	var cabin_trim := _material(Color(0.075, 0.082, 0.09), 0.12, 0.68)
	_build_body_shell(root, length, width, float(profile.body_top), paint)
	_build_cabin(root, length, width, float(profile.base_y), float(profile.roof_y), float(profile.roof_width), float(profile.front_base), float(profile.front_top), float(profile.rear_top), float(profile.rear_base), paint, glass, dark)
	_build_wheels(root, length, width, kind, dark, chrome, paint)
	_build_exterior_details(root, length, width, kind, paint, dark, chrome, lamp, red_lamp, profile)
	_build_interior(root, length, width, kind, cabin_trim, chrome)
	if kind == "sedan":
		_build_dena_plus_details(root, length, width, paint, dark, chrome, lamp, red_lamp)
		_build_dena_plus_cabin_details(root, length, width, dark, chrome)
	root.set_meta("vehicle_model_kind", kind)
	root.set_meta("vehicle_model_source", "LIFE CITY original procedural mesh")

static func _profile(kind: String, height: float) -> Dictionary:
	match kind:
		"suv":
			return {"body_top": 1.02, "base_y": 0.98, "roof_y": maxf(height, 1.88), "roof_width": 0.78, "front_base": -0.25, "front_top": -0.16, "rear_top": 0.16, "rear_base": 0.43}
		"crossover":
			return {"body_top": 0.98, "base_y": 0.94, "roof_y": maxf(height, 1.76), "roof_width": 0.73, "front_base": -0.25, "front_top": -0.13, "rear_top": 0.15, "rear_base": 0.42}
		"sports":
			return {"body_top": 0.78, "base_y": 0.77, "roof_y": minf(height, 1.28), "roof_width": 0.68, "front_base": -0.21, "front_top": -0.07, "rear_top": 0.12, "rear_base": 0.29}
		"supercar":
			return {"body_top": 0.76, "base_y": 0.75, "roof_y": minf(height, 1.24), "roof_width": 0.70, "front_base": -0.20, "front_top": -0.06, "rear_top": 0.11, "rear_base": 0.30}
		"hatchback":
			return {"body_top": 0.91, "base_y": 0.91, "roof_y": maxf(height, 1.48), "roof_width": 0.68, "front_base": -0.25, "front_top": -0.13, "rear_top": 0.25, "rear_base": 0.47}
		"compact":
			return {"body_top": 0.86, "base_y": 0.87, "roof_y": maxf(height, 1.42), "roof_width": 0.68, "front_base": -0.24, "front_top": -0.12, "rear_top": 0.12, "rear_base": 0.36}
		"tiba":
			return {"body_top": 0.87, "base_y": 0.87, "roof_y": maxf(height, 1.44), "roof_width": 0.66, "front_base": -0.23, "front_top": -0.11, "rear_top": 0.10, "rear_base": 0.36}
		"tiba2":
			return {"body_top": 0.91, "base_y": 0.91, "roof_y": maxf(height, 1.48), "roof_width": 0.68, "front_base": -0.24, "front_top": -0.12, "rear_top": 0.24, "rear_base": 0.47}
		"pride":
			return {"body_top": 0.84, "base_y": 0.86, "roof_y": maxf(height, 1.42), "roof_width": 0.66, "front_base": -0.22, "front_top": -0.11, "rear_top": 0.11, "rear_base": 0.34}
		_:
			return {"body_top": 0.91, "base_y": 0.91, "roof_y": maxf(height, 1.46), "roof_width": 0.66, "front_base": -0.23, "front_top": -0.12, "rear_top": 0.11, "rear_base": 0.34}

static func _build_body_shell(root: Node3D, length: float, width: float, top_y: float, material: Material) -> void:
	var sections := [
		[-0.50, 0.66, top_y - 0.13],
		[-0.45, 0.86, top_y],
		[-0.31, 0.98, top_y + 0.015],
		[-0.12, 1.0, top_y],
		[0.16, 1.0, top_y],
		[0.34, 0.96, top_y - 0.015],
		[0.46, 0.82, top_y - 0.06],
		[0.50, 0.64, top_y - 0.16]
	]
	var rings: Array = []
	for section in sections:
		var z := float(section[0]) * length
		var half := width * 0.5 * float(section[1])
		var top := float(section[2])
		var bottom := 0.28
		var shoulder := top - 0.16
		rings.append([
			Vector3(-half * 0.76, bottom, z),
			Vector3(-half, bottom + 0.12, z),
			Vector3(-half, shoulder, z),
			Vector3(-half * 0.78, top, z),
			Vector3(half * 0.78, top, z),
			Vector3(half, shoulder, z),
			Vector3(half, bottom + 0.12, z),
			Vector3(half * 0.76, bottom, z)
		])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for i in range(rings.size() - 1):
		for j in range(8):
			var next_j := (j + 1) % 8
			var a: Vector3 = rings[i][j]
			var b: Vector3 = rings[i + 1][j]
			var c: Vector3 = rings[i + 1][next_j]
			var d: Vector3 = rings[i][next_j]
			surface.add_vertex(a)
			surface.add_vertex(b)
			surface.add_vertex(c)
			surface.add_vertex(a)
			surface.add_vertex(c)
			surface.add_vertex(d)
	var front_center := Vector3(0, 0.56, -length * 0.5)
	var rear_center := Vector3(0, 0.56, length * 0.5)
	for j in range(8):
		var next_j := (j + 1) % 8
		surface.add_vertex(front_center)
		surface.add_vertex(rings[0][next_j])
		surface.add_vertex(rings[0][j])
		surface.add_vertex(rear_center)
		surface.add_vertex(rings[rings.size() - 1][j])
		surface.add_vertex(rings[rings.size() - 1][next_j])
	surface.generate_normals()
	var body := MeshInstance3D.new()
	body.name = "DetailedBodyShell"
	body.mesh = surface.commit()
	root.add_child(body)

static func _build_cabin(root: Node3D, length: float, width: float, base_y: float, roof_y: float, roof_width_factor: float, front_base: float, front_top: float, rear_top: float, rear_base: float, paint: Material, glass: Material, dark: Material) -> void:
	var base_half := width * 0.405
	var roof_half := width * roof_width_factor * 0.5
	var fb := front_base * length
	var ft := front_top * length
	var rt := rear_top * length
	var rb := rear_base * length
	var roof_front_y := roof_y - 0.08
	var roof_rear_y := roof_y
	var v_fl := Vector3(-base_half, base_y, fb)
	var v_fr := Vector3(base_half, base_y, fb)
	var v_rl := Vector3(-base_half, base_y, rb)
	var v_rr := Vector3(base_half, base_y, rb)
	var v_tfl := Vector3(-roof_half, roof_front_y, ft)
	var v_tfr := Vector3(roof_half, roof_front_y, ft)
	var v_trl := Vector3(-roof_half, roof_rear_y, rt)
	var v_trr := Vector3(roof_half, roof_rear_y, rt)
	_add_quad(root, "CabinLeftSide", v_fl, v_rl, v_trl, v_tfl, paint)
	_add_quad(root, "CabinRightSide", v_fr, v_tfr, v_trr, v_rr, paint)
	_add_quad(root, "FrontWindshield", v_fl + Vector3(0, 0.035, -0.015), v_fr + Vector3(0, 0.035, -0.015), v_tfr, v_tfl, glass)
	_add_quad(root, "RearWindshield", v_rl, v_trl, v_trr, v_rr, glass)
	_add_quad(root, "CabinRoof", v_tfl, v_tfr, v_trr, v_trl, paint)
	var pillar_mat := dark
	for side in [-1.0, 1.0]:
		var side_window_group := Node3D.new()
		side_window_group.name = "LeftWindowGroup" if side < 0.0 else "RightWindowGroup"
		root.add_child(side_window_group)
		var x_base: float = side * (base_half + 0.012)
		var x_top: float = side * (roof_half + 0.012)
		var pillar := MeshInstance3D.new()
		pillar.name = "A_Pillar"
		var pillar_mesh := BoxMesh.new()
		pillar_mesh.size = Vector3(0.045, roof_y - base_y, 0.055)
		pillar.mesh = pillar_mesh
		pillar.material_override = pillar_mat
		pillar.position = Vector3((x_base + x_top) * 0.5, (roof_y + base_y) * 0.5, (fb + ft) * 0.5)
		pillar.rotation.x = -0.12
		root.add_child(pillar)
		var b_pillar := MeshInstance3D.new()
		b_pillar.name = "B_Pillar"
		var b_mesh := BoxMesh.new()
		b_mesh.size = Vector3(0.05, roof_y - base_y, 0.055)
		b_pillar.mesh = b_mesh
		b_pillar.material_override = pillar_mat
		b_pillar.position = Vector3(side * (base_half + roof_half) * 0.5, (roof_y + base_y) * 0.5, (ft + rt) * 0.5)
		root.add_child(b_pillar)
		var c_pillar := MeshInstance3D.new()
		c_pillar.name = "C_Pillar"
		var c_mesh := BoxMesh.new()
		c_mesh.size = Vector3(0.05, roof_y - base_y, 0.055)
		c_pillar.mesh = c_mesh
		c_pillar.material_override = pillar_mat
		c_pillar.position = Vector3((x_base + x_top) * 0.5, (roof_y + base_y) * 0.5, (rt + rb) * 0.5)
		root.add_child(c_pillar)
		var front_window_z0 := lerpf(fb, ft, 0.2)
		var front_window_z1 := lerpf(ft, (ft + rt) * 0.5, 0.45)
		var rear_window_z0 := lerpf((ft + rt) * 0.5, rt, 0.12)
		var rear_window_z1 := lerpf(rt, rb, 0.76)
		_add_quad(side_window_group, "FrontSideWindow", Vector3(side * base_half * 0.985, base_y + 0.07, front_window_z0), Vector3(side * roof_half * 0.985, roof_y - 0.16, front_window_z1), Vector3(side * roof_half * 0.985, roof_y - 0.16, (ft + rt) * 0.5 - 0.05), Vector3(side * base_half * 0.985, base_y + 0.07, (fb + rb) * 0.12), glass)
		_add_quad(side_window_group, "RearSideWindow", Vector3(side * base_half * 0.985, base_y + 0.07, (ft + rb) * 0.48), Vector3(side * roof_half * 0.985, roof_y - 0.16, (ft + rt) * 0.5 + 0.05), Vector3(side * roof_half * 0.985, roof_y - 0.16, rear_window_z0), Vector3(side * base_half * 0.985, base_y + 0.07, rear_window_z1), glass)

static func _build_wheels(root: Node3D, length: float, width: float, kind: String, tire_mat: Material, rim_mat: Material, body_mat: Material) -> void:
	var radius := 0.34
	if kind in ["suv", "crossover"]:
		radius = 0.39
	elif kind in ["sports", "supercar"]:
		radius = 0.36
	for side in [-1.0, 1.0]:
		for wheel_index in range(2):
			var z_factor := -0.32 if wheel_index == 0 else 0.32
			var z := length * z_factor
			var x: float = side * (width * 0.5 + 0.025)
			var wheel_root := Node3D.new()
			wheel_root.name = "Wheel_%s_%s" % ["Front" if wheel_index == 0 else "Rear", "Left" if side < 0.0 else "Right"]
			wheel_root.position = Vector3(x, radius + 0.05, z)
			wheel_root.set_meta("wheel_radius", radius)
			root.add_child(wheel_root)
			var arch := MeshInstance3D.new()
			arch.name = "WheelArchTrim"
			var arch_mesh := TorusMesh.new()
			arch_mesh.inner_radius = radius * 0.91
			arch_mesh.outer_radius = radius * 1.12
			arch.mesh = arch_mesh
			arch.material_override = body_mat
			arch.position = wheel_root.position
			arch.rotation.z = PI * 0.5
			root.add_child(arch)
			var tire := MeshInstance3D.new()
			tire.name = "Tire"
			var tire_mesh := CylinderMesh.new()
			tire_mesh.top_radius = radius
			tire_mesh.bottom_radius = radius
			tire_mesh.height = 0.24
			tire.mesh = tire_mesh
			tire.material_override = tire_mat
			tire.rotation.z = PI * 0.5
			wheel_root.add_child(tire)
			var rim := MeshInstance3D.new()
			rim.name = "AlloyWheel"
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = radius * 0.63
			rim_mesh.bottom_radius = radius * 0.63
			rim_mesh.height = 0.252
			rim.mesh = rim_mesh
			rim.material_override = rim_mat
			rim.rotation.z = PI * 0.5
			wheel_root.add_child(rim)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = radius * 0.19
			hub_mesh.bottom_radius = radius * 0.19
			hub_mesh.height = 0.26
			hub.mesh = hub_mesh
			hub.material_override = tire_mat
			hub.rotation.z = PI * 0.5
			wheel_root.add_child(hub)
			for spoke in range(5):
				var spoke_node := MeshInstance3D.new()
				var spoke_mesh := BoxMesh.new()
				spoke_mesh.size = Vector3(0.035, radius * 0.78, 0.025)
				spoke_node.mesh = spoke_mesh
				spoke_node.material_override = rim_mat
				spoke_node.rotation.x = float(spoke) * TAU / 5.0
				wheel_root.add_child(spoke_node)

static func _build_exterior_details(root: Node3D, length: float, width: float, kind: String, paint: StandardMaterial3D, dark: StandardMaterial3D, chrome: StandardMaterial3D, headlamp: StandardMaterial3D, tail_lamp: StandardMaterial3D, profile: Dictionary) -> void:
	var front_z := -length * 0.505
	var rear_z := length * 0.505
	_add_box(root, "FrontBumper", Vector3(0, 0.43, front_z), Vector3(width * 0.94, 0.22, 0.16), paint.albedo_color, 0.0, 0.3)
	_add_box(root, "RearBumper", Vector3(0, 0.43, rear_z), Vector3(width * 0.94, 0.22, 0.16), paint.albedo_color, 0.0, 0.3)
	var grille_width := width * (0.32 if kind not in ["suv", "crossover"] else 0.48)
	var grille_height := 0.22 if kind not in ["sports", "supercar"] else 0.13
	_add_box(root, "FrontGrille", Vector3(0, 0.65, front_z - 0.045), Vector3(grille_width, grille_height, 0.055), dark.albedo_color, 0.0, 0.4)
	_add_box(root, "GrilleChromeBar", Vector3(0, 0.76, front_z - 0.078), Vector3(grille_width * 1.05, 0.025, 0.025), chrome.albedo_color, 0.0, 0.3)
	for side in [-1.0, 1.0]:
		_add_box(root, "Headlamp", Vector3(side * width * 0.34, 0.78, front_z - 0.04), Vector3(width * 0.22, 0.11, 0.06), headlamp.albedo_color, 0.0, 0.25)
		_add_box(root, "TailLamp", Vector3(side * width * 0.36, 0.78, rear_z + 0.035), Vector3(width * 0.16, 0.18, 0.06), tail_lamp.albedo_color, 0.0, 0.28)
		_add_box(root, "FogLamp", Vector3(side * width * 0.34, 0.48, front_z - 0.045), Vector3(0.13, 0.07, 0.045), headlamp.albedo_color, 0.0, 0.3)
		_add_box(root, "SideMirror", Vector3(side * width * 0.48, 1.10, -length * 0.24), Vector3(0.18, 0.12, 0.22), paint.albedo_color, 0.0, 0.3)
		for door_z in [-length * 0.10, length * 0.16]:
			_add_box(root, "DoorHandle", Vector3(side * width * 0.414, 0.79, door_z), Vector3(0.035, 0.045, 0.16), chrome.albedo_color, 0.0, 0.25)
		_add_box(root, "SideSkirt", Vector3(side * width * 0.43, 0.37, 0), Vector3(0.07, 0.12, length * 0.48), dark.albedo_color, 0.0, 0.7)
	if kind in ["suv", "crossover"]:
		for side in [-1.0, 1.0]:
			_add_box(root, "RoofRail", Vector3(side * width * 0.31, float(profile.roof_y) + 0.035, 0.02), Vector3(0.045, 0.055, length * 0.48), chrome.albedo_color, 0.0, 0.3)
		_add_box(root, "RearSpoiler", Vector3(0, float(profile.roof_y) - 0.02, length * 0.39), Vector3(width * 0.58, 0.07, 0.22), paint.albedo_color, 0.0, 0.3)
	elif kind in ["hatchback", "compact", "tiba2"]:
		_add_box(root, "RearSpoiler", Vector3(0, float(profile.roof_y) + 0.01, length * 0.42), Vector3(width * 0.48, 0.06, 0.18), paint.albedo_color, 0.0, 0.3)
	if kind in ["sports", "supercar"]:
		_add_box(root, "FrontSplitter", Vector3(0, 0.28, front_z - 0.11), Vector3(width * 0.94, 0.045, 0.25), dark.albedo_color, 0.0, 0.7)
		_add_box(root, "RearDiffuser", Vector3(0, 0.27, rear_z + 0.09), Vector3(width * 0.72, 0.08, 0.22), dark.albedo_color, 0.0, 0.7)
		_add_box(root, "RearDeckVent", Vector3(0, 0.88, length * 0.30), Vector3(width * 0.45, 0.025, 0.35), dark.albedo_color, 0.0, 0.8)
	match kind:
		"sedan":
			_add_box(root, "DenaChromeUpperGrille", Vector3(0, 0.79, front_z - 0.085), Vector3(width * 0.40, 0.035, 0.025), chrome.albedo_color, 0.0, 0.25)
			_add_box(root, "DenaLowerIntake", Vector3(0, 0.49, front_z - 0.06), Vector3(width * 0.48, 0.075, 0.035), dark.albedo_color, 0.0, 0.7)
		"hatchback", "tiba2":
			_add_box(root, "HatchRearWiper", Vector3(0, float(profile.roof_y) - 0.17, length * 0.405), Vector3(width * 0.34, 0.025, 0.035), dark.albedo_color, 0.0, 0.65)
			_add_box(root, "HatchLowerTrim", Vector3(0, 0.34, rear_z + 0.09), Vector3(width * 0.56, 0.06, 0.04), dark.albedo_color, 0.0, 0.75)
		"suv":
			_add_box(root, "SUVFrontSkidPlate", Vector3(0, 0.30, front_z - 0.10), Vector3(width * 0.68, 0.09, 0.12), chrome.albedo_color, 0.45, 0.35)
			_add_box(root, "SUVRearSkidPlate", Vector3(0, 0.30, rear_z + 0.09), Vector3(width * 0.62, 0.08, 0.10), chrome.albedo_color, 0.45, 0.35)
		"crossover":
			_add_box(root, "LexusSpindleGrilleSurround", Vector3(0, 0.65, front_z - 0.085), Vector3(width * 0.44, 0.31, 0.035), chrome.albedo_color, 0.7, 0.24)
			_add_box(root, "LexusLowerIntake", Vector3(0, 0.43, front_z - 0.075), Vector3(width * 0.54, 0.08, 0.035), dark.albedo_color, 0.0, 0.7)
		"sports":
			for side in [-1.0, 1.0]:
				_add_box(root, "FerrariSideIntake", Vector3(side * width * 0.475, 0.66, length * 0.20), Vector3(0.045, 0.24, 0.50), dark.albedo_color, 0.0, 0.65)
				_add_box(root, "FerrariHoodVent", Vector3(side * width * 0.22, 0.91, -length * 0.34), Vector3(0.20, 0.025, 0.26), dark.albedo_color, 0.0, 0.8)
		"supercar":
			for side in [-1.0, 1.0]:
				_add_box(root, "LamboAngularIntake", Vector3(side * width * 0.475, 0.63, length * 0.19), Vector3(0.045, 0.30, 0.58), dark.albedo_color, 0.0, 0.65)
			_add_box(root, "LamboRearWing", Vector3(0, 1.0, length * 0.40), Vector3(width * 0.72, 0.07, 0.25), dark.albedo_color, 0.2, 0.4)
		"tiba":
			_add_box(root, "TibaNarrowGrille", Vector3(0, 0.68, front_z - 0.075), Vector3(width * 0.27, 0.12, 0.03), dark.albedo_color, 0.0, 0.7)
			_add_box(root, "TibaRearTrim", Vector3(0, 0.55, rear_z + 0.07), Vector3(width * 0.40, 0.035, 0.025), chrome.albedo_color, 0.55, 0.3)
		"pride":
			_add_box(root, "PrideSmallGrille", Vector3(0, 0.67, front_z - 0.07), Vector3(width * 0.25, 0.11, 0.03), dark.albedo_color, 0.0, 0.75)
			_add_box(root, "PrideSimpleBumperTrim", Vector3(0, 0.38, front_z - 0.09), Vector3(width * 0.72, 0.055, 0.03), dark.albedo_color, 0.0, 0.8)
	_add_box(root, "RearLicensePlate", Vector3(0, 0.53, rear_z + 0.08), Vector3(0.34, 0.12, 0.025), chrome.albedo_color, 0.0, 0.4)

static func _build_interior(root: Node3D, length: float, width: float, kind: String, trim: StandardMaterial3D, chrome: StandardMaterial3D) -> void:
	_add_box(root, "CabinFloor", Vector3(0, 0.89, 0.015), Vector3(width * 0.70, 0.08, length * 0.42), trim.albedo_color, 0.0, 0.9)
	for row in [ -0.16, 0.20 ]:
		for side in [-1.0, 1.0]:
			_add_box(root, "SeatCushion", Vector3(side * width * 0.19, 1.02, float(row)), Vector3(width * 0.19, 0.14, 0.30), trim.albedo_color, 0.0, 0.8)
			_add_box(root, "SeatBack", Vector3(side * width * 0.19, 1.23, float(row) - 0.10), Vector3(width * 0.19, 0.36, 0.11), trim.albedo_color, 0.0, 0.8)
	_add_box(root, "Dashboard", Vector3(0, 1.03, -length * 0.22), Vector3(width * 0.70, 0.17, 0.22), trim.albedo_color, 0.0, 0.65)
	_add_box(root, "CenterConsole", Vector3(0, 0.99, -0.02), Vector3(0.17, 0.16, 0.62), trim.albedo_color, 0.0, 0.7)
	_add_box(root, "InstrumentPanel", Vector3(0, 1.12, -length * 0.19), Vector3(0.45, 0.08, 0.10), chrome.albedo_color, 0.0, 0.35)
	var steering := MeshInstance3D.new()
	steering.name = "SteeringWheel"
	var steering_mesh := TorusMesh.new()
	steering_mesh.inner_radius = 0.105
	steering_mesh.outer_radius = 0.135
	steering.mesh = steering_mesh
	steering.material_override = trim
	steering.position = Vector3(-width * 0.22, 1.13, -length * 0.19)
	steering.rotation.x = PI * 0.5
	root.add_child(steering)
	_add_box(root, "SteeringColumn", steering.position + Vector3(0, -0.09, 0.07), Vector3(0.07, 0.15, 0.13), trim.albedo_color, 0.0, 0.65)
	for side in [-1.0, 1.0]:
		var arm_root := Node3D.new()
		arm_root.name = "DriverArmLeft" if side < 0.0 else "DriverArmRight"
		arm_root.position = Vector3(side * width * 0.18, 1.10, -length * 0.17)
		root.add_child(arm_root)
		var arm := MeshInstance3D.new()
		arm.name = "Sleeve"
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.035
		arm_mesh.height = 0.36
		arm.mesh = arm_mesh
		arm.material_override = trim
		arm.position = Vector3(-side * 0.055, -0.045, -0.015)
		arm.rotation.z = side * deg_to_rad(38.0)
		arm_root.add_child(arm)
		var hand := MeshInstance3D.new()
		hand.name = "Hand"
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.052
		hand_mesh.height = 0.10
		hand.mesh = hand_mesh
		hand.material_override = _material(Color(0.73, 0.53, 0.39), 0.0, 0.82)
		hand.position = Vector3(-side * 0.11, 0.055, -0.035)
		arm_root.add_child(hand)
	_add_box(root, "GearSelector", Vector3(width * 0.10, 1.08, -0.02), Vector3(0.07, 0.16, 0.08), chrome.albedo_color, 0.0, 0.35)
	if kind in ["suv", "crossover"]:
		_add_box(root, "ThirdRowSeat", Vector3(0, 1.02, length * 0.28), Vector3(width * 0.46, 0.14, 0.30), trim.albedo_color, 0.0, 0.8)
	var fan := Node3D.new()
	fan.name = "CabinVentFan"
	fan.position = Vector3(0, 1.14, -length * 0.20)
	root.add_child(fan)
	var fan_blade := MeshInstance3D.new()
	var fan_mesh := BoxMesh.new()
	fan_mesh.size = Vector3(0.20, 0.025, 0.04)
	fan_blade.mesh = fan_mesh
	fan_blade.material_override = trim
	fan.add_child(fan_blade)


static func _build_dena_plus_cabin_details(root: Node3D, length: float, width: float, dark: StandardMaterial3D, chrome: StandardMaterial3D) -> void:
	# Dena Plus-specific cockpit and cabin finish.
	var soft_trim := _material(Color(0.055, 0.06, 0.065), 0.0, 0.88)
	var leather := _material(Color(0.105, 0.095, 0.082), 0.0, 0.92)
	var display := _material(Color(0.012, 0.025, 0.032), 0.12, 0.18)
	var gauge := _material(Color(0.18, 0.72, 0.86), 0.25, 0.24)
	_add_box(root, "Dena_Steering_Hub", Vector3(-width * 0.22, 1.13, -length * 0.19), Vector3(0.075, 0.075, 0.045), chrome.albedo_color, 0.72, 0.24)
	for spoke_index in range(3):
		var angle := TAU * float(spoke_index) / 3.0
		var spoke := MeshInstance3D.new()
		spoke.name = "Dena_Steering_Spoke_%d" % spoke_index
		var spoke_mesh := BoxMesh.new()
		spoke_mesh.size = Vector3(0.018, 0.12, 0.022)
		spoke.mesh = spoke_mesh
		spoke.material_override = chrome
		spoke.position = Vector3(-width * 0.22, 1.13, -length * 0.19) + Vector3(sin(angle) * 0.055, cos(angle) * 0.055, 0.0)
		spoke.rotation.z = -angle
		root.add_child(spoke)
	_add_box(root, "Dena_Instrument_Display", Vector3(-width * 0.22, 1.16, -length * 0.225), Vector3(0.31, 0.075, 0.018), display.albedo_color, 0.0, 0.22)
	for gauge_index in range(2):
		_add_box(root, "Dena_Gauge_%d" % gauge_index, Vector3(-width * 0.22 + (float(gauge_index) - 0.5) * 0.13, 1.16, -length * 0.238), Vector3(0.085, 0.045, 0.012), gauge.albedo_color, 0.0, 0.35)
	_add_box(root, "Dena_Gear_Shift_Boot", Vector3(width * 0.10, 1.035, -0.02), Vector3(0.14, 0.045, 0.15), soft_trim.albedo_color, 0.0, 0.9)
	_add_box(root, "Dena_Accelerator_Pedal", Vector3(-width * 0.16, 0.91, -length * 0.16), Vector3(0.07, 0.13, 0.025), chrome.albedo_color, 0.25, 0.62)
	_add_box(root, "Dena_Brake_Pedal", Vector3(-width * 0.25, 0.91, -length * 0.16), Vector3(0.075, 0.13, 0.025), chrome.albedo_color, 0.25, 0.62)
	_add_box(root, "Dena_Clutch_Pedal", Vector3(-width * 0.34, 0.91, -length * 0.16), Vector3(0.075, 0.13, 0.025), chrome.albedo_color, 0.25, 0.62)
	for seat_row in [-0.16, 0.20]:
		for side in [-1.0, 1.0]:
			var seat_x: float = side * width * 0.19
			_add_box(root, "Dena_Seat_Headrest_%s_%s" % [seat_row, side], Vector3(seat_x, 1.47, seat_row - 0.10), Vector3(0.22, 0.13, 0.10), leather.albedo_color, 0.0, 0.9)
			_add_box(root, "Dena_Seat_Insert_%s_%s" % [seat_row, side], Vector3(seat_x, 1.245, seat_row - 0.10), Vector3(0.20, 0.22, 0.035), soft_trim.albedo_color, 0.0, 0.95)
	for side in [-1.0, 1.0]:
		_add_box(root, "Dena_Door_Card_%s" % side, Vector3(side * width * 0.355, 0.98, 0.015), Vector3(0.045, 0.24, length * 0.29), leather.albedo_color, 0.0, 0.9)
		_add_box(root, "Dena_Interior_Door_Trim_%s" % side, Vector3(side * width * 0.382, 1.045, -0.005), Vector3(0.018, 0.025, length * 0.20), chrome.albedo_color, 0.65, 0.32)
		_add_box(root, "Dena_Door_Speaker_%s" % side, Vector3(side * width * 0.383, 0.91, length * 0.105), Vector3(0.018, 0.13, 0.13), dark.albedo_color, 0.0, 0.8)
	_add_box(root, "Dena_Rear_Armrest", Vector3(0.0, 1.12, length * 0.205), Vector3(0.20, 0.07, 0.16), leather.albedo_color, 0.0, 0.9)
	_add_box(root, "Dena_Rear_Air_Vents", Vector3(0.0, 1.015, 0.045), Vector3(0.16, 0.075, 0.025), chrome.albedo_color, 0.55, 0.35)


static func _add_quad(root: Node3D, label: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)
	surface.add_vertex(a)
	surface.add_vertex(c)
	surface.add_vertex(d)
	surface.generate_normals()
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = surface.commit()
	instance.material_override = material
	root.add_child(instance)

static func _add_box(root: Node3D, label: String, pos: Vector3, size: Vector3, color: Color, metallic: float = 0.0, roughness: float = 0.72) -> void:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = _material(color, metallic, roughness)
	instance.position = pos
	root.add_child(instance)

static func _material(color: Color, metallic: float = 0.0, roughness: float = 0.72, use_alpha: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	if use_alpha:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


static func _build_dena_plus_details(root: Node3D, length: float, width: float, paint: StandardMaterial3D, dark: StandardMaterial3D, chrome: StandardMaterial3D, headlamp: StandardMaterial3D, tail_lamp: StandardMaterial3D) -> void:
	# Original Dena-inspired detailing; all dimensions are in metres.
	var front_z := -length * 0.505
	var rear_z := length * 0.505
	var silver := chrome.albedo_color
	var black := dark.albedo_color
	# Layered front grille and lower intake.
	_add_box(root, "Dena_Grille_Recess", Vector3(0, 0.665, front_z - 0.082), Vector3(width * 0.43, 0.205, 0.035), black, 0.05, 0.42)
	for bar in range(4):
		_add_box(root, "Dena_Grille_Horizontal_%d" % bar, Vector3(0, 0.595 + float(bar) * 0.047, front_z - 0.108), Vector3(width * 0.39, 0.012, 0.018), silver, 0.78, 0.24)
	_add_box(root, "Dena_Grille_Upper_Chrome", Vector3(0, 0.785, front_z - 0.105), Vector3(width * 0.47, 0.025, 0.022), silver, 0.82, 0.2)
	_add_box(root, "Dena_Lower_Intake_Inner", Vector3(0, 0.465, front_z - 0.105), Vector3(width * 0.54, 0.075, 0.025), black, 0.0, 0.75)
	for side in [-1.0, 1.0]:
		# Headlamp layers and fog-lamp bezels.
		_add_box(root, "Dena_Headlamp_Outer_%s" % side, Vector3(side * width * 0.345, 0.785, front_z - 0.082), Vector3(width * 0.235, 0.115, 0.025), chrome.albedo_color, 0.45, 0.22)
		_add_box(root, "Dena_Headlamp_Inner_%s" % side, Vector3(side * width * 0.345, 0.79, front_z - 0.101), Vector3(width * 0.205, 0.078, 0.018), headlamp.albedo_color, 0.15, 0.18)
		_add_box(root, "Dena_Fog_Bezel_%s" % side, Vector3(side * width * 0.345, 0.465, front_z - 0.09), Vector3(0.19, 0.105, 0.025), chrome.albedo_color, 0.62, 0.28)
		_add_box(root, "Dena_Fog_Lamp_%s" % side, Vector3(side * width * 0.345, 0.465, front_z - 0.11), Vector3(0.135, 0.055, 0.018), headlamp.albedo_color, 0.12, 0.2)
		# Side character crease, turn repeater and rear lamp layers.
		_add_box(root, "Dena_Side_Crease_%s" % side, Vector3(side * width * 0.497, 0.675, -length * 0.005), Vector3(0.018, 0.025, length * 0.48), paint.albedo_color.lightened(0.10), 0.35, 0.32)
		_add_box(root, "Dena_Side_Repeater_%s" % side, Vector3(side * width * 0.497, 0.76, -length * 0.22), Vector3(0.018, 0.045, 0.11), headlamp.albedo_color, 0.0, 0.25)
		_add_box(root, "Dena_Tail_Lamp_Outer_%s" % side, Vector3(side * width * 0.36, 0.79, rear_z + 0.062), Vector3(width * 0.17, 0.205, 0.025), tail_lamp.albedo_color, 0.1, 0.24)
		_add_box(root, "Dena_Tail_Lamp_Reverse_%s" % side, Vector3(side * width * 0.36, 0.765, rear_z + 0.081), Vector3(width * 0.105, 0.045, 0.012), Color(0.88, 0.9, 0.88), 0.05, 0.22)
		_add_box(root, "Dena_Exhaust_Tip_%s" % side, Vector3(side * width * 0.34, 0.305, rear_z + 0.12), Vector3(0.12, 0.075, 0.10), silver, 0.82, 0.25)
	# Hood character lines, roof antenna and trunk garnish.
	for side in [-1.0, 1.0]:
		_add_box(root, "Dena_Hood_Crease_%s" % side, Vector3(side * width * 0.27, 0.925, -length * 0.34), Vector3(0.018, 0.012, length * 0.23), paint.albedo_color.lightened(0.08), 0.25, 0.35)
	_add_box(root, "Dena_Roof_Antenna_Base", Vector3(0, 1.485, length * 0.30), Vector3(0.12, 0.025, 0.16), black, 0.0, 0.7)
	_add_box(root, "Dena_Roof_Antenna", Vector3(0, 1.535, length * 0.31), Vector3(0.025, 0.09, 0.035), black, 0.0, 0.65)
	_add_box(root, "Dena_Trunk_Chrome_Garnish", Vector3(0, 0.735, rear_z + 0.075), Vector3(width * 0.52, 0.018, 0.018), silver, 0.8, 0.22)
	_add_box(root, "Dena_Rear_Reflector", Vector3(0, 0.40, rear_z + 0.09), Vector3(width * 0.50, 0.025, 0.018), Color(0.65, 0.025, 0.02), 0.0, 0.35)
	# Cabin detail visible through the glazing.
	_add_box(root, "Dena_Infotainment_Screen", Vector3(0, 1.145, -length * 0.205), Vector3(0.30, 0.105, 0.018), Color(0.012, 0.025, 0.035), 0.12, 0.2)
	_add_box(root, "Dena_Screen_Bezel", Vector3(0, 1.15, -length * 0.213), Vector3(0.34, 0.13, 0.012), black, 0.1, 0.5)
	for vent_side in [-1.0, 1.0]:
		_add_box(root, "Dena_Dashboard_Vent_%s" % vent_side, Vector3(vent_side * 0.23, 1.105, -length * 0.205), Vector3(0.13, 0.045, 0.025), silver, 0.65, 0.3)
	for button_index in range(3):
		_add_box(root, "Dena_Climate_Button_%d" % button_index, Vector3((float(button_index) - 1.0) * 0.075, 1.035, -length * 0.105), Vector3(0.045, 0.025, 0.035), silver, 0.35, 0.4)
	_add_box(root, "Dena_Instrument_Hood", Vector3(-width * 0.22, 1.205, -length * 0.22), Vector3(0.36, 0.075, 0.16), black, 0.0, 0.75)
	_add_box(root, "Dena_Center_Armrest", Vector3(0.10, 1.06, 0.13), Vector3(0.19, 0.09, 0.28), dark.albedo_color, 0.0, 0.82)
