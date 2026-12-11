extends Node3D

@export var box_scene: PackedScene
@export var store_manager: StoreManager


func _ready() -> void:
	await get_tree().process_frame
	spawn_boxes()


func spawn_boxes() -> void:

	var markers: Array[Marker3D] = []

	for child in get_children():
		if child is Marker3D:
			markers.append(child)

	var item_ids := store_manager.stock.keys()

	for i in range(mini(markers.size(), item_ids.size())):
		var box := box_scene.instantiate() as RestockBox

		box.item_id = item_ids[i]

		add_child(box)
		box.global_position = markers[i].global_position
		box.global_rotation = markers[i].global_rotation
		box.rotation_degrees.y += randf_range(-15, 15)
