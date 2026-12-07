class_name PettyAggressiveBehavior
extends Node3D

@export var punch_damage: float = 10.0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var punch_area: Area3D = $PunchArea
@onready var punch_flash := $PunchArea.get_node_or_null("Flash") as MeshInstance3D

var punch_window_open: bool = false
var punch_hit_player: bool = false


func _ready() -> void:
	close_punch_window()

# just goes and play attack
func play_attack() -> void:
	var thief := get_parent() as Node3D
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(thief) or not is_instance_valid(player):
		return

	if not animation_player.has_animation("punch"):
		push_warning("PettyAggresive: Needs a  punch animation.")
		return

	var facing := player.global_position - thief.global_position
	facing.y = 0.0
	if facing.length_squared() > 0.01:
		thief.look_at(thief.global_position + facing, Vector3.UP)

	punch_hit_player = false
	close_punch_window()
	animation_player.play("punch")
	await animation_player.animation_finished
	close_punch_window()


func _physics_process(_delta: float) -> void:
	if not punch_window_open or punch_hit_player:
		return

	for body in punch_area.get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			punch_hit_player = true
			body.call("take_damage", punch_damage)
			break

# Hit box activation
func open_punch_window() -> void:
	punch_window_open = true
	if is_instance_valid(punch_flash):
		punch_flash.show()


func close_punch_window() -> void:
	punch_window_open = false
	if is_instance_valid(punch_flash):
		punch_flash.hide()
