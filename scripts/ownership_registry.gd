extends Node
class_name LifeCityOwnershipRegistry

## Persistent local deed ledger. Online transfers must be authorized by a trusted server.
signal deed_created(deed_id: String, owner_id: String)
signal transfer_proposed(transfer_id: String, deed_id: String, from_id: String, to_id: String)
signal transfer_completed(transfer_id: String, deed_id: String, from_id: String, to_id: String)
signal deed_locked_changed(deed_id: String, locked: bool)

const SAVE_PATH := "user://lifecity_deeds.cfg"
const TRANSFER_EXPIRY_DAYS := 3

var _deeds: Dictionary = {}
var _offers: Dictionary = {}
var _sequence := 0

func _ready() -> void:
	_load_state()

func register_deed(kind: String, owner_id: String, description: Dictionary) -> String:
	if kind not in ["home", "vehicle", "share"] or owner_id.strip_edges().is_empty():
		return ""
	_sequence += 1
	var deed_id := "LC-%s-%08d" % [kind.to_upper(), _sequence]
	var day := _current_day()
	_deeds[deed_id] = {
		"id": deed_id, "kind": kind, "owner": owner_id,
		"description": description.duplicate(true), "locked": false,
		"created_day": day, "history": [{
			"day": day, "action": "صدور سند", "from": "", "to": owner_id
		}]
	}
	_save_state()
	deed_created.emit(deed_id, owner_id)
	return deed_id

func get_deed(deed_id: String) -> Dictionary:
	return _deeds.get(deed_id, {}).duplicate(true)

