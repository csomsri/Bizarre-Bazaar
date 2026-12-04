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

# NPC Type
@export var thief_scene: PackedScene
@export_range(0.0, 1.0, 0.01) var thief_chance: float = 0.10	

# Spawning
@onready var spawn_point: Marker3D = $SpawnPoint
@onready var npc_manager: NPCManager = $NPCManager

# For Spawning Randomness
@export var minimum_spawn_delay: float = 3.5
@export var maximum_spawn_delay: float = 7.0
var spawn_timer: Timer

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

	
	spawn_timer = Timer.new()
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(_on_spawn_timeout)
	add_child(spawn_timer)
	_schedule_next_spawn()


func _schedule_next_spawn() -> void:
	var minimum := maxf(0.1, minimum_spawn_delay)
	var maximum := maxf(minimum, maximum_spawn_delay)
	spawn_timer.start(randf_range(minimum, maximum))


func _on_spawn_timeout() -> void:
	spawn_npc()
	_schedule_next_spawn()


func spawn_npc() -> Customer:
	if not npc_manager.can_spawn():
		return null

	var selected_scene := npc_scene
	if thief_scene != null and randf() < thief_chance:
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
	customer.transform = (
		npc_container.global_transform.affine_inverse()
		* spawn_point.global_transform
	)

	npc_manager.register_npc(customer)
	customer.add_to_group("entity")
	
	npc_container.add_child(customer)
	return customer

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
	customer.checkout_line = checkout_line
	customer.exit_approach = exit_approach
	
	# Thief
	if customer is PettyThief:
		var thief := customer as PettyThief
		thief.is_complacent = randf() < 0.75
	
	return
