extends Node
class_name LifeCityEconomy

signal balance_changed(account_id: String, balance: int)
signal transaction_recorded(record: Dictionary)
signal check_status_changed(check_id: String, status: String)

const STARTING_BALANCE := 10000
const PURCHASE_TAX_RATE := 0.10
const MAX_ACCOUNTS := 6
const MAX_ONLINE_TRANSFER := 100000
const REAL_SECONDS_PER_GAME_DAY := 1440.0
const SAVE_PATH := "user://lifecity_economy.cfg"

var game_day := 1
var state_treasury := 0
var prison_records: Array = []
var online_orders: Array = []
var loan_records: Array = []
var _check_exceptions: Dictionary = {}
var _day_seconds := 0.0
var _accounts: Dictionary = {}
var _checks: Dictionary = {}
var _ledger: Array = []
var _active_account := "PLAYER-001"
var _account_owner := "بازیکن"
var _pin_salt := ""
var _is_creator := false
var _panel: PanelContainer
var _panel_scroll: ScrollContainer
var _status: Label
var _account_picker: OptionButton
var _amount_input: LineEdit
var _pin_input: LineEdit
var _target_input: LineEdit
var _check_days: OptionButton

func _ready() -> void:
	_load_state()
	if _accounts.is_empty():
		_create_initial_account()
	if _accounts.has("PLAYER-001"):
		_accounts["PLAYER-001"]["creator"] = true
		_accounts["PLAYER-001"]["balance"] = 9999999999
		_is_creator = true
		_save_state()
	_build_economy_ui()
	_set_status("حساب آزمایشی آماده است. موجودی فقط در اینترنت‌بانک نمایش داده می‌شود.")

func _process(delta: float) -> void:
	_day_seconds += delta
	if _day_seconds >= REAL_SECONDS_PER_GAME_DAY:
		_day_seconds -= REAL_SECONDS_PER_GAME_DAY
		advance_game_day()

func _generate_salt() -> String:
	var crypto := Crypto.new()
	return crypto.generate_random_bytes(16).hex_encode()

func _create_initial_account() -> void:
	var salt := _generate_salt()
	_accounts["PLAYER-001"] = {
		"owner": _account_owner,
		"number": 1,
		"card_number": _new_card_number(),
		"balance": 9999999999,
		"pin_salt": salt,
		"pin_hash": _hash_pin("1234", salt),
		"creator": true,
		"active": true
	}
	_is_creator = true
	_active_account = "PLAYER-001"
	_save_state()
	_record("افتتاح حساب", _active_account, STARTING_BALANCE, "موجودی آغازین حساب آزمایشی")

func _new_card_number() -> String:
	var candidate := ""
	for attempt in range(20):
		candidate = "%04d-%04d-%04d-%04d" % [randi_range(1000,9999),randi_range(1000,9999),randi_range(1000,9999),randi_range(1000,9999)]
		var duplicate := false
		for account in _accounts.values():
			if String(account.get("card_number","")) == candidate:
				duplicate = true
				break
		if not duplicate:
			return candidate
	return "9999-%04d-%04d-%04d" % [randi_range(1000,9999),randi_range(1000,9999),randi_range(1000,9999)]

func _hash_pin(pin: String, salt: String) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(salt.to_utf8_buffer())
	context.update(pin.to_utf8_buffer())
	return context.finish().hex_encode()

func _verify_pin(account_id: String, pin: String) -> bool:
	if not _accounts.has(account_id):
		return false
	var account: Dictionary = _accounts[account_id]
	return _hash_pin(pin, String(account.pin_salt)) == String(account.pin_hash)

func _save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("economy", "game_day", game_day)
	config.set_value("economy", "state_treasury", state_treasury)
	config.set_value("economy", "prison_records", prison_records)
	config.set_value("economy", "online_orders", online_orders)
	config.set_value("economy", "loan_records", loan_records)
	config.set_value("economy", "check_exceptions", _check_exceptions)
	config.set_value("economy", "accounts", _accounts)
	config.set_value("economy", "checks", _checks)
	config.set_value("economy", "ledger", _ledger)
	config.set_value("economy", "active_account", _active_account)
	config.save(SAVE_PATH)

func _load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	game_day = int(config.get_value("economy", "game_day", 1))
	state_treasury = int(config.get_value("economy", "state_treasury", 0))
	prison_records = config.get_value("economy", "prison_records", [])
	online_orders = config.get_value("economy", "online_orders", [])
	loan_records = config.get_value("economy", "loan_records", [])
	_check_exceptions = config.get_value("economy", "check_exceptions", {})
	_accounts = config.get_value("economy", "accounts", {})
	_checks = config.get_value("economy", "checks", {})
	_ledger = config.get_value("economy", "ledger", [])
	_active_account = String(config.get_value("economy", "active_account", "PLAYER-001"))

func _record(kind: String, account_id: String, amount: int, details: String) -> void:
	var record := {
		"id": "TX-%06d" % (_ledger.size() + 1),
		"day": game_day,
		"type": kind,
		"account": account_id,
		"amount": amount,
		"details": details
	}
	_ledger.append(record)
	transaction_recorded.emit(record)
	_save_state()

func register_npc_account(npc_name: String, npc_index: int) -> String:
	var account_id := "NPC-%03d" % npc_index
	if _accounts.has(account_id):
		return account_id
	var salt := _generate_salt()
	var generated_pin := "%04d" % (randi() % 10000)
	_accounts[account_id] = {
		"owner": npc_name,
		"number": 1,
		"card_number": _new_card_number(),
		"balance": STARTING_BALANCE,
		"pin_salt": salt,
		"pin_hash": _hash_pin(generated_pin, salt),
		"creator": false,
		"active": true,
		"npc": true
	}
	_record("افتتاح حساب NPC", account_id, STARTING_BALANCE, "حساب شهروند غیرقابل‌ورود برای بازیکن")
	return account_id

