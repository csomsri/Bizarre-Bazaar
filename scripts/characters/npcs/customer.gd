class_name Customer
extends CharacterBody3D

var customer_names: Array[String] = [
	"Arthur Morgan",
	"Bob Baboy",
	"Emily Winters",
	"Walter White",
	"Freddy Harar",
	"Susan Miller",
	"Greg Normalman",
	"Barry Flashmann",
	"Kanna Beans",
	"Bean San Toast",
	"David Martinez",
	"Margaret Ta",
	"Peter Pancakes",
	"George Ordinary",
	"Frank Nobody",
	"Todd Mahkar",
	"Ronald Burger",
	"Jerry Milkman",
	"Eugene Butterscotch",
	"Steve Stevenson",
	"Sir Loin",
	"Al B. Back",
	"Bill O'Rights",
	"Hugh Mann",
	"Anita Discount",
	"Chick N. Joe Key",
	"Unpaid Intern"
]

# for dialogue
var customer_name: String
var original_camera_transform: Transform3D
var dialogue_ctx: CutsceneContext
@onready var dialogue_shot: Marker3D = %CustomerConfrontMarker
var player: CharacterBody3D
@onready var customer_confr_area: Area3D = $Confront_Zone

# State defined
const State = CustomerStates.State
var leaving_for_closing: bool = false

# Scaring
@export var gunfire_escape_speed_multiplier: float = 1.75
var fleeing_from_gunfire: bool = false

# Routing
@export var route: AisleRoute
@export var checkout_position: Marker3D
@export var exit_position: Marker3D

# Attributes
@export var movement_speed: float = 3.0
@export var turn_speed: float = 10.0
@export var run_animation_threshold: float = 4.0

var movement_speed_multiplier: float = 1.0
var locomotion_player: AnimationPlayer

# Routing Decisions
var arrival_pause: float = 0.0

# Orientation
@export var walk_wobble_degrees: float = 5.0
@export var walk_wobble_cycles_per_meter: float = 0.8
var use_walk_wobble: bool = false

# Identity
@export_enum("Outstanding_Citizen", "Thief", "Criminal")
var identity: String = "Outstanding_Citizen"
@export_group("Character Models")
@export var npc_models: Array[PackedScene] = []
var is_thief := false
var engaged := false


@onready var model_holder: Node3D = get_node_or_null("ModelHolder")

var current_model: Node3D

# Instantiate
@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var resources: ResourceManager = $ResourceManager
@onready var orientation := CharacterOrientation.new(self, $ModelHolder)

# State machine
var state: CustomerStates.State = State.WAITING
var state_before_confrontation: CustomerStates.State = State.WAITING
var state_machine := CustomerStateMachine.new()

# Cmmands
var route_progress := CustomerRoute.new()
var browse_command := BrowseCommand.new()
var checkout_command := CheckoutCommand.new()

# Shpping
var shopping_list := ShoppingList.new()
var store_manager: StoreManager

# Exting
@export var checkout_patience_seconds: float = 20.0
var checkout_wait_elapsed: float = 0.0
var checkout_line: CheckoutLine
var checkout_slot: int = -1
var exit_approach: Marker3D
var store_interior: Area3D
var parked_car_marker: Marker3D
var heading_to_parked_car: bool = false
signal reached_exit

# Browinsg
var target_shelf: Shelf
var skipped_shelves: Array[Shelf] = []
var wait_remaining: float = 0.0
var shelf_reach_playing: bool = false

# Confrontation
var dialogue_in_progress: bool = false

# Stuck in case
@export var shelf_stuck_timeout: float = 3.0
@export var stuck_timeout: float = 30.0
var stuck_elapsed: float = 0.0
var last_position: Vector3

# Death and Loot
var loot_scene: PackedScene
var wallet_loot_scene: PackedScene
var legal_kill: bool = false


func _ready() -> void:
	randomize_model()
	if is_instance_valid(model_holder):
		locomotion_player = model_holder.find_child("AnimationPlayer", true, false) as AnimationPlayer

	customer_name = customer_names.pick_random()
	if route == null or route.waypoints.is_empty():
		_stop_with_error("Customer: Customer needs route waypoints.")
		return

	if checkout_position == null or exit_position == null:
		_stop_with_error("Customer: Customer needs checkout and exit markers.")
		return

	await get_tree().physics_frame
	await get_tree().physics_frame

	# Pause the NPC to make it look like they locking the door
	if arrival_pause > 0.0:
		await get_tree().create_timer(arrival_pause).timeout
		if is_queued_for_deletion():
			return

	add_to_group("store_customers")

	if leaving_for_closing or is_queued_for_deletion():
		return

	print(name, " budget: $%.2f" % resources.wallet.check_balance())
	shopping_list.generate(
		route.aisles,
		store_manager,
		resources.wallet.check_balance()
	)
	print(name, " wants: ", shopping_list.get_remaining_items())
	_start_store_visit()


