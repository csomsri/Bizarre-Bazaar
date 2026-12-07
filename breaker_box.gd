extends Node3D

@export var panel: Node3D
@export var light_manager: LightManager
@export var opening_duration: float = 0.8
@export var repair_duration: float = 3.0

var is_open: bool = false
var is_animating: bool = false
var repair_progress: float = 0.0
var repair_armed: bool = false
var tween: Tween

const CLOSED_ROTATION = Vector3(-90, 0, 0)
const OPEN_ROTATION = Vector3(-90, 120.3, 0)


func _ready() -> void:
	panel.rotation_degrees = CLOSED_ROTATION


func open_panel() -> void:
	if is_open or is_animating:
		return

	is_animating = true
	repair_armed = false

	tween = create_tween()
	tween.tween_property(
		panel,
		"rotation_degrees",
		OPEN_ROTATION,
		opening_duration
	)

	await tween.finished

	is_open = true
	is_animating = false


func close_panel() -> void:
	if not is_open or is_animating:
		return

	is_animating = true
	is_open = false
	repair_armed = false

	tween = create_tween()
	tween.tween_property(
		panel,
		"rotation_degrees",
		CLOSED_ROTATION,
		opening_duration
	)

	await tween.finished

	is_animating = false


func interact() -> void:
	if is_animating:
		return

	if not is_open:
		open_panel()
	elif light_manager.power_on:
		close_panel()


func hold_interact(delta: float) -> void:
	if not is_open or is_animating:
		return

	if not repair_armed:
		return

	if light_manager.power_on:
		return

	repair_progress += delta

	if repair_progress >= repair_duration:
		light_manager.restore_lights()
		repair_progress = 0.0
		close_panel()


func release_interact() -> void:
	repair_progress = 0.0
	repair_armed = true


func get_interaction_prompt() -> String:
	if is_animating:
		return "Please wait..."

	if not is_open:
		return "Open breaker box"

	if not light_manager.power_on:
		if repair_progress > 0.0:
			var percent = int(
				repair_progress / repair_duration * 100
			)
			return "Restoring power... " + str(percent) + "%"

		return "Hold E to restore power"

	return "Close breaker box"
