extends Node3D

@export var item_id: String
@export var shelf : Shelf
@export var store_manager: StoreManager
@export var item_to_hold: PackedScene
@export var scale_item: float = 1.0
# Initial Quantity in the Shelf, Make sure its less than JSON quantity
@export var initial_shelf_quantity: int = 10
@export var collision_shape: CollisionShape3D 

# UI/Interactions: products need access to inventory node

# Inventory is a direct child of Terrain (not Player)

@onready var inventory: Inventory = _find_player_inventory()
# NEED TO FIX: Inventory node search by pl	ayer, so it should be player.inventory?
# 			   I don't know how this works


var stock_visuals: Array[Node3D] = []
@onready var product_visuals: MultiMeshInstance3D = get_node_or_null("ProductVisuals")
func _ready() -> void:
	# Hotbar
	add_to_group("products")
	
	if not is_instance_valid(shelf) or item_id.is_empty():
		return
		
	setup_interaction()
	# Find what 3D item is supposed to render based via tree		
	for child in find_children("*", "Node3D", true, false):
		if child.is_in_group("stock_visual"):
			stock_visuals.append(child as Node3D)
			
	shelf.stock_changed.connect(_shelf_stock_changed, CONNECT_DEFERRED)
	_set_stock_visible()
	call_deferred("initial_stock")

func _shelf_stock_changed(changed_item_id: String) -> void:
	if changed_item_id == item_id:
		_set_stock_visible()

# Once empty, sdisable
func _set_stock_visible() -> void:
	var quantity: int = shelf.shelf_items.get(item_id, 0)

	if is_instance_valid(product_visuals) and product_visuals.multimesh != null:
		product_visuals.multimesh.visible_instance_count = -1
	else:
		for product in stock_visuals:
			product.visible = true

	visible = quantity > 0

	if is_instance_valid(collision_shape):
		collision_shape.set_deferred("disabled", quantity <= 0)
func _find_player_inventory() -> Inventory:
	var player_parent := get_parent()

	while player_parent != null:
		var found := player_parent.get_node_or_null("Inventory") as Inventory
		if found != null:
			return found

		player_parent = player_parent.get_parent()

	return null

# Called when the node enters the scene tree for the first time.
func pickup() -> void:
		# Adding Inventory Access
	if inventory == null:
		print("Inventory not found!")
		return
	
	# whether inventory can accept item
	if not inventory.add_item(item_id, 1):
		print("Inventory full or stack limit reached")
		return
	
	# Remove item from shelf
	if shelf.take_item(item_id, 1):
		var quantity = shelf.shelf_items.get(item_id, 0)
		print ("Items Remaining: ", quantity)
		
		if quantity <= 0:
			hide_product()
	
	else: # Return item to players hands
		inventory.remove_item(item_id, 1)
		return

func hide_product():
	hide()
	
	if is_instance_valid(collision_shape):
		collision_shape.set_deferred("disabled", true)

func restock():
	pass

func initial_stock() -> void:
	if store_manager == null or shelf == null:
		print("missing",get_path())
		return
	var quantity := mini(store_manager.get_stock(item_id), initial_shelf_quantity)
	
	print("Product: ", item_id)
	print("Backroom quantity: ", quantity)
	print("Shelf ID: ", shelf.shelf_id)
	print("Shelf found: ", store_manager.find_shelf(shelf.shelf_id))
	print("Shelf capacity: ", shelf.shelf_capacity)
	print("Items on shelf: ", shelf.items_on_shelf)
	
	if store_manager.player_restock(item_id, quantity, shelf.shelf_id):
		print("Initial stock: ", item_id, " = ", quantity)
	else:
		hide_product()
		print("Failed to stock: ", item_id)
	
func setup_interaction() -> void:
	var interactable: InteractableObject = null
	
	for child in get_children():
		if child is InteractableObject:
			interactable = child
			break
	
	if interactable == null:
		interactable = InteractableObject.new()
		interactable.name = "interactable_object"
		add_child(interactable)
	
	interactable.prompt_text = "Pick up " + item_id.capitalize()
	interactable.interaction_target = self
	interactable.interaction_method = "pickup"	
	
func _return_to_backroom() -> bool:
	if not is_instance_valid(inventory) or not is_instance_valid(store_manager):
		return false

	if not inventory.remove_item(item_id, 1):
		return false

	if store_manager.add_stock(item_id, 1):
		return true

	inventory.add_item(item_id, 1)
	return false
