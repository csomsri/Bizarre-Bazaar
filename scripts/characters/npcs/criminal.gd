# NPC Logic: Extends Gunners class, now criminal
class_name Criminal
extends Gunner

@onready var fight_gun: Node3D = $FightGun
var is_robbing: bool = false

# On fight start up get the fight dialogue
func _init() -> void:
	first_fight_dialogue = CustomerPersonalities.CRIMINAL_FIGHT_INTRO


func _ready() -> void:
	super._ready()
	shot_ray.set_collision_mask_value(9, true)


# Fight police if shot by police
func react_to_police_shot(officer: CharacterBody3D) -> void:
	if resources.is_dead or is_queued_for_deletion() or leaving_for_closing:
		return
	if fight_target == officer or fight_phase == FightPhase.INTRO:
		return

	if fight_phase == FightPhase.IDLE:
		state_before_confrontation = state
		leave_checkout_line()

	state = State.CONFRONTED
	fight_phase = FightPhase.IDLE
	start_fight(officer)


# At the checkout line, start eh fight
func begin_robbery() -> bool:
	if fight_phase != FightPhase.IDLE:
		return false
		
	if is_robbing or resources.is_dead or is_queued_for_deletion():
		return false

	var suspect := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if not is_instance_valid(suspect):
		return false
	
	# Players can legally kill the mnow
	is_robbing = true
	legal_kill = true
	state_before_confrontation = state
	state = State.CONFRONTED
	velocity = Vector3.ZERO

	if is_instance_valid(checkout_line):
		checkout_line.remove_customer(self)

	checkout_slot = -1
	start_fight(suspect)
	return true


func start_fight(target: CharacterBody3D) -> void:
	await super.start_fight(target)

	if fight_phase != FightPhase.IDLE and fight_phase != FightPhase.INTRO:
		_attach_fight_gun()
		fight_gun.show()


func end_fight() -> void:
	fight_gun.hide()
	is_robbing = false
	super.end_fight()


func leave_for_closing_cutscene() -> void:
	fight_gun.hide()
	super.leave_for_closing_cutscene()


# Attaches the gun to the right wrist of the model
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
