# NPC Logic: Cop Class, the law enforcement of the game
# This class extends the gunner class
class_name Cop
extends Gunner

# Police will patrol the store
var patrol_laps: int = 1

# Vision
@export var vision_range: float = 8.0
# Sweep through a range
@export_range(1.0, 179.0, 1.0) var vision_angle_degrees: float = 90.0
@onready var vision_ray: RayCast3D = $VisionRay

# Dialogue
@export_multiline var first_weapon_warning: String = CustomerPersonalities.POLICE_FIRST_WARNING
@export_multiline var second_weapon_warning: String = CustomerPersonalities.POLICE_SECOND_WARNING
@export_multiline var third_weapon_warning: String = CustomerPersonalities.POLICE_THIRD_WARNING
@export_multiline var ignored_weapon_warning_dialogue: String = CustomerPersonalities.POLICE_FINAL_WARNING_IGNORED
@export_multiline var cops_help_layer_dialogue: String = CustomerPersonalities.POLICE_CONFRONT_CRIMINAL

# If cops catches you doing semi things they will warn you
const WARNINGS = 3
const WARNING_COOLDOWN_MS: int = 4000

func _init() -> void:
	first_fight_dialogue = CustomerPersonalities.POLICE_FIGHT_INTRO


func _ready() -> void:
	patrol_laps = randi_range(1, 2)
	add_to_group("police")
	super._ready()
	vision_ray.set_collision_mask_value(9, true)
	shot_ray.set_collision_mask_value(9, true)


# Catches a suspect and confronts them by starting fight agaisnt suspect
func player_caught(suspect: CharacterBody3D) -> void:
	if resources.is_dead or is_queued_for_deletion():
		return
	if fight_phase != FightPhase.IDLE:
		return

	# Save the patrol state so Gunner.end_fight() can restore it
	state_before_confrontation = state
	state = State.CONFRONTED
	start_fight(suspect)


# Follow routes
func on_destination_reached() -> void:
	if state != State.FOLLOWING_ROUTE or leaving_for_closing:
		super.on_destination_reached()
		return

	# Finish based on patrol laps, independent of the shopping lis
	if route_progress.advance(route, patrol_laps):
		_go_to_waypoint()
	else:
		finish_shopping()


# Cops don't really shop they jsut patrol
func finish_shopping() -> void:
	# The inherited exit states handle the outside marker and parked car
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
		return

	go_to(exit_position.global_position, State.LEAVING)
	


# This function can see the target by using a vision raycast that sweeps horizontally
# and also vertically
func can_see(target: CharacterBody3D) -> bool:
	if not is_instance_valid(target) or target == self:
		return false

	var aim_point := target.global_position + Vector3.UP
	var offset := aim_point - vision_ray.global_position
	if offset.length_squared() > vision_range * vision_range:
		return false

	# Go through the horizontal offset
	var direction := Vector3(offset.x, 0.0, offset.z).normalized()
	var forward := -global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	
	# A * B = COS(Som
	var minimum_dot := cos(deg_to_rad(vision_angle_degrees * 0.5))
	if forward.dot(direction) < minimum_dot:
		return false

	vision_ray.target_position = vision_ray.to_local(aim_point)
	vision_ray.force_raycast_update()
	
	return vision_ray.get_collider() == target


# If killed a player, play custscene
func fire_shot() -> bool:
	var target := fight_target
	var criminal := target as Criminal
	var hit_player := is_instance_valid(target) and target.is_in_group("player")
	var player_was_alive = hit_player and target.get("health") > 0.0

	if not super.fire_shot():
		return false

	if player_was_alive and is_instance_valid(target) and target.get("health") <= 0.0:
		ShiftMgr.lose_game("arrested")

	if is_instance_valid(criminal) and not criminal.is_queued_for_deletion():
		criminal.react_to_police_shot(self)

	return true


# Follow the route but only sstop if there is a sussy
func _follow_route() -> void:
	var suspect_player := get_tree().get_first_node_in_group("player") as CharacterBody3D
	var gun_is_warranted := false

	for entity in get_tree().get_nodes_in_group("entity"):
		var suspect := entity as Customer
		if not is_instance_valid(suspect) or suspect == self:
			continue
		if suspect.resources.is_dead or suspect.is_queued_for_deletion():
			continue

		var criminal := suspect as Criminal
		var criminal_is_fighting := (
			is_instance_valid(criminal)
			and is_instance_valid(criminal.fight_target)
			and not criminal.fight_target.is_queued_for_deletion()
		)
		var thief := suspect as PettyThief
		var is_fleeing := is_instance_valid(thief) and thief.leaving_without_paying
		var is_fighting := is_instance_valid(thief) and thief.is_fighting

		if not (criminal_is_fighting or is_fleeing or is_fighting):
			continue
		if not can_see(suspect):
			continue

		if criminal_is_fighting or is_fleeing:
			player_caught(suspect)
			return

		gun_is_warranted = true

	if is_instance_valid(suspect_player) and can_see(suspect_player):
		if ShiftMgr.player_wanted_level > 0:
			player_caught(suspect_player)
			return

		if not gun_is_warranted and _check_drawn_gun(suspect_player):
			return

	update_movement()


# Play dialogue on fight startup
func _get_fight_intro(target: CharacterBody3D) -> String:
	if target is Criminal:
		return cops_help_layer_dialogue

	return super._get_fight_intro(target)


# Go back to normal, no more running and fighting
func end_fight() -> void:
	if leaving_for_closing or state_before_confrontation != State.FOLLOWING_ROUTE:
		super.end_fight()
		return

	fight_phase = FightPhase.IDLE
	fight_target = null
	active_combat_marker = null
	velocity = Vector3.ZERO

	state = State.FOLLOWING_ROUTE
	on_destination_reached()


# Cops warning system
# Please replace this wit dialogue!!!!
func _check_drawn_gun(suspect_player: CharacterBody3D) -> bool:
	if not suspect_player.controls_enabled:
		return false
	if not suspect_player.get("weapon_selected"):
		return false
	if not is_instance_valid(suspect_player.get("equipped_gun")):
		return false
	if Time.get_ticks_msec() < ShiftMgr.next_gun_warning_at:
		return false

	var final_warning_ignored := ShiftMgr.player_gun_warnings >= WARNINGS
	if not final_warning_ignored:
		ShiftMgr.player_gun_warnings += 1

	_play_weapon_warning(suspect_player, final_warning_ignored)
	return true


# Three warnings for players to put away weapons
func _play_weapon_warning(suspect_player: CharacterBody3D, final_warning_ignored: bool) -> void:
	var line := ignored_weapon_warning_dialogue
	if not final_warning_ignored:
		var warning_lines: Array[String] = [
			first_weapon_warning,
			second_weapon_warning,
			third_weapon_warning,
		]
		line = warning_lines[ShiftMgr.player_gun_warnings - 1]

	await _play_combat_cutscene(line)
	ShiftMgr.next_gun_warning_at = Time.get_ticks_msec() + WARNING_COOLDOWN_MS

	if final_warning_ignored and is_instance_valid(suspect_player):
		player_caught(suspect_player)
		

func _start_store_visit() -> void:
	_go_to_waypoint()
