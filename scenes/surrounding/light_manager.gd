
class_name LightManager
extends Node3D

@export var store_music: AudioStreamPlayer

@export var player: CharacterBody3D
@export var player_camera: Camera3D

@export var world_environment: WorldEnvironment
@export var directional_light: DirectionalLight3D

@export var min_background_energy: float = 0.0
@export var min_directional_energy: float = 0.0

var original_background_energy: float
var original_directional_energy: float
var darkness: float = 0.0
@export var darkness_speed: float = 0.05
@export var safe_zone: Area3D

var outside_safe_zone: bool = false

signal power_changed(power_on: bool)

var audio_tweens: Dictionary = {}

var nightly_limit: int = 1
var outage_timer: float = 0.0

@export var max_outages: int = 2
@onready var lights_off_sound: AudioStreamPlayer = %LightsOffSound
@onready var lights_on_sound: AudioStreamPlayer = %LightsOnSound
@onready var laugh: AudioStreamPlayer = %Laugh

@export var breaker_outline: MeshInstance3D

var lights: Array[SpotLight3D] = []
var original_light_energies: Dictionary = {}
var power_on: bool = true
var outage_count: int = 0

@export var eyes_scene: PackedScene
@export var eyes_count: int = 5

var floating_eyes: Array[Node3D] = []

var insanity_timer: float = 0.0
var original_fov: float


func _ready() -> void:
	safe_zone.body_exited.connect(_on_safe_zone_exited)
	safe_zone.body_entered.connect(_on_safe_zone_entered)
	collect_lights(self)
	ShiftMgr.shift_started.connect(reset_night)
	ShiftMgr.shift_ended.connect(_on_shift_ended)
	ShiftMgr.game_ended.connect(store_music.stop)
	ShiftMgr.game_lost.connect(_on_game_lost)
	print("Spotlights found: ", lights.size())
	breaker_outline.hide()

	original_fov = player_camera.fov


func _process(delta: float) -> void:
	if not ShiftMgr.clock_running or ShiftMgr.is_closing:
		return

	update_insanity(delta)

	if ShiftMgr.get_hour() < 3 or ShiftMgr.get_hour() >= 6:
		return

	update_outages(delta)


func collect_lights(node: Node) -> void:
	for child in node.get_children():
		if child is SpotLight3D:
			lights.append(child)
			original_light_energies[child] = child.light_energy

		collect_lights(child)


func blackout() -> void:
	if not power_on:
		return

	if outage_count >= max_outages:
		return

	power_on = false
	outage_count += 1

	store_music.stream_paused = true

	original_background_energy = world_environment.environment.background_energy_multiplier
	original_directional_energy = directional_light.light_energy

	if audio_tweens.has(lights_off_sound):
		audio_tweens[lights_off_sound].kill()

	lights_off_sound.pitch_scale = 1.0
	lights_off_sound.volume_db = 0.0
	lights_off_sound.play()

	for light in lights:
		light.light_energy = 0.0

	breaker_outline.show()

	power_changed.emit(false)


func restore_lights() -> void:
	darkness = 0.0
	if power_on:
		return

	power_on = true

	insanity_timer = 0.0
	player_camera.fov = original_fov
	remove_eyes()

	world_environment.environment.background_energy_multiplier = original_background_energy
	directional_light.light_energy = original_directional_energy

	for light in lights:
		light.light_energy = original_light_energies[light]

	breaker_outline.hide()
	stop_with_fade(lights_off_sound, 1.5)
	play_with_fade(laugh, 1.0)
	store_music.stream_paused = false
	power_changed.emit(true)


func reset_night(_shift_no: int = 0) -> void:
	outage_count = 0
	nightly_limit = randi_range(1, max_outages)
	outage_timer = randf_range(10.0, 40.0)
	restore_lights()
	store_music.stream_paused = false
	store_music.play()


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


func start_insanity() -> void:
	if not power_on:
		spawn_eyes()


func update_insanity(delta: float) -> void:
	if power_on and not outside_safe_zone:
			return

	if not outside_safe_zone:
		if lights_off_sound.get_playback_position() < 15.0 and floating_eyes.is_empty():
			return

	if floating_eyes.is_empty():
		spawn_eyes()

	lights_off_sound.pitch_scale = move_toward(lights_off_sound.pitch_scale, 0.5, delta * 0.2)

	darkness = move_toward(darkness, 1.0, delta * darkness_speed)

	world_environment.environment.background_energy_multiplier = lerpf(original_background_energy, min_background_energy, darkness)

	directional_light.light_energy = lerpf(
		original_directional_energy,
		min_directional_energy,
		darkness
	)

	player_camera.fov = original_fov + sin(Time.get_ticks_msec() / 1000.0 * 3.0) * 5.0

	insanity_timer += delta

	if insanity_timer >= 3.0:
		insanity_timer = 0.0
		player.take_damage(5)


# changed to make them appear one by one because of rendering spike also creepier n stuff
func spawn_eyes() -> void:
	for i in range(eyes_count):
		if power_on and not outside_safe_zone:
			return

		var eyes = eyes_scene.instantiate()
		eyes.player = player
		add_child(eyes)
		floating_eyes.append(eyes)

		await get_tree().create_timer(0.5).timeout


func remove_eyes() -> void:
	for eyes in floating_eyes:
		eyes.queue_free()

	floating_eyes.clear()


func _on_shift_ended(_shift_no: int) -> void:
	store_music.stop()


func _on_game_lost(_reason: String) -> void:
	store_music.stop()

func _on_safe_zone_exited(body: Node3D) -> void:
	if body != player:
		return
		
	if not ShiftMgr.clock_running:
		return

	outside_safe_zone = true

	original_background_energy = world_environment.environment.background_energy_multiplier
	original_directional_energy = directional_light.light_energy

	store_music.stream_paused = true

	lights_off_sound.pitch_scale = 0.5
	lights_off_sound.volume_db = 0.0
	lights_off_sound.play(8.0)


func _on_safe_zone_entered(body: Node3D) -> void:
	if body != player or not outside_safe_zone:
		return

	outside_safe_zone = false

	darkness = 0.0
	insanity_timer = 0.0
	player_camera.fov = original_fov

	world_environment.environment.background_energy_multiplier = original_background_energy
	directional_light.light_energy = original_directional_energy

	remove_eyes()
	stop_with_fade(lights_off_sound, 1.5)
	store_music.stream_paused = false
