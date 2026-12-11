# NPC Logic: Randomly generate a shopping list based on a budget and aisles 
class_name ShoppingList
extends RefCounted

var _remaining_items: Array[String] = []

# Given the aisles and amount of items, generate a list of items
# for the NPC to buy
func generate(
	aisles: Array[Aisle],
	store_manager: StoreManager,
	budget: float,
	max_items: int = 3
) -> void:
	_remaining_items.clear()

	if not is_instance_valid(store_manager) or max_items <= 0:
		return

	var candidates: Array[String] = []
	for aisle in aisles:
		if not is_instance_valid(aisle):
			continue

		for shelf in aisle.shelves:
			if not is_instance_valid(shelf):
				continue

			for item_id in shelf.shelf_items:
				if shelf.shelf_items[item_id] > 0 and not candidates.has(item_id):
					candidates.append(item_id)

	if candidates.is_empty():
		return

	candidates.shuffle()
	var target_count := randi_range(1, mini(max_items, candidates.size()))
	var remaining_cents := roundi(budget * 100.0)
	
	# Get items based on budget
	for item_id in candidates:
		var price := store_manager.get_price(item_id)
		if price < 0.0:
			continue

		var price_cents := roundi(price * 100.0)
		if price_cents > remaining_cents:
			continue

		_remaining_items.append(item_id)
		remaining_cents -= price_cents

		if _remaining_items.size() >= target_count:
			break


func find_match(shelf_items: Dictionary[String, int]) -> String:
	for item_id in _remaining_items:
		if shelf_items.get(item_id, 0) > 0:
			return item_id

	return ""


# Remove from vector
func mark_collected(item_id: String) -> void:
	_remaining_items.erase(item_id)


func is_complete() -> bool:
	return _remaining_items.is_empty()


func get_remaining_items() -> Array[String]:
	return _remaining_items.duplicate()
