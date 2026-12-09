extends Node

## Same-Wi-Fi room prototype. Room code is the host LAN address and UDP port.
## Economy, deeds and roles remain local until a trusted backend is added.
const DEFAULT_PORT := 24567
var _peer: ENetMultiplayerPeer
var _player: CharacterBody3D
var _panel: PanelContainer
var _ip_input: LineEdit
var _port_input: LineEdit
var _status: Label
var _sync_elapsed := 0.0
var _remote_players: Dictionary = {}

func _ready() -> void:
	_player = get_parent().get_node_or_null("Player") as CharacterBody3D
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(func(): _set_status("به اتاق متصل شدی. همگام‌سازی موقعیت بازیکنان فعال است."))
	multiplayer.connection_failed.connect(func(): _set_status("اتصال ناموفق بود؛ IP، پورت و یکسان‌بودن شبکه Wi-Fi را بررسی کن."))
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	_build_ui()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "RoomNetworkUI"
	layer.layer = 20
	add_child(layer)
	var open := Button.new()
	open.text = "اتاق دونفره"
	open.position = Vector2(18, 398)
	open.custom_minimum_size = Vector2(160, 44)
	open.pressed.connect(func(): _panel.visible = not _panel.visible)
	layer.add_child(open)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -210
	_panel.offset_right = 210
	_panel.offset_top = -170
	_panel.offset_bottom = 170
	_panel.visible = false
	layer.add_child(_panel)
	var column := VBoxContainer.new()
	_panel.add_child(column)
	var heading := Label.new()
	heading.text = "اتاق محلی LIFE CITY"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	_ip_input = LineEdit.new()
	_ip_input.placeholder_text = "IP میزبان برای پیوستن"
	column.add_child(_ip_input)
	_port_input = LineEdit.new()
	_port_input.text = str(DEFAULT_PORT)
	_port_input.placeholder_text = "پورت"
	column.add_child(_port_input)
	var host := Button.new()
	host.text = "ساخت اتاق"
	host.pressed.connect(_host_room)
	column.add_child(host)
	var join := Button.new()
	join.text = "پیوستن به اتاق"
	join.pressed.connect(_join_room)
	column.add_child(join)
	var leave := Button.new()
	leave.text = "خروج از اتاق"
	leave.pressed.connect(_leave_room)
	column.add_child(leave)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	_set_status("برای دو دستگاه روی یک Wi-Fi طراحی شده است. کد اتاق = IP میزبان:پورت.")

func _host_room() -> void:
	_leave_room()
	var port := int(_port_input.text) if _port_input.text.is_valid_int() else DEFAULT_PORT
	if port < 1024 or port > 65535:
		_set_status("پورت باید بین ۱۰۲۴ تا ۶۵۵۳۵ باشد.")
		return
	var candidate := ENetMultiplayerPeer.new()
	var error := candidate.create_server(port, 1)
	if error != OK:
		_set_status("ساخت اتاق ناموفق شد. پورت دیگری انتخاب کن.")
		return
	_peer = candidate
	multiplayer.multiplayer_peer = _peer
	var addresses := PackedStringArray()
	for address in IP.get_local_addresses():
		if address.contains(".") and not address.begins_with("127."):
			addresses.append(address)
	_set_status("اتاق ساخته شد. کد اتاق: %s:%d | همین کد را به بازیکن دوم بده." % [", ".join(addresses), port])

func _join_room() -> void:
	_leave_room()
	var host_address := _ip_input.text.strip_edges()
	var port := int(_port_input.text) if _port_input.text.is_valid_int() else DEFAULT_PORT
	if host_address.is_empty() or port < 1024 or port > 65535:
		_set_status("IP میزبان و پورت معتبر وارد کن.")
		return
	var candidate := ENetMultiplayerPeer.new()
	var error := candidate.create_client(host_address, port)
	if error != OK:
		_set_status("ساخت اتصال ناموفق شد.")
		return
	_peer = candidate
	multiplayer.multiplayer_peer = _peer
	_set_status("در حال اتصال به %s:%d ..." % [host_address, port])

func _leave_room() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	_peer = null
	for peer_id in _remote_players.keys():
		var marker: Node = _remote_players[peer_id]
		if is_instance_valid(marker):
			marker.queue_free()
	_remote_players.clear()
	_set_status("از اتاق خارج شدی.")

func _process(delta: float) -> void:
	if multiplayer.multiplayer_peer == null or not is_instance_valid(_player):
		return
	_sync_elapsed += delta
	if _sync_elapsed < 0.12:
		return
	_sync_elapsed = 0.0
	var position := _player.global_position
	var yaw := _player.global_rotation.y
	if multiplayer.is_server():
		rpc("apply_remote_state", 1, position, yaw)
	else:
		rpc_id(1, "submit_remote_state", position, yaw)

@rpc("any_peer", "call_remote", "unreliable")
func submit_remote_state(position: Vector3, yaw: float) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender <= 1:
		return
	var marker := _get_or_create_marker(sender)
	marker.global_position = position
	marker.global_rotation.y = yaw
	rpc("apply_remote_state", sender, position, yaw)

@rpc("authority", "call_remote", "unreliable")
func apply_remote_state(peer_id: int, position: Vector3, yaw: float) -> void:
	if peer_id == multiplayer.get_unique_id():
		return
	var marker := _get_or_create_marker(peer_id)
	marker.global_position = position
	marker.global_rotation.y = yaw

func _get_or_create_marker(peer_id: int) -> Node3D:
	if _remote_players.has(peer_id) and is_instance_valid(_remote_players[peer_id]):
		return _remote_players[peer_id]
	var marker := Node3D.new()
	marker.name = "RemotePlayer_%d" % peer_id
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.65
	body.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.72, 0.48)
	body.material_override = material
	marker.add_child(body)
	var label := Label3D.new()
	label.text = "بازیکن %d" % peer_id
	label.position.y = 1.25
	marker.add_child(label)
	get_parent().add_child(marker)
	_remote_players[peer_id] = marker
	return marker

func _on_peer_connected(peer_id: int) -> void:
	_set_status("بازیکن %d وارد اتاق شد." % peer_id)

func _on_peer_disconnected(peer_id: int) -> void:
	if _remote_players.has(peer_id):
		var marker: Node = _remote_players[peer_id]
		if is_instance_valid(marker):
			marker.queue_free()
		_remote_players.erase(peer_id)
	_set_status("بازیکن %d از اتاق خارج شد." % peer_id)

func _on_server_disconnected() -> void:
	_leave_room()
	_set_status("اتصال میزبان قطع شد.")

func _set_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message
