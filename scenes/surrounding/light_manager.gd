class_name LightManager
extends Node3D

signal power_changed(power_on: bool)

var audio_tweens: Dictionary = {}

@export var max_outages: int = 2
@onready var lights_off_sound: AudioStreamPlayer = %LightsOffSound
@onready var lights_on_sound: AudioStreamPlayer = %LightsOnSound
@onready var laugh: AudioStreamPlayer = %Laugh

var lights: Array[SpotLight3D] = []
var power_on: bool = true
var outage_count: int = 0


func _ready() -> void:
	collect_lights(self)
	print("Spotlights found: ", lights.size())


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
	

	power_changed.emit(false)


func restore_lights() -> void:
	if power_on:
		return

	power_on = true

	for light in lights:
		light.show()
	stop_with_fade(lights_off_sound, 1.5)
	play_with_fade(laugh, 1.0)
	power_changed.emit(true)


func reset_night() -> void:
	outage_count = 0
	restore_lights()
	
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
