class_name Shelf
extends Node3D

# Update signal
signal stock_changed(changed_item_id: String)
@export var shelf_id: int
@export var shelf_capacity: int = 30
@export var shelf_type: String = "two_shelf"
@export var label_height :float = 3.25
@export var menu_range := 5.0

# UI/Interaction: Adding this for restock task list UI
@export var item_id: String = ""

var shelf_items: Dictionary[String, int] = {}
var items_on_shelf: int = 0
var stock_label : Label3D

var shelf_marker: Marker3D
var _player :Node3D = null



func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	shelf_marker = Marker3D.new()
	shelf_marker.name = "ShelfMarker"
	add_child(shelf_marker)
	shelf_marker.position = Vector3.ZERO
	
	setup_stock_label()
	#setup_interaction()
	#update_restock_prompt()
	
	# Restock Prompt changing based on inventory
	#var inventory: Inventory = _get_inventory()
	#if inventory != null:
		#inventory.inventory_changed.connect(update_restock_prompt)


func _process(delta: float)-> void:
	stock_label.visible = player_in_range()

	
func player_in_range() ->bool:
	return global_position.distance_squared_to(_player.global_position) <= menu_range*menu_range


func get_shelf_position() -> Vector3:
	if is_instance_valid(shelf_marker):
		return shelf_marker.global_position

	return global_position


#  show its name
func set_item_id(id: String) -> void:
	if item_id.is_empty():
		item_id = id
		if is_instance_valid(stock_label):
			update_stock_label()





func add_item(product_id: String, quantity: int = 1) -> bool:
	if product_id.is_empty() or quantity <= 0:
		return false

	if items_on_shelf + quantity > shelf_capacity:
		return false

	shelf_items[product_id] = shelf_items.get(product_id, 0) + quantity
	items_on_shelf += quantity
	
	stock_changed.emit(product_id)
	#update_restock_prompt()
	update_stock_label()
	return true





func is_full() -> bool:
	return items_on_shelf >= shelf_capacity


#func setup_interaction() -> void:
	#var interactable: InteractableObject = null
	#
	#for child in get_children():
		#if child is InteractableObject:
			#interactable = child
			#break
	#
	#if interactable == null:
		#interactable = InteractableObject.new()
		#interactable.name = "InteractableObject"
		#add_child(interactable)
	#
	#interactable.interaction_target = self
	#interactable.interaction_method = "take_one"
	#interactable.prompt_text = "[R] Restock " + item_id.capitalize()
#func _unhandled_input(event: InputEvent) -> void:
	#if  event.is_action_pressed("reload") and player_in_range():
		#if restock_all():
			#get_viewport().set_input_as_handled()
#func update_restock_prompt() -> void:
	#var interactable: InteractableObject = get_node_or_null("InteractableObject")
#
	#if interactable == null: return
#
	#var inventory: Inventory = _get_inventory()
	#var lines := PackedStringArray()
#
	#
	#if items_on_shelf > 0:
		#lines.append("[E] - Take One")
#
	#
	#if not is_full() and inventory != null and inventory.items.get(item_id, 0) > 0:
		#lines.append("[R] - Restock Shelf")
#
	## Empty text means there's nothing to offer
	#interactable.prompt_text = "\n".join(lines)
#func take_one() -> void:
	#if take_item(item_id, 1):
		#var inv: Inventory = _get_inventory()
		## Inventory full: put it back on the shelf
		#if not inv.add_item(item_id, 1):
			#add_item(item_id, 1)
#func restock_all() -> bool:
	#var inv: Inventory = _get_inventory()
	#if inv.is_empty():
		#return false
		#
	#var held : int = inv.items.get(item_id,0)
	#var space := shelf_capacity - items_on_shelf
	#var amount := mini(held,space)
	#if amount <= 0: return false
	#
	#if not add_item(item_id, amount):
		#return false
	#
	#inv.remove_item(item_id, amount)
	#return true
#func _get_inventory() -> Inventory:
	#if not is_instance_valid(_player):
		#_player = get_tree().get_first_node_in_group("player") as Node3D
	#if not is_instance_valid(_player):
		#return null
	#return _player.get_node_or_null("../Inventory") as Inventory





func take_item(product_id: String, quantity: int = 1) -> bool:
	if quantity <= 0 or shelf_items.get(product_id, 0) < quantity:
		return false

	shelf_items[product_id] -= quantity
	items_on_shelf -= quantity

	if shelf_items[product_id] == 0:
		shelf_items.erase(product_id)
	
	stock_changed.emit(product_id)
	#update_restock_prompt()
	update_stock_label()
	return true




func setup_stock_label() -> void:
	stock_label = Label3D.new()
	stock_label.name = "StockLabel"
	stock_label.position = Vector3(0.0, label_height, 0)
	
	#So it always turns to the player
	stock_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	stock_label.pixel_size = 0.01
	stock_label.font_size = 48
	stock_label.outline_size = 12
	add_child(stock_label)
	update_stock_label()
	

#format of 'Item: # in stock / capacity'
func update_stock_label() ->void:
	
	var title := item_id.capitalize() if not item_id.is_empty() else "Shelf"
	stock_label.text = "%s\n%d / %d" %[title, items_on_shelf, shelf_capacity]
	
	if items_on_shelf >= shelf_capacity*.85:
		stock_label.modulate = Color(0.0, 0.703, 0.0, 1.0)
	elif items_on_shelf <= shelf_capacity/4:
		stock_label.modulate = Color(1.0, 0.23, 0.0, 1.0)
	else:
		stock_label.modulate = Color(0.408, 0.769, 0.299, 1.0)
