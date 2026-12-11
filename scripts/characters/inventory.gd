# Filename: inventory.gd
# Inventory: Handles all the items the player may have
# inventory.gd
class_name Inventory
extends Node

# Signals needed to update inventory
signal inventory_changed
signal selection_changed

# Toolbar 
const MAX_SLOTS: int = 5
const MAX_STACK_SIZE: int = 15

# Store item quantities
var items: Dictionary[String, int] = {}

# Each slot stores one item id or empty string
var slots: Array[String] = ["", "", "", "", ""]

# Currently selected grocery slot (slot 1)
var selected_slot: int = 0

# Shopping Cart
var basket_paid: bool = false

# Loot
const RECOVERED_WALLET_ID: String = "stolen_wallet"

# Add item logic by ID and Quantity
func add_item(item_id: String, quantity: int = 1) -> bool:
	if item_id.is_empty() or quantity <= 0:
		return false
	
	# Checking if item has slot
	if items.has(item_id):
		if items[item_id] + quantity > MAX_STACK_SIZE:
			return false
		items[item_id] += quantity
	else:
		# Find empty slot for new item
		if quantity > MAX_STACK_SIZE:
			return false
		
		var empty_slot := -1
		
		for i in range(MAX_SLOTS):
			if slots[i].is_empty():
				empty_slot = i
				break
		
		if empty_slot == -1:
			return false
		
		slots[empty_slot] = item_id
		items[item_id] = quantity
	
	inventory_changed.emit()
	return true


# Remove item via item ID and quantity
func remove_item(item_id: String, quantity: int = 1) -> bool:
	if item_id.is_empty() or quantity <=0:
		return false
	
	if items.get(item_id, 0) < quantity:
		return false
	
	items[item_id] -= quantity
	
	# Remove from slot when stack reaches 0
	if items[item_id] == 0:
		items.erase(item_id)
		
		for i in range(MAX_SLOTS):
			if slots[i] == item_id:
				slots[i] = ""
				break
	
	inventory_changed.emit()
	return true


# Select slot via index and send a signal
func select_slot(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= MAX_SLOTS:
		return
	
	selected_slot = slot_index
	selection_changed.emit()


# Selected item from the toolbar
func get_selected_item_id() -> String:
	return slots[selected_slot]


# If NPC has items that they have not paid
func has_unpaid_items() -> bool:
	return not basket_paid and not items.is_empty()


# All slots are empty
func is_empty() ->bool:
	return true if slots ==["", "", "", "", ""] else false
