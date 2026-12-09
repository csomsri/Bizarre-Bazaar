class_name PlaySoundCommand
extends CutsceneCommand

var sound_name: String
var play: bool
var delay: float

func _init(sound_name_in: String, play_in: bool = true, delay_in: float = 0.0) -> void:
	sound_name = sound_name_in
	play = play_in
	delay = delay_in

# runs in the background: the cutscene doesn't wait for the sound
func execute(ctx: CutsceneContext) -> void:
	var sound: AudioStreamPlayer = ctx.host.get_node_or_null("Sounds/" + sound_name)
	if sound == null:
		push_error("[PlaySoundCommand] sound not found: Sounds/%s" % sound_name)
		return
	
	if not play:
		sound.stop()
		return
	
	if delay > 0.0:
		ctx.host.get_tree().create_timer(delay).timeout.connect(sound.play)
	else:
		sound.play()

func skip(ctx: CutsceneContext) -> void:
	var sound: AudioStreamPlayer = ctx.host.get_node_or_null("Sounds/" + sound_name)
	if sound != null and not play:
		sound.stop()
