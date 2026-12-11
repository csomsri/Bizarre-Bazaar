# NPC Logic: Gunner class, fights being handled an aviaalbe for inheritance
# Inherited customer movement
class_name Gunner
extends Customer

signal shot_fired

# Fighting states
enum FightPhase { IDLE, MOVING, STRAFING, AIMING, RECOVERING, INTRO }

# This multiline got replaced
@export_multiline var first_fight_dialogue: String
var _has_started_fight: bool = false

# Attributes
@export var aim_seconds: float = 0.8
@export var recovery_seconds: float = 0.6
@export var strafe_seconds: float = 0.4
@export var strafe_speed: float = 2.8
@export var minimum_firing_distance: float = 3.0
@export var pursuit_game_hours: float = 1.0
@export var pursuit_stuck_seconds: float = 1.0
@export var pursuit_sight_range: float = 24.0
@export var pursuit_speed_multiplier: float = 1.5

# Shooting
@export var shoot_animation: StringName = &"Idle_Gun_Shoot"
@export var shot_damage: float = 10.0
@export var shot_range: float = 12.0
@export var shots_per_fight: int = 3

# Gun logic
@onready var shot_ray: RayCast3D = $AimRay
@onready var gun_shot_sound := get_node_or_null("GunShotSound") as AudioStreamPlayer3D

# Fight
var fight_phase: FightPhase = FightPhase.IDLE
var fight_target: CharacterBody3D
var phase_time_left: float = 0.0
var shots_left: int = 0

# After a set of time just give up
var pursuit_deadline: float = 0.0
var pursuit_grace_seconds: float = 0.0
var last_seen_position: Vector3 = Vector3.ZERO
var strafe_direction: Vector3 = Vector3.ZERO

# Place marker on target
var active_combat_marker: Marker3D
var blocked_combat_markers: Array[Marker3D] = []


# If shooter shoots agunner, the gunner will start fight agaisnt shooter
func react_to_player_shot(shooter: CharacterBody3D) -> void:
	if leaving_for_closing or dialogue_in_progress or fight_phase != FightPhase.IDLE:
		return


	leave_checkout_line()
	state_before_confrontation = state
	state = State.CONFRONTED
	start_fight(shooter)


func start_fight(target: CharacterBody3D) -> void:
	if leaving_for_closing or fight_phase != FightPhase.IDLE:
		return
		
	if resources.is_dead or is_queued_for_deletion():
		return

	if not is_instance_valid(target) or target.is_queued_for_deletion():
		state = state_before_confrontation
		return
	
	# Start of fight play intor line
	var intro_line := _get_fight_intro(target)
	_has_started_fight = true
	if not intro_line.is_empty():
		fight_phase = FightPhase.INTRO
		await _play_combat_cutscene(intro_line)
		fight_phase = FightPhase.IDLE

		if resources.is_dead or is_queued_for_deletion() or leaving_for_closing:
			return
			
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			end_fight()
			return

	fight_target = target
	blocked_combat_markers.clear()
	
	# End fight if duration s too much
	var seconds_per_game_hour := (
		ShiftMgr.shift_duration_seconds / maxf(1.0, float(ShiftMgr.shift_hours))
	)
	pursuit_grace_seconds = pursuit_game_hours * seconds_per_game_hour
	pursuit_deadline = ShiftMgr.current_shift_elapsed + pursuit_grace_seconds
	last_seen_position = target.global_position

	_choose_fight_position()


func _get_fight_intro(_target: CharacterBody3D) -> String:
	if _has_started_fight:
		return ""
	return first_fight_dialogue