func _has_central_bank_access(actor_id: String = "PLAYER-001") -> bool:
	if actor_id == "PLAYER-001" and _is_creator:
		return true
	var services := get_parent().get_node_or_null("CityServices")
	return services != null and services.has_role(actor_id, "مدیر بانک مرکزی")

func central_bank_adjust_balance(account_id: String, amount: int, reason: String) -> bool:
	if not _has_central_bank_access() or not _accounts.has(account_id) or amount == 0:
		return false
	var account: Dictionary = _accounts[account_id]
	if not bool(account.creator) and int(account.balance) + amount < 0:
		return false
	if not bool(account.creator):
		account.balance = int(account.balance) + amount
	_record("عملیات بانک مرکزی", account_id, amount, reason)
	balance_changed.emit(account_id, int(account.balance))
	return true

func pay_salary(account_id: String, amount: int, reason: String) -> bool:
	if not _is_creator or amount <= 0 or not _accounts.has(account_id):
		return false
	var account: Dictionary = _accounts[account_id]
	if bool(account.get("creator",false)):
		return false
	account["balance"] = int(account.get("balance",0)) + amount
	_accounts[account_id] = account
	state_treasury -= amount
	_record("حقوق روزانه",account_id,amount,reason)
	balance_changed.emit(account_id,int(account.balance))
	return true

func open_account(owner: String, pin: String) -> String:
	if pin.length() != 4 or not pin.is_valid_int() or pin.to_int() < 0:
		return ""
	var owner_count := 0
	for account_id in _accounts:
		if String(_accounts[account_id].owner) == owner:
			owner_count += 1
	if owner_count >= MAX_ACCOUNTS:
		return ""
	if owner == _account_owner:
		var services := get_parent().get_node_or_null("CityServices")
		if services != null and services.get_sim_count(owner) <= owner_count:
			return ""
	var number := owner_count + 1
	var account_id := "ACC-%04d-%02d" % [int(Time.get_unix_time_from_system()) % 10000, number]
	while _accounts.has(account_id):
		account_id += "X"
	var salt := _generate_salt()
	_accounts[account_id] = {
		"owner": owner,
		"number": number,
		"card_number": _new_card_number(),
		"balance": 0,
		"pin_salt": salt,
		"pin_hash": _hash_pin(pin, salt),
		"creator": false,
		"active": true
	}
	_record("افتتاح حساب", account_id, 0, "افتتاح حساب شماره %d" % number)
	return account_id

func deposit(account_id: String, amount: int, pin: String) -> bool:
	if amount <= 0 or not _verify_pin(account_id, pin):
		return false
	_accounts[account_id].balance = int(_accounts[account_id].balance) + amount
	_record("واریز", account_id, amount, "واریز به حساب")
	balance_changed.emit(account_id, int(_accounts[account_id].balance))
	return true

func withdraw(account_id: String, amount: int, pin: String, in_person: bool = false) -> bool:
	if amount <= 0 or not _verify_pin(account_id, pin):
		return false
	if amount > MAX_ONLINE_TRANSFER and not in_person:
		return false
	var account: Dictionary = _accounts[account_id]
	if not bool(account.creator) and int(account.balance) < amount:
		return false
	if not bool(account.creator):
		account.balance = int(account.balance) - amount
		_record("برداشت", account_id, amount, "برداشت حضوری" if in_person else "برداشت اینترنتی")
	else:
		_record("برداشت سازنده", account_id, amount, "حساب نامحدود سازنده")
	balance_changed.emit(account_id, int(account.balance))
	return true

func transfer(from_id: String, to_id: String, amount: int, pin: String, in_person: bool = false) -> bool:
	if amount <= 0 or not _accounts.has(to_id) or not _verify_pin(from_id, pin):
		return false
	if amount > MAX_ONLINE_TRANSFER and not in_person:
		return false
	var source: Dictionary = _accounts[from_id]
	if not bool(source.creator) and int(source.balance) < amount:
		return false
	if not bool(source.creator):
		source.balance = int(source.balance) - amount
	var target: Dictionary = _accounts[to_id]
	if not bool(target.creator):
		target.balance = int(target.balance) + amount
	_record("انتقال خروجی", from_id, amount, "انتقال به %s" % to_id)
	_record("انتقال ورودی", to_id, amount, "دریافت از %s" % from_id)
	balance_changed.emit(from_id, int(source.balance))
	balance_changed.emit(to_id, int(target.balance))
	return true

func purchase(account_id: String, amount: int, pin: String, item_name: String) -> bool:
	if amount <= 0 or not _verify_pin(account_id, pin):
		return false
	var account: Dictionary = _accounts[account_id]
	var tax := int(round(float(amount) * PURCHASE_TAX_RATE))
	var total_cost := amount + tax
	if not bool(account.creator) and int(account.balance) < total_cost:
		return false
	if not bool(account.creator):
		account.balance = int(account.balance) - total_cost
	_record("خرید", account_id, amount, item_name)
	state_treasury += tax
	_record("مالیات خرید", "STATE-TREASURY", tax, "۱۰٪ مالیات از خرید: %s" % item_name)
	balance_changed.emit(account_id, int(account.balance))
	return true

