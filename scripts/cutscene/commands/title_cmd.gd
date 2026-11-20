class_name TitleCommand
extends CutsceneCommand

var hold_dur:float
var fade_dur:float
var title_text:String


func _init(title:String, hold_time:float=1.0, fade_time:float=0.5) -> void:
	hold_dur = hold_time
	fade_dur = fade_time
	title_text = title

func execute(ctx: CutsceneContext) -> void:
	var title:Label = ctx.cutscene_ui.get_node("TitleCard")
	#title.text = "NIGHT %d" % (ctx.shift +1)
	title.text = title_text
	
	# sound effect for title displaying
	var title_sound: AudioStreamPlayer = ctx.host.get_node("Sounds/TitleSound")
	title_sound.play()
	
	#fade-in, hold, and fade-out the title
	var tween := ctx.host.create_tween()
	tween.tween_property(title, "modulate:a", 1.0, fade_dur)
	tween.tween_interval(hold_dur)
	tween.tween_property(title, "modulate:a", 0.0, fade_dur)
	
	await tween.finished

	
func skip(ctx: CutsceneContext) -> void:
	var title:Label = ctx.cutscene_ui.get_node("TitleCard")
	title.text = "NIGHT %d" % (ctx.shift +1)
	title.modulate.a = 0.0
