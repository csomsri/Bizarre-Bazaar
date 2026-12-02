class_name BrowseCommand
extends Resource

@export var minimum_seconds: float = 0.8
@export var maximum_seconds: float = 2.0


func execute() -> float:
	var minimum := maxf(0.0, minimum_seconds)
	var maximum := maxf(minimum, maximum_seconds)
	return randf_range(minimum, maximum)

# Find the item in the aisle and shelf
func wants_to_browse(aisle: Aisle, shopping_list: ShoppingList) -> bool:
	if aisle == null:
		return false

	for shelf in aisle.shelves:
		if (shelf != null and 
			shopping_list.find_match(shelf.shelf_items) != ""):
			return true

	return false

# Find the shelf in shopping list
func find_wanted_shelf(aisle: Aisle, shopping_list: ShoppingList) -> Shelf:
	for shelf in aisle.shelves:
		if shelf != null and shopping_list.find_match(shelf.shelf_items) != "":
			return shelf

	return null