func _physics_process(delta: float) -> void:
	if dialogue_in_progress:
		return

	velocity = Vector3.ZERO
	_update_checkout_patience(delta)
	state_machine.tick(self, delta)
	

	# Don't process
	if is_queued_for_deletion():
		return

	move_and_slide()
	_update_locomotion_animation()
	check_if_stuck(delta)
	_update_orientation(delta)


# Update navigation
func go_to(destination: Vector3, next_state: CustomerStates.State) -> void:
	navigation.target_position = destination
	state = next_state
	stuck_elapsed = 0.0
	last_position = global_position


func update_movement() -> void:
	if state == State.LEAVING:
		var offset := navigation.target_position - global_position
		offset.y = 0.0
		if offset.length() <= 0.4:
			on_destination_reached()
			return

	var next_position := navigation.get_next_path_position()
	if navigation.is_navigation_finished():
		if state == State.CONFRONTED:
			return

		if navigation.is_target_reached():
			on_destination_reached()
		elif is_walking_to_shop():
			_recover_shopping_path()
		else:
			_stop_with_error(
				"Customer: Could not reach position %s." % navigation.target_position
			)
		return

	var direction := next_position - global_position
	direction.y = 0.0
	velocity = direction.normalized() * movement_speed * movement_speed_multiplier


func on_destination_reached() -> void:
	state_machine.on_destination_reached(self)


func _start_store_visit() -> void:
	go_to(exit_position.global_position, State.WALKING_TO_ENTRANCE)


func _walk_through_entrance() -> void:
	if not is_instance_valid(exit_approach):
		_go_to_next_shelf()
		return

	go_to(exit_approach.global_position, State.WALKING_INTO_STORE)


func _go_to_waypoint() -> void:
	var marker := route_progress.get_waypoint(route)
	if not is_instance_valid(marker):
		_stop_with_error("Customer: Waypoint missing at index %d." % route_progress.waypoint_index)
		return

	go_to(marker.global_position, State.FOLLOWING_ROUTE)


func _follow_route() -> void:
	update_movement()


func _go_to_next_shelf() -> void:
	target_shelf = null
	var next_position := Vector3.ZERO
	var best_distance := INF

	for aisle in route.aisles:
		if not is_instance_valid(aisle):
			continue
		if not is_instance_valid(aisle.start_marker) or not is_instance_valid(aisle.end_marker):
			continue

		var shelf := browse_command.find_wanted_shelf(aisle, shopping_list, skipped_shelves)
		if not is_instance_valid(shelf):
			continue

		var browse_position := aisle.get_browse_position(shelf)
		var distance := global_position.distance_squared_to(browse_position)
		if distance < best_distance:
			best_distance = distance
			target_shelf = shelf
			next_position = browse_position

	if is_instance_valid(target_shelf):
		go_to(next_position, State.WALKING_TO_SHELF)
	else:
		finish_shopping()


func _finish_browse_stop() -> void:
	if shelf_reach_playing:
		return

	var items_before := shopping_list.get_remaining_items().size()
	await browse_command.collect_with_reach(self)

	if state != State.BROWSING or is_queued_for_deletion():
		return

	if shopping_list.get_remaining_items().size() == items_before:
		_skip_target_shelf()
	else:
		_go_to_next_shelf()


func _skip_target_shelf() -> void:
	if is_instance_valid(target_shelf):
		skipped_shelves.append(target_shelf)

	_go_to_next_shelf()


func _collect_wanted_item() -> void:
	var item_id := browse_command.collect_wanted_item(
		target_shelf, shopping_list, resources.inventory
	)
	if item_id.is_empty():
		return

	var stock_after: int = target_shelf.shelf_items.get(item_id, 0)
	print(
		name, " picked up ", item_id, " from ", target_shelf.get_path(),
		" == shelf stock: ", stock_after + 1, " -> ", stock_after
	)


func is_walking_to_shop() -> bool:
	return (
		state == State.WALKING_TO_ENTRANCE
		or state == State.WALKING_INTO_STORE
		or state == State.WALKING_TO_SHELF
		or state == State.FOLLOWING_ROUTE
	)

func check_if_stuck(delta: float) -> void:
	if not is_walking_to_shop():
		stuck_elapsed = 0.0
		return

	var progress := global_position - last_position
	progress.y = 0.0

	if progress.length_squared() >= 0.04:
		last_position = global_position
		stuck_elapsed = 0.0
		return

	stuck_elapsed += delta
	var timeout := shelf_stuck_timeout if state == State.WALKING_TO_SHELF else stuck_timeout
	if stuck_elapsed >= timeout:
		_recover_shopping_path()


