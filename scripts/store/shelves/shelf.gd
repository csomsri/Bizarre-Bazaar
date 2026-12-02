class_name Shelf
extends Node3D

# Update signal
signal stock_changed(changed_item_id: String)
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
	
	setup_interaction()
	update_restock_prompt()
	
	# Restock Prompt changing based on inventory
	var inventory: Inventory = get_tree().current_scene.get_node_or_null("Inventory")
	if inventory != null:
		inventory.inventory_changed.connect(update_restock_prompt)


func get_shelf_position() -> Vector3:
	if is_instance_valid(shelf_marker):
		return shelf_marker.global_position

	return global_position

func add_item(product_id: String, quantity: int = 1) -> bool:
	if product_id.is_empty() or quantity <= 0:
		return false

	if items_on_shelf + quantity > shelf_capacity:
		return false

	shelf_items[product_id] = shelf_items.get(product_id, 0) + quantity
	items_on_shelf += quantity
	
	stock_changed.emit(product_id)
	update_restock_prompt()
	return true


func take_item(product_id: String, quantity: int = 1) -> bool:
	if quantity <= 0 or shelf_items.get(product_id, 0) < quantity:
		return false

	shelf_items[product_id] -= quantity
	items_on_shelf -= quantity

	if shelf_items[product_id] == 0:
		shelf_items.erase(product_id)
	
	stock_changed.emit(product_id)
	update_restock_prompt()
	return true


func is_full() -> bool:
	return items_on_shelf >= shelf_capacity


func setup_interaction() -> void:
	var interactable: InteractableObject = null
	
	for child in get_children():
		if child is InteractableObject:
			interactable = child
			break
	
	if interactable == null:
		interactable = InteractableObject.new()
		interactable.name = "InteractableObject"
		add_child(interactable)
	
	interactable.interaction_target = self
	interactable.interaction_method = "restock"
	interactable.prompt_text = "Restock " + item_id.capitalize()
	

func update_restock_prompt() -> void:
	var interactable: InteractableObject = get_node_or_null("InteractableObject")
	
	if interactable == null: return
	
	var inventory: Inventory = get_tree().current_scene.get_node_or_null("Inventory")
	
	if items_on_shelf >= shelf_capacity:
		interactable.prompt_text = "Shelf Full"
	elif inventory == null or inventory.items.get(item_id, 0) <=0:
		interactable.prompt_text = "No " + item_id.capitalize() + " in Inventory"
	else:
		interactable.prompt_text = "Restock " + item_id.capitalize()


func restock() -> void:
	var inventory: Inventory = get_tree().current_scene.get_node_or_null("Inventory")
	
	if inventory == null:
		print("Inventory not found!")
		return
	
	if inventory.items.get(item_id, 0) <= 0:
		print ("No ", item_id, " in inventory!")
		return
	
	print("Inventory before restock: ", inventory.items)
	
	if not add_item(item_id, 1):
		print("Shelf is full!")
		return
	
	inventory.remove_item(item_id, 1)
	print("Inventory after restock: ", inventory.items)
	print("Restocked ", item_id)
