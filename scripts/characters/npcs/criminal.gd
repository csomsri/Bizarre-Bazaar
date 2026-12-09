class_name Criminal
extends Gunner

var is_robbing: bool = false


func begin_robbery() -> bool:
	if is_robbing or resources.is_dead or is_queued_for_deletion():
		return false

	var suspect := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if not is_instance_valid(suspect):
		return false

	is_robbing = true
	legal_kill = true
	state_before_confrontation = state
	state = State.CONFRONTED
	velocity = Vector3.ZERO

	if is_instance_valid(checkout_line):
		checkout_line.remove_customer(self)

	checkout_slot = -1
	_run_robbery(suspect)
	return true


func _run_robbery(suspect: CharacterBody3D) -> void:
	await show_dialogue(customer_name, "Open the register. Now.")

	if resources.is_dead or is_queued_for_deletion():
		return

	if not is_instance_valid(suspect):
		end_fight()
		return

	start_fight(suspect)


func end_fight() -> void:
	super.end_fight()

	is_robbing = false
	legal_kill = false

	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
		return

	go_to(exit_position.global_position, State.LEAVING)
