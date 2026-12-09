class_name Cop
extends Gunner

var patrol_laps: int = 1

# Vision
@export var vision_range: float = 8.0
# Sweep through a range
@export_range(1.0, 179.0, 1.0) var vision_angle_degrees: float = 90.0
@onready var vision_ray: RayCast3D = $VisionRay

# If cops catches you doing semi things they will warn you
const WARNINGS = 3

func _ready() -> void:
	patrol_laps = randi_range(1, 2)
	add_to_group("police")
	super._ready()


func player_caught(suspect: CharacterBody3D) -> void:
	if resources.is_dead or is_queued_for_deletion():
		return
	if fight_phase != FightPhase.IDLE:
		return

	# Save the patrol state so Gunner.end_fight() can restore it
	state_before_confrontation = state
	state = State.CONFRONTED
	start_fight(suspect)



func on_destination_reached() -> void:
	if state != State.FOLLOWING_ROUTE or leaving_for_closing:
		super.on_destination_reached()
		return

	# Finish based on patrol laps, independent of the shopping lis
	if route_progress.advance(route, false, patrol_laps):
		_go_to_waypoint()
	else:
		finish_shopping()


func finish_shopping() -> void:
	# The inherited exit states handle the outside marker and parked car
	if is_instance_valid(exit_approach):
		go_to(exit_approach.global_position, State.WALKING_TO_EXIT)
		return

	go_to(exit_position.global_position, State.LEAVING)
	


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


func _follow_route() -> void:
	if ShiftMgr.player_wanted_level > 0:
		var suspect := get_tree().get_first_node_in_group("player") as CharacterBody3D
		if is_instance_valid(suspect) and can_see(suspect):
			player_caught(suspect)
			return

	update_movement()
