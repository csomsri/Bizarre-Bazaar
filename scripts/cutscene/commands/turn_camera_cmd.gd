class_name TurnCameraCommand
extends CutsceneCommand

var degrees:float
var duration: float

# currently used in win cutscene for clock shot to exit walk transition
func _init(deg_in:float, duration_in:float=1.0) -> void:
	degrees = deg_in
	duration = duration_in
	
func execute(ctx: CutsceneContext) -> void:
	var start_cam_y := ctx.camera.global_rotation.y
	var end_cam_y := start_cam_y + deg_to_rad(degrees)
	
	# smooth curve with ease (maybe should change)
	var tween := ctx.host.create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# callbalck for smooth camera roation (like in follow path)
	tween.tween_method(func(y: float) -> void:
		ctx.camera.global_rotation.y = y, start_cam_y, end_cam_y, duration)
	await tween.finished
	
	
func skip(ctx: CutsceneContext) -> void:
	ctx.camera.global_rotation.y += deg_to_rad(degrees)
