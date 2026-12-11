class_name PettyThief
extends Customer

enum ReturnToCheckout {
	NONE,
	WALKING_OUTSIDE,
	WALKING_TO_DOORWAY
}


# Assign Complacent in NPC Spawner
@export var is_complacent: bool = false
# var is_complacent: bool = randf() < 0.5

# Make Aggresive Behavior Animation in the Scene
@onready var aggressive_behavior: PettyAggressiveBehavior = $AggressiveBehavior
@export var escape_speed_multiplier: float = 1.75

# Stealing
var leaving_without_paying: bool = false
var return_to_checkout: ReturnToCheckout = ReturnToCheckout.NONE
var head_movement: SkeletonModifier3D
var was_moving := false

# Confrontation
var has_confronted: bool = false
var is_fighting: bool = false
var counted_as_caught: bool = false


func _init()  ->void:
	is_thief = true



func _ready() -> void:
	super._ready()

	var skeleton = model_holder.find_child("Skeleton3D", true, false)

	if skeleton == null:
		print("Skeleton not found")
		return

	head_movement = SkeletonModifier3D.new()
	head_movement.set_script(preload("res://scripts/characters/npcs/head_movement.gd"))
	head_movement.name = "HeadMovement"

	skeleton.add_child(head_movement)

	print("Head movement added: ", head_movement)

func _physics_process(delta: float) -> void:
	if leaving_for_closing or fleeing_from_gunfire or not is_fighting:
		var previous_state = state

		super._physics_process(delta)

		if previous_state != State.BROWSING and state == State.BROWSING:
			if is_instance_valid(head_movement):
				head_movement.look_around()
				print("Thief looking around")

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


func can_confront_theft() -> bool:
	return (
		leaving_without_paying
		and heading_to_parked_car
		and not has_confronted
		and not is_fighting
	)


func confront() -> void:
	if ShiftMgr.is_closing and can_be_asked_to_leave():
		super.confront()
		return

	if can_confront_theft():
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
	var player := get_tree().get_first_node_in_group("player")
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

	var dialog_option = dialogues.pick_random()
	original_camera_transform = player.view_camera.transform
	dialogue_ctx = CutsceneContext.new()
	dialogue_ctx.player = player
	dialogue_ctx.camera = player.view_camera
	dialogue_ctx.cutscene_ui = get_tree().root.find_child("CutsceneUI", true, false)

	print("Cutscene UI: ", dialogue_ctx.cutscene_ui)

	if dialogue_ctx.cutscene_ui == null:
		push_warning("Could not find CutsceneUI")
		state = state_before_confrontation
		return

	dialogue_ctx.camera_shots = {
		"DialogueShot": dialogue_shot
	}

	player.controls_enabled = false
	state = State.CONFRONTED
	velocity = Vector3.ZERO
	player.hide_for_confrontation()

	MoveCameraCommand.new("DialogueShot").execute(dialogue_ctx)
	await play_confrontation_dialogue(dialog_option)

	state = State.CONFRONTED
	player.view_camera.transform = original_camera_transform
	player.restore_after_confrontation()
	player.controls_enabled = true

	leaving_without_paying = false
	movement_speed_multiplier = 1.0
	
	record_caught_once()
	
	legal_kill = false
	return_to_checkout = ReturnToCheckout.WALKING_OUTSIDE
	go_to(exit_position.global_position, State.WALKING_TO_CHECKOUT)


func on_destination_reached() -> void:
	if state != State.WALKING_TO_CHECKOUT or return_to_checkout == ReturnToCheckout.NONE:
		super.on_destination_reached()
		return

	if return_to_checkout == ReturnToCheckout.WALKING_OUTSIDE \
			and is_instance_valid(exit_approach):
		return_to_checkout = ReturnToCheckout.WALKING_TO_DOORWAY
		go_to(exit_approach.global_position, State.WALKING_TO_CHECKOUT)
		return

	return_to_checkout = ReturnToCheckout.NONE
	super.finish_shopping()


# Tries to fight you
# Once at THRESHOLD health
# go back in line
# OR make a run and then the player has to kill them
# for them to drop the item and money
func aggresive_thief() -> void:
	var player := get_tree().get_first_node_in_group("player")
	var dialogues: Array[String] = [
		"These hotfries are mine!!",
		"You're gonna make me pay?",
		"Should've minded your own business.",
		"Come and take them.",
		"I ain't paying for anything.",
		"Minimum wage ain't worth this, buddy.",
		"You're not getting paid enough for this."
	]

	var dialog_option = dialogues.pick_random()
	original_camera_transform = player.view_camera.transform
	dialogue_ctx = CutsceneContext.new()
	dialogue_ctx.player = player
	dialogue_ctx.camera = player.view_camera
	dialogue_ctx.cutscene_ui = get_tree().root.find_child("CutsceneUI", true, false)

	print("Cutscene UI: ", dialogue_ctx.cutscene_ui)

	if dialogue_ctx.cutscene_ui == null:
		push_warning("Could not find CutsceneUI")
		state = state_before_confrontation
		return

	dialogue_ctx.camera_shots = {
		"DialogueShot": dialogue_shot
	}

	player.controls_enabled = false
	player.hide_for_confrontation()

	MoveCameraCommand.new("DialogueShot").execute(dialogue_ctx)
	await play_confrontation_dialogue(dialog_option)

	state = state_before_confrontation
	player.view_camera.transform = original_camera_transform
	player.restore_after_confrontation()
	player.controls_enabled = true

	if not is_instance_valid(aggressive_behavior.animation_player):
		aggressive_behavior.animation_player = locomotion_player

	is_fighting = true
	await aggressive_behavior.fight_sequence()
	is_fighting = false
	
	if leaving_for_closing or fleeing_from_gunfire:
		return

	if resources.is_dead or is_queued_for_deletion():
		return

	if (
		not aggressive_behavior.chase_timed_out
		and aggressive_behavior.reached_low_health()
		and not aggressive_behavior.will_run
	):
		await complacent_thief()
		return

	legal_kill = true
	run_towards_car()


func react_to_player_shot(shooter: CharacterBody3D) -> void:
	var resume_car_escape := (
		is_fighting
		and heading_to_parked_car
		and not leaving_for_closing
		and not fleeing_from_gunfire
	)

	super.react_to_player_shot(shooter)

	if resume_car_escape:
		heading_to_parked_car = true
		run_towards_car()


func run_towards_car() -> void:
	movement_speed_multiplier = maxf(movement_speed_multiplier, escape_speed_multiplier)

	if heading_to_parked_car and is_instance_valid(parked_car_marker):
		go_to(parked_car_marker.global_position, State.LEAVING)
		return

	heading_to_parked_car = false
	leave_through_exit()


func leave_through_exit() -> void:
	movement_speed_multiplier = escape_speed_multiplier

	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)


func record_caught_once() -> void:
	if counted_as_caught or not is_instance_valid(store_manager):
		return

	counted_as_caught = true
	store_manager.record_thief_caught()


func drop_loot_and_despawn() -> void:
	if legal_kill:
		print("Legal kill: ", customer_name)
	else:
		print("Illegal kill: ", customer_name)

	record_caught_once()
	super.drop_loot_and_despawn()
