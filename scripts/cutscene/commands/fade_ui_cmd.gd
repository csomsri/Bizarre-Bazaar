class_name FadeUICommand
extends CutsceneCommand

var fade_in:bool
var duration:float
var node_name:String

func _init(name:String, fade:bool, dur:float) -> void:
	fade_in = fade
	duration = dur
	node_name = name

func execute(ctx: CutsceneContext) -> void:
	# find node in cutscene ui
	var node = ctx.cutscene_ui.get_node_or_null(node_name)
	if node == null:
		# TODO
		return
	
	# fade the node in or out
	var tween := ctx.host.create_tween()
	if fade_in:
		tween.tween_property(node, "modulate:a", 1.0, duration)
	else:
		tween.tween_property(node, "modulate:a", 0.0, duration)
	await tween.finished
		
func skip(ctx: CutsceneContext) -> void:
	var node = ctx.cutscene_ui.get_node_or_null(node_name)
	if node == null:
		# TODO
		return
	
	if fade_in:
		node.modulate.a = 1.0
	else:
		node.modulate.a = 0.0
