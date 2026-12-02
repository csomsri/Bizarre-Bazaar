class_name Customer
extends CharacterBody3D

enum State {
	WAITING,
	FOLLOWING_ROUTE,
	BROWSING,
	WALKING_TO_CHECKOUT,
	WAITING_IN_CHECKOUT_LINE,
	CHECKING_OUT,
	WALKING_TO_EXIT,
	LEAVING,
	CONFRONTED,
	WALKING_TO_AISLE_ENTRANCE,
	WALKING_IN_AISLE,
	RETURNING_FROM_AISLE
}	 
#	Customers Need to:
#		Wall around the store
#		Browse
# 		Once done, go to checkout
# 		Leave

# Bonuses:
# 	Walk to Aisle and Back
# 	Confrontation

# NPC Routing
@export var route: AisleRoute
@export var checkout_position: Marker3D
@export var exit_position: Marker3D
var rejoining_walkway: bool = false

# NPC Attributes
@export var movement_speed: float = 3.0
@export var turn_speed: float = 10.0

# Aisle Logic
@export var aisle_entry_distance: float = 2.0
@export var max_tour_laps: int = 2

var visited_aisles: Array[Aisle] = []
var aisle_entry: Marker3D
var aisle_far_end: Marker3D
var completed_laps: int = 0

# GET RID LATER: WOBBLE FOR SWOMAN
@export var walk_wobble_degrees: float = 5.0
@export var walk_wobble_cycles_per_meter: float = 0.8

@onready var customer_mesh: Node3D = $MeshInstance3D
@onready var mesh_rest_roll: float = customer_mesh.rotation.z

var walk_phase: float = 0.0

var follow_route_command: FollowRouteCommand = FollowRouteCommand.new()
var browse_command: BrowseCommand = BrowseCommand.new()
var checkout_command := CheckoutCommand.new()
# END OF WOBBLE


# Navigation
@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var resources: ResourceManager = $ResourceManager

# Checking out
var checkout_line: CheckoutLine
var checkout_slot: int = -1

# States
var state: State = State.WAITING
var state_before_confrontation: State = State.WAITING

# Pathing
var waypoint_index: int = 0
var exit_approach: Marker3D

# Browse
var wait_remaining: float = 0.0

# Shopping and Soter
var store_manager: StoreManager
var shopping_list := ShoppingList.new()

# Temp variables for when going to an aisle
var target_aisle: Aisle
var target_shelf: Shelf
var attempted_shelves: Array[Shelf] = []

func _ready() -> void:
	if route == null or route.waypoints.is_empty():
		_stop_with_error("ENTER WAY POINTS")
		return

	if checkout_position == null or exit_position == null:
		_stop_with_error("ENTER EXIT MARKERS")
		return
	
	# 
	#shopping_list.generate()
	#print(name, " wants: ", shopping_list.get_remaining_items())
		
	# Give the navigation map time to sync before setting the first target.
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Generate shopping list and then tell me what it wants
	shopping_list.generate(route.aisles)
	print(name, " wants: ", shopping_list.get_remaining_items())
	
	_go_to_waypoint()


func _physics_process(delta: float) -> void:
	velocity = Vector3.ZERO

	match state:
		State.FOLLOWING_ROUTE:
			_follow_route()

		State.WALKING_TO_AISLE_ENTRANCE, State.WALKING_IN_AISLE, \
		State.RETURNING_FROM_AISLE, State.WALKING_TO_CHECKOUT, State.LEAVING:
			update_movement()

		State.BROWSING:
			wait_remaining -= delta
			if wait_remaining <= 0.0:
					_finish_browse_stop()

		State.WAITING_IN_CHECKOUT_LINE:
			_update_checkout_slot()
			if state == State.WAITING_IN_CHECKOUT_LINE:
				_face_register(delta)

		State.CHECKING_OUT:
			_face_register(delta)
			if not is_instance_valid(checkout_line) or checkout_line.counter == null:
				wait_remaining -= delta
				if wait_remaining <= 0.0:
					complete_checkout()
		
		State.WALKING_TO_EXIT:
			update_movement()
			

	move_and_slide()
	_update_facing(delta)
	_update_walk_wobble(delta)


