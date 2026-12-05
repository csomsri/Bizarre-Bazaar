extends Control

# TODO: should be in spec
@export var min_wait := 1.5
@export var max_wait := 4.0
@export var dim_alpha := 0.15

func _ready() -> void:
	_flicker_loop()

# like neon sign which is losing connection
func _flicker_loop() -> void:
	# only if in the scne
	while is_inside_tree():
		await get_tree().create_timer(randf_range(min_wait, max_wait)).timeout
		
		# number of blinks
		for i in randi_range(1, 3):
			# stutter
			modulate.a = dim_alpha
			await get_tree().create_timer(randf_range(0.04, 0.10)).timeout
			
			# turingin it off
			modulate.a = 1.0
			await get_tree().create_timer(randf_range(0.04, 0.12)).timeout
