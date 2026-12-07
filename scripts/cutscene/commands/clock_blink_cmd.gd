class_name ClockBlinkCommand
extends CutsceneCommand

var blink:bool
var text:Array[String] # time/'you won'
var interval:float

func _init(blink_in:bool=false, text_in:Array[String]=["YOU WON!"], interval_in:float=0.3) -> void:
	blink = blink_in
	text = text_in
	interval = interval_in

# clock display blinking (win cutscene)
func execute(ctx: CutsceneContext) -> void:
	var clock:WallClock = ctx.clock
	if clock == null:
		push_error("[ClockBlinkCommand] clock not found" )
		return
		
	if blink:
		clock.start_blink(text, interval)
	else:
		clock.end_blink()
	
func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
	
