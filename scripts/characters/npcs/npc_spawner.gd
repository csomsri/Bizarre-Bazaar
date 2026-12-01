class_name NPCSpawner
extends Node3D

@export var npc_scene: PackedScene
@export var npc_container: Node3D
@export var routes: Array[AisleRoute] = []
@export var checkout_position: Marker3D
@export var exit_position: Marker3D
@export var store_manager: StoreManager
@export_range(0.5, 60.0, 0.5) var spawn_interval: float = 5.0

@onready var spawn_point: Marker3D = $SpawnPoint
@onready var npc_manager: NPCManager = $NPCManager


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

	var spawn_timer := Timer.new()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timeout)
	add_child(spawn_timer)
	spawn_timer.start()


func _on_spawn_timeout() -> void:
	spawn_npc()


func spawn_npc() -> Customer:
	if not npc_manager.can_spawn():
		return null

	var instance := npc_scene.instantiate()
	var customer := instance as Customer
	if customer == null:
		push_error("NPCSpawner needs a scene with Customer on its root.")
		instance.free()
		return null

	customer.route = routes.pick_random()
	customer.store_manager = store_manager
	customer.checkout_position = checkout_position
	customer.exit_position = exit_position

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
