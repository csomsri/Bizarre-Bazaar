# NPC Logic: Aggresive behavior from petty thief
class_name PettyAggressiveBehavior
extends Node3D

# ANiamtons and attacking
@export var animation_player: AnimationPlayer
@export var punch_damage: float = 10.0
@export var attack_range: float = 1.5
@export var chase_timeout: float = 5.0
@export_range(0.0, 1.0) var low_health_fraction: float = 0.25

# Punch
@onready var thief := get_parent() as Customer
@onready var punch_area: Area3D = $PunchArea
@onready var punch_flash := punch_area.get_node_or_null("Flash") as MeshInstance3D

# Chasing player
@export var chase_speed_multiplier: float = 1.5
var will_run: bool = randf() < 0.5
var chasing: bool = false
var chase_timed_out: bool = false

# Player
var _player: Node3D
var _hit_window_open: bool = false
var _hit_player: bool = false


func _ready() -> void:
	close_punch_window()


# Threshold health
func reached_low_health() -> bool:
	var max_health := maxf(1.0, thief.resources.max_health)
	return float(thief.resources.health) / max_health <= low_health_fraction


# Fight Sequence: Left right, roll left irgh
func fight_sequence() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	chase_timed_out = false
	
	# Function pointers????
	var moves: Array[Callable] = [
		left_punch, right_punch, roll, left_kick, right_kick
	]
	
	# Go thorugh each move
	while _can_fight():
		for move in moves:
			if not (await walk_towards_player()):
				return

			if not (await move.call()):
				return


func walk_towards_player() -> bool:
	if not _can_fight(): 	
		return false

	var elapsed := 0.0
	chasing = true
	thief.navigation.target_position = _player.global_position

	while _can_fight() and _distance_to_player() > attack_range:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
		if elapsed >= chase_timeout:
			chase_timed_out = _can_fight() and _distance_to_player() > attack_range
			break

	chasing = false
	thief.velocity = Vector3.ZERO
	return _can_fight() and _distance_to_player() <= attack_range


func update_chase() -> void:
	if not chasing or not _can_fight():
		return

	if thief.navigation.target_position.distance_squared_to(_player.global_position) > 0.25:
		thief.navigation.target_position = _player.global_position

	thief.update_movement()
	thief.velocity *= chase_speed_multiplier
	_face_player()


func left_punch() -> bool:
	return await _play_clip(&"Punch_Left")


func right_punch() -> bool:
	return await _play_clip(&"Punch_Right")


func roll() -> bool:
	return await _play_clip(&"Roll")


func left_kick() -> bool:
	return await _play_clip(&"Kick_Left")


func right_kick() -> bool:
	return await _play_clip(&"Kick_Right")


func _play_clip(clip: StringName) -> bool:
	if not _can_fight():
		return false

	if animation_player == null or not animation_player.has_animation(clip):
		push_warning("Petty thief is missing animation: %s" % clip)
		return false

	if animation_player.get_animation(clip).loop_mode != Animation.LOOP_NONE:
		push_warning("Petty thief attack animation must not loop: %s" % clip)
		return false

	_face_player()
	_hit_player = false
	close_punch_window()

	var clip_length := animation_player.get_animation(clip).length
	var can_hit := clip != &"Roll"
	animation_player.play(clip)

	while animation_player.is_playing() and animation_player.current_animation == clip:
		if not _can_fight():
			animation_player.stop()
			break

		var progress := animation_player.current_animation_position / maxf(clip_length, 0.001)
		var should_open := can_hit and progress >= 0.35 and progress < 0.60

		if should_open and not _hit_window_open:
			open_punch_window()
		elif not should_open and _hit_window_open:
			close_punch_window()

		await get_tree().physics_frame

	close_punch_window()
	return _can_fight()


func _physics_process(_delta: float) -> void:
	if not _hit_window_open or _hit_player:
		return

	if not _can_fight():
		close_punch_window()
		return

	for body in punch_area.get_overlapping_bodies():
		if body == _player and body.has_method("take_damage"):
			_hit_player = true
			body.call("take_damage", punch_damage)
			break


func open_punch_window() -> void:
	_hit_window_open = true
	if is_instance_valid(punch_flash):
		punch_flash.show()


# They are so strong they have black flash
func close_punch_window() -> void:
	_hit_window_open = false
	if is_instance_valid(punch_flash):
		punch_flash.hide()


# Fighting conditions
func _can_fight() -> bool:
	return (
		is_instance_valid(_player)
		and not thief.resources.is_dead
		and not thief.is_queued_for_deletion()
		and not reached_low_health()
		and not thief.leaving_for_closing
		and not thief.fleeing_from_gunfire
	)


func _distance_to_player() -> float:
	var offset := _player.global_position - thief.global_position
	offset.y = 0.0
	return offset.length()


# Face Palyer
func _face_player() -> void:
	var direction := _player.global_position - thief.global_position
	direction.y = 0.0
	if direction.length_squared() > 0.01:
		thief.look_at(thief.global_position + direction, Vector3.UP)
