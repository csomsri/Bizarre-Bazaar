class_name StoreManager
extends Node3D

# Signal for updates
signal stock_changed(item_id: String, quantity: int)
signal thieves_caught_changed(total: int)


# Stock
@export var stock_path: String = "res://json/grocery_items.json"
@export var shelves: Array[Shelf] = []

var stock: Dictionary = {}
var max_amounts :Dictionary[String, int] = {}
# Prices
var prices: Dictionary[String, float] = {}
var store_wallet := Wallet.new()

# Thieves
var thieves_caught: int = 0


#Handleing the boss trust
signal boss_trust_change(trust: int)

@export var boss_trust : int = 75
@export var trust_change_innocent_killed: int = -15
@export var trust_change_thief_killed: int = 1
@export var trust_change_thief_escaped: int = -10







func _ready() -> void:
	if not FileAccess.file_exists(stock_path):
		push_error("Stock File Not Found " + stock_path)
		return

	var parsed: Variant = JSON.parse_string(
		FileAccess.get_file_as_string(stock_path)
	)

	if not parsed is Dictionary:
		push_error("Stock JSON Unable to be Parsed")
		return

	var groceries: Variant = parsed.get("groceries")

	if not groceries is Array:
		push_error("Need Groceries Array")
		return

	for grocery in groceries:
		if not grocery is Dictionary:
			continue

		var item_name: String = str(grocery.get("name", ""))
		var item_id: String = item_name.strip_edges().to_lower().replace(" ", "_")
		var quantity: int = int(grocery.get("quantity", 0))

		if item_id.is_empty() or quantity < 0:
			continue

		stock[item_id] = quantity
		max_amounts[item_id] = int(grocery.get("max_amount", 0))
		
		# Grab the prices and fill it out
		var raw_price: Variant = grocery.get("price_per_unit")
		if raw_price is float or raw_price is int:
			var price := float(raw_price)
			if is_finite(price) and price >= 0.0:
				prices[item_id] = price
				


func find_shelf(shelf_id: int) -> Shelf:
	for current_shelf in shelves:
		if is_instance_valid(current_shelf):
			if current_shelf.shelf_id == shelf_id:
				return current_shelf

	return null


func get_stock(item_id: String) -> int:
	return stock.get(item_id, 0)


# -1 Means no valid price
func get_price(item_id: String) -> float:
	return prices.get(item_id, -1.0)


# Backroom Stock Add via Item ID
func add_stock(item_id: String, amount: int = 1) -> bool:
	if item_id.is_empty() or amount <= 0:
		return false

	stock[item_id] = get_stock(item_id) + amount
	stock_changed.emit(item_id, stock[item_id])
	return true


# NPC or Player Take Item (Remove from Shelf)
func take_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or get_stock(item_id) < amount:
		return false

	stock[item_id] -= amount
	stock_changed.emit(item_id, stock[item_id])
	return true


# Player Put in Item
func player_restock(
	item_id: String,
	amount: int,
	shelf_id: int
) -> bool:
	if amount <= 0 or get_stock(item_id) < amount:
		return false

	var target_shelf: Shelf = find_shelf(shelf_id)
	if target_shelf == null:
		return false

	if not target_shelf.add_item(item_id, amount):
		return false

	stock[item_id] -= amount
	stock_changed.emit(item_id, stock[item_id])
	return true


func record_thief_caught() -> void:
	thieves_caught += 1
	thieves_caught_changed.emit(thieves_caught)


func record_theft(items: Dictionary[String, int]) -> void:
	var loss: float = 0.0

	for item_id in items:
		var price := get_price(item_id)
		if price < 0.0:
			push_warning("Theft: Missing price for " + item_id)
			continue

		loss += price * items[item_id]

	if loss > 0.0 and store_wallet._give_money(loss, true):
		print("Theft: $%.2f lost | Store cash: $%.2f" %
			[loss, store_wallet.check_balance()])

func get_max_amount(id: String) -> int:
	return max_amounts.get(id,0)


# ------------------------------------------
#boss trust functions
func trust_change(amount: int) -> void:
	boss_trust = clampi(boss_trust + amount,0,100)
	boss_trust_change.emit(boss_trust)
	
	if boss_trust <=  0 :
		ShiftMgr.lose_game("arrested")
	
func innocent_killed() -> void:
	trust_change(trust_change_innocent_killed)
	
func thief_stopped() -> void:
	trust_change(trust_change_thief_killed)

func thief_escaped() -> void:
	trust_change(trust_change_thief_escaped)
