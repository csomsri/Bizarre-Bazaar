# NPC Logic:
# This file handles the browing logic of customers. 
 
class_name BrowseCommand
extends Resource

@export var minimum_seconds: float = 0.8
@export var maximum_seconds: float = 2.0


func execute() -> float:
	var minimum := maxf(0.0, minimum_seconds)
	var maximum := maxf(minimum, maximum_seconds)
	var duration := randf_range(minimum, maximum)
	
	# Random duration of when staying
	if randf() < 0.25:
		duration += randf_range(1.0, 2.5)

	return duration


# Find the item in the aisle and shelf
func wants_to_browse(aisle: Aisle, shopping_list: ShoppingList) -> bool:
	if aisle == null:
		return false
	
	# For each shelves available the in the list of aisles,
	# Find the item from the shopping list
	for shelf in aisle.shelves:
		if (shelf != null and 
			shopping_list.find_match(shelf.shelf_items) != ""):
			return true

	return false


# Find the shelf in shopping list
func find_wanted_shelf(
	aisle: Aisle,
	shopping_list: ShoppingList,
	attempted_shelves: Array[Shelf] = []
) -> Shelf:
	if not is_instance_valid(aisle):
		return null
	
	# Through shopping_list find item_id
	for item_id in shopping_list.get_remaining_items():
		for shelf in aisle.shelves:
			if not is_instance_valid(shelf) or attempted_shelves.has(shelf):
				continue

			if shelf.shelf_items.get(item_id, 0) > 0:
				return shelf

	return null


# Once finding the item, collect it
func collect_wanted_item(
	shelf: Shelf,
	shopping_list: ShoppingList,
	inventory: Inventory
) -> String:
	if not is_instance_valid(shelf) or not is_instance_valid(inventory):
		return ""

	var item_id := shopping_list.find_match(shelf.shelf_items)
	if item_id.is_empty() or not shelf.take_item(item_id, 1):
		return ""
	
	# If the item is not already in inventory
	if not inventory.add_item(item_id, 1):
		shelf.add_item(item_id, 1)
		push_warning("Browse: Customer inventory rejected " + item_id + ". Returned to shelf.")
		return ""
	
	# Mark as collect
	shopping_list.mark_collected(item_id)
	return item_id
	

# This function takes a customer and plays the reach animation
# to show that they are 
func collect_with_reach(customer) -> void:
	var animation_player: AnimationPlayer = customer.locomotion_player
	if customer.use_walk_wobble or not is_instance_valid(animation_player):
		customer._collect_wanted_item()
		return

	var clip: StringName = &"Interact"
	if not animation_player.has_animation(clip):
		customer._collect_wanted_item()
		return

	var reach := animation_player.get_animation(clip)
	if reach.loop_mode != Animation.LOOP_NONE:
		customer._collect_wanted_item()
		return

	var pickup_time := reach.length * 0.55
	var picked_up := false

	customer.shelf_reach_playing = true
	animation_player.play(clip, 0.1)

	while customer.state == CustomerStates.State.BROWSING and not customer.is_queued_for_deletion():
		if animation_player.current_animation != clip or not animation_player.is_playing():
			break

		if not picked_up and animation_player.current_animation_position >= pickup_time:
			customer._collect_wanted_item()
			picked_up = true

		await customer.get_tree().physics_frame

	if not picked_up and customer.state == CustomerStates.State.BROWSING \
			and not customer.is_queued_for_deletion():
		customer._collect_wanted_item()

	customer.shelf_reach_playing = false
