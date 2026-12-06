class_name PettyThief
extends Customer

@export var is_complacent: bool = false
var leaving_without_paying: bool = false
var has_confronted: bool = false


func finish_shopping() -> void:
	# Need to empty out when buying
	leaving_without_paying = not resources.inventory.items.is_empty()
	leave_through_exit()


# Pick up means take the customer
func can_pickup() -> bool:
	return leaving_without_paying and not has_confronted


func confront() -> void:
	if can_pickup():
		super.confront()


func confrontation() -> void:
	if is_complacent:
		complacent_thief()
		return_unpaid_items()
	else:
		aggresive_thief()
	
	leave_through_exit()
	

# Dialogue Options
func complacent_thief() -> void:
	print("Chill Choom, it's only a KitKat")
	# DIALOGUE BOX:
	return
	
	
func aggresive_thief() -> void:
	print("These hot fries mean everything to me!!")
	return


# Return Unpaid Items
func return_unpaid_items() -> void:
	if not is_instance_valid(store_manager):
		push_warning("PettyThief: Instantiate store manager in order to return.")
		return

	var inventory := resources.inventory
	for item_id in inventory.items.keys():
		var quantity: int = inventory.items[item_id]
		if not inventory.remove_item(item_id, quantity):
			continue
		
		# Instantly return back to stock, should we do player?
		if store_manager.add_stock(item_id, quantity):
			print(name, " returned ", quantity, " x ", item_id)
		else:
			inventory.add_item(item_id, quantity)

	leaving_without_paying = not inventory.items.is_empty()
	

func leave_through_exit() -> void:
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)
