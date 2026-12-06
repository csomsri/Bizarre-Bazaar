class_name CheckoutLine
extends StaticBody3D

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


func can_pickup() -> bool:
	if not is_instance_valid(counter) or line.is_empty():
		return false

	if is_instance_valid(leaving_customer):
		return false

	var customer := line[0]
	return is_instance_valid(customer) and customer.call("is_ready_for_checkout") == true


func serve_next_customer() -> void:
	if not can_pickup():
		return
	
	# Customer is at the front of the line
	var customer := line[0]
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
