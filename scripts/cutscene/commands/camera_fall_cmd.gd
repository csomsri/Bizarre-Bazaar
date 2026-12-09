class_name CameraFallCommand
extends CutsceneCommand

const FLOOR_OFFSET := 0.25 #final camera heigh
const ROTATE_Z_DEG := 75.0 #final camera angle
const ROTATE_X_DEG := -10.0 # forward rotation as camera falls
const SIDE_SHIFT := 0.3 # slides a little sideways while falling

var duration: float

func _init(duration_in: float = 2) -> void:
	duration = duration_in

func execute(ctx: CutsceneContext) -> void:
	var cam := ctx.camera
	
	#put cameara where player camera is
	var player_cam: Camera3D = ctx.player.view_camera
	ctx.camera.global_transform = player_cam.global_transform
	ctx.camera.fov = player_cam.fov
	ctx.camera.make_current()
	
	var start_pos := cam.global_position
	var start_rot := cam.global_rotation
	var end_pos := _end_position(ctx, start_pos)
	var end_rot := _end_rotation(start_rot)
	
	# fall step function (ease in)
	var fall := func(t: float) -> void:
		cam.global_position = start_pos.lerp(end_pos, t)
		cam.global_rotation = start_rot.lerp(end_rot, t)
	
	var tween := ctx.host.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_method(fall, 0.0, 1.0, duration)
	
	# bounce on hitting the ground (first up, then down)
	tween.tween_property(cam, "global_position:y", end_pos.y + 0.06, 0.08).set_ease(Tween.EASE_OUT)
	tween.tween_property(cam, "global_position:y", end_pos.y, 0.12).set_ease(Tween.EASE_IN)
	
	await tween.finished

func skip(ctx: CutsceneContext) -> void:
	var cam := ctx.camera
	
	#put cameara where player camera is
	var player_cam: Camera3D = ctx.player.view_camera
	ctx.camera.global_transform = player_cam.global_transform
	ctx.camera.fov = player_cam.fov
	ctx.camera.make_current()
	
	var start_pos := cam.global_position
	var start_rot := cam.global_rotation
	cam.global_position = _end_position(ctx, start_pos)
	cam.global_rotation = _end_rotation(start_rot)


# near the floor, shifted a bit to the camera's side
func _end_position(ctx: CutsceneContext, start_pos: Vector3) -> Vector3:
	var right := ctx.camera.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	
	var end_pos := start_pos+ right * SIDE_SHIFT
	end_pos.y = ctx.player.global_position.y +FLOOR_OFFSET
	return end_pos

# rotated sideways and slightly donw
func _end_rotation(start_rot: Vector3) -> Vector3:
	return start_rot + Vector3(deg_to_rad(ROTATE_X_DEG), 0.0, deg_to_rad(ROTATE_Z_DEG))
