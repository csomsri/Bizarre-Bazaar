class_name CheckoutLine
extends StaticBody3D

# Store
@export var store_manager: StoreManager

# Queue Entry Spot
@export var counter: Marker3D
@export var queue_entry: Marker3D
@export var spacing: float = 1.5
@export var clear_distance: float = 1.25

var line: Array[Node3D] = []
var leaving_customer: Node3D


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

# 
func _can_serve_customer() -> bool:
	if not is_instance_valid(counter) or line.is_empty():
		return false

	if is_instance_valid(leaving_customer):
		return false

	var customer := line[0]
	return is_instance_valid(customer) and customer.call("is_ready_for_checkout") == true


func _selected_wallet_amount() -> float:
	if not is_instance_valid(store_manager):
		return 0.0

	var player := get_tree().get_first_node_in_group("player")
	if not is_instance_valid(player) or not player.has_method("get_wallet_amount"):
		return 0.0

	return float(player.call("get_wallet_amount"))


# sdasdas
func can_pickup() -> bool:
	return _selected_wallet_amount() > 0.0 or _can_serve_customer()


func get_interaction_prompt() -> String:
	var amount := _selected_wallet_amount()
	if amount > 0.0:
		return "Deposit $%.2f" % amount

	return "Check out customer"


func serve_next_customer() -> void:
	if _selected_wallet_amount() > 0.0:
		var player := get_tree().get_first_node_in_group("player")
		player.call("deposit_wallet", store_manager)
		return

	if not _can_serve_customer():
		return

	var customer := line[0]
	if customer.has_method("begin_robbery"):
		if customer.call("begin_robbery") == true:
			return
	
	if customer.call("pay_for_checkout") != true:
		return

	leaving_customer = customer
	customer.call("complete_checkout")

func remove_customer(customer: Node3D) -> void:
	line.erase(customer)
	if leaving_customer == customer:
		leaving_customer = null
		
		
func get_entry_position() -> Vector3:
	return get_spot_position(line.size())
