class_name Gunner
extends Customer

signal shot_fired

enum FightPhase { IDLE, AIMING, RECOVERING }

# Staes
@export var aim_seconds: float = 0.8
@export var recovery_seconds: float = 0.6

# Shooting and Aiming
@export var shoot_animation: StringName = &"Idle_Gun_Shoot"
@export var shot_damage: float = 10.0
@export var shot_range: float = 12.0
@export var shots_per_fight: int = 3
@onready var shot_ray: RayCast3D = $AimRay


var fight_phase: FightPhase = FightPhase.IDLE
var fight_target: CharacterBody3D
var phase_time_left: float = 0.0
var shots_left: int = 0


func start_fight(target: CharacterBody3D) -> void:
	if fight_phase != FightPhase.IDLE:
		return

	if not is_instance_valid(target):
		state = state_before_confrontation
		return

	fight_target = target
	shots_left = maxi(1, shots_per_fight)
	phase_time_left = aim_seconds
	fight_phase = FightPhase.AIMING
	velocity = Vector3.ZERO


func _physics_process(delta: float) -> void:
	if leaving_for_closing or fight_phase == FightPhase.IDLE:
		super._physics_process(delta)
		return

	if resources.is_dead or is_queued_for_deletion():
		return

	if not is_instance_valid(fight_target):
		end_fight()
		return
		
	var direction_to_target := fight_target.global_position - global_position
	orientation.turn_toward(direction_to_target, turn_speed, delta)

	velocity = Vector3.ZERO
	move_and_slide()
	var playing_shot := (
		fight_phase == FightPhase.RECOVERING
		and is_instance_valid(locomotion_player)
		and locomotion_player.current_animation == shoot_animation
		and locomotion_player.is_playing()
	)

	if not playing_shot:
		_update_locomotion_animation()

	phase_time_left -= delta
	if phase_time_left > 0.0:
		return

	match fight_phase:
		FightPhase.AIMING:
			fire_shot()
			shots_left -= 1
			fight_phase = FightPhase.RECOVERING
			phase_time_left = recovery_seconds

		FightPhase.RECOVERING:
			if shots_left <= 0:
				end_fight()
			else:
				fight_phase = FightPhase.AIMING
				phase_time_left = aim_seconds


func fire_shot() -> void:
	var aim_point := fight_target.global_position + Vector3.UP
	if shot_ray.global_position.is_equal_approx(aim_point):
		return

	shot_ray.look_at(aim_point)
	shot_ray.target_position = Vector3.FORWARD * shot_range
	shot_ray.force_raycast_update()
	if is_instance_valid(locomotion_player):
		if locomotion_player.has_animation(shoot_animation):
			locomotion_player.play(shoot_animation, 0.05)
	shot_fired.emit()

	if shot_ray.get_collider() == fight_target:
		fight_target.call("take_damage", shot_damage)


func end_fight() -> void:
	fight_phase = FightPhase.IDLE
	fight_target = null
	state = state_before_confrontation
	
