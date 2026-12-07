class_name FadeFogCommand
extends CutsceneCommand

var fade_in: bool
var duration: float
var delay:float # for timelapse

func _init(fade_in_fog: bool, dur: float = 2.0, delay_in:float=0.0) -> void:
	fade_in = fade_in_fog
	duration = dur
	delay = delay_in
	
# runs in the background, no event/awati
func execute(ctx: CutsceneContext) -> void:
	# store currently running fade
	var previous := ctx.fog_tween 
	
	var tween := ctx.host.create_tween()
	
	if delay > 0.0:
		tween.tween_interval(delay)
	
	# stop only on start
	tween.tween_callback(func():if previous != null and previous.is_valid():previous.kill())
	
	# fade all fog densities in prallel
	tween.set_parallel()
	for mat in ctx.fog_densities:
		var target: float = 0.0
		if fade_in:
			target = ctx.fog_densities[mat]
		tween.tween_property(mat, "density", target, duration)
	
	ctx.fog_tween = tween
	
	
func skip(ctx: CutsceneContext) -> void:
	_kill_fade(ctx)
	for mat in ctx.fog_densities:
		mat.density = ctx.fog_densities[mat] if fade_in else 0.0

func _kill_fade(ctx: CutsceneContext) -> void:
	if ctx.fog_tween != null and ctx.fog_tween.is_valid():
		ctx.fog_tween.kill()
