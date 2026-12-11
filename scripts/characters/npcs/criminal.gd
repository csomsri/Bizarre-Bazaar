class_name Criminal
extends Gunner

@onready var fight_gun: Node3D = $FightGun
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

func start_fight(target: CharacterBody3D) -> void:
	super.start_fight(target)

	if fight_phase != FightPhase.IDLE:
		_attach_fight_gun()
		fight_gun.show()


func end_fight() -> void:
	fight_gun.hide()
	is_robbing = false
	super.end_fight()


func leave_for_closing_cutscene() -> void:
	fight_gun.hide()
	super.leave_for_closing_cutscene()


func _attach_fight_gun() -> void:
	if fight_gun.get_parent() != self or not is_instance_valid(current_model):
		return

	var skeleton := current_model.find_child("Skeleton3D", true, false) as Skeleton3D
	if not is_instance_valid(skeleton) or skeleton.find_bone("Wrist.R") == -1:
		return

	var hand := BoneAttachment3D.new()
	hand.name = "FightGunHand"
	skeleton.add_child(hand)
	hand.bone_name = "Wrist.R"
	fight_gun.reparent(hand, false)
