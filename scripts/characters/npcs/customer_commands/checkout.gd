# NPC Logic: Puts customers into the checkout line
class_name CheckoutCommand
extends Resource

const State = CustomerStates.State

@export var wait_seconds: float = 2.0


# Checking out based on wait time
func execute() -> float:
	return maxf(0.0, wait_seconds)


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
	
	# Check out slots and place customer at the slot behind
	customer.checkout_slot = next_slot
	var destination: Vector3 = customer.checkout_line.get_spot_position(next_slot)
	customer.go_to(destination, State.WALKING_TO_CHECKOUT)


# Customer goes to the checkout position and also joins the line
func start_checkout(customer) -> void:
	var destination: Vector3 = customer.checkout_position.global_position
	if has_line(customer):
		var entry: Marker3D = customer.checkout_line.queue_entry
		if is_instance_valid(entry):
			destination = entry.global_position

	customer.go_to(destination, State.WALKING_TO_CHECKOUT)


# On arrival
func on_arrival(customer) -> void:
	# If no line, check out
	if not has_line(customer):
		customer.wait_remaining = execute()
		customer.state = State.CHECKING_OUT
		return
	
	# -1 Means last
	if customer.checkout_slot == -1:
		customer.checkout_line.join(customer)
		update_slot(customer)
		return
	
	# Front of line = 0
	if customer.checkout_slot == 0:
		customer.state = State.CHECKING_OUT
	else:
		customer.state = State.WAITING_IN_CHECKOUT_LINE


# Update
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
	

# Customer now has to pay
func pay(customer) -> bool:
	if not is_ready(customer):
		print("Checkout: Customer not ready.")
		return false
		
	var inventory: Inventory = customer.resources.inventory
	if inventory.basket_paid:
		print("Checkout: Customer already paid.")
		return false
	
	# Maybe should be false
	if inventory.items.is_empty():
		return true
		
	var store_manager = customer.store_manager
	if not is_instance_valid(store_manager):
		push_warning("Checkout: Customer has no store_manager.")
		return false
	
	var total_price: float = 0.0
	for item_id in inventory.items:
		var price = store_manager.get_price(item_id)
		if price < 0.0:
			push_warning("Checkout: Invalid item price, less than 0.0.")
			return false
			
		total_price += price * inventory.items[item_id]
	
	
	var wallet: Wallet = customer.resources.wallet
	if not wallet._give_money(total_price):
		print("%s cannot afford the $%.2f basket." % [customer.name, total_price])
		return false	 	
	
	store_manager.store_wallet._add_money(total_price)
	inventory.basket_paid = true
	
	print("%s paid $%.2f | Wallet: $%.2f | Store Cash: $%.2f" %
		  [customer.name, total_price, wallet.check_balance(), 
		   store_manager.store_wallet.check_balance()]
		  )
	
	return true
