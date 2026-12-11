extends MeshInstance3D

var player: Node3D
var angle: float
var radius: float
var speed: float
var height: float


func _ready() -> void:
	angle = randf_range(0.0, TAU)
	radius = randf_range(3.0, 6.0)
	speed = randf_range(0.3, 0.8)
	height = randf_range(1.0, 3.0)


func _process(delta: float) -> void:
	angle += delta * speed

	global_position = player.global_position + Vector3(
		cos(angle) * radius,
		height + sin(angle * 3.0) * 0.4,
		sin(angle) * radius
	)

	look_at(player.global_position + Vector3.UP * 1.5)
