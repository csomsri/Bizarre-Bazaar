class_name CustomerStateMachine
extends RefCounted

const State = CustomerStates.State

# Tick == Update
func tick(customer, delta: float) -> void:
	match customer.state:
		State.FOLLOWING_ROUTE:
			customer._follow_route()

		State.WALKING_TO_AISLE_ENTRANCE, State.WALKING_IN_AISLE, \
		State.RETURNING_FROM_AISLE, State.WALKING_TO_CHECKOUT, \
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


func on_destination_reached(customer) -> void:
	match customer.state:
		State.FOLLOWING_ROUTE:
			var has_next_stop: bool = customer.route_progress.advance(
				customer.route,
				customer.shopping_list.is_complete(),
				customer.max_tour_laps
			)
			if has_next_stop:
				customer._go_to_waypoint()
			else:
				customer.finish_shopping()

		State.WALKING_TO_AISLE_ENTRANCE:
			customer._go_to_target_shelf()

		State.WALKING_IN_AISLE:
			customer.wait_remaining = customer.browse_command.execute()
			customer.state = State.BROWSING

		State.RETURNING_FROM_AISLE:
			customer.route_progress.rejoining_walkway = true
			customer._go_to_waypoint()

		State.WALKING_TO_CHECKOUT:
			customer.checkout_command.on_arrival(customer)

		State.WALKING_TO_EXIT:
			customer.go_to(customer.exit_position.global_position, State.LEAVING)

		State.LEAVING:
			var car_marker: Marker3D = customer.parked_car_marker

			if not customer.heading_to_parked_car and is_instance_valid(car_marker):
				customer.heading_to_parked_car = true
				customer.go_to(car_marker.global_position, State.LEAVING)
				return

			

			customer.finish_exit()
