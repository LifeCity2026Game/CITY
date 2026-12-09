extends CharacterBody3D

@export var move_speed: float = 6.0
@export var gravity: float = 18.0
@export var camera_sensitivity: float = 0.0032
var camera_touch_id: int = -1
var mobile_direction := Vector2.ZERO
var camera_pivot: Node3D
var camera: Camera3D
var body_visual: Node3D
var limbs: Array[Node3D] = []
var walk_phase := 0.0
var dragging_camera := false
var is_driving := false
var vehicle_first_person := false
var _camera_target_position := Vector3(0, 4.0, 10.5)
var _camera_target_pitch := deg_to_rad(-15.0)
var _camera_target_yaw := 0.0

func _ready() -> void:
	_build_humanoid()
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 4.0, 10.5)
	camera_pivot.add_child(camera)
	camera.fov = 78.0
	camera.near = 0.05
	camera.far = 600.0
	camera.current = true
	camera_pivot.rotation.x = deg_to_rad(-15.0)
	call_deferred("_activate_game_camera")

func _activate_game_camera() -> void:
	if is_instance_valid(camera):
		camera.make_current()
		camera.force_update_transform()

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.72
	return m

func _capsule(parent: Node3D, name_text: String, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = name_text
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.material_override = _mat(color)
	node.position = pos
	parent.add_child(node)
	return node

func _build_humanoid() -> void:
	body_visual = Node3D.new()
	body_visual.name = "HumanoidCharacter"
	add_child(body_visual)
	var skin := Color(0.78, 0.57, 0.42)
	var shirt := Color(0.12, 0.28, 0.62)
	var pants := Color(0.10, 0.13, 0.20)
	_capsule(body_visual, "Torso", 0.28, 0.72, Vector3(0, 1.12, 0), shirt)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	head.mesh = head_mesh
	head.material_override = _mat(skin)
	head.position = Vector3(0, 1.72, 0)
	body_visual.add_child(head)
	_capsule(body_visual, "Neck", 0.09, 0.18, Vector3(0, 1.52, 0), skin)
	for side in [-1.0, 1.0]:
		var arm := _capsule(body_visual, "Arm", 0.095, 0.62, Vector3(side * 0.36, 1.12, 0), shirt)
		arm.rotation.z = side * deg_to_rad(-10)
		limbs.append(arm)
		var hand := MeshInstance3D.new()
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.085
		hand_mesh.height = 0.16
		hand.mesh = hand_mesh
		hand.material_override = _mat(skin)
		hand.position = Vector3(side * 0.39, 0.78, 0)
		body_visual.add_child(hand)
		var leg := _capsule(body_visual, "Leg", 0.12, 0.72, Vector3(side * 0.14, 0.48, 0), pants)
		limbs.append(leg)
		var shoe := MeshInstance3D.new()
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.19, 0.11, 0.31)
		shoe.mesh = shoe_mesh
		shoe.material_override = _mat(Color(0.045, 0.045, 0.05))
		shoe.position = Vector3(side * 0.14, 0.09, -0.06)
		body_visual.add_child(shoe)
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.85
	collider.shape = shape
	collider.position.y = 0.93
	add_child(collider)

func set_mobile_direction(value: Vector2) -> void:
	mobile_direction = value.limit_length(1.0)

func set_driving(value: bool) -> void:
	is_driving = value
	if is_instance_valid(body_visual):
		body_visual.visible = not value
	if value:
		mobile_direction = Vector2.ZERO
		vehicle_first_person = false
		set_vehicle_camera(false)

func toggle_vehicle_camera() -> void:
	if not is_driving or not is_instance_valid(camera) or not is_instance_valid(camera_pivot):
		return
	set_vehicle_camera(not vehicle_first_person)

func set_vehicle_camera(first_person: bool) -> void:
	vehicle_first_person = first_person
	if not is_instance_valid(camera) or not is_instance_valid(camera_pivot):
		return
	_camera_target_yaw = 0.0
	if first_person:
		_camera_target_position = Vector3(0.0, 0.10, -0.38)
		_camera_target_pitch = 0.0
	else:
		_camera_target_position = Vector3(0.0, 2.45, 6.8)
		_camera_target_pitch = deg_to_rad(-10.0)

func set_mobile_axis(axis: String, pressed: bool) -> void:
	match axis:
		"left": mobile_direction.x = -1.0 if pressed else 0.0
		"right": mobile_direction.x = 1.0 if pressed else 0.0
		"forward": mobile_direction.y = 1.0 if pressed else 0.0
		"back": mobile_direction.y = -1.0 if pressed else 0.0

func _process(delta: float) -> void:
	if is_instance_valid(camera) and is_instance_valid(camera_pivot):
		camera.position = camera.position.lerp(_camera_target_position, clampf(delta * 8.0, 0.0, 1.0))
		camera_pivot.rotation.x = lerp_angle(camera_pivot.rotation.x, _camera_target_pitch, clampf(delta * 8.0, 0.0, 1.0))
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, _camera_target_yaw, clampf(delta * 8.0, 0.0, 1.0))

func _unhandled_input(event: InputEvent) -> void:
	var viewport_width := get_viewport().get_visible_rect().size.x
	if event is InputEventScreenTouch:
		if event.pressed:
			# Camera gestures start on the right half; the left half stays dedicated to movement.
			if event.position.x >= viewport_width * 0.48:
				camera_touch_id = event.index
		elif event.index == camera_touch_id:
			camera_touch_id = -1
	elif event is InputEventScreenDrag and event.index == camera_touch_id:
		_apply_camera_drag(event.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_apply_camera_drag(event.relative)

func _apply_camera_drag(relative_motion: Vector2) -> void:
	# Clamp each event and use a conservative sensitivity to prevent runaway spins.
	var drag := relative_motion.limit_length(18.0)
	camera_pivot.rotation.y = wrapf(camera_pivot.rotation.y - drag.x * camera_sensitivity, -PI, PI)
	_camera_target_yaw = camera_pivot.rotation.y
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - drag.y * camera_sensitivity,
		deg_to_rad(-35.0),
		deg_to_rad(28.0)
	)
	_camera_target_pitch = camera_pivot.rotation.x

func _physics_process(delta: float) -> void:
	if is_driving:
		velocity = Vector3.ZERO
		return
	var keyboard := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): keyboard.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): keyboard.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): keyboard.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): keyboard.y -= 1.0
	var direction := keyboard if keyboard.length() > 0.0 else mobile_direction
	direction = direction.normalized()
	var move := Vector3(direction.x, 0.0, -direction.y)
	var basis_move := camera_pivot.global_transform.basis * move
	basis_move.y = 0.0
	basis_move = basis_move.normalized() if basis_move.length() > 0.01 else Vector3.ZERO
	velocity.x = basis_move.x * move_speed
	velocity.z = basis_move.z * move_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	if basis_move.length() > 0.05:
		look_at(global_position + basis_move, Vector3.UP)
		walk_phase += delta * 8.0
		limbs[0].rotation.z = sin(walk_phase) * 0.35
		limbs[1].rotation.x = sin(walk_phase) * 0.55
		limbs[2].rotation.x = -sin(walk_phase) * 0.55
		limbs[3].rotation.x = sin(walk_phase) * 0.55
	else:
		for limb in limbs:
			limb.rotation = limb.rotation.lerp(Vector3.ZERO, delta * 8.0)
	move_and_slide()