func _play_combat_cutscene(line: String) -> void:
	var fight_player := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if not is_instance_valid(fight_player) or not fight_player.controls_enabled:
		return

	var tree := get_tree()
	var cutscene_ui := tree.root.find_child("CutsceneUI", true, false) as CanvasLayer
	if cutscene_ui == null or not cutscene_ui.visible:
		return

	var box := cutscene_ui.get_node_or_null("DialogueBox") as DialogueBox
	var camera := fight_player.view_camera as Camera3D
	if box == null or box.visible or camera == null or not is_instance_valid(dialogue_shot):
		return

	var saved_camera_transform := camera.transform
	var close_dialogue := box.hide_box

	# This callback can restore the player even if the speaker is killed
	var restore_player := func() -> void:
		if is_instance_valid(box):
			if box.continue_pressed.is_connected(close_dialogue):
				box.continue_pressed.disconnect(close_dialogue)
			box.hide_box()

		if is_instance_valid(fight_player):
			if is_instance_valid(camera):
				camera.transform = saved_camera_transform
			fight_player.restore_after_confrontation()
			fight_player.controls_enabled = true

	tree_exiting.connect(restore_player, CONNECT_ONE_SHOT)
	box.continue_pressed.connect(close_dialogue, CONNECT_ONE_SHOT)

	dialogue_in_progress = true
	velocity = Vector3.ZERO
	fight_player.controls_enabled = false
	fight_player.hide_for_confrontation()

	camera.global_transform = dialogue_shot.global_transform
	camera.make_current()
	box.show_box()
	box.show_line(customer_name, line)

	while is_instance_valid(box) and box.is_visible_in_tree():
		await tree.process_frame
		if Input.is_action_just_pressed("skip_cutscene"):
			break

	if tree_exiting.is_connected(restore_player):
		tree_exiting.disconnect(restore_player)
		restore_player.call()

	dialogue_in_progress = false


func _physics_process(delta: float) -> void:
	if leaving_for_closing or fight_phase == FightPhase.IDLE:
		super._physics_process(delta)
		return

	if fight_phase == FightPhase.INTRO or resources.is_dead or is_queued_for_deletion():
		return

	if not is_instance_valid(fight_target) or fight_target.is_queued_for_deletion():
		end_fight()
		return

	var shift_elapsed := ShiftMgr.current_shift_elapsed
	if _target_visible_within(pursuit_sight_range):
		last_seen_position = fight_target.global_position
		pursuit_deadline = shift_elapsed + pursuit_grace_seconds
	elif shift_elapsed >= pursuit_deadline:
		end_fight()
		return

	var toward_target := last_seen_position - global_position
	toward_target.y = 0.0
	velocity = Vector3.ZERO
	phase_time_left -= delta
	
	# Fight cycle
	match fight_phase:
		FightPhase.MOVING:
			_move_during_pursuit()

		FightPhase.STRAFING:
			if phase_time_left > 0.0:
				velocity = strafe_direction * strafe_speed
			else:
				fight_phase = FightPhase.AIMING
				phase_time_left = aim_seconds

		FightPhase.AIMING:
			if phase_time_left <= 0.0:
				if fire_shot():
					shots_left -= 1
					fight_phase = FightPhase.RECOVERING
					phase_time_left = recovery_seconds
				else:
					_choose_fight_position()

		FightPhase.RECOVERING:
			if phase_time_left <= 0.0:
				if shots_left <= 0 or not _has_clear_shot():
					_choose_fight_position()
				else:
					fight_phase = FightPhase.AIMING
					phase_time_left = aim_seconds
	
	# Try to face the player all time during the fight
	var facing := toward_target
	if fight_phase == FightPhase.MOVING and not velocity.is_zero_approx():
		facing = velocity
	if not facing.is_zero_approx():
		orientation.turn_toward(facing, turn_speed, delta)

	move_and_slide()

	if fight_phase == FightPhase.MOVING and is_instance_valid(active_combat_marker):
		_check_pursuit_progress(delta)

	var playing_shot := (
		fight_phase == FightPhase.RECOVERING
		and is_instance_valid(locomotion_player)
		and locomotion_player.current_animation == shoot_animation
		and locomotion_player.is_playing()
	)
	if not playing_shot:
		_update_locomotion_animation()


