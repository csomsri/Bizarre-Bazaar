class_name SetVisibleCommand
extends CutsceneCommand

var prop_name:String
var make_visible:bool

func _init(prop_name_in:String, visible_in:bool) -> void:
	prop_name = prop_name_in
	make_visible = visible_in

func execute(ctx: CutsceneContext) -> void:
	# this may be a problem for props of diff type
	var prop:Node3D = ctx.props.get(prop_name)
	if prop == null:
		push_error("[SetVisibleCommand] prop not found: %s" % prop_name)
		return
		
	prop.visible = make_visible
	
func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
