extends Node3D

@export var traffic_car: PackedScene
@export var car_assets: Array[PackedScene]

# Police only
@export var police_car_asset: PackedScene
@export var npc_spawner: NPCSpawner

@export var speed: float = 8.0
@export var min_spawn_time: float = 3.0
@export var max_spawn_time: float = 6.0

@onready var straight_path_1 = $StraightPath1
@onready var straight_path_2 = $StraightPath2
@onready var spawn_timer = $SpawnTimer

@export_group("Parking Settings")
@export_range(0.0, 1.0) var parking_chance: float = 1.0
@export var parking_speed: float = 10.0
@export var slowdown_start: float = 40.0
@export var deceleration: float = 3.0

@onready var parking_paths = $ParkingPaths

var occupied_spots = []
var parked_cars = {}

var active_cars: Array[Dictionary] = []


# Used to update when NPCS can also spawn
signal car_parked(customer_marker: Marker3D)

func _ready():
	spawn_timer.one_shot = true
	spawn_timer.timeout.connect(spawn_car)
	spawn_car()


func spawn_car():
	var delay_multiplier: float = 1.0

	if ShiftMgr.clock_running and not ShiftMgr.is_closing:
		var shift_progress := ShiftMgr.get_progress()
		delay_multiplier = lerpf(0.65, 1.6, shift_progress)

	var spawn_delay := randf_range(min_spawn_time, max_spawn_time)
	spawn_timer.start(spawn_delay * delay_multiplier)

	if car_assets.is_empty() or traffic_car == null:
		return

	var selected_path: Path3D
	var is_parking = false

	# Attempt to find a parking spot.
	if randf() < parking_chance:
		var spot = get_random_parking_spot()

		if spot != null:
			selected_path = spot
			occupied_spots.append(spot)
			is_parking = true
			print("Reserved: ", spot.name)

	# Otherwise, select a straight path.
	if selected_path == null:
		selected_path = [
			straight_path_1,
			straight_path_2
		].pick_random()

	var follower = PathFollow3D.new()

	follower.loop = false
	follower.rotation_mode = PathFollow3D.ROTATION_Y
	follower.use_model_front = false

	selected_path.add_child(follower)

	var car = traffic_car.instantiate()
	follower.add_child(car)

	# Pick a random car and only give police the police car
	var car_model: PackedScene = car_assets.pick_random()

	if (
		is_parking
		and police_car_asset != null
		and is_instance_valid(npc_spawner)
		and npc_spawner.reserve_police_arrival()
	):
		car_model = police_car_asset
		car.customer_marker.set_meta("police_shift", ShiftMgr.current_shift)

	car.set_car_model(car_model)

	active_cars.append({
		"car": car,
		"follower": follower,
		"path": selected_path,
		"is_parking": is_parking,
		"current_speed": speed
	})


func _physics_process(delta):
	for i in range(active_cars.size() - 1, -1, -1):
		var data = active_cars[i]
		var follower = data["follower"]

		var target_speed = speed

		if data["is_parking"]:
			if follower.progress >= slowdown_start:
				target_speed = parking_speed

		data["current_speed"] = move_toward(
			data["current_speed"],
			target_speed,
			deceleration * delta
		)

		follower.progress += data["current_speed"] * delta

		if follower.progress_ratio >= 1.0:
			active_cars.remove_at(i)

			if data["is_parking"]:
				park_car(data)
			else:
				follower.queue_free()

func get_random_parking_spot():
	var available_spots = []

	for spot in parking_paths.get_children():
		if spot is Path3D and spot not in occupied_spots:
			available_spots.append(spot)

	if available_spots.is_empty():
		return null

	return available_spots.pick_random()

func park_car(data):
	var marker = data["car"].customer_marker

	parked_cars[marker] = data
	car_parked.emit(marker)
	print("Parked at: ", data["path"].name)
	
func free_parked_car(marker: Marker3D) -> void:
	if not is_instance_valid(marker) or not parked_cars.has(marker):
		return

	var data: Dictionary = parked_cars[marker]
	parked_cars.erase(marker)
	occupied_spots.erase(data["path"])

	var follower: PathFollow3D = data["follower"]
	if is_instance_valid(follower):
		follower.queue_free()

	print("Parking spot released: ", data["path"].name)
	
