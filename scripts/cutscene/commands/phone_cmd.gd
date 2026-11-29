class_name PhoneCommand
extends CutsceneCommand

var ring:bool

func _init(ring_in:bool) -> void:
	ring = ring_in

func execute(ctx: CutsceneContext) -> void:
	var phone = ctx.props.get("Phone")
	if phone == null:
		push_error("[PhoneCommand] phone not found" )
		return
		
	if ring:
		phone.start_ringing()
	else:
		phone.stop_ringing()
	
func skip(ctx: CutsceneContext) -> void:
	pass
