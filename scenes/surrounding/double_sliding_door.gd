
extends Node3D

# Attributes
@export var slide_distance: float = 1.5
@export var slide_duration: float = 0.6

# Animations
@onready var left_door: AnimatableBody3D = $StaticBody3D
@onready var right_door: AnimatableBody3D = $StaticBody3D2

# Objects
@onready var left_panel_shape: CollisionShape3D = $StaticBody3D/CollisionShape3D
@onready var right_panel_shape: CollisionShape3D = $StaticBody3D2/CollisionShape3D2

# Detection
@onready var detection_area: Area3D = $DetectionArea
@onready var door_sound: AudioStreamPlayer3D = $AudioStreamPlayer3D

var left_closed: Vector3
var right_closed: Vector3
var is_open := false
var tween: Tween

# set by cutscenes
var held_open := false 

func _ready():
	left_closed = left_door.position
	right_closed = right_door.position

func _physics_process(_delta: float) -> void:
	# for OpenDoorCommand
	if held_open:
		return
		
	for body in detection_area.get_overlapping_bodies():
		if body.is_in_group("entity"):
			open_doors()
			return

	close_doors()

func open_doors():
	if is_open:
		return

	is_open = true
	if not door_sound.playing:
		door_sound.play(0.7)
	move_doors(true)

# used by OpenDoorCommand
func set_held_open(hold: bool) -> void:
	held_open = hold
	if hold:
		open_doors()
	else:
		close_doors()

func close_doors():
	if not is_open:
		return

	is_open = false
	move_doors(false)


func move_doors(open: bool) -> void:
	if tween:
		tween.kill()

	_set_panel_collision_disabled(true)

	var left_target := left_closed
	var right_target := right_closed

	if open:
		left_target += Vector3(0, 0, -slide_distance)
		right_target += Vector3(0, 0, slide_distance)

	tween = create_tween()
	tween.set_parallel(true)
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(left_door, "position", left_target, slide_duration)
	tween.tween_property(right_door, "position", right_target, slide_duration)

	if not open:
		tween.chain().tween_callback(_set_panel_collision_disabled.bind(false))


func _set_panel_collision_disabled(disabled: bool) -> void:
	left_panel_shape.set_deferred("disabled", disabled)
	right_panel_shape.set_deferred("disabled", disabled)