# Chase player, gunner will run towards them
func _move_during_pursuit() -> void:
	var next_position := navigation.get_next_path_position()

	if navigation.is_navigation_finished():
		if _has_clear_shot():
			_start_strafe()
		elif is_instance_valid(active_combat_marker):
			blocked_combat_markers.append(active_combat_marker)
			_choose_fight_position()
		elif phase_time_left <= 0.0:
			_choose_fight_position()
		return

	if phase_time_left <= 0.0:
		_choose_fight_position()
		return

	var direction := next_position - global_position
	direction.y = 0.0
	velocity = direction.normalized() * movement_speed * pursuit_speed_multiplier


# Plan was to place markers as points of fighting
# Currently unused 
func _choose_fight_position() -> void:
	active_combat_marker = null

	var target_position := last_seen_position
	var best_distance := global_position.distance_to(target_position) - 0.75
	var best_marker: Marker3D
	var navigation_map := navigation.get_navigation_map()
	var arrival_distance := maxf(0.6, navigation.target_desired_distance)

	for node in get_tree().get_nodes_in_group("gunner_combat_marker"):
		var marker := node as Marker3D
		if not is_instance_valid(marker) or blocked_combat_markers.has(marker):
			continue
		if global_position.distance_to(marker.global_position) <= arrival_distance:
			continue

		var distance_to_target := marker.global_position.distance_to(target_position)
		if distance_to_target < minimum_firing_distance or distance_to_target >= best_distance:
			continue

		var path := NavigationServer3D.map_get_path(
			navigation_map,
			global_position,
			marker.global_position,
			true,
			navigation.navigation_layers
		)
		if path.is_empty():
			continue
		if path[path.size() - 1].distance_to(marker.global_position) > 0.75:
			continue

		best_marker = marker
		best_distance = distance_to_target

	if is_instance_valid(best_marker):
		active_combat_marker = best_marker
		go_to(best_marker.global_position, State.CONFRONTED)
		fight_phase = FightPhase.MOVING
		phase_time_left = INF
	elif _has_clear_shot():
		_start_strafe()
	else:
		go_to(target_position, State.CONFRONTED)
		fight_phase = FightPhase.MOVING
		phase_time_left = 0.5


func _check_pursuit_progress(delta: float) -> void:
	var displacement := global_position - last_position
	displacement.y = 0.0

	if displacement.length_squared() >= 0.04:
		last_position = global_position
		stuck_elapsed = 0.0
		return

	stuck_elapsed += delta
	if stuck_elapsed >= pursuit_stuck_seconds:
		blocked_combat_markers.append(active_combat_marker)
		_choose_fight_position()


# Strafe
func _start_strafe() -> void:
	var toward_target := fight_target.global_position - global_position
	toward_target.y = 0.0

	strafe_direction = toward_target.normalized().cross(Vector3.UP)
	if randf() < 0.5:
		strafe_direction = -strafe_direction

	shots_left = maxi(1, shots_per_fight)
	fight_phase = FightPhase.STRAFING
	phase_time_left = strafe_seconds


func _has_clear_shot() -> bool:
	return _target_visible_within(shot_range)


func _target_visible_within(max_distance: float) -> bool:
	var aim_point := fight_target.global_position + Vector3.UP
	var aim_offset := aim_point - shot_ray.global_position

	if aim_offset.is_zero_approx() or aim_offset.length_squared() > max_distance * max_distance:
		return false

	shot_ray.target_position = shot_ray.to_local(aim_point)
	shot_ray.force_raycast_update()
	return shot_ray.get_collider() == fight_target


func fire_shot() -> bool:
	if not is_instance_valid(fight_target) or not _has_clear_shot():
		return false

	if is_instance_valid(locomotion_player) and locomotion_player.has_animation(shoot_animation):
		locomotion_player.play(shoot_animation, 0.05)

	shot_fired.emit()
	if is_instance_valid(gun_shot_sound):
		gun_shot_sound.play()
		
	fight_target.call("take_damage", shot_damage)
	return true


func end_fight() -> void:
	fight_phase = FightPhase.IDLE
	fight_target = null
	active_combat_marker = null
	velocity = Vector3.ZERO
	heading_to_parked_car = false

	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
	else:
		go_to(exit_position.global_position, State.LEAVING)
