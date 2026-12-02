class_name ShoppingList
extends RefCounted

var _remaining_items: Array[String] = []

# Given the aisles and amount of items, generate a list of items
# for the NPC to buy
func generate(aisles: Array[Aisle], max_items: int = 3) -> void:
	_remaining_items.clear()

	if max_items <= 0:
		return

	var candidates: Array[String] = []
	for aisle in aisles:
		if aisle == null:
			continue

		for shelf in aisle.shelves:
			if shelf == null:
				continue

			for item_id in shelf.shelf_items:
				if shelf.shelf_items[item_id] > 0 and not candidates.has(item_id):
					candidates.append(item_id)

	if candidates.is_empty():
		return

	candidates.shuffle()
	var count := randi_range(1, mini(max_items, candidates.size()))
	for index in range(count):
		_remaining_items.append(candidates[index])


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
