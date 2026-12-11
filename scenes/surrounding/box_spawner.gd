extends Node3D

@export var box_scene: PackedScene
@export var store_manager: StoreManager


func _ready() -> void:
	print("BoxSpawner ready")
	await get_tree().process_frame
	spawn_boxes()


func spawn_boxes() -> void:
	print("Starting box spawning")

	if box_scene == null:
		print("ERROR: Box scene not assigned")
		return

	if store_manager == null:
		print("ERROR: Store manager not assigned")
		return

	var markers: Array[Marker3D] = []

	for child in get_children():
		if child is Marker3D:
			markers.append(child)

	var item_ids := store_manager.stock.keys()

	print("Markers found: ", markers.size())
	print("Products found: ", item_ids.size())
	print("Product IDs: ", item_ids)

	for i in range(mini(markers.size(), item_ids.size())):
		var box := box_scene.instantiate() as RestockBox

		if box == null:
			print("ERROR: Invalid box scene")
			continue

		box.item_id = item_ids[i]

		add_child(box)
		box.global_position = markers[i].global_position
		box.rotation_degrees.y = randf_range(-15, 15)

		print("Spawned box: ", box.item_id, " at ", box.global_position)
