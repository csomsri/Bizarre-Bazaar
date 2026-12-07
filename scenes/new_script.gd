extends Node2D

func _ready():
	print("TEST 1: Starting")
	await get_tree().create_timer(1.0).timeout

	print("TEST 2: Loading terrain")
	var terrain = load("res://scenes/surrounding/terrain_web_test.tscn")

	print("TEST 3: Terrain loaded")
	var instance = terrain.instantiate()

	print("TEST 4: Terrain instantiated")
	add_child(instance)

	print("TEST 5: Terrain added")
