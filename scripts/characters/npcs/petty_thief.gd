class_name PettyThief
extends Customer

# Assign Complacent in NPC Spawner
@export var is_complacent: bool = false
# var is_complacent: bool = randf() < 0.5

# Make Aggresive Behavior Animation in the Scene
@onready var aggressive_behavior: PettyAggressiveBehavior = $AggressiveBehavior

var leaving_without_paying: bool = false
var has_confronted: bool = false
var is_fighting: bool = false

func finish_shopping() -> void:
	# Need to empty out when buying
	leaving_without_paying = resources.inventory.has_unpaid_items()
	leave_through_exit()


# Pick up means take the customer
func can_pickup() -> bool:
	return leaving_without_paying and not has_confronted and super.can_pickup()


func confront() -> void:
	super.confront()


func confrontation() -> void:
	if has_confronted or not leaving_without_paying:
		await super.confrontation()
		return

	has_confronted = true

	if is_complacent:
		await complacent_thief()
	else:
		await aggresive_thief()

# Dialogue Options THIEF CACTIONS ADD LATER
func complacent_thief() -> void:
	var dialogues: Array[String] = [
		"Alright, choom. I'll go back and pay.",
		"Fine. Whatever.",
		"Man, I almost made it.",
		"Alright, you got me.",
		"It was worth a shot.",
		"Relax, I'm going back inside.",
		"Can't a man get some free hot fries?",
		"In this economy? Really?"
	]

	await show_dialogue(customer_name, dialogues.pick_random())

	leaving_without_paying = false
	super.finish_shopping()

# Tries to fight you
# Once at THRESHOLD health
# go back in line
# OR make a run and then the player has to kill them
# for them to drop the item and money
func aggresive_thief() -> void:
	var dialogues: Array[String] = [
		"These hotfries are mine!!",
		"You're gonna make me pay?",
		"Should've minded your own business.",
		"Come and take them.",
		"I ain't paying for anything.",
		"Minimum wage ain't worth this, buddy.",
		"You're not getting paid enough for this."
	]

	await show_dialogue(customer_name, dialogues.pick_random())

	is_fighting = true
	#await aggressive_behavior.play_attack()


func leave_through_exit() -> void:
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)