func issue_check(account_id: String, amount: int, pin: String, due_days: int, item_name: String = "") -> String:
	if amount <= 0 or due_days < 1 or due_days > 10 or not _verify_pin(account_id, pin):
		return ""
	if int(_accounts[account_id].number) != 1:
		return ""
	var has_returned_check := false
	for existing_check in _checks.values():
		if String(existing_check.get("issuer","")) == account_id and String(existing_check.get("status","")) == "برگشتی":
			has_returned_check = true
			break
	if has_returned_check:
		var exceptions := int(_check_exceptions.get(account_id,0))
		if exceptions <= 0:
			return ""
		_check_exceptions[account_id] = exceptions - 1
	var check_id := "CHK-%06d" % (randi() % 1000000)
	while _checks.has(check_id):
		check_id = "CHK-%06d" % (randi() % 1000000)
	_checks[check_id] = {
		"id": check_id,
		"issuer": account_id,
		"amount": amount,
		"due_day": game_day + due_days,
		"status": "در انتظار",
		"item": item_name,
		"tax_amount": 0,
		"used_amount": 0,
		"tax_total": 0,
		"remaining_amount": amount,
		"uses": []
	}
	_record("صدور چک", account_id, amount, "%s | سررسید روز %d" % [check_id, game_day + due_days])
	_save_state()
	return check_id

func use_check(check_id: String, purchase_amount: int, item_name: String) -> bool:
	if not _checks.has(check_id) or purchase_amount <= 0:
		return false
	var check: Dictionary = _checks[check_id]
	if String(check.get("status", "")) != "در انتظار" or int(check.get("due_day", 0)) < game_day:
		return false
	var tax := int(round(float(purchase_amount) * PURCHASE_TAX_RATE))
	var gross := purchase_amount + tax
	var remaining := int(check.get("remaining_amount", check.get("amount", 0)))
	if gross > remaining:
		return false
	check["used_amount"] = int(check.get("used_amount", 0)) + purchase_amount
	check["tax_total"] = int(check.get("tax_total", check.get("tax_amount", 0))) + tax
	check["remaining_amount"] = remaining - gross
	var uses: Array = check.get("uses", [])
	uses.append({"day": game_day, "item": item_name, "amount": purchase_amount, "tax": tax})
	check["uses"] = uses
	_checks[check_id] = check
	_record("خرید با چک", String(check.get("issuer", "")), purchase_amount, "%s | چک %s | مالیات %d | مانده %d" % [item_name, check_id, tax, int(check.remaining_amount)])
	_save_state()
	return true

func get_prison_records() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for record in prison_records:
		result.append(record.duplicate(true))
	return result

func _has_prison_management_access(actor_id: String) -> bool:
	if actor_id == "PLAYER-001" and _is_creator:
		return true
	var services := get_parent().get_node_or_null("CityServices")
	return services != null and (services.has_role(actor_id, "رئیس زندان") or services.has_role(actor_id, "مدیر بانک مرکزی"))

func _citizen_id_for_account(account_id: String) -> String:
	var registry := get_parent().get_node_or_null("CitizenRegistry")
	if registry != null:
		for profile in registry.get_all_profiles():
			var citizen_id := String(profile.get("id",""))
			if String(profile.get("account_id","")) == account_id:
				return citizen_id
			var owner_name := String(profile.get("name",""))
			if not owner_name.is_empty() and get_account_owner(account_id) == owner_name:
				return citizen_id
	return account_id

func post_bail_bond(issuer_id: String, deed_id: String) -> bool:
	var ownership := get_parent().get_node_or_null("OwnershipRegistry")
	if ownership == null or not _accounts.has(issuer_id):
		return false
	var active_index := -1
	for i in range(prison_records.size()):
		var record: Dictionary = prison_records[i]
		if String(record.get("issuer", "")) == issuer_id and String(record.get("status", "")) == "در حال اجرا":
			active_index = i
			break
	if active_index < 0:
		return false
	var deed: Dictionary = ownership.get_deed(deed_id)
	var citizen_id := _citizen_id_for_account(issuer_id)
	if deed.is_empty() or String(deed.get("owner", "")) != citizen_id or bool(deed.get("locked", false)):
		return false
	var description: Dictionary = deed.get("description", {})
	var value := int(description.get("price", description.get("value", 0)))
	var check_amount := int(prison_records[active_index].get("amount", 0))
	if value <= 0 or value < int(ceil(float(check_amount) * 0.25)):
		return false
	if not ownership.set_deed_locked(deed_id, true, issuer_id, "وثیقه آزادی حکم چک برگشتی"):
		return false
	var record: Dictionary = prison_records[active_index]
	record["status"] = "آزاد با وثیقه"
	record["bail_deed_id"] = deed_id
	record["bail_release_day"] = game_day + maxi(1, int(record.get("sentence_days", 1)))
	record["release_reason"] = "وثیقه سند ملکی"
	prison_records[active_index] = record
	_record("آزادی با وثیقه", issuer_id, value, "سند %s تا روز %d در وثیقه است" % [deed_id, int(record["bail_release_day"])])
	_save_state()
	return true

func release_prisoner(issuer_id: String, actor_id: String, reason: String) -> bool:
	if not _has_prison_management_access(actor_id) or reason.strip_edges().is_empty():
		return false
	for i in range(prison_records.size()):
		var record: Dictionary = prison_records[i]
		if String(record.get("issuer", "")) != issuer_id or String(record.get("status", "")) != "در حال اجرا":
			continue
		record["status"] = "آزاد"
		record["release_reason"] = reason
		record["released_by"] = actor_id
		prison_records[i] = record
		_record("آزادی زودهنگام", issuer_id, 0, "مدیر %s | %s" % [actor_id, reason])
		_save_state()
		return true
	return false

func extend_sentence(issuer_id: String, extra_days: int, actor_id: String, reason: String) -> bool:
	if not _has_prison_management_access(actor_id) or extra_days <= 0 or extra_days > 30 or reason.strip_edges().is_empty():
		return false
	for i in range(prison_records.size()):
		var record: Dictionary = prison_records[i]
		if String(record.get("issuer", "")) != issuer_id or String(record.get("status", "")) != "در حال اجرا":
			continue
		record["sentence_days"] = int(record.get("sentence_days", 0)) + extra_days
		record["last_extension_reason"] = reason
		record["extended_by"] = actor_id
		prison_records[i] = record
		_record("تمدید حکم", issuer_id, extra_days, "مدیر %s | %s" % [actor_id, reason])
		_save_state()
		return true
	return false

