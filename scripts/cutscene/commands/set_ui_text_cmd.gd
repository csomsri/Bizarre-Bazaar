class_name SetUITextCommand
extends CutsceneCommand

var node_path: String
var text: String

func _init(node_path_in: String, text_in: String) -> void:
	node_path = node_path_in
	text = text_in

func execute(ctx: CutsceneContext) -> void:
	var label := ctx.cutscene_ui.get_node_or_null(node_path) as Label
	if label == null:
		push_error("[SetUITextCommand] label not found: %s" % node_path)
		return
	label.text = text

func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
