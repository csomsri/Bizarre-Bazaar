# Shelve Logic: Handles Interaction and Item pdates
extends Node3D

@export var item_id: String
@export var shelf : Shelf
@export var store_manager: StoreManager
@export var item_to_hold: PackedScene
@export var scale_item: float = 1.0
# Initial Quantity in the Shelf, Make sure its less than JSON quantity
@export var initial_shelf_quantity: int = 10
# R only restocks while the player is within this distance of the stack
@export var restock_range := 5.0

# Range is measured from the stack's collider (what the player aims at), not the node's origin
var _range_point: Node3D = null

# UI/Interactions: products need access to inventory node
# Inventory is a direct child of Terrain (not Player)
@onready var inventory: Inventory = _find_player_inventory()

var stock_visuals: Array[Node3D] = []
@onready var product_visuals: MultiMeshInstance3D = get_node_or_null("ProductVisuals")

# The popup this stack shows when the player looks at it
var _interactable: InteractableObject = null
# Single-player game, so the player is found once
var _player: Node3D = null


func _ready() -> void:
	# Hotbar
	add_to_group("products")
	_player = get_tree().get_first_node_in_group("player") as Node3D

	if not is_instance_valid(shelf) or item_id.is_empty():
		return

	shelf.set_item_id(item_id)
	setup_interaction()
	var shapes := find_children("*", "CollisionShape3D", true, false)
	_range_point = (shapes[0] as Node3D) if not shapes.is_empty() else self
	
	
	# Find what 3D item is supposed to render based via tree
	for child in find_children("*", "Node3D", true, false):
		if child.is_in_group("stock_visual"):
			stock_visuals.append(child as Node3D)

	shelf.stock_changed.connect(_shelf_stock_changed, CONNECT_DEFERRED)
	# The menu text depends on what the player carries
	if inventory != null:
		inventory.inventory_changed.connect(update_prompt)

	_set_stock_visible()
	update_prompt()
	call_deferred("initial_stock")


# R: restock this shelf from the player's inventory
func _get_player() -> Node3D:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	return _player


func _range_origin() -> Vector3:
	return _range_point.global_position if _range_point != null else global_position


# R: restock this shelf from the player's inventory
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("reload") or not is_instance_valid(shelf):
		return

	var player := _get_player()
	if not is_instance_valid(player):
		return

	if is_instance_valid(player.held_box):
		if not is_instance_valid(player.current_interactable):
			return

		if player.current_interactable.interaction_target != self:
			return

		if restock_from_box():
			get_viewport().set_input_as_handled()
		return

	if _player_in_range() and restock():
		get_viewport().set_input_as_handled()


# Player in range at set distance
func _player_in_range() -> bool:
	return _range_origin().distance_squared_to(_get_player().global_position) <= restock_range * restock_range


# Update prompt for interaction
func _shelf_stock_changed(changed_item_id: String) -> void:
	if changed_item_id == item_id:
		_set_stock_visible()
		update_prompt()


# One model per unit on the shelf; the whole stack hides when it's empty
func _set_stock_visible() -> void:
	var quantity: int = shelf.shelf_items.get(item_id, 0)

	# Scale the real stock 0-30 up to the number of models 
	var models := ceili(float(quantity * _model_capacity()) / shelf.shelf_capacity)

	if is_instance_valid(product_visuals) and product_visuals.multimesh != null:
		product_visuals.multimesh.visible_instance_count = mini(models, product_visuals.multimesh.instance_count)
	else:
		for index in range(stock_visuals.size()):
			stock_visuals[index].visible = index < models


# How many models this stack shows when completely full
func _model_capacity() -> int:
	# The JSON max_amount from the store manager
	if store_manager != null:
		var json_max :int = store_manager.get_max_amount(item_id)
		if json_max > 0:
			return json_max

	# Otherwise however many models the stack actually contains
	if is_instance_valid(product_visuals) and product_visuals.multimesh != null:
		return product_visuals.multimesh.instance_count
	return stock_visuals.size()


# Player ivnentory as a child of parent
func _find_player_inventory() -> Inventory:
	var player_parent := get_parent()

	while player_parent != null:
		var found := player_parent.get_node_or_null("Inventory") as Inventory
		if found != null:
			return found

		player_parent = player_parent.get_parent()

	return null


# E: takes one item from the shelf into the player's inventory
func pickup() -> void:
	var player := _get_player()

	if is_instance_valid(player) and is_instance_valid(player.held_box):
		return

	if inventory == null:
		return

	if shelf.shelf_items.get(item_id, 0) <= 0:
		return

	if not inventory.add_item(item_id, 1):
		return

	if not shelf.take_item(item_id, 1):
		inventory.remove_item(item_id, 1)


# R: moves as many of this item as fit from the inventory onto the shelf
# Returns true if anything was moved
func restock() -> bool:
	if inventory == null or shelf == null:
		return false

	var held: int = inventory.items.get(item_id, 0)
	var space := shelf.shelf_capacity - shelf.items_on_shelf
	var amount := mini(held, space)
	if amount <= 0:
		return false

	# Same order as before: shelf first, then take from the inventory
	if not shelf.add_item(item_id, amount):
		return false

	inventory.remove_item(item_id, amount)
	return true


# Up date shelf stock ammount 
# Restock from player box
func restock_from_box() -> bool:
	var player := _get_player()
	if not is_instance_valid(player) or not is_instance_valid(shelf):
		return false

	var box = player.held_box

	if not is_instance_valid(box):
		return false

	if box.item_id != item_id:
		return false

	if not _player_in_range():
		return false

	var space := shelf.shelf_capacity - shelf.items_on_shelf
	var amount := space

	if amount <= 0:
		return false

	if not shelf.add_item(item_id, amount):
		return false

	box.take_items(amount)
	print("Restocked: ", item_id, " x", amount)
	return true
	

# Find interactable object as as child and setup the intearction
func setup_interaction() -> void:
	for child in get_children():
		if child is InteractableObject:
			_interactable = child
			break

	if _interactable == null:
		_interactable = InteractableObject.new()
		_interactable.name = "interactable_object"
		add_child(_interactable)

	_interactable.interaction_target = self
	_interactable.interaction_method = "pickup"


# The popup text: E only if there's something to take, R only if you can restock
func update_prompt() -> void:
	if _interactable == null:
		return

	var player := _get_player()

	if is_instance_valid(player) and is_instance_valid(player.held_box):
		var box = player.held_box

		if box.is_empty():
			_interactable.prompt_text = "Box is empty"
		elif box.item_id != item_id:
			_interactable.prompt_text = "Wrong product"
		elif shelf.is_full():
			_interactable.prompt_text = "Shelf is full"
		else:
			_interactable.prompt_text = "[R] - Restock Shelf"
		return

	var lines := PackedStringArray()

	if shelf.shelf_items.get(item_id, 0) > 0:
		lines.append("[E] - Take One")

	if inventory != null and not shelf.is_full() and inventory.items.get(item_id, 0) > 0:
		lines.append("[R] - Restock Shelf")

	_interactable.prompt_text = "\n".join(lines)


# Self Explanitory
func hide_product() -> void:
	_set_stock_visible()


# If there are no store manager, tell missing
# Print all avialable stock initially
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


func _return_to_backroom() -> bool:
	if not is_instance_valid(inventory) or not is_instance_valid(store_manager):
		return false

	if not inventory.remove_item(item_id, 1):
		return false

	if store_manager.add_stock(item_id, 1):
		return true

	inventory.add_item(item_id, 1)
	return false