func _release_completed_bonds() -> void:
	var ownership := get_parent().get_node_or_null("OwnershipRegistry")
	if ownership == null:
		return
	for i in range(prison_records.size()):
		var record: Dictionary = prison_records[i]
		var deed_id := String(record.get("bail_deed_id", ""))
		if deed_id.is_empty() or int(record.get("bail_release_day", 0)) > game_day:
			continue
		if bool(record.get("bail_deed_locked", true)):
			ownership.set_deed_locked(deed_id, false, "BANK-COURT", "پایان دوره وثیقه")
			record["bail_deed_locked"] = false
			record["bail_released_day"] = game_day
			prison_records[i] = record
			_record("رفع وثیقه سند", String(record.get("issuer", "")), 0, deed_id)
	_save_state()

func pardon_prisoner(issuer_id: String, actor_id: String = "PLAYER-001") -> bool:
	if not _has_central_bank_access(actor_id) or issuer_id.is_empty():
		return false
	var changed := false
	for i in range(prison_records.size()):
		var record: Dictionary = prison_records[i]
		if String(record.get("issuer", "")) == issuer_id and String(record.get("status", "")) != "آزاد":
			record["status"] = "آزاد"
			record["release_reason"] = "بخشودگی سازنده"
			record["released_by"] = actor_id
			var bail_deed_id := String(record.get("bail_deed_id",""))
			if not bail_deed_id.is_empty():
				var ownership := get_parent().get_node_or_null("OwnershipRegistry")
				if ownership != null and bool(ownership.get_deed(bail_deed_id).get("locked",false)):
					ownership.set_deed_locked(bail_deed_id,false,actor_id,"بخشودگی و رفع وثیقه")
				record["bail_deed_locked"] = false
			prison_records[i] = record
			changed = true
	if changed:
		_release_completed_bonds()
		_record("بخشودگی زندان", issuer_id, 0, "حکم با مجوز %s بخشوده شد" % actor_id)
		_save_state()
	return changed

func advance_game_day() -> void:
	game_day += 1
	_release_completed_bonds()
	for i in range(prison_records.size()):
		var record: Dictionary = prison_records[i]
		if String(record.get("status", "")) != "در حال اجرا":
			continue
		record["served_days"] = int(record.get("served_days", 0)) + 1
		if int(record.get("served_days", 0)) >= int(record.get("sentence_days", 0)):
			record["status"] = "آزاد"
			_record("پایان محکومیت", String(record.get("issuer", "")), 0, "پایان مدت حکم")
		prison_records[i] = record
	for loan_index in range(loan_records.size()):
		var loan: Dictionary = loan_records[loan_index]
		if String(loan.get("status","")) == "فعال" and int(loan.get("due_day",0)) <= game_day:
			loan["status"] = "سررسیدگذشته"
			loan_records[loan_index] = loan
			_record("سررسید وام", String(loan.get("account","")), int(loan.get("principal",0)) + int(loan.get("interest",0)), String(loan.get("id","")))
	for check_id in _checks:
		var check: Dictionary = _checks[check_id]
		if String(check.status) != "در انتظار" or int(check.due_day) > game_day:
			continue
		var issuer: Dictionary = _accounts[check.issuer]
		var used_amount := int(check.get("used_amount", 0))
		var tax_total := int(check.get("tax_total", check.get("tax_amount", 0)))
		var total_due := used_amount + tax_total
		if used_amount <= 0:
			check.status = "منقضی"
			check_status_changed.emit(String(check_id), String(check.status))
			continue
		if bool(issuer.creator) or int(issuer.balance) >= total_due:
			if not bool(issuer.creator):
				issuer.balance = int(issuer.balance) - total_due
			if tax_total > 0:
				state_treasury += tax_total
				_record("مالیات خرید با چک", "STATE-TREASURY", tax_total, "۱۰٪ مالیات خریدهای چک %s" % check_id)
			check.status = "پاس‌شده"
			_record("وصول چک", String(check.issuer), total_due, "%s | مبلغ مصرف‌شده %d | مانده استفاده‌نشده %d" % [String(check_id), used_amount, int(check.get("remaining_amount", 0))])
		else:
			check.status = "برگشتی"
			var sentence_days := int(ceil(float(check.amount) / 100000.0))
			prison_records.append({"issuer": String(check.issuer), "check": String(check_id), "amount": int(check.amount), "sentence_days": sentence_days, "served_days": 0, "status": "در حال اجرا", "confiscated_items": check.get("uses", []).duplicate(true), "bail_deed_id": "", "bail_release_day": 0})
			_record("چک برگشتی", String(check.issuer), int(check.amount), "چک %s | کالا: %s | حکم: %d روز بازی" % [check_id, String(check.item), sentence_days])
		check_status_changed.emit(String(check_id), String(check.status))
	for order in online_orders:
		if String(order.status) == "در انتظار تحویل" and int(order.delivery_day) <= game_day:
			order.status = "تحویل‌شده"
			_record("تحویل سفارش", String(order.account), 0, "%s | %s" % [String(order.id), String(order.item)])
	_save_state()

