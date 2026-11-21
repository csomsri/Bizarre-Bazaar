class_name DialogueCommand
extends CutsceneCommand

var name_tag:String
var lines:String

func _init(name_tag_in:String, txt_lines:String) -> void:
	name_tag = name_tag_in
	lines = txt_lines

func execute(ctx: CutsceneContext) -> void:
	var dialogue_box:DialogueBox = ctx.cutscene_ui.get_node("DialogueBox")
	dialogue_box.show_box()
	dialogue_box.show_line(name_tag, lines)
	
	await dialogue_box.continue_pressed
	dialogue_box.hide_box()
	

func skip(ctx: CutsceneContext) -> void:
	var dialogue_box:DialogueBox = ctx.cutscene_ui.get_node("DialogueBox")
	dialogue_box.hide_box()
