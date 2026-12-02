class_name MovePlayerCommand
extends CutsceneCommand

var marker_name:String

func _init(maker_name_in:String) -> void:
	marker_name = maker_name_in

func execute(ctx: CutsceneContext) -> void:
	var marker: Marker3D = ctx.camera_shots.get(marker_name)
	if marker == null:
		push_error("[MovePlayerCommand] marker not found: %s" % marker_name)
		return
		
	var player = ctx.player
	var player_cam:Camera3D = player.view_camera
	
	# match angle of the camera and player camera (eye height)
	player.global_rotation.y += marker.global_rotation.y - player_cam.global_rotation.y
		
	# get the height difference and move player camera accordingly
	var pos_diff = marker.global_position - player_cam.global_position
	player.global_position += pos_diff

	
func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
