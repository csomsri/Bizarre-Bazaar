class_name MusicCommand
extends CutsceneCommand

const MUSIC_BUS :="Music"
const LOWPASS_EFFECT := 0

var play: bool
var muffled: bool
var fade_out: float
var music_name: String # Title or Win song

func _init(music_name_in: String, play_in: bool, muffled_in: bool = false, fade_out_in: float = 0.0) -> void:
	music_name = music_name_in
	play = play_in
	muffled = muffled_in
	fade_out = fade_out_in

func execute(ctx: CutsceneContext) -> void:
	var music: AudioStreamPlayer = ctx.host.get_node("Sounds/" + music_name)
	
	# muffle already playing sounds, otherwis start playing
	if play:
		set_muffled(muffled)
		if not music.playing: 
			music.play()
		return
	
	# either stop of fade out to the background
	if fade_out <= 0.0:
		music.stop()
		return
	
	var start_db := music.volume_db
	var tween := ctx.host.create_tween()
	tween.tween_property(music, "volume_db", -60.0, fade_out)
	tween.tween_callback(music.stop)
	tween.tween_callback(func(): music.volume_db = start_db)

func skip(ctx: CutsceneContext) -> void:
	var music: AudioStreamPlayer = ctx.host.get_node("Sounds/" + music_name)
	if play:
		set_muffled(muffled)
		music.play()
	else:
		music.stop()

# toggle the lowpass filter on the music bus 
static func set_muffled(on: bool) -> void:
	var bus := AudioServer.get_bus_index(MUSIC_BUS)
	if bus == -1:
		push_error("[MusicCommand] audio bus not found: %s" % MUSIC_BUS)
		return
	AudioServer.set_bus_effect_enabled(bus, LOWPASS_EFFECT, on)