func _recover_shopping_path() -> void:
	match state:
		State.WALKING_TO_SHELF:
			_skip_target_shelf()

		State.FOLLOWING_ROUTE:
			on_destination_reached()

		State.WALKING_TO_ENTRANCE, State.WALKING_INTO_STORE:
			push_warning("Customer: Could not reach the store entrance.")
			queue_free()


# Once done with shopping
func finish_shopping() -> void:
	checkout_command.start_checkout(self)


func is_ready_for_checkout() -> bool:
	return checkout_command.is_ready(self)


func pay_for_checkout() -> bool:
	return checkout_command.pay(self)


func complete_checkout() -> void:
	checkout_command.complete(self)


func finish_exit() -> void:
	if is_queued_for_deletion():
		return

	if is_instance_valid(store_manager) and resources.inventory.has_unpaid_items():
		store_manager.record_theft(resources.inventory.items)
		report_exit()
	
	print("Customer reached exit: ", name)
	reached_exit.emit()
	queue_free()


# Confrontation, override based on class
func confront() -> void:
	player = get_tree().get_first_node_in_group("player")
	if not is_instance_valid(player) or not player.controls_enabled:
		return
	if state == State.CONFRONTED or resources.is_dead or is_queued_for_deletion():
		return

	engaged = true
	if ShiftMgr.is_closing and can_be_asked_to_leave():
		ask_to_leave()
		return

	state_before_confrontation = state
	state = State.CONFRONTED
	velocity = Vector3.ZERO
	confrontation()


func can_be_asked_to_leave() -> bool:
	if leaving_for_closing:
		return false

	return state == State.WAITING or state == State.BROWSING or is_walking_to_shop()


func ask_to_leave() -> void:
	leave_for_closing_cutscene()


# Confronts the customer
func can_pickup() -> bool:
	return state != State.CONFRONTED and not is_queued_for_deletion()


func confrontation() -> void:
	var customer_dialogues: Array[String] = [
		"Is there a problem?",
		"Can I help you?",
		"You come here often?",
		"Do you work here?",
		"I haven't done anything wrong.",
		"Is this about the expired coupon?",
		"Ya'll heard about the Hamburgler?",
		"I would like to speak to your manager.",
		"Is staring at customers part of your job?",
		"I have places to be.",
		"This is why I usually shop online.",
		"It wasn't me who parked sideways, trust me please",
		"Can we make this quick?",
		"You met me at a very chinese time in my life.",
		"I literally just got here."
	]
	var dialog_option = customer_dialogues.pick_random()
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


# Dialogue option once confronted
func show_dialogue(speaker: String, text: String) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if not is_instance_valid(player):
		return

	# Maybe need to fix
	var hud := player.get_node_or_null("../GameplayHUD") as GameplayHUD
	if is_instance_valid(hud):
		dialogue_in_progress = true
		velocity = Vector3.ZERO
		await hud.show_customer_dialogue(speaker, text)
		dialogue_in_progress = false


func react_to_player_shot(_shooter: CharacterBody3D) -> void:
	if leaving_for_closing or fleeing_from_gunfire:
		return

	fleeing_from_gunfire = true
	movement_speed_multiplier = maxf(
		movement_speed_multiplier,
		gunfire_escape_speed_multiplier
	)
	leave_checkout_line()

	var is_outside := (
		is_instance_valid(store_interior)
		and not store_interior.overlaps_body(self)
	)

	if is_outside:
		heading_to_parked_car = is_instance_valid(parked_car_marker)
		if heading_to_parked_car:
			go_to(parked_car_marker.global_position, State.LEAVING)
		else:
			go_to(exit_position.global_position, State.LEAVING)
		return

	if state == State.WALKING_TO_EXIT or state == State.LEAVING:
		return

	heading_to_parked_car = false
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)

func leave_checkout_line() -> void:
	if is_instance_valid(checkout_line):
		checkout_line.remove_customer(self)
	checkout_slot = -1


func take_damage(damage: float) -> void:
	engaged = true
	if resources.is_dead or damage <= 0.0:
		return

	resources._take_damage(ceili(damage))
	if resources.is_dead:
		report_death()
		drop_loot_and_despawn()


func drop_loot_and_despawn() -> void:
	var basket := resources.inventory.items
	if not basket.is_empty():
		var groceries := _spawn_loot(loot_scene, Vector3(-0.65, 0.2, 0.0))
		if groceries != null:
			groceries.items = basket.duplicate()

	if resources.wallet.check_balance() > 0.0:
		var wallet_drop := _spawn_loot(wallet_loot_scene, Vector3(0.65, 0.2, 0.0))
		if wallet_drop != null:
			wallet_drop.money = resources.wallet.give_all_balance()

	queue_free()