func get_deeds_for_owner(owner_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for deed_id in _deeds:
		var deed: Dictionary = _deeds[deed_id]
		if String(deed.get("owner", "")) == owner_id:
			result.append(deed.duplicate(true))
	return result

func get_all_deeds() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for deed_id in _deeds:
		result.append(_deeds[deed_id].duplicate(true))
	return result

func update_deed_description(deed_id: String, owner_id: String, description: Dictionary, action: String) -> bool:
	if not _deeds.has(deed_id) or action.strip_edges().is_empty():
		return false
	var deed: Dictionary = _deeds[deed_id]
	if String(deed.get("owner", "")) != owner_id or bool(deed.get("locked", false)):
		return false
	deed["description"] = description.duplicate(true)
	var history: Array = deed.get("history", [])
	history.append({"day": _current_day(), "action": action, "actor": owner_id})
	deed["history"] = history
	_deeds[deed_id] = deed
	_save_state()
	return true

func void_deed(deed_id: String, owner_id: String, reason: String) -> bool:
	if not _deeds.has(deed_id) or reason.strip_edges().is_empty():
		return false
	var deed: Dictionary = _deeds[deed_id]
	if String(deed.get("owner", "")) != owner_id or bool(deed.get("locked", false)):
		return false
	deed["void"] = true
	deed["void_reason"] = reason
	for offer_id in _offers:
		var offer: Dictionary = _offers[offer_id]
		if String(offer.get("deed_id","")) == deed_id and String(offer.get("status","")) == "pending":
			offer["status"] = "cancelled_voided"
			_offers[offer_id] = offer
	var history: Array = deed.get("history", [])
	history.append({"day": _current_day(), "action": "ابطال سند", "actor": owner_id, "reason": reason})
	deed["history"] = history
	_deeds[deed_id] = deed
	_save_state()
	return true

func set_deed_locked(deed_id: String, locked: bool, actor_id: String, reason: String) -> bool:
	if not _deeds.has(deed_id) or actor_id.strip_edges().is_empty() or reason.strip_edges().is_empty():
		return false
	var deed: Dictionary = _deeds[deed_id]
	deed["locked"] = locked
	var history: Array = deed.get("history", [])
	history.append({"day": _current_day(), "action": "تغییر وضعیت محدودیت", "actor": actor_id, "locked": locked, "reason": reason})
	deed["history"] = history
	_deeds[deed_id] = deed
	_save_state()
	deed_locked_changed.emit(deed_id, locked)
	return true

func propose_transfer(deed_id: String, from_id: String, to_id: String) -> String:
	if not _deeds.has(deed_id) or from_id == to_id or to_id.strip_edges().is_empty():
		return ""
	var deed: Dictionary = _deeds[deed_id]
	if String(deed.get("owner", "")) != from_id or bool(deed.get("locked", false)) or bool(deed.get("void", false)):
		return ""
	for offer_id in _offers:
		var old: Dictionary = _offers[offer_id]
		if String(old.get("deed_id", "")) == deed_id and String(old.get("status", "")) == "pending":
			return ""
	var transfer_id := "TR-%08d" % (_sequence + _offers.size() + 1)
	_offers[transfer_id] = {
		"id": transfer_id, "deed_id": deed_id, "from": from_id, "to": to_id,
		"status": "pending", "created_day": _current_day()
	}
	_save_state()
	transfer_proposed.emit(transfer_id, deed_id, from_id, to_id)
	return transfer_id

func accept_transfer(transfer_id: String, accepting_citizen_id: String) -> bool:
	if not _offers.has(transfer_id):
		return false
	var offer: Dictionary = _offers[transfer_id]
	if String(offer.get("status", "")) != "pending" or String(offer.get("to", "")) != accepting_citizen_id:
		return false
	if _current_day() - int(offer.get("created_day", 0)) > TRANSFER_EXPIRY_DAYS:
		offer["status"] = "expired"
		_offers[transfer_id] = offer
		_save_state()
		return false
	var deed_id := String(offer.get("deed_id", ""))
	if not _deeds.has(deed_id):
		return false
	var deed: Dictionary = _deeds[deed_id]
	if bool(deed.get("locked", false)) or bool(deed.get("void", false)) or String(deed.get("owner", "")) != String(offer.get("from", "")):
		return false
	var previous_owner := String(deed["owner"])
	deed["owner"] = accepting_citizen_id
	var history: Array = deed.get("history", [])
	history.append({
		"day": _current_day(), "action": "انتقال با تأیید دوطرفه",
		"from": previous_owner, "to": accepting_citizen_id, "transfer_id": transfer_id
	})
	deed["history"] = history
	_deeds[deed_id] = deed
	offer["status"] = "completed"
	offer["completed_day"] = _current_day()
	_offers[transfer_id] = offer
	_save_state()
	transfer_completed.emit(transfer_id, deed_id, previous_owner, accepting_citizen_id)
	return true

func reject_transfer(transfer_id: String, rejecting_citizen_id: String) -> bool:
	if not _offers.has(transfer_id):
		return false
	var offer: Dictionary = _offers[transfer_id]
	if String(offer.get("status", "")) != "pending":
		return false
	if rejecting_citizen_id not in [String(offer.get("from", "")), String(offer.get("to", ""))]:
		return false
	offer["status"] = "rejected"
	offer["rejected_by"] = rejecting_citizen_id
	_offers[transfer_id] = offer
	_save_state()
	return true

func get_pending_transfers_for(citizen_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for transfer_id in _offers:
		var offer: Dictionary = _offers[transfer_id]
		if String(offer.get("status", "")) == "pending" and citizen_id in [String(offer.get("from", "")), String(offer.get("to", ""))]:
			result.append(offer.duplicate(true))
	return result

func get_transfer(transfer_id: String) -> Dictionary:
	return _offers.get(transfer_id, {}).duplicate(true)

func _current_day() -> int:
	var economy := get_parent().get_node_or_null("EconomySystem")
	return int(economy.game_day) if economy != null else 1

func _save_state() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ledger", "deeds", _deeds)
	cfg.set_value("ledger", "offers", _offers)
	cfg.set_value("ledger", "sequence", _sequence)
	cfg.save(SAVE_PATH)

func _load_state() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		_deeds = cfg.get_value("ledger", "deeds", {})
		_offers = cfg.get_value("ledger", "offers", {})
		_sequence = int(cfg.get_value("ledger", "sequence", 0))
