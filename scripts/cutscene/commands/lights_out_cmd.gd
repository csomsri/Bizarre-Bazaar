class_name LightsOutCommand
extends CutsceneCommand

var delay: float   # pause between each ceiling light going out

func _init(delay_in: float = 0.4) -> void:
	delay = delay_in

func execute(ctx: CutsceneContext) -> void:
	if ctx.light_manager == null:
		push_error("[LightsOutCommand] not found")
		return
	
	# turn ofg light clunk
	var clunk: AudioStreamPlayer = ctx.host.get_node_or_null("Sounds/LightClunk")
	
	# turn off lights furthest to nearest
	var fixtures := _fixtures_far_to_near(ctx)
	for i in fixtures.size():
		for light in fixtures[i]:
			light.hide()
		if clunk != null and i % 2 == 0:
			clunk.play()
		await ctx.host.get_tree().create_timer(delay).timeout

# kill all the ligths at once
func skip(ctx: CutsceneContext) -> void:
	if ctx.light_manager == null:
		return
	for light in ctx.light_manager.lights:
		light.hide()

# groups the spotlights by ceiling light clusters (parent), and order by distance
func _fixtures_far_to_near(ctx: CutsceneContext) -> Array:
	
	# group ligths by ceiling light (cluster)
	var groups := {}  
	for light in ctx.light_manager.lights:
		var fixture := light.get_parent() as Node3D
		if not groups.has(fixture):
			groups[fixture] = []
		groups[fixture].append(light)
	
	# get camera postions and sort light groups by distance
	var cam_pos := ctx.host.get_viewport().get_camera_3d().global_position
	var fixtures := groups.keys()
	fixtures.sort_custom(func(a, b):
		return a.global_position.distance_to(cam_pos) > b.global_position.distance_to(cam_pos))
	
	var ordered := []
	for fixture in fixtures:
		ordered.append(groups[fixture])
	return ordered
