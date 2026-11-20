class_name SetTimeCommand
extends CutsceneCommand


var hour:float

func _init(in_hour:float) -> void:
	hour = in_hour

func execute(ctx: CutsceneContext) -> void:
	ctx.day_night.set_time_of_day(hour)
	
# same as exec, since instant
func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
