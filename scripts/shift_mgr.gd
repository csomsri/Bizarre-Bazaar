extends Node

signal closing_started
signal illegal_player_hit(shooter: CharacterBody3D)

# Allowed player kills
const KILLS_BEFORE_REINFORCEMENTS: int = 3
const MAX_REINFORCEMENT_EXPONENT: int = 3
const MAX_PENDING_REINFORCEMENTS: int = 8

var illegal_player_kills: int = 0
var pending_police_reinforcements: int = 0

# Player Wanted Level
var player_wanted_level: int = 0
var player_gun_warnings: int = 0
var next_gun_warning_at: int = 0

var is_closing: bool = false

# populated from json
var shift_total:int
var shift_hours:int
var shift_start_hour:int
var shift_duration_seconds:float # real life

var current_shift:int = 0
var current_shift_elapsed:float = 0.0

var clock_running:bool = false

# player stats displayed in on the shift report (placeholder for now)
var player_stats:Dictionary = {
	"balance": 500,
	"thieves_caught":0,
	"robbers_defeated":0,
	"boss_trust":0
}



# add singals for end of night
# start night
# end night
signal shift_started(shift_no:int)
signal shift_ended(shift_no:int)

signal time_changed(hour: int, minute:int)

# nothing listens for GAME ending signal
signal game_ended()
signal game_lost(reason:String)

func _ready() -> void:
	shift_total = GameSettings.get_value("shift", "total_shifts")
	shift_hours = GameSettings.get_value("shift", "length_hours")
	shift_start_hour = GameSettings.get_value("shift", "start_hour")
	shift_duration_seconds = GameSettings.get_value("shift", "length_seconds")
	
	illegal_player_hit.connect(_on_illegal_player_hit)
	
	# moved to cs_mgr.ready
	#start_shift(1)

	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("debug_end_shift"):
		print("debugging END SHIFT")
		end_shift()
	
	if Input.is_action_just_pressed("debug_win"):
		print("debugging WIN")
		end_game()
		
	if Input.is_action_just_pressed("debug_died"):
		print("debugging DIED")
		lose_game("died")
		
	if Input.is_action_just_pressed("debug_fired"):
		print("debugging FIRED")
		lose_game("fired")	
		
	if Input.is_action_just_pressed("debug_arrested"):
		print("debugging ARRESTED")
		lose_game("arrested")
		
	if not clock_running or is_closing:
		return

	if Input.is_action_just_pressed("debug_end_shift"):
		current_shift_elapsed = shift_duration_seconds

	current_shift_elapsed = minf(
		current_shift_elapsed + delta,
		shift_duration_seconds
	)

	if current_shift_elapsed >= shift_duration_seconds:
		begin_closing()
		return

	time_changed.emit(get_hour(), get_minute())


func begin_closing() -> void:
	if not clock_running or is_closing:
		return

	for entity in get_tree().get_nodes_in_group("entity"):
		var customer := entity as Customer
		if is_instance_valid(customer) and customer.dialogue_in_progress:
			return

	current_shift_elapsed = shift_duration_seconds
	is_closing = true
	time_changed.emit(get_hour(), get_minute())
	closing_started.emit()
	end_shift()

	
func start_shift(shift_no:int, hour:float=-1.0) -> void:
	is_closing = false
	player_stats["thieves_caught"] = 0
	player_stats["robbers_defeated"] = 0
	current_shift = shift_no
	current_shift_elapsed = 0
	
	if hour >= 0:
		set_time(hour)
		
	clock_running = true
	
	# Warnings
	player_gun_warnings = 0
	next_gun_warning_at = 0
	shift_started.emit(shift_no)
	
func end_shift() -> void:
	if not clock_running:
		return 
		
	clock_running = false
	if current_shift != shift_total:
		shift_ended.emit(current_shift)
		return
	
	end_game()
	
func end_game() -> void:
	clock_running = false
	game_ended.emit()
	
	
func lose_game(reason: String) -> void:
	clock_running = false
	game_lost.emit(reason)
	
func get_minute() -> int:
	return get_minutes_of_day() %60
	
func get_hour() -> int:
	return floori(get_minutes_of_day()/60.0)
	
# helper: % progress of the shift, 0.0 i start, 1.0 is edn of the shift
func get_progress()-> float:
	return clampf(current_shift_elapsed/shift_duration_seconds, 0.0, 1.0)
	
# helper: minuts since midnight
func get_minutes_of_day() -> int:
	var game_minutes = int(get_progress()*shift_hours*60)
	return (shift_start_hour*60 + game_minutes) %(24*60)
	
# convert to 12 hour clock, defined period AM/PM, return formatted string
# will be used by the wall clock
func get_time_str() -> String:
	var hour := get_hour()
	var hour_12 := hour %12
	if hour_12==0:
		hour_12 = 12

	var period
	if hour < 12:
		period = "AM"
	else:
		period = "PM"
	return "%d:%02d %s" % [hour_12,get_minute(),period]

func get_player_stats() -> Dictionary:
	return player_stats.duplicate()
	
	
# set the ingame (military) time
func set_time(hour:float) ->void:
	var h := hour
	if h < shift_start_hour: #hours after midnight
		h += 24.0 
	var hours_into_shift := h - shift_start_hour
	
	# must be within shift hours range (based on elapsed)
	if hours_into_shift > shift_hours:
		push_error("[ShiftManager] time outside the shift: %.2f" % hour)
		return
	
	current_shift_elapsed = hours_into_shift / shift_hours * shift_duration_seconds

	# signal time has changed (for clock display update)
	time_changed.emit(get_hour(), get_minute())


func _on_illegal_player_hit(shooter: CharacterBody3D) -> void:
	for cop in get_tree().get_nodes_in_group("police"):
		if cop.can_see(shooter):
			player_wanted_level += 1
			cop.player_caught(shooter)
			return 	


func record_illegal_player_kill() -> void:
	illegal_player_kills += 1
	if illegal_player_kills < KILLS_BEFORE_REINFORCEMENTS:
		return

	player_wanted_level = maxi(player_wanted_level, 1)

	var exponent := mini(
		illegal_player_kills - KILLS_BEFORE_REINFORCEMENTS,
		MAX_REINFORCEMENT_EXPONENT
	)
	var wave_size := 1 << exponent
	pending_police_reinforcements = mini(
		pending_police_reinforcements + wave_size,
		MAX_PENDING_REINFORCEMENTS
	)

# reset all the state vals on game end
func reset() -> void:
	player_wanted_level = 0
	illegal_player_kills = 0
	pending_police_reinforcements = 0
	clock_running = false
	current_shift = 0
	current_shift_elapsed = 0.0
	player_stats = {
		"balance": 0,
		"thieves_caught": 0,
		"robbers_defeated": 0,
		"boss_trust": 0,
	}