func place_online_order(account_id: String, amount: int, pin: String, item_name: String) -> bool:
	if item_name.strip_edges().is_empty() or amount <= 0 or not purchase(account_id, amount, pin, "سفارش اینترنتی: " + item_name):
		return false
	var order_id := "BANK-ORDER-%05d" % (online_orders.size() + 1)
	online_orders.append({"id":order_id,"account":account_id,"item":item_name,"amount":amount,"placed_day":game_day,"delivery_day":game_day+1,"status":"در انتظار تحویل"})
	_record("ثبت سفارش اینترنتی",account_id,amount,"%s | %s" % [order_id,item_name])
	_save_state()
	return true

func get_online_orders(account_id: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for order in online_orders:
		if account_id.is_empty() or String(order.get("account","")) == account_id:
			result.append(order.duplicate(true))
	return result

func _has_bank_access(actor_id: String) -> bool:
	if actor_id == "PLAYER-001" and _is_creator:
		return true
	var services := get_parent().get_node_or_null("CityServices")
	return services != null and services.has_role(actor_id, "مدیر بانک")

func request_loan(account_id: String, amount: int, pin: String, duration_days: int = 7) -> String:
	if not _accounts.has(account_id) or not _verify_pin(account_id, pin) or amount < 1000 or amount > 100000 or duration_days < 1 or duration_days > 30:
		return ""
	for loan in loan_records:
		if String(loan.get("account","")) == account_id and String(loan.get("status","")) in ["در انتظار بررسی","فعال","سررسیدگذشته"]:
			return ""
	var loan_id := "LOAN-%06d" % (randi() % 1000000)
	while _find_loan(loan_id) >= 0:
		loan_id = "LOAN-%06d" % (randi() % 1000000)
	loan_records.append({"id":loan_id,"account":account_id,"principal":amount,"interest":int(ceil(float(amount)*0.10)),"due_day":game_day+duration_days,"status":"در انتظار بررسی","requested_day":game_day})
	_record("درخواست وام", account_id, amount, "%s | مدت %d روز بازی" % [loan_id,duration_days])
	_save_state()
	return loan_id

func _find_loan(loan_id: String) -> int:
	for i in range(loan_records.size()):
		if String(loan_records[i].get("id","")) == loan_id:
			return i
	return -1

func approve_loan(loan_id: String, actor_id: String) -> bool:
	var index := _find_loan(loan_id)
	if index < 0 or not _has_bank_access(actor_id):
		return false
	var loan: Dictionary = loan_records[index]
	if String(loan.get("status","")) != "در انتظار بررسی":
		return false
	var account_id := String(loan.get("account",""))
	if not _accounts.has(account_id):
		return false
	var account: Dictionary = _accounts[account_id]
	if not bool(account.get("creator",false)):
		account["balance"] = int(account.get("balance",0)) + int(loan.get("principal",0))
		_accounts[account_id] = account
	loan["status"] = "فعال"
	loan["approved_by"] = actor_id
	loan["approved_day"] = game_day
	loan_records[index] = loan
	_record("پرداخت وام", account_id, int(loan.get("principal",0)), "%s | سررسید روز %d" % [loan_id,int(loan.get("due_day",0))])
	balance_changed.emit(account_id,int(account.get("balance",0)))
	_save_state()
	return true

func repay_loan(loan_id: String, account_id: String, pin: String) -> bool:
	var index := _find_loan(loan_id)
	if index < 0 or not _verify_pin(account_id, pin):
		return false
	var loan: Dictionary = loan_records[index]
	if String(loan.get("account","")) != account_id or String(loan.get("status","")) not in ["فعال","سررسیدگذشته"]:
		return false
	var total := int(loan.get("principal",0)) + int(loan.get("interest",0))
	var account: Dictionary = _accounts[account_id]
	if not bool(account.get("creator",false)) and int(account.get("balance",0)) < total:
		return false
	if not bool(account.get("creator",false)):
		account["balance"] = int(account.get("balance",0)) - total
		_accounts[account_id] = account
	loan["status"] = "تسویه‌شده"
	loan["paid_day"] = game_day
	loan_records[index] = loan
	_record("تسویه وام", account_id, total, loan_id)
	balance_changed.emit(account_id,int(account.get("balance",0)))
	_save_state()
	return true

func get_loan_records() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for loan in loan_records:
		result.append(loan.duplicate(true))
	return result

func record_business_revenue(account_id: String, amount: int, details: String) -> bool:
	if not _accounts.has(account_id) or amount <= 0 or details.strip_edges().is_empty():
		return false
	var account: Dictionary = _accounts[account_id]
	if not bool(account.get("creator",false)):
		account["balance"] = int(account.get("balance",0)) + amount
		_accounts[account_id] = account
	_record("درآمد کسب‌وکار", account_id, amount, details)
	balance_changed.emit(account_id,int(account.get("balance",0)))
	return true

func is_creator_account() -> bool:
	return _is_creator

func get_active_account_id() -> String:
	return _active_account

func set_active_account_id(account_id: String) -> bool:
	if not _accounts.has(account_id) or String(_accounts[account_id].get("owner","")) != _account_owner:
		return false
	_active_account = account_id
	_save_state()
	_refresh_balance()
	return true

func get_account_ids_for_owner(owner_id: String) -> Array[String]:
	var ids: Array[String] = []
	for account_id in _accounts:
		var account: Dictionary = _accounts[account_id]
		if String(account.get("owner", "")) == owner_id or String(account_id) == owner_id:
			ids.append(String(account_id))
	ids.sort()
	return ids

func get_account_snapshot(account_id: String) -> Dictionary:
	if not _accounts.has(account_id):
		return {}
	var account: Dictionary = _accounts[account_id]
	return {
		"id": account_id,
		"owner": String(account.get("owner", "")),
		"number": int(account.get("number", 0)),
		"card_number": String(account.get("card_number", "")),
		"balance": int(account.get("balance", 0)),
		"creator": bool(account.get("creator", false)),
		"active": bool(account.get("active", true))
	}

func get_account_ids() -> Array[String]:
	var ids: Array[String] = []
	for account_id in _accounts.keys():
		ids.append(String(account_id))
	return ids

func get_account_owner(account_id: String) -> String:
	if not _accounts.has(account_id):
		return ""
	return String(_accounts[account_id].get("owner", ""))

func get_account_number(account_id: String) -> int:
	if not _accounts.has(account_id):
		return 0
	return int(_accounts[account_id].get("number", 0))

func get_all_transactions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in _ledger:
		result.append(row.duplicate(true))
	return result

func get_balance(account_id: String) -> int:
	if not _accounts.has(account_id):
		return 0
	return int(_accounts[account_id].balance)

func get_statement(account_id: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row in _ledger:
		if String(row.account) == account_id:
			rows.append(row)
	return rows

func grant_check_exception(account_id: String, actor_id: String, reason: String) -> bool:
	if not _accounts.has(account_id) or not _has_central_bank_access(actor_id) or reason.strip_edges().is_empty():
		return false
	_check_exceptions[account_id] = int(_check_exceptions.get(account_id,0)) + 1
	_record("مجوز استثنای صدور چک",account_id,int(_check_exceptions[account_id]),"مدیر %s | %s" % [actor_id,reason])
	_save_state()
	return true

func get_checks_for_account(account_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for check_id in _checks:
		var check: Dictionary = _checks[check_id]
		if String(check.get("issuer","")) == account_id:
			var copy := check.duplicate(true)
			copy["id"] = String(check_id)
			result.append(copy)
	return result

func get_check_list() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for check_id in _checks:
		rows.append(_checks[check_id])
	return rows

func set_creator_authorized(authorized: bool) -> void:
	# Production must replace this with authenticated server-side role checks.
	_is_creator = authorized

func open_panel() -> void:
	_panel.visible = true
	_refresh_balance()

func open_panel_to_action(action_label: String) -> void:
	open_panel()
	call_deferred("_scroll_to_action", action_label)

func _scroll_to_action(action_label: String) -> void:
	if not is_instance_valid(_panel_scroll):
		return
	var target := _find_action_button(_panel, action_label)
	if target != null:
		_panel_scroll.ensure_control_visible(target)

func _find_action_button(root: Node, action_label: String) -> Button:
	for child in root.get_children():
		if child is Button and (child as Button).text == action_label:
			return child as Button
		var nested := _find_action_button(child, action_label)
		if nested != null:
			return nested
	return null

func _build_economy_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "EconomyUI"
	add_child(layer)
	var open_button := Button.new()
	open_button.text = "بانک و اقتصاد"
	open_button.position = Vector2(18, 74)
	open_button.custom_minimum_size = Vector2(190, 48)
	open_button.visible = false
	layer.add_child(open_button)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 28
	_panel.offset_top = 76
	_panel.offset_right = -28
	_panel.offset_bottom = -28
	_panel.visible = false
	layer.add_child(_panel)
	_panel_scroll = ScrollContainer.new()
	_panel_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel_scroll.offset_left = 10
	_panel_scroll.offset_top = 10
	_panel_scroll.offset_right = -10
	_panel_scroll.offset_bottom = -10
	_panel.add_child(_panel_scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 6)
	_panel_scroll.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var heading := Label.new()
	heading.text = "اینترنت‌بانک و اقتصاد شهر"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	var close := Button.new()
	close.text = "بستن"
	close.pressed.connect(func(): _panel.visible = false)
	header.add_child(close)
	_account_picker = OptionButton.new()
	for account_id in _accounts.keys():
		if String(_accounts[account_id].owner) == _account_owner:
			_account_picker.add_item(String(account_id))
	_account_picker.item_selected.connect(func(index: int):
		_active_account = _account_picker.get_item_text(index)
		_refresh_balance()
	)
	column.add_child(_account_picker)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	_amount_input = LineEdit.new()
	_amount_input.placeholder_text = "مبلغ به سکه"
	column.add_child(_amount_input)
	_pin_input = LineEdit.new()
	_pin_input.placeholder_text = "رمز چهاررقمی حساب آزمایشی: 1234"
	_pin_input.secret = true
	_pin_input.max_length = 4
	column.add_child(_pin_input)
	_target_input = LineEdit.new()
	_target_input.placeholder_text = "شناسه حساب / کد چک / نام کالا"
	column.add_child(_target_input)
	_check_days = OptionButton.new()
	for day_count in range(1, 11):
		_check_days.add_item("%d روز مهلت چک" % day_count)
	column.add_child(_check_days)
	_add_action_row(column, [["موجودی", _refresh_balance], ["گردش حساب", _show_statement]])
	_add_action_row(column, [["افتتاح حساب", _ui_open_account], ["خزانه دولت", _show_treasury]])
	_add_action_row(column, [["فهرست حساب‌های بانک مرکزی", _show_all_accounts], ["تعدیل موجودی حساب", _ui_central_bank_adjust]])
	_add_action_row(column, [["واریز", _ui_deposit], ["برداشت اینترنتی", _ui_withdraw]])
	_add_action_row(column, [["برداشت حضوری بانک", _ui_withdraw_in_person], ["انتقال اینترنتی", _ui_transfer]])
	_add_action_row(column, [["انتقال حضوری بیش از سقف", _ui_transfer_in_person], ["خرید با مالیات ۱۰٪", _ui_purchase]])
	_add_action_row(column, [["صدور چک", _ui_issue_check], ["پرداخت با چک", _ui_use_check]])
	_add_action_row(column, [["وضعیت چک‌ها", _show_checks], ["اعطای استثنای چک", _ui_grant_check_exception]])
	_add_action_row(column, [["سفارش اینترنتی", _ui_online_order], ["سوابق زندان", _show_prison]])
	_add_action_row(column, [["درخواست وام", _ui_request_loan], ["تأیید وام (بانک)", _ui_approve_loan]])
	_add_action_row(column, [["سوابق وام‌ها", _show_loans], ["تسویه وام", _ui_repay_loan]])
	_add_action_row(column, [["وثیقه با سند ملکی", _ui_post_bail], ["آزادی زودهنگام", _ui_release_prisoner]])
	_add_action_row(column, [["تمدید حکم", _ui_extend_sentence], ["بخشودگی حکم (سازنده)", _ui_pardon_prisoner]])
	open_button.pressed.connect(func():
		_panel.visible = not _panel.visible
		_refresh_balance()
	)

func _add_action_row(parent: VBoxContainer, actions: Array) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	for action in actions:
		var button := Button.new()
		button.text = String(action[0])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 40)
		button.pressed.connect(action[1])
		row.add_child(button)

func _input_amount() -> int:
	return int(_amount_input.text) if _amount_input.text.is_valid_int() else 0

func _ui_open_account() -> void:
	var account_id := open_account(_account_owner, _pin_input.text)
	if account_id.is_empty():
		_set_status("افتتاح حساب ناموفق: رمز باید چهاررقمی باشد و سقف شش حساب رعایت شود.")
		return
	_account_picker.add_item(account_id)
	_account_picker.select(_account_picker.item_count - 1)
	_active_account = account_id
	_set_status("حساب جدید ساخته شد: %s" % account_id)

func _show_treasury() -> void:
	_set_status("خزانه دولت: %s سکه | مالیات خرید: ۱۰٪" % _format_number(state_treasury))

func _show_all_accounts() -> void:
	if not _has_central_bank_access():
		_set_status("دسترسی بانک مرکزی فقط برای سازنده یا مدیر منصوب‌شده مجاز است.")
		return
	var rows := ["فهرست حساب‌های شهر:"]
	for account_id in _accounts:
		var account: Dictionary = _accounts[account_id]
		var balance := "نامحدود" if bool(account.get("creator",false)) else _format_number(int(account.get("balance",0)))
		rows.append("%s | %s | حساب %d | %s سکه" % [String(account_id),String(account.get("owner","")),int(account.get("number",0)),balance])
	_set_status("\\n".join(rows))

func _ui_central_bank_adjust() -> void:
	if not _has_central_bank_access():
		_set_status("دسترسی بانک مرکزی رد شد.")
		return
	var account_id := _target_input.text.strip_edges()
	var raw_amount := _amount_input.text.strip_edges()
	if account_id.is_empty() or not raw_amount.is_valid_int() or raw_amount.to_int() == 0:
		_set_status("شناسه حساب و مبلغ مثبت/منفی غیرصفر را وارد کن.")
		return
	if central_bank_adjust_balance(account_id,raw_amount.to_int(),"عملیات مدیر بانک مرکزی"):
		_set_status("موجودی حساب %s با موفقیت تعدیل شد." % account_id)
	else:
		_set_status("عملیات ناموفق بود؛ حساب یا موجودی را بررسی کن.")

func _ui_online_order() -> void:
	var item := _target_input.text.strip_edges()
	if item.is_empty():
		item = "سفارش فروشگاه اینترنتی"
	_set_status("سفارش ثبت شد و فردا تحویل می‌شود." if place_online_order(_active_account, _input_amount(), _pin_input.text, item) else "ثبت سفارش ناموفق: موجودی یا رمز را بررسی کنید.")

func _show_prison() -> void:
	var lines := ["سوابق چک برگشتی و احکام:"]
	for record in prison_records:
		lines.append("%s | چک %s | %d سکه | %d/%d روز | %s | وثیقه: %s | اقلام: %s | دلیل آزادی: %s" % [String(record.get("issuer","")),String(record.get("check","")),int(record.get("amount",0)),int(record.get("served_days",0)),int(record.get("sentence_days",0)),String(record.get("status","")),String(record.get("bail_deed_id","ندارد")),str(record.get("confiscated_items",[])),String(record.get("release_reason","-"))])
	_set_status("\n".join(lines))

func _ui_repay_loan() -> void:
	var loan_id := _target_input.text.strip_edges()
	_set_status("وام تسویه شد." if repay_loan(loan_id, _active_account, _pin_input.text) else "تسویه ناموفق؛ کد وام، حساب، رمز یا موجودی را بررسی کن.")

func _ui_request_loan() -> void:
	var loan_id := request_loan(_active_account, _input_amount(), _pin_input.text, 7)
	_set_status("درخواست وام ثبت شد: %s | بررسی توسط بانک لازم است." % loan_id if not loan_id.is_empty() else "درخواست وام ناموفق؛ مبلغ ۱۰۰۰ تا ۱۰۰هزار، رمز معتبر و نداشتن وام فعال لازم است.")

func _ui_approve_loan() -> void:
	var loan_id := _target_input.text.strip_edges()
	_set_status("وام تأیید و پرداخت شد." if approve_loan(loan_id, "PLAYER-001") else "تأیید وام ناموفق؛ درخواست یا مجوز بانک معتبر نیست.")

func _show_loans() -> void:
	var lines := ["سوابق وام‌ها:"]
	for loan in loan_records:
		lines.append("%s | %s | اصل %d | سود %d | سررسید روز %d | %s" % [String(loan.get("id","")),String(loan.get("account","")),int(loan.get("principal",0)),int(loan.get("interest",0)),int(loan.get("due_day",0)),String(loan.get("status",""))])
	_set_status("\n".join(lines))

func _ui_post_bail() -> void:
	var deed_id := _target_input.text.strip_edges()
	_set_status("آزادی با وثیقه ثبت شد؛ سند تا پایان دوره قفل شد." if post_bail_bond(_active_account, deed_id) else "وثیقه رد شد؛ سند باید متعلق به صادرکننده، آزاد و دارای ارزش کافی باشد.")

func _ui_release_prisoner() -> void:
	var issuer_id := _target_input.text.strip_edges()
	_set_status("آزادی ثبت شد." if release_prisoner(issuer_id, "PLAYER-001", "آزادی زودهنگام با مجوز مدیریت") else "آزادی انجام نشد؛ حکم فعال یا مجوز معتبر وجود ندارد.")

func _ui_extend_sentence() -> void:
	var issuer_id := _target_input.text.strip_edges()
	var days := _input_amount()
	_set_status("حکم تمدید شد." if extend_sentence(issuer_id, days, "PLAYER-001", "تمدید ثبت‌شده در پنل زندان") else "تمدید انجام نشد؛ شناسه، تعداد روز یا مجوز معتبر نیست.")

func _ui_pardon_prisoner() -> void:
	var citizen_id := _target_input.text.strip_edges()
	_set_status("حکم بخشوده شد." if pardon_prisoner(citizen_id, "PLAYER-001") else "حکم فعالی برای این شناسه پیدا نشد یا مجوز بانک مرکزی معتبر نیست.")

func _ui_deposit() -> void:
	var amount := _input_amount()
	_set_status("واریز انجام شد." if deposit(_active_account, amount, _pin_input.text) else "واریز ناموفق: مبلغ یا رمز را بررسی کنید.")

func _ui_withdraw() -> void:
	var amount := _input_amount()
	_set_status("برداشت انجام شد." if withdraw(_active_account, amount, _pin_input.text) else "برداشت ناموفق یا نیازمند مراجعه حضوری است.")

func _ui_transfer() -> void:
	var amount := _input_amount()
	_set_status("انتقال اینترنتی انجام شد." if transfer(_active_account, _target_input.text.strip_edges(), amount, _pin_input.text) else "انتقال اینترنتی ناموفق؛ سقف ۱۰۰هزار، حساب مقصد یا موجودی را بررسی کن.")

func _ui_transfer_in_person() -> void:
	var amount := _input_amount()
	_set_status("انتقال حضوری بانک انجام شد." if transfer(_active_account, _target_input.text.strip_edges(), amount, _pin_input.text, true) else "انتقال حضوری ناموفق؛ حساب مقصد یا موجودی را بررسی کن.")

func _ui_withdraw_in_person() -> void:
	var amount := _input_amount()
	_set_status("برداشت حضوری بانک انجام شد." if withdraw(_active_account, amount, _pin_input.text, true) else "برداشت حضوری ناموفق؛ مبلغ، رمز یا موجودی را بررسی کن.")

func _ui_purchase() -> void:
	var amount := _input_amount()
	var item := _target_input.text.strip_edges()
	if item.is_empty():
		item = "خرید فروشگاهی"
	_set_status("خرید ثبت شد؛ ۱۰٪ مالیات به خزانه رفت." if purchase(_active_account, amount, _pin_input.text, item) else "خرید ناموفق: موجودی یا رمز کافی نیست.")

func _ui_issue_check() -> void:
	var check_id := issue_check(_active_account, _input_amount(), _pin_input.text, _check_days.selected + 1, _target_input.text)
	_set_status("چک صادر شد: %s" % check_id if not check_id.is_empty() else "صدور چک ناموفق؛ فقط حساب شماره ۱ و مهلت ۱ تا ۱۰ روز مجاز است.")

func _ui_grant_check_exception() -> void:
	var account_id := _target_input.text.strip_edges()
	_set_status("مجوز یک‌بار صدور چک اعطا شد." if grant_check_exception(account_id,"PLAYER-001","استثنای تأییدشده توسط بانک مرکزی") else "اعطای استثنا ناموفق؛ حساب یا مجوز بانک مرکزی معتبر نیست.")

func _ui_use_check() -> void:
	var check_id := _target_input.text.strip_edges()
	var amount := _input_amount()
	if check_id.is_empty() or amount <= 0:
		_set_status("کد چک و مبلغ خرید را وارد کن.")
		return
	if use_check(check_id, amount, "خرید فروشگاه"):
		_set_status("خرید با چک ثبت شد. مانده چک تا سررسید قابل استفاده است.")
	else:
		_set_status("پرداخت ناموفق: کد، سررسید یا مانده چک را بررسی کن.")

func _refresh_balance() -> void:
	if _accounts.has(_active_account):
		var balance_text := "نامحدود" if bool(_accounts[_active_account].get("creator",false)) else _format_number(get_balance(_active_account))
		var card_number := String(_accounts[_active_account].get("card_number","ثبت‌نشده"))
		_set_status("حساب: %s | کارت: %s | موجودی: %s سکه | روز بازی: %d" % [_active_account, card_number, balance_text, game_day])

func _show_statement() -> void:
	var rows := get_statement(_active_account)
	var lines := ["گردش حساب:"]
	for i in range(maxi(0, rows.size() - 6), rows.size()):
		var row: Dictionary = rows[i]
		lines.append("%s | %s | %s سکه" % [row.type, row.details, _format_number(int(row.amount))])
	_set_status("\n".join(lines))

func _show_checks() -> void:
	var lines := ["وضعیت چک‌ها:"]
	for check in get_check_list():
		lines.append("%s | %s | مبلغ %s | مانده %s | سررسید روز %s" % [String(check.id), String(check.status), _format_number(int(check.amount)), _format_number(int(check.get("remaining_amount", check.amount))), str(check.get("due_day", "?"))])
	_set_status("\n".join(lines))

func _set_status(message: String) -> void:
	if is_instance_valid(_status):
		_status.text = message

func _format_number(value: int) -> String:
	return String.num_int64(value)
