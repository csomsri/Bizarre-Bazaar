class_name Customer
extends CharacterBody3D

# State defined
const State = CustomerStates.State

# Routing
@export var route: AisleRoute
@export var checkout_position: Marker3D
@export var exit_position: Marker3D

# Attributes
@export var movement_speed: float = 3.0
@export var turn_speed: float = 10.0

# Routing Decisions
@export var aisle_entry_distance: float = 2.0
@export var max_tour_laps: int = 2

# Orientation
@export var walk_wobble_degrees: float = 5.0
@export var walk_wobble_cycles_per_meter: float = 0.8

# Identity
@export_enum("Outstanding_Citizen", "Thief", "Criminal")
var identity: String = "Outstanding_Citizen"

# Instantiate
@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var resources: ResourceManager = $ResourceManager
@onready var orientation := CharacterOrientation.new(self, $MeshInstance3D)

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
var checkout_line: CheckoutLine
var checkout_slot: int = -1
var exit_approach: Marker3D

# Browinsg
var aisle_detour: CustomerRoute.AisleDetour
var target_shelf: Shelf
var attempted_shelves: Array[Shelf] = []
var wait_remaining: float = 0.0


func _ready() -> void:
	if route == null or route.waypoints.is_empty():
		_stop_with_error("Customer: Customer needs route waypoints.")
		return

	if checkout_position == null or exit_position == null:
		_stop_with_error("Customer: Customer needs checkout and exit markers.")
		return

	await get_tree().physics_frame
	await get_tree().physics_frame
	
	print(name, " budget: $%.2f" % resources.wallet.check_balance())
	shopping_list.generate(route.aisles)
	print(name, " wants: ", shopping_list.get_remaining_items())
	_go_to_waypoint()


func _physics_process(delta: float) -> void:
	velocity = Vector3.ZERO
	state_machine.tick(self, delta)
	
	# Don't process
	if is_queued_for_deletion():
		return

	move_and_slide()
	_update_orientation(delta)


# Update navigation
func go_to(destination: Vector3, next_state: CustomerStates.State) -> void:
	navigation.target_position = destination
	state = next_state


func update_movement() -> void:
	var next_position := navigation.get_next_path_position()
	if navigation.is_navigation_finished():
		if state == State.CONFRONTED:
			return

		if navigation.is_target_reached():
			on_destination_reached()
		else:
			_stop_with_error("Customer: Could not reach position %s." % navigation.target_position)
		return



	var direction := next_position - global_position
	direction.y = 0.0
	velocity = direction.normalized() * movement_speed


func on_destination_reached() -> void:
	state_machine.on_destination_reached(self)


func _go_to_waypoint() -> void:
	var marker := route_progress.get_waypoint(route)
	if marker == null:
		_stop_with_error("Customer: Waypoint missing at index %d." % route_progress.waypoint_index)
		return

	go_to(marker.global_position, State.FOLLOWING_ROUTE)


func _follow_route() -> void:
	var detour := route_progress.find_aisle_detour(
		route, global_position, aisle_entry_distance, shopping_list, browse_command
	)
	if detour == null:
		update_movement()
		return

	aisle_detour = detour
	target_shelf = detour.shelf
	attempted_shelves.clear()
	route_progress.visited_aisles.append(detour.aisle)
	go_to(detour.entrance.global_position, State.WALKING_TO_AISLE_ENTRANCE)


func _go_to_target_shelf() -> void:
	var standing_position := aisle_detour.aisle.get_browse_position(target_shelf)
	go_to(standing_position, State.WALKING_IN_AISLE)


func _finish_browse_stop() -> void:
	attempted_shelves.append(target_shelf)
	_collect_wanted_item()

	var next_shelf := browse_command.find_wanted_shelf(
		aisle_detour.aisle, shopping_list, attempted_shelves
	)
	if next_shelf == null:
		go_to(aisle_detour.entrance.global_position, State.RETURNING_FROM_AISLE)
		return

	
	
	target_shelf = next_shelf
	_go_to_target_shelf()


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


func finish_shopping() -> void:
	checkout_command.start_checkout(self)


func is_ready_for_checkout() -> bool:
	return checkout_command.is_ready(self)


func complete_checkout() -> void:
	checkout_command.complete(self)


# Confrontation, override based on class 
func confront() -> void:
	if state == State.CONFRONTED:
		return

	state_before_confrontation = state
	state = State.CONFRONTED
	velocity = Vector3.ZERO
	confrontation()


func confrontation() -> void:
	print("Customer: Just shopping choom")
	state = state_before_confrontation


func _stop_with_error(message: String) -> void:
	push_warning(message)
	velocity = Vector3.ZERO
	state = State.WAITING


func _update_orientation(delta: float) -> void:
	var travel := get_real_velocity()
	var facing := travel

	if state == State.WAITING_IN_CHECKOUT_LINE or state == State.CHECKING_OUT:
		facing = -checkout_position.global_transform.basis.z

	orientation.turn_toward(facing, turn_speed, delta)
	orientation.update_walk_wobble(
		travel, walk_wobble_degrees, walk_wobble_cycles_per_meter, delta
	)
