# NPC Logic: Handles the customers' queue in checkout line
class_name CheckoutLine
extends StaticBody3D

signal scanning_changed
signal paid(amount: float)

# Exports
@export var store_manager: StoreManager
@export var counter: Marker3D
@export var queue_entry: Marker3D
@export var spacing: float = 1.5
@export var clear_distance: float = 1.25
@export var item_start: Marker3D
@export var register_position: Marker3D
@export var item_spacing: float = -0.25

# Line attributes
var line: Array[Node3D] = []
var leaving_customer: Node3D
var current_customer: Node3D
var items_on_counter: Array[String] = []
var item_nodes: Array[Node3D] = []
var scanned: int = 0
var total: float = 0.0

# Join a line by adding to the customer queue
func join(customer: Node3D) -> void:
	if line.has(customer):
		return

	line.append(customer)
	customer.tree_exited.connect(remove_customer.bind(customer), CONNECT_ONE_SHOT)


func get_spot(customer: Node3D) -> int:
	return line.find(customer)


func get_spot_position(slot: int) -> Vector3:
	var backwards := counter.global_transform.basis.z
	backwards.y = 0.0
	return counter.global_position + backwards.normalized() * spacing * slot


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(counter) or not is_instance_valid(leaving_customer):
		return

	var offset := leaving_customer.global_position - counter.global_position
	offset.y = 0.0
	if offset.length() >= clear_distance:
		remove_customer(leaving_customer)


# Serve customers in the front of the line
func _can_serve_customer() -> bool:
	if not is_instance_valid(counter) or line.is_empty():
		return false

	if is_instance_valid(leaving_customer):
		return false

	var customer := line[0]
	return is_instance_valid(customer) and customer.call("is_ready_for_checkout") == true


# Player select wallet
func _selected_wallet_amount() -> float:
	if not is_instance_valid(store_manager):
		return 0.0

	var player := get_tree().get_first_node_in_group("player")
	if not is_instance_valid(player) or not player.has_method("get_wallet_amount"):
		return 0.0

	return float(player.call("get_wallet_amount"))


# Can pickup money if serve customer or wallet
func can_pickup() -> bool:
	return _selected_wallet_amount() > 0.0 or _can_serve_customer()


# Interaction handeling for checkout
func get_interaction_prompt() -> String:
	var amount := _selected_wallet_amount()
	if amount > 0.0:
		return "Deposit $%.2f" % amount

	if not _can_serve_customer():
		return ""
	if current_customer != line[0]:
		return "Begin Checkout"
	if scanned < items_on_counter.size():
		return "Scan %s (%d/%d) | $%.2f" % [items_on_counter[scanned],
		scanned, items_on_counter.size(), total]
	return "Complete Payment"


# Update queue
func serve_next_customer() -> void:
	if _selected_wallet_amount() > 0.0:
		var player := get_tree().get_first_node_in_group("player")
		player.call("deposit_wallet", store_manager)
		return

	if not _can_serve_customer():
		return

	var customer := line[0]
	if(current_customer != customer):
		reset()
		
		if customer.has_method("begin_robbery"):
			if customer.call("begin_robbery") == true:
				return
		start(customer)
		return
	

	if(scanned < items_on_counter.size()):
		scan_item()
		return
	if(customer.call("pay_for_checkout") != true):
		return
		
	leaving_customer = customer
	customer.call("complete_checkout")
	paid.emit(total)
	reset()
	
	
func remove_customer(customer: Node3D) -> void:
	line.erase(customer)
	
	if(current_customer == customer):
		reset()
		
	if leaving_customer == customer:
		leaving_customer = null
		
		
func get_entry_position() -> Vector3:
	return get_spot_position(line.size())
	
	
func start(customer: Node3D) -> void:
	current_customer = customer
	
	items_on_counter.clear()
	scanned = 0
	total = 0.0

	

	print("starting checkout for", customer.name)
	var inventory: Inventory = customer.resources.inventory
	
	for item_id in inventory.items:
		for i in range(inventory.items[item_id]):
			items_on_counter.append(item_id)
	
	for i in range(items_on_counter.size()):
		spawn_item(items_on_counter[i],i)
		
	scanning_changed.emit()
	

# Player manual scanning of items
func scan_item() -> bool:
	if not is_instance_valid(current_customer):
		return false
	if scanned >= items_on_counter.size():
		return false
	var item_id := items_on_counter[scanned]
	var price: float = store_manager.get_price(item_id)
	
	if price < 0.0:
		return false
	
	if scanned < item_nodes.size():
		if is_instance_valid(item_nodes[scanned]):
			item_animation(item_nodes[scanned])
	
	total += price
	scanned += 1
	
	print("Scanned: ", item_id)
	print("Progress: ", scanned, "/", items_on_counter.size())
	print("Total: $%.2f" % total)
	scanning_changed.emit()
	return true
	
	
func reset() -> void:
	current_customer = null
	items_on_counter.clear()
	scanned = 0
	total = 0.0
	
	for item in item_nodes:
		if is_instance_valid(item):
			item.queue_free()
	
	item_nodes.clear()
	scanning_changed.emit()


# Move items one position to another
func item_animation(item: Node3D) -> void:
	var tween := item.create_tween()
	tween.tween_property(item,"global_position",register_position.global_position,0.3)
	tween.tween_callback(item.queue_free)
	
	
func spawn_item(item_id: String, index: int) -> void:
	for product in get_tree().get_nodes_in_group("products"):
		if product.item_id.to_lower() != item_id.to_lower():
			continue
		
		if product.item_to_hold == null:
			continue
		
		var item := product.item_to_hold.instantiate() as Node3D
		
		add_child(item)
		
		item.global_position = item_start.to_global(Vector3(index*item_spacing,0,0))
		item.scale *= product.scale_item
		item_nodes.append(item)
		return
	
	item_nodes.append(null)
