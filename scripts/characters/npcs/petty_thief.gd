class_name PettyThief
extends Customer

@export var is_complacent: bool = false
var leaving_without_paying: bool = false
var has_confronted: bool = false


func finish_shopping() -> void:
	# Need to empty out when buying
	leaving_without_paying = resources.inventory.has_unpaid_items()
	leave_through_exit()


# Pick up means take the customer
func can_pickup() -> bool:
	return leaving_without_paying and not has_confronted and super.can_pickup()


func confront() -> void:
	if can_pickup():
		super.confront()


# Confrontation Options
func confrontation() -> void:
	if has_confronted or not resources.inventory.has_unpaid_items():
		await super.confrontation()
		return

	has_confronted = true
	if is_complacent:
		await show_dialogue("Customer", "Alright, choom. I'll go back and pay.")
		complacent_thief()
		return

	# Play dialogue option
	await aggresive_thief()
	leave_through_exit()


# Dialogue Options THIEF CACTIONS ADD LATER
func complacent_thief() -> void:
	leaving_without_paying = false
	super.finish_shopping()

# Tries to fight you
# Once at THRESHOLD health
# go back in line
# OR make a run and then the player has to kill them
# for them to drop the item and money
func aggresive_thief() -> void:
	await show_dialogue("Customer", "These hotfries are mine!!")


func leave_through_exit() -> void:
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)