func _count_as_thief() -> bool:
	return is_thief or legal_kill or identity == "Thief" or get("counted_as_caught") == true
#boost trust if thief else decrease
func report_death() -> void:
	tree_exiting.connect(_apply_death_trust, CONNECT_ONE_SHOT)
	

func _apply_death_trust() -> void:
	if not is_instance_valid(store_manager):
		return

	if _count_as_thief():
		store_manager.thief_stopped()
	else:
		store_manager.innocent_killed()
		
		
func report_exit() -> void:
	if is_instance_valid(store_manager) and _count_as_thief() and not engaged:
		store_manager.thief_escaped()


# On Deat, spawn loot
func _spawn_loot(scene: PackedScene, offset: Vector3) -> CustomerLoot:
	var container := get_parent() as Node3D
	if scene == null or container == null:
		push_warning("Customer: Missing loot scene or customer container.")
		return null

	var instance := scene.instantiate()
	var loot := instance as CustomerLoot
	if loot == null:
		instance.free()
		push_warning("Customer: Loot scene root needs customer_loot.gd.")
		return null

	loot.position = container.to_local(global_position + offset)
	container.call_deferred("add_child", loot)
	return loot


func _stop_with_error(message: String) -> void:
	push_warning(message)
	velocity = Vector3.ZERO
	state = State.WAITING


func _update_locomotion_animation() -> void:
	if shelf_reach_playing or not is_instance_valid(locomotion_player):
		return

	var travel := get_real_velocity()
	travel.y = 0.0
	var speed := travel.length()

	var clip: StringName = &"Idle"
	if speed >= run_animation_threshold:
		clip = &"Run"
	elif speed > 0.1:
		clip = &"Walk"

	if not locomotion_player.has_animation(clip):
		return

	if locomotion_player.current_animation != clip or not locomotion_player.is_playing():
		locomotion_player.play(clip, 0.12)


func _update_orientation(delta: float) -> void:
	var travel := get_real_velocity()
	var facing := travel

	if state == State.BROWSING and is_instance_valid(target_shelf):
		facing = target_shelf.get_shelf_position() - global_position
	elif state == State.WAITING_IN_CHECKOUT_LINE or state == State.CHECKING_OUT:
		facing = -checkout_position.global_transform.basis.z

	orientation.turn_toward(facing, turn_speed, delta)

	if use_walk_wobble:
		orientation.update_walk_wobble(
			travel, walk_wobble_degrees, walk_wobble_cycles_per_meter, delta
		)



func play_confrontation_dialogue(dialog_option: String) -> void:
	dialogue_in_progress = true
	velocity = Vector3.ZERO

	await DialogueCommand.new(customer_name, dialog_option).execute(dialogue_ctx)

	dialogue_in_progress = false


func randomize_model() -> void:
	if model_holder == null or npc_models.is_empty():
		return

	var selected_model: PackedScene = npc_models.pick_random()
	if selected_model == null:
		return

	var model_file := selected_model.resource_path.get_file().to_lower()
	use_walk_wobble = model_file.begins_with("snowman_")

	for child in model_holder.get_children():
		model_holder.remove_child(child)
		child.queue_free()

	current_model = selected_model.instantiate() as Node3D
	model_holder.add_child(current_model)


# 
func _update_checkout_patience(delta: float) -> void:
	var waiting_in_line := checkout_slot >= 0 and (
		state == State.WALKING_TO_CHECKOUT
		or state == State.WAITING_IN_CHECKOUT_LINE
		or state == State.CHECKING_OUT
	)

	if not waiting_in_line:
		checkout_wait_elapsed = 0.0
		return

	checkout_wait_elapsed += delta
	if checkout_wait_elapsed < checkout_patience_seconds:
		return

	leave_checkout_line()

	var inventory := resources.inventory
	if is_instance_valid(store_manager) and inventory.has_unpaid_items():
		for item_id in inventory.items.keys():
			var quantity: int = inventory.items[item_id]
			if store_manager.add_stock(item_id, quantity):
				inventory.remove_item(item_id, quantity)

	heading_to_parked_car = false
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)


func leave_for_closing_cutscene() -> void:
	if resources.is_dead or is_queued_for_deletion():
		return

	leaving_for_closing = true

	if is_instance_valid(checkout_line):
		checkout_line.remove_customer(self)
	checkout_slot = -1

	if state == State.WALKING_TO_EXIT or state == State.LEAVING:
		return

	heading_to_parked_car = false
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)
