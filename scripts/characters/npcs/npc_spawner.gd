# NPC LOGIC: Spawning NPCS
class_name NPCSpawner
extends Node3D

# NPC Containment and Managing
@export var npc_scene: PackedScene
@export var npc_container: Node3D
@export var store_manager: StoreManager

# NPC Pathing
@export var routes: Array[AisleRoute] = []
@export var exit_position: Marker3D

# Checkout
@export var checkout_position: Marker3D
@export var checkout_line: CheckoutLine
@export var exit_approach: Marker3D


# NPC Type PLESAE CHANGE
@export var thief_scene: PackedScene
@export_range(0.0, 1.0, 0.01) var thief_chance: float = 0.35

# Spawning
@onready var spawn_point: Marker3D = $SpawnPoint
@onready var npc_manager: NPCManager = $NPCManager
@export var traffic_manager: Node
@export var front_walkway: Marker3D

# This to make sure that they have already walked in
@export var store_interior: Area3D
# List of waiting to be spawned
var pending_arrivals: Array[Marker3D] = []

# For Spawning Randomness
@export var minimum_spawn_delay: float = 3.5
@export var maximum_spawn_delay: float = 7.0
var spawn_timer: Timer

# Death
@export var loot_scene: PackedScene
@export var wallet_loot_scene: PackedScene

# Cops
@export var cop_scene: PackedScene
@export_range(0, 20, 1) var max_police_spawns_per_shift: int = 4
var police_arrivals_reserved_this_shift: int = 0
var cops_remaining_this_shift: int = 0

# Criminals
@export var criminal_scene: PackedScene
@export_range(0.0, 1.0, 0.01) var criminal_chance: float = 0.15

func _ready() -> void:
	# I think imma get rid of these, maybe not
	if npc_scene == null or npc_container == null or routes.is_empty():
		push_error("NPCSpawner needs a customer scene, container, and route.")
		return

	if checkout_position == null or exit_position == null:
		push_error("NPCSpawner needs checkout and exit markers.")
		return

	for route in routes:
		if route == null or route.waypoints.is_empty():
			push_error("NPCSpawner has an empty route.")
			return
	
	ShiftMgr.closing_started.connect(_on_closing_started)
	ShiftMgr.shift_started.connect(_on_shift_started)
	
	spawn_timer = Timer.new()
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(_on_spawn_timeout)
	
	add_child(spawn_timer)
	if is_instance_valid(traffic_manager):
		traffic_manager.connect("car_parked", _car_parked)
	else:
		_schedule_next_spawn()


# Spawn delay based on a random set of time
func _schedule_next_spawn() -> void:
	var minimum := maxf(0.1, minimum_spawn_delay)
	var maximum := maxf(minimum, maximum_spawn_delay)
	spawn_timer.start(randf_range(minimum, maximum))


func _on_spawn_timeout() -> void:
	if not is_instance_valid(traffic_manager):
		spawn_npc()
		_schedule_next_spawn()
		return

	while not pending_arrivals.is_empty():
		var marker := pending_arrivals[0]
		if not is_instance_valid(marker):
			pending_arrivals.pop_front()
			continue

		if spawn_npc(marker) == null:
			# Keep this arrival pending while all NPC slots are occupied.
			_schedule_next_spawn()
			return

		pending_arrivals.pop_front()


func _car_parked(marker: Marker3D) -> void:
	if ShiftMgr.is_closing:
		_release_waiting_car(marker)
		return
	
	# Police only
	if marker.has_meta("police_shift"):
		if marker.get_meta("police_shift") != ShiftMgr.current_shift:
			_release_waiting_car(marker)
			return

	pending_arrivals.append(marker)
	if spawn_timer.is_stopped():
		_on_spawn_timeout()
		
		
