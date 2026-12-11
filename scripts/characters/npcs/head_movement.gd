# NPC Animation: Thiefs will look left and right 
extends SkeletonModifier3D

var head_angle := 0.0
var head_tween: Tween

func _process_modification() -> void:
	var skeleton = get_skeleton()
	var head_id = skeleton.find_bone("Head")

	if head_id == -1:
		return

	var original = skeleton.get_bone_pose_rotation(head_id)
	var offset = Quaternion(Vector3.UP, deg_to_rad(head_angle))

	skeleton.set_bone_pose_rotation(head_id, original * offset)


func look_around():
	if head_tween and head_tween.is_running():
		return

	head_tween = create_tween()
	head_tween.set_trans(Tween.TRANS_SINE)
	head_tween.set_ease(Tween.EASE_IN_OUT)

	head_tween.tween_property(self, "head_angle", -45.0, 0.5)
	head_tween.tween_interval(0.3)
	head_tween.tween_property(self, "head_angle", 45.0, 1.0)
	head_tween.tween_interval(0.3)
	head_tween.tween_property(self, "head_angle", 0.0, 0.5)
