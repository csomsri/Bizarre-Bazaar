class_name Shelf
extends Node3D

# Update signal
signal stock_changed(item_id: String)
@export var shelf_id: int
@export var shelf_capacity: int = 30
@export var shelf_type: String = "two_shelf"

# UI/Interaction: Adding this for restock task list UI
@export var item_id: String = ""

var shelf_items: Dictionary[String, int] = {}
var items_on_shelf: int = 0

var shelf_marker: Marker3D


func _ready() -> void:
	shelf_marker = Marker3D.new()
	shelf_marker.name = "ShelfMarker"
	add_child(shelf_marker)
	shelf_marker.position = Vector3.ZERO


func get_shelf_position() -> Vector3:
	if is_instance_valid(shelf_marker):
		return shelf_marker.global_position

	return global_position

func add_item(item_id: String, quantity: int = 1) -> bool:
	if item_id.is_empty() or quantity <= 0:
		return false

	if items_on_shelf + quantity > shelf_capacity:
		return false

	shelf_items[item_id] = shelf_items.get(item_id, 0) + quantity
	items_on_shelf += quantity
	
	stock_changed.emit(item_id)
	return true


func take_item(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0 or shelf_items.get(item_id, 0) < quantity:
		return false

	shelf_items[item_id] -= quantity
	items_on_shelf -= quantity

	if shelf_items[item_id] == 0:
		shelf_items.erase(item_id)
	
	stock_changed.emit(item_id)
	return true


func is_full() -> bool:
	return items_on_shelf >= shelf_capacity
