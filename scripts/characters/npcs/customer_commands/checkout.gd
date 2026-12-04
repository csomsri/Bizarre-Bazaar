class_name CheckoutCommand
extends Resource

const State = CustomerStates.State

@export var wait_seconds: float = 2.0


# Checking out based on wait time
func execute() -> float:
	return maxf(0.0, wait_seconds)


func start_checkout(customer) -> void:
	if not has_line(customer):
		customer.go_to(
			customer.checkout_position.global_position,
			State.WALKING_TO_CHECKOUT
		)
		return

	customer.checkout_line.join(customer)
	update_slot(customer)


# Enter the line and make a spot
func update_slot(customer) -> void:
	if not has_line(customer):
		customer.go_to(
			customer.checkout_position.global_position,
			State.WALKING_TO_CHECKOUT
		)
		return

	var next_slot: int = customer.checkout_line.get_spot(customer)
	if next_slot < 0 or next_slot == customer.checkout_slot:
		return

	customer.checkout_slot = next_slot
	var destination: Vector3 = customer.checkout_line.get_spot_position(next_slot)
	customer.go_to(destination, State.WALKING_TO_CHECKOUT)


func on_arrival(customer) -> void:
	if not has_line(customer):
		customer.wait_remaining = execute()
		customer.state = State.CHECKING_OUT
	elif customer.checkout_slot == 0:
		customer.state = State.CHECKING_OUT
	else:
		customer.state = State.WAITING_IN_CHECKOUT_LINE


func tick(customer, delta: float) -> void:
	if has_line(customer):
		return

	customer.wait_remaining -= delta
	if customer.wait_remaining <= 0.0:
		customer.complete_checkout()


# Ready to checkout and is in front of line
func is_ready(customer) -> bool:
	return customer.state == State.CHECKING_OUT and customer.checkout_slot == 0


# Once complete, leave
func complete(customer) -> void:
	if customer.state != State.CHECKING_OUT:
		return

	if is_instance_valid(customer.exit_approach):
		customer.go_to(customer.exit_approach.global_position, State.WALKING_TO_EXIT)
		return

	customer.go_to(customer.exit_position.global_position, State.LEAVING)


# Check for a checkout line
func has_line(customer) -> bool:
	return (
		is_instance_valid(customer.checkout_line)
		and is_instance_valid(customer.checkout_line.counter)
	)
