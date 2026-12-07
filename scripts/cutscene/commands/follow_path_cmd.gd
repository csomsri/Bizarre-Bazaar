class_name FollowPathCommand
extends CutsceneCommand

const STEPS_PER_SECOND := 2 # for walk
const BOB_HEIGHT := 0.05 # for walk

var path_name:String

var duration:float
var is_walk:bool
var end_shot_name:String
var turn_start:float # at which point in tha path start matching camera rotation

func _init(path_name_in:String, duration_in:float, end_shot_name_in:String,turn_start_in:float,is_walk_in:bool=false) -> void:
	path_name = path_name_in	
	duration = duration_in
	is_walk = is_walk_in
	turn_start = turn_start_in
	end_shot_name = end_shot_name_in

func execute(ctx: CutsceneContext) -> void:
	var path:Path3D = ctx.paths.get(path_name)
	if path == null:
		push_error("[FollowPath] path not found: %s" % path_name)
		return
		
	# get follow path and set the camera to it's starting pos
	var follower:PathFollow3D = path.get_child(0)
	ctx.camera.make_current()
	
	# get end shot marker (for rotating cam angle)
	var end_shot:Marker3D = ctx.camera_shots.get(end_shot_name)
	if end_shot == null:
		push_error("[FollowPath] shot not found: %s" % end_shot_name)
		return
	
	# move the camera with a speed up and slow down 
	var tween := ctx.host.create_tween()
	
	var step:Callable
	var starting_cam_angle := ctx.camera.global_rotation
	if is_walk:
		tween.set_trans(Tween.TRANS_LINEAR)
		
		# lambda for walk like head movement
		step = func(t: float) -> void:
			follower.progress_ratio = t
			var pos := follower.global_position
			var time_walked := t * duration
			var bob := sin(time_walked * STEPS_PER_SECOND * TAU) * BOB_HEIGHT
			pos.y += bob * sin(t * PI)
			ctx.camera.global_position = pos
			
			# rotate camera to the end shot angle
			var turn_t := smoothstep(turn_start, 1.0, t)
			ctx.camera.global_rotation = Vector3(
				lerp_angle(starting_cam_angle.x, end_shot.global_rotation.x, turn_t),
				lerp_angle(starting_cam_angle.y,end_shot.global_rotation.y,  turn_t),
				lerp_angle(starting_cam_angle.z, end_shot.global_rotation.z,  turn_t),
			)
	else:
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		# lambda for moving the camera along tha path
		step = func(t: float) -> void:
			follower.progress_ratio = t
			ctx.camera.global_position = follower.global_position
			
			# rotate camera to the end shot angle
			var turn_t := smoothstep(turn_start, 1.0, t)
			ctx.camera.global_rotation = Vector3(
				lerp_angle(starting_cam_angle.x, end_shot.global_rotation.x, turn_t),
				lerp_angle(starting_cam_angle.y,end_shot.global_rotation.y,  turn_t),
				lerp_angle(starting_cam_angle.z, end_shot.global_rotation.z,  turn_t),
			)
	
	tween.tween_method(step, 0.0, 1.0, duration)
	
	await tween.finished

	
func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