func spawn_npc(arrival_marker: Marker3D = null) -> Customer:
	if not npc_manager.can_spawn():
		return null
	
	# Don't spawn NPCS
	if ShiftMgr.is_closing:
		return null

	var selected_scene := npc_scene
	var spawning_cop := (
		is_instance_valid(arrival_marker)
		and arrival_marker.has_meta("police_shift")
	)

	if spawning_cop:
		selected_scene = cop_scene
	elif criminal_scene != null and randf() < criminal_chance:
		selected_scene = criminal_scene
	elif thief_scene != null and randf() < thief_chance:
		selected_scene = thief_scene

	var instance := selected_scene.instantiate()
	var customer := instance as Customer
	if customer == null:
		push_error("NPCSpawner needs a scene with Customer on its root.")
		instance.free()
		return null
	
	# Assign exports before spawning
	_assign_exports(customer)
	
	# Spawn Point Location next to Container
	# Like relative to it so when placing the container (Node containing customers)
	# Make sure to put it somewhere good
	var marker := spawn_point
	if is_instance_valid(arrival_marker):
		marker = arrival_marker
		customer.parked_car_marker = arrival_marker
		customer.arrival_pause = randf_range(1.0, 3.0)
		
		# Makes sure that we are parking at a free parking spot
		if is_instance_valid(traffic_manager):
			var release_car := Callable(traffic_manager, "free_parked_car")
			customer.tree_exiting.connect(
				release_car.bind(arrival_marker),
				CONNECT_ONE_SHOT
			)
	
	# Spawning Customer at marker
	customer.transform = (
		npc_container.global_transform.affine_inverse()
		* marker.global_transform
	)
	
	npc_manager.register_npc(customer)
	customer.add_to_group("entity")
	npc_container.add_child(customer)
		
	return customer


# Assign exports in script
func _assign_exports(customer: Customer):
	# Routes
	customer.route = routes.pick_random()
	# Over or under for reverse order
	customer.route_progress.reverse_order = randf() < 0.5
	
	# Economy
	customer.store_manager = store_manager
	var customer_resources := customer.get_node("ResourceManager") as ResourceManager
	# This is money in cents BTW
	customer_resources.start_money = float(randi_range(800, 2000)) / 100.0
	
	# Positions
	customer.checkout_position = checkout_position
	customer.exit_position = exit_position
	customer.exit_approach = exit_approach
	customer.checkout_line = checkout_line
	customer.store_interior = store_interior
	customer.loot_scene = loot_scene
	customer.wallet_loot_scene = wallet_loot_scene
	
	# Thief
	if customer is PettyThief:
		var thief := customer as PettyThief
		thief.is_complacent = randf() < 0.25
	
	return
	
	
# Stop spawning and relaese the cars
func _on_closing_started() -> void:
	spawn_timer.stop()

	for marker in pending_arrivals:
		_release_waiting_car(marker)

	pending_arrivals.clear()

	for npc in npc_manager.active_npcs:
		if is_instance_valid(npc):
			npc.queue_free()


func _on_shift_started(_shift_no: int) -> void:
	police_arrivals_reserved_this_shift = 0
	cops_remaining_this_shift = randi_range(1, 2)

	if not is_instance_valid(traffic_manager):
		_schedule_next_spawn()


# Save police cars for ONLY police cars
func reserve_police_arrival() -> bool:
	if cop_scene == null or not ShiftMgr.clock_running or ShiftMgr.is_closing:
		return false

	if police_arrivals_reserved_this_shift >= max_police_spawns_per_shift:
		return false

	if cops_remaining_this_shift > 0:
		cops_remaining_this_shift -= 1
	elif ShiftMgr.pending_police_reinforcements > 0:
		ShiftMgr.pending_police_reinforcements -= 1
	else:
		return false

	police_arrivals_reserved_this_shift += 1
	return true
	

func _release_waiting_car(marker: Marker3D) -> void:
	if is_instance_valid(traffic_manager) and is_instance_valid(marker):
		traffic_manager.call("free_parked_car", marker)
		