# Can be command?
func _go_to_waypoint() -> void:
	var marker := follow_route_command.get_waypoint(route, waypoint_index)
	if marker == null:
		_stop_with_error("Waypoint missing at index %d." % waypoint_index)
		return

	go_to(marker.global_position, State.FOLLOWING_ROUTE)


func _follow_route() -> void:
	if rejoining_walkway:
		update_movement()
		return

	if not _try_start_aisle_detour():
		update_movement()


func _try_start_aisle_detour() -> bool:
	if shopping_list.is_complete():
		return false

	var closest_aisle: Aisle
	var closest_shelf: Shelf
	var closest_entrance: Marker3D
	var closest_distance := aisle_entry_distance

	for aisle in route.aisles:
		if aisle == null or visited_aisles.has(aisle):
			continue

		if aisle.start_marker == null or aisle.end_marker == null:
			continue

		var entrance := aisle.start_marker
		var distance := _horizontal_distance_to(entrance)
		var end_distance := _horizontal_distance_to(aisle.end_marker)

		if end_distance < distance:
			entrance = aisle.end_marker
			distance = end_distance

		if distance > closest_distance:
			continue

		var shelf := browse_command.find_wanted_shelf(aisle, shopping_list)
		if shelf == null:
			continue

		closest_aisle = aisle
		closest_shelf = shelf
		closest_entrance = entrance
		closest_distance = distance

	if closest_aisle == null:
		return false

	target_aisle = closest_aisle
	target_shelf = closest_shelf
	attempted_shelves.clear()
	aisle_entry = closest_entrance
	visited_aisles.append(target_aisle)

	go_to(aisle_entry.global_position, State.WALKING_TO_AISLE_ENTRANCE)
	return true


func _horizontal_distance_to(marker: Marker3D) -> float:
	var offset := marker.global_position - global_position
	offset.y = 0.0
	return offset.length()


func go_to(destination: Vector3, next_state: State) -> void:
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
			_stop_with_error(
				"Could Not Reach Position %s:" % navigation.target_position
			)
		return

	var direction := next_position - global_position
	direction.y = 0.0
	velocity = direction.normalized() * movement_speed


func on_destination_reached() -> void:
	match state:
		State.FOLLOWING_ROUTE:
			# Make sure to go back to the walkway
			rejoining_walkway = false
			waypoint_index += 1
			if waypoint_index < route.waypoints.size():
				_go_to_waypoint()
				return

			completed_laps += 1
			if shopping_list.is_complete() or completed_laps >= max_tour_laps:
				finish_shopping()
				return

			visited_aisles.clear()
			waypoint_index = 0
			_go_to_waypoint()

		State.WALKING_TO_AISLE_ENTRANCE:
			var standing_position = target_aisle.get_browse_position(target_shelf)
			go_to(standing_position, State.WALKING_IN_AISLE)
			

		State.WALKING_IN_AISLE:
			wait_remaining = browse_command.execute()
			state = State.BROWSING

		State.RETURNING_FROM_AISLE:
			rejoining_walkway = true
			_go_to_waypoint()

		State.WALKING_TO_CHECKOUT:
			if not is_instance_valid(checkout_line) or checkout_line.counter == null:
				wait_remaining = checkout_command.execute()
				state = State.CHECKING_OUT
			elif checkout_slot == 0:
				state = State.CHECKING_OUT
			else:
				state = State.WAITING_IN_CHECKOUT_LINE
				
		State.WALKING_TO_EXIT:
			go_to(exit_position.global_position, State.LEAVING)
			
		State.LEAVING:
			queue_free()


func finish_shopping() -> void:
	if not is_instance_valid(checkout_line) or checkout_line.counter == null:
		go_to(checkout_position.global_position, State.WALKING_TO_CHECKOUT)
		return

	checkout_line.join(self)
	_update_checkout_slot()


