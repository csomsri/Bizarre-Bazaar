class_name Phone
extends Node3D

# TODO: pass in through specs
const RING_ANGLE :=0.1 
const RING_STEP:= 0.04 
const SHAKE_COUNT := 20
const RING_PAUSE:= 1.5

@export var handset:MeshInstance3D

var ring_sound: AudioStreamPlayer3D
var clank_sound: AudioStreamPlayer3D

var _rest_rotation:Vector3
var _rest_position:Vector3
var _ring_tween:Tween

func _ready() -> void:
	ring_sound = $RingSound
	clank_sound = $ClankSound
	_rest_position = handset.position
	_rest_rotation = handset.rotation
	

func start_ringing() -> void:
	stop_ringing() # prevent double ringing
	_ring_tween = create_tween().set_loops()
	
	_ring_tween.tween_callback(ring_sound.play)

	# phone shakes per ring
	for i in SHAKE_COUNT:
		_ring_tween.tween_property(handset, "rotation:z", _rest_rotation.z + RING_ANGLE, RING_STEP)
		_ring_tween.tween_property(handset, "rotation:z", _rest_rotation.z - RING_ANGLE, RING_STEP)

	# settle back, then pause before the next ring
	_ring_tween.tween_property(handset, "rotation:z", _rest_rotation.z, RING_STEP)
	_ring_tween.tween_interval(RING_PAUSE)
	
func stop_ringing() -> void:
	if _ring_tween:
		_ring_tween.kill()
		_ring_tween = null
	handset.rotation = _rest_rotation

	ring_sound.stop()
	clank_sound.play()
