extends Node

@export var snowman_model: Node3D
@export var sway_degrees: float = 4.0
@export var sway_cycles_per_second: float = 0.6

var rest_roll: float = 0.0
var sway_phase: float = 0.0


func _ready() -> void:
	if snowman_model == null:
		set_process(false)
		return

	rest_roll = snowman_model.rotation.z


func _process(delta: float) -> void:
	sway_phase += delta * sway_cycles_per_second * TAU
	snowman_model.rotation.z = rest_roll + sin(sway_phase) * deg_to_rad(sway_degrees)
