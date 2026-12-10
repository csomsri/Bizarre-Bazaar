class_name OpenDoorCommand
extends CutsceneCommand

var open:bool

func _init(open_in:bool) -> void:
	open = open_in

func execute(ctx: CutsceneContext) -> void:
	var door = ctx.props.get("SlidingDoor")
	if door == null:
		push_error("[OpenDoor] cannot find door")
		return
	if open:
		door.open_doors()
	else:
		door.close_doors()
	
func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
