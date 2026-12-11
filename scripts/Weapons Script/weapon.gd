class_name Gun
extends RigidBody3D

#use for sound/animations
signal fired
signal reload_started
signal reload_finished
signal out_of_ammo
@onready var shot_sound: AudioStreamPlayer3D = get_node_or_null("Shot_sound")
@onready var reload_sound: AudioStreamPlayer3D = get_node_or_null("reload_sound")
@onready var muzzle_flash : Sprite3D = get_node_or_null("MuzzleFlash")
@onready var empty_mag: AudioStreamPlayer3D = get_node_or_null("Empty_mag")

#use for hud changed if we dispaly ammo/mag size
signal current_ammo(current:int, mag_size: int)

@export var damage:= 10.0
@export var mag_size := 30
@export var reload_time := 3.0
@export var fire_rate := 0.1
@export var max_range := 100.0
@export var automatic: bool = true
@export var bullets := 1
@export var spread_deg := 0.0
@export var pickup_range := 5.0
@export var weapon_id: String = ""

var ammo:= 0
var reloading := false
var _next_shot_time := 0.0
var _reload_id := 0
var flash_id := 0


var equipped := false
var nearby_player: CharacterBody3D = null
var holder : CharacterBody3D = null
var world_parent: Node = null
var org_collision_layer :=0
var org_collision_mask := 0

# Illegal
var shot_had_illegal_hit: bool = false

func _ready() -> void:
	ammo = mag_size
	current_ammo.emit(ammo, mag_size)
	world_parent = get_parent()
	org_collision_layer = collision_layer
	org_collision_mask = collision_mask
	
	fired.connect(_play_shot_sound)
	reload_started.connect(_play_reload_sound)
	
	
#handels shooting logic by checking the gun the gets player cam info to fire a ray
func shoot(camera: Camera3D, exclude: Array[RID] = []) -> bool:
	if reloading:
		return false
	
	var now:= Time.get_ticks_msec()/1000.0
	if now < _next_shot_time:
		return false
	
	if ammo <= 0:
		reload()
		return false
	
	_next_shot_time = now + fire_rate
	ammo -= 1
	#print("weapon fired")
	#print("ammo left:", ammo)
	shot_had_illegal_hit = false

	for i in bullets:
		_cast_ray(camera, exclude)

	if shot_had_illegal_hit:
		ShiftMgr.illegal_player_hit.emit(holder)
	_play_muzzle_flash()
	fired.emit()
	current_ammo.emit(ammo, mag_size)
	return true


func ammo_id() -> String:
	if not weapon_id.is_empty():
		return weapon_id
	return scene_file_path.get_file().get_basename()


# Play Muzzle image
func _play_muzzle_flash() -> void:
	if muzzle_flash == null:
		return
	
	flash_id +=1
	var id = flash_id
	muzzle_flash.visible = true
	
	#random size/rotation varience
	muzzle_flash.rotation.z = randf_range(-0.4,0.4)
	muzzle_flash.scale = Vector3.ONE * randf_range(0.7, 1.3)
	await get_tree().create_timer(0.05).timeout
	if id == flash_id:
		muzzle_flash.visible = false
		


func _play_shot_sound() -> void:
	if shot_sound:
		shot_sound.play()


func _play_reload_sound()-> void:
	if reload_sound:
		reload_sound.play()


# begins relaod if allowed
func reload() -> void:
	if reloading or ammo == mag_size or holder == null:
		return

	# No spare ammo
	if holder.get_reserve(ammo_id()) <= 0:
		out_of_ammo.emit()
		empty_mag.play()
		return

	reloading = true
	_reload_id += 1
	var id := _reload_id
	reload_started.emit()
	await get_tree().create_timer(reload_time).timeout

	# If player canceled the reload
	if id != _reload_id:
		return

	# Only load what the reserve can cover
	ammo += holder.take_reserve(ammo_id(), mag_size - ammo)
	reloading = false
	reload_finished.emit()
	current_ammo.emit(ammo, mag_size)
	
	
func cancel_reload() -> void:
	_reload_id +=1
	reloading = false
	
	
#fire a ray per bullet/ multiple for shotguns
func _cast_ray(cam: Camera3D, exclude: Array[RID]) -> void:
	
	var origin := cam.global_position
	var direction := - cam.global_transform.basis.z
	
	#handles spread from center of cam
	if spread_deg > 0.0:
		var spread := deg_to_rad(spread_deg)
		#random x,y amount to spread out pellets
		var offset:= Basis.from_euler(Vector3(randf_range(-spread, spread), randf_range(-spread, spread), 0.0))
		direction = cam.global_transform.basis * offset * Vector3.FORWARD
	
	#build the ray
	var query := PhysicsRayQueryParameters3D.create(origin, origin+direction.normalized() * max_range) 
	
	#ignore the player and gun model so they dont eat the bullet/ray path
	var ignore: Array[RID] = exclude.duplicate()
	ignore.append(get_rid())
	query.exclude = ignore
	
	
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		#print("got a hit")
		_on_hit(hit)
		
	
func _on_hit(hit: Dictionary) -> void:
	var target: Object = hit.collider
	if not is_instance_valid(target) or not target.has_method("take_damage"):
		return

	var customer := target as Customer
	var is_player_hit := (
		damage > 0.0
		and is_instance_valid(holder)
		and holder.is_in_group("player")
		and is_instance_valid(customer)
		and not customer.resources.is_dead
	)
	var counts_for_reinforcements := false

	if is_player_hit:
		if not customer.legal_kill:
			shot_had_illegal_hit = true

		counts_for_reinforcements = customer is Cop or not customer.legal_kill

	target.take_damage(damage)

	if not is_player_hit:
		return

	if customer.resources.is_dead:
		if counts_for_reinforcements:
			ShiftMgr.record_illegal_player_kill()
	elif not customer.is_queued_for_deletion():
		customer.react_to_player_shot(holder)
		

# UI/Interaction
# FUNC can_pickup: checks if player can actually pick up weapon
func can_pickup() -> bool:
	if equipped or nearby_player == null:
		return false
	if global_position.distance_to(nearby_player.global_position) > pickup_range:
		return false
	if nearby_player.equipped_gun != null:
		return false
	
	return true


func pickup() -> void:
	if equipped or nearby_player == null:
		return
	
	if global_position.distance_to(nearby_player.global_position) > pickup_range:
		return
	
	if nearby_player.equipped_gun != null:
		return
	
	var gun_holder := nearby_player.get_node_or_null("Camera3D/Gun")
	if gun_holder == null:
		push_warning("player not found")
		return
		
	#gun cant collide with surrousnings
	freeze = true
	collision_layer =0
	collision_mask=0
	
	#move to hand position
	reparent(gun_holder, false)
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	
	#set players
	holder = nearby_player
	holder.equipped_gun = self
	equipped = true
	# UI/Interaction
	holder.set_weapon_selected(true)
	

func drop_gun() -> void:
	if not equipped:
		return
	
	cancel_reload()
	reparent(world_parent, true)
	collision_layer = org_collision_layer
	collision_mask = org_collision_mask
	freeze = false
	
	if holder:
		# UI/Interaction
		holder.gameplay_hud.hide_weapon_controls()
		
		holder.equipped_gun = null
		holder = null
	
	equipped = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("drop") && equipped and holder.weapon_selected:
		drop_gun()
		

func _on_pickup_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		nearby_player = body
	
	
func _on_pickup_body_exit(body: Node3D) -> void:
	if body == nearby_player:
		nearby_player = null
