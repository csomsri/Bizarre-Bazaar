class_name FollowPathCommand
extends CutsceneCommand

var path_name:String
var duration:float

func _init(path_name_in:String, duration_in:float) -> void:
	path_name = path_name_in	
	duration = duration_in

func execute(ctx: CutsceneContext) -> void:
	var path:Path3D = ctx.paths.get(path_name)
	if path == null:
		push_error("[FollowPath] path not found: %s" % path_name)
		return
		
	# get follow path and set the camera to it's starting pos
	var follower:PathFollow3D = path.get_child(0)
	ctx.camera.make_current()
	
	# move the camera with a speed up and slow down 
	var tween := ctx.host.create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# lambda for moving the camera along tha path
	var step := func(t: float) -> void:
		follower.progress_ratio = t
		ctx.camera.global_position = follower.global_position

	tween.tween_method(step, 0.0, 1.0, duration)
	
	await tween.finished
	
func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
