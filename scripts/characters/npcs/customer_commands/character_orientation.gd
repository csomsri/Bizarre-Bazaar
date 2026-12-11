# NPC Animations: This is used to make the wobble and turning logic
class_name CharacterOrientation
extends RefCounted

var _body: Node3D
var _mesh: Node3D
var _rest_roll: float
var _walk_phase: float = 0.0


func _init(body: Node3D, mesh: Node3D) -> void:
	_body = body
	_mesh = mesh
	_rest_roll = mesh.rotation.z


# Turn towards a target
func turn_toward(direction: Vector3, turn_speed: float, delta: float) -> void:
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		return

	var target_yaw := atan2(-direction.x, -direction.z)
	var weight := 1.0 - exp(-turn_speed * delta)
	_body.global_rotation.y = lerp_angle(_body.global_rotation.y, target_yaw, weight)


# This function is made specifically with AI assistance
func update_walk_wobble(
	travel: Vector3,
	wobble_degrees: float,
	cycles_per_meter: float,
	delta: float
) -> void:
	travel.y = 0.0
	var speed := travel.length()
	var target_roll := _rest_roll

	if speed > 0.1:
		_walk_phase += speed * delta * cycles_per_meter * TAU
		target_roll += sin(_walk_phase) * deg_to_rad(wobble_degrees)
	else:
		_walk_phase = 0.0

	var weight := 1.0 - exp(-12.0 * delta)
	_mesh.rotation.z = lerp_angle(_mesh.rotation.z, target_roll, weight)
