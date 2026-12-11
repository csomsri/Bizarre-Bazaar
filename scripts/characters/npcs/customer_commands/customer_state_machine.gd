# NPC Logic: All NPCS States
class_name CustomerStateMachine
extends RefCounted

const State = CustomerStates.State


# Update function for customer states
func tick(customer, delta: float) -> void:
	match customer.state:
		State.FOLLOWING_ROUTE:
			customer._follow_route()

		State.WALKING_TO_ENTRANCE, State.WALKING_INTO_STORE, \
		State.WALKING_TO_SHELF, State.WALKING_TO_CHECKOUT, \
		State.WALKING_TO_EXIT, State.LEAVING:
			customer.update_movement()

		State.BROWSING:
			customer.wait_remaining -= delta
			if customer.wait_remaining <= 0.0:
				customer._finish_browse_stop()

		State.WAITING_IN_CHECKOUT_LINE:
			customer.checkout_command.update_slot(customer)

		State.CHECKING_OUT:
			customer.checkout_command.tick(customer, delta)


# When reaching a destination, match states
func on_destination_reached(customer) -> void:
	match customer.state:
		State.WALKING_TO_ENTRANCE:
			customer._walk_through_entrance()
		
		State.WALKING_INTO_STORE:
			customer._go_to_next_shelf()

		State.WALKING_TO_SHELF:
			customer.wait_remaining = customer.browse_command.execute()
			customer.state = State.BROWSING

		State.WALKING_TO_CHECKOUT:
			customer.checkout_command.on_arrival(customer)

		State.WALKING_TO_EXIT:
			customer.go_to(customer.exit_position.global_position, State.LEAVING)

		State.LEAVING:
			var car_marker: Marker3D = customer.parked_car_marker
			if not customer.heading_to_parked_car and is_instance_valid(car_marker):
				customer.heading_to_parked_car = true
				customer.go_to(car_marker.global_position, State.LEAVING)
			else:
				customer.finish_exit()