func _update_checkout_slot() -> void:
	if not is_instance_valid(checkout_line) or checkout_line.counter == null:
		go_to(checkout_position.global_position, State.WALKING_TO_CHECKOUT)
		return

	var next_slot := checkout_line.get_spot(self)
	if next_slot < 0 or next_slot == checkout_slot:
		return

	checkout_slot = next_slot
	var destination := checkout_line.get_spot_position(checkout_slot)
	go_to(destination, State.WALKING_TO_CHECKOUT)

func is_ready_for_checkout() -> bool:
	return state == State.CHECKING_OUT and checkout_slot == 0

# Finish checking out then go to exit position
func complete_checkout() -> void:
	if state != State.CHECKING_OUT:
		return

	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
		return

	go_to(exit_position.global_position, State.LEAVING)


func _face_register(delta: float) -> void:
	var forward := -checkout_position.global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.01:
		return

	var target_yaw := atan2(-forward.x, -forward.z)
	var weight := 1.0 - exp(-turn_speed * delta)
	global_rotation.y = lerp_angle(global_rotation.y, target_yaw, weight)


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


# Error message setup
func _stop_with_error(message: String) -> void:
	push_warning(message)
	velocity = Vector3.ZERO
	state = State.WAITING

# On arrival, find the item and take it 
func _collect_wanted_item() -> void:
	if not is_instance_valid(target_shelf):
		return

	var item_id := shopping_list.find_match(target_shelf.shelf_items)
	if item_id.is_empty():
		print(name, " found nothing wanted on ", target_shelf.get_path())
		return

	var stock_before: int = target_shelf.shelf_items.get(item_id, 0)
	if not target_shelf.take_item(item_id, 1):
		push_warning("Could not take %s from %s" % [item_id, target_shelf.get_path()])
		return

	if not resources.inventory.add_item(item_id, 1):
		target_shelf.add_item(item_id, 1)
		push_warning("Customer inventory rejected %s. Item returned to shelf." % item_id)
		return

	shopping_list.mark_collected(item_id)
	var stock_after: int = target_shelf.shelf_items.get(item_id, 0)
	print(
		name, " picked up ", item_id, " from ", target_shelf.get_path(),
		" | shelf stock: ", stock_before, " -> ", stock_after
	)

# FIX, Lookat HW	
func _update_facing(delta: float) -> void:
	var travel := get_real_velocity()
	travel.y = 0.0

	if travel.length_squared() < 0.01:
		return
	
	# This don't make sense
	var target_yaw := atan2(-travel.x, -travel.z)
	var turn_weight := 1.0 - exp(-turn_speed * delta)
	global_rotation.y = lerp_angle(global_rotation.y, target_yaw, turn_weight)


func _finish_browse_stop() -> void:
	attempted_shelves.append(target_shelf)
	_collect_wanted_item()

	var next_shelf := browse_command.find_wanted_shelf(
		target_aisle, shopping_list, attempted_shelves
	)

	if next_shelf == null:
		go_to(aisle_entry.global_position, State.RETURNING_FROM_AISLE)
		return

	target_shelf = next_shelf
	var standing_position := target_aisle.get_browse_position(target_shelf)
	go_to(standing_position, State.WALKING_IN_AISLE)

# Wobble for Snowman
func _update_walk_wobble(delta: float) -> void:
	var travel := get_real_velocity()
	travel.y = 0.0
	var speed := travel.length()

	var target_roll := mesh_rest_roll
	if speed > 0.1:
		walk_phase += speed * delta * walk_wobble_cycles_per_meter * TAU
		target_roll += sin(walk_phase) * deg_to_rad(walk_wobble_degrees)
	else:
		walk_phase = 0.0

	var blend := 1.0 - exp(-12.0 * delta)
	customer_mesh.rotation.z = lerp_angle(
		customer_mesh.rotation.z, target_roll, blend
	)
