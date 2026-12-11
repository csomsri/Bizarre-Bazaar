class_name LightManager
extends Node3D

signal power_changed(power_on: bool)

var audio_tweens: Dictionary = {}

var outage_times: Array[float] = []
var next_outage: int = 0

var nightly_limit: int = 1
var outage_timer: float = 0.0

@export var max_outages: int = 2
@onready var lights_off_sound: AudioStreamPlayer = %LightsOffSound
@onready var lights_on_sound: AudioStreamPlayer = %LightsOnSound
@onready var laugh: AudioStreamPlayer = %Laugh

@export var breaker_outline: MeshInstance3D

var lights: Array[SpotLight3D] = []
var power_on: bool = true
var outage_count: int = 0


func _ready() -> void:
	collect_lights(self)
	ShiftMgr.shift_started.connect(reset_night)
	print("Spotlights found: ", lights.size())
	breaker_outline.hide()


func _process(delta: float) -> void:
	if not ShiftMgr.clock_running or ShiftMgr.is_closing:
		return

	if ShiftMgr.get_hour() < 3 or ShiftMgr.get_hour() >= 6:
		return

	if not power_on or outage_count >= nightly_limit:
		return

	outage_timer -= delta

	if outage_timer <= 0:
		blackout()
		outage_timer = randf_range(30.0, 60.0)

func collect_lights(node: Node) -> void:
	for child in node.get_children():
		if child is SpotLight3D:
			lights.append(child)

		collect_lights(child)


func blackout() -> void:
	play_with_fade(lights_off_sound, 2.0)
	
	
	if not power_on:
		return

	if not power_on and  not lights_off_sound.is_playing(): #come back here fix this
		return # add jumpscare/someone pulling up to kill or damage
		
	if outage_count >= max_outages:
		return

	power_on = false
	outage_count += 1

	for light in lights:
		light.hide()
	
	breaker_outline.show()

	power_changed.emit(false)


func restore_lights() -> void:
	if power_on:
		return

	power_on = true

	for light in lights:
		light.show()
	breaker_outline.hide()
	stop_with_fade(lights_off_sound, 1.5)
	play_with_fade(laugh, 1.0)
	power_changed.emit(true)


func reset_night(_shift_no: int = 0) -> void:
	outage_count = 0
	nightly_limit = randi_range(1, max_outages)
	outage_timer = randf_range(10.0, 40.0)
	restore_lights()
	
func update_outages(delta: float) -> void:
	if not power_on or outage_count >= nightly_limit:
		return

	outage_timer -= delta

	if outage_timer <= 0:
		blackout()
		outage_timer = randf_range(30.0, 60.0)
	
func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_P:
				if power_on:
					blackout()
				else:
					restore_lights()

func play_with_fade(audio: AudioStreamPlayer, fade_duration: float = 2.0) -> void:
	if audio.stream == null:
		return

	if audio_tweens.has(audio):
		audio_tweens[audio].kill()

	audio.volume_db = 0.0
	audio.play()

	var duration = audio.stream.get_length() / audio.pitch_scale
	fade_duration = minf(fade_duration, duration)

	var tween = create_tween()
	audio_tweens[audio] = tween

	tween.tween_interval(duration - fade_duration)
	tween.tween_property(audio, "volume_db", -60.0, fade_duration)
	
func stop_with_fade(audio: AudioStreamPlayer, fade_duration: float = 1.5) -> void:
	if not audio.playing:
		return

	if audio_tweens.has(audio):
		audio_tweens[audio].kill()

	var tween = create_tween()
	audio_tweens[audio] = tween

	tween.tween_property(audio, "volume_db", -60.0, fade_duration)
	tween.tween_callback(audio.stop)
