class_name PettyThief
extends Customer

# Assign Complacent in NPC Spawner
@export var is_complacent: bool = false
# var is_complacent: bool = randf() < 0.5

# Make Aggresive Behavior Animation in the Scene
@onready var aggressive_behavior: PettyAggressiveBehavior = $AggressiveBehavior
@export var escape_speed_multiplier: float = 1.75

var leaving_without_paying: bool = false
var has_confronted: bool = false
var is_fighting: bool = false


func _physics_process(delta: float) -> void:
	if not is_fighting:
		super._physics_process(delta)
		return

	if resources.is_dead or is_queued_for_deletion():
		return

	velocity = Vector3.ZERO
	aggressive_behavior.update_chase()
	move_and_slide()

	if aggressive_behavior.chasing:
		_update_locomotion_animation()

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
	movement_speed_multiplier = 1.0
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

	if not is_instance_valid(aggressive_behavior.animation_player):
		aggressive_behavior.animation_player = locomotion_player

	is_fighting = true
	await aggressive_behavior.fight_sequence()
	is_fighting = false

	if resources.is_dead or is_queued_for_deletion():
		return

	if aggressive_behavior.chase_timed_out:
		run_towards_car()
	elif aggressive_behavior.reached_low_health() and not aggressive_behavior.will_run:
		await complacent_thief()
	else:
		leave_through_exit()


func run_towards_car() -> void:
	if not is_instance_valid(parked_car_marker):
		leave_through_exit()
		return

	var car_position := parked_car_marker.global_position
	parked_car_marker = null
	movement_speed_multiplier = escape_speed_multiplier
	go_to(car_position, State.LEAVING)


func leave_through_exit() -> void:
	movement_speed_multiplier = escape_speed_multiplier

	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)
