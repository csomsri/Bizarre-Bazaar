class_name CutsceneManager
extends Node3D

var runner:CutsceneRunner
var camera:Camera3D
var cutscene_ui:CanvasLayer
var play_button:Button

@export var player: CharacterBody3D 

@export var clock_shot:Marker3D
@export var timelapse_shot: Marker3D
@export var boss_shot:Marker3D
@export var door_shot:Marker3D

@export var clock: WallClock
@export var day_night: Node3D

@export var boss:Node3D # TODO: placeholder
@export var now_hiring_sign:Node3D
	
@export var glide_path: Path3D
@export var walk_path: Path3D

@export var sliding_door:Node3D
@export var phone:Node3D

@export var hud: GameplayHUD
@export var inventory_ui: Control
@export var fog_volumes: Array[FogVolume]

@export var door_inside_shot: Marker3D
@export var new_employee: Node3D
@export var exit_walk_path1:Path3D
@export var exit_walk_p1: Marker3D
@export var exit_walk_path2:Path3D
@export var exit_walk_p2: Marker3D
@export var exit_walk_path3:Path3D

var bars_slide_time:float

var fade_time:float

var title_fade_time:float
var title_hold_time:float

var timelapse_seconds:float
var timelapse_from_hour:float
var timelapse_to_hour:float

var _inventory_was_visible: bool
var _inventory_process_mode: Node.ProcessMode

var fog_densities: Dictionary = {}
var _ending_started := false

func _ready() -> void:
	runner = $CutsceneRunner
	camera = $CutsceneCamera
	cutscene_ui = $CutsceneUI
	play_button = $CutsceneUI/TitleScreen/PlayButton
	
	ShiftMgr.shift_ended.connect(_on_shift_ended)
	ShiftMgr.game_ended.connect(func(): play_ending("win"))
	
	#start on black screen, with hidden title
	cutscene_ui.get_node("Fade").modulate.a =1.0
	cutscene_ui.get_node("TitleCard").modulate.a= 0.0
	
	# load from json settings fole
	bars_slide_time = GameSettings.get_value("cutscene", "bars_slide_time")
	fade_time = GameSettings.get_value("cutscene", "fade_time")
	title_fade_time = GameSettings.get_value("cutscene", "title_fade_time")
	title_hold_time = GameSettings.get_value("cutscene", "title_hold_time")
	
	timelapse_seconds = GameSettings.get_value("cutscene", "timelapse_seconds")
	timelapse_from_hour = fmod(GameSettings.get_value("shift", "start_hour") + GameSettings.get_value("shift", "length_hours"),24)
	timelapse_to_hour = GameSettings.get_value("shift", "start_hour")
	
	# wait for entire terrain scene to be ready
	await owner.ready
	
	# store fog densities (to hide during curscne)
	for volume in fog_volumes:
		var mat:= volume.material as FogMaterial
		if mat !=null:
			fog_densities[mat] = mat.density
	
	_hide_gameplay_ui()
	ShiftMgr.set_time(22.5) # TODO: should be in spec
	
	# load and run title screen
	var ctx := _build_ctx(0)
	var commands:Array[CutsceneCommand] = _title_screen_cs_commands()
	await runner.run(commands, ctx)
	$Sounds/TitleMusic.play()
	
	# wait for player to start the game
	play_button.grab_focus()
	await play_button.pressed
	_fade_out_sound($Sounds/TitleMusic, 2.0)
	
	# load and run opening cutscene
	commands = _game_intro_cs_commands()
	await runner.run(commands, ctx)
	
	_restore_gameplay_ui()
	ShiftMgr.start_shift(1, 22.5)
	
func _fade_out_sound(player: AudioStreamPlayer, duration: float) -> void:
	var start_db := player.volume_db
	var tween := create_tween()
	tween.tween_property(player, "volume_db", -60.0, duration)
	tween.tween_callback(player.stop)
	tween.tween_callback(func(): player.volume_db = start_db)	
		
func _on_shift_ended(shift_no:int) -> void:
	_hide_gameplay_ui()
	# init cutscne context
	var ctx := _build_ctx(shift_no)
	
	# set the cutscene commands
	var commands:Array[CutsceneCommand] = _shift_end_cs_commands(shift_no)
	
	# wait for cutscene commadns to complet
	await runner.run(commands, ctx)
	
	_restore_gameplay_ui()
	ShiftMgr.start_shift(shift_no + 1)

func _build_ctx(shift_no:int) -> CutsceneContext:
	var ctx := CutsceneContext.new()
	ctx.host = self
	ctx.camera = camera
	ctx.player = player
	ctx.cutscene_ui = cutscene_ui
	ctx.clock = clock
	ctx.shift = shift_no
	ctx.stats = ShiftMgr.get_player_stats()
	ctx.day_night = day_night
	ctx.paths = {
		"IntroGlide": glide_path,
		"IntroWalk": walk_path,
		"ExitWalk1": exit_walk_path1,
		"ExitWalk2":exit_walk_path2,
		"ExitWalk3":exit_walk_path3,
	}
	ctx.props = {
		"NowHiringSign": now_hiring_sign,
		"SlidingDoor": sliding_door,
		"Phone":phone,
		"NewEmployee":new_employee,
	}
	ctx.camera_shots ={
		"ClockShot":clock_shot,
		"TimeLapseShot":timelapse_shot,
		"BossShot":boss_shot,
		"DoorShot":door_shot,
		"DoorInsideShot": door_inside_shot,
		"ExitWalkP1": exit_walk_p1,
		"ExitWalkP2":exit_walk_p2,
	}
	ctx.fog_volumes = fog_volumes
	ctx.fog_densities = fog_densities
	
	return ctx
	
func _hide_gameplay_ui() -> void:
	hud.hide()
	
	# save the inventory statte before making it not visibke
	_inventory_was_visible = inventory_ui.visible
	_inventory_process_mode = inventory_ui.process_mode
	
	inventory_ui.hide()
	# stop I key in process
	inventory_ui.process_mode = Node.PROCESS_MODE_DISABLED
	
func _restore_gameplay_ui() -> void:
	hud.show()
	
	inventory_ui.process_mode = _inventory_process_mode
	inventory_ui.visible = _inventory_was_visible
	
func _shift_end_cs_commands(shift_no:int) -> Array[CutsceneCommand]:
	return [
		LockPlayerCommand.new(true),
		CinemaBarsCommand.new(true, bars_slide_time),
		MoveCameraCommand.new("ClockShot"),
		ClockPressCommand.new("OUT"),
		PrintReceiptCommand.new(),
		FadeFogCommand.new(false, 0, 1),
		FadeCommand.new(true, fade_time),
		MoveCameraCommand.new("TimeLapseShot"),
		
		FadeCommand.new(false, fade_time),
		FadeFogCommand.new(true, 3, 7),
		TimeLapseCommand.new(timelapse_from_hour, timelapse_to_hour, timelapse_seconds),
		FadeCommand.new(true, fade_time),
		TitleCommand.new("NIGHT %d" % (shift_no + 1), title_hold_time, title_fade_time),
		FadeCommand.new(false, 0),
		MoveCameraCommand.new("ClockShot"),
		ClockPressCommand.new("IN"),
		# boss dialogue
		CinemaBarsCommand.new(false, bars_slide_time),
		MoveCameraCommand.new("Player"),
		LockPlayerCommand.new(false),
	]

func _title_screen_cs_commands() ->Array[CutsceneCommand]:
	return [
		LockPlayerCommand.new(true),
		MovePlayerCommand.new("DoorShot"),
		SetVisibleCommand.new("NowHiringSign", true),
		SetVisibleCommand.new("NewEmployee", false),
		#SetVisibleCommand.new("Boss", true),
		FadeFogCommand.new(false, 0),
		MoveCameraCommand.new("TimeLapseShot"),
		#FadeCommand.new(false, fade_time),
		FadeUICommand.new("TitleScreen", true, 0.5),
		# show title screenn
	]

func _game_intro_cs_commands() -> Array[CutsceneCommand]:
	return [
		CinemaBarsCommand.new(true, bars_slide_time),
		FadeUICommand.new("TitleScreen", false, fade_time),
		FadeCommand.new(false, fade_time),
		FadeFogCommand.new(true, 6),
		FollowPathCommand.new("IntroGlide", 6.0, "DoorShot", 0.995),
		OpenDoorCommand.new(true),
		PhoneCommand.new(true),
		FollowPathCommand.new("IntroWalk", 4, "BossShot", 0.8, true),
		PhoneCommand.new(false),
		MoveCameraCommand.new("BossShot"),
		DialogueCommand.new("BOSS", "Why, why are you late"),
		MoveCameraCommand.new("ClockShot"), 
		MovePlayerCommand.new("ClockShot"),
		ClockPressCommand.new("IN"),
		OpenDoorCommand.new(false),
		SetVisibleCommand.new("NowHiringSign", false),
		CinemaBarsCommand.new(false, bars_slide_time),
		MoveCameraCommand.new("Player"),
		LockPlayerCommand.new(false),
	]

func _win_cs_commands() -> Array[CutsceneCommand]:
	return [
		LockPlayerCommand.new(true),
		FadeFogCommand.new(false, 2.0),
		CinemaBarsCommand.new(true, bars_slide_time),
		ClockBlinkCommand.new(true, ["YOU WON!", "6:30 AM"]),
		MoveCameraCommand.new("ClockShot"),
		ClockPressCommand.new("OUT"),
		PrintReceiptCommand.new(),
		SetVisibleCommand.new("NewEmployee", true),
		TurnCameraCommand.new(-90, 0.5),
		FollowPathCommand.new("ExitWalk1", 2, "ExitWalkP1", 0.8, true),
		FollowPathCommand.new("ExitWalk2", 2, "ExitWalkP2", 0.8, true),
		FollowPathCommand.new("ExitWalk3", 3, "DoorInsideShot", 0.8, true),
		OpenDoorCommand.new(true),
		DialogueCommand.new("NEW EMPLOYEE", "Hi, i'm new employee, sorry i'm 30 min late"),
		#MoveCameraCommand.new("DoorInsideShot"),
		FadeCommand.new(true, fade_time),
		PhoneCommand.new(true),
		ClockBlinkCommand.new(false),
		#FadeCommand.new(false, fade_time),
	]
	
#func _process(_delta: float) -> void:
	#if Input.is_action_just_pressed("debug_win"):
		#play_ending("won")
		
func play_ending(reason: String) ->void:
	# no double ending
	if _ending_started:
		return
	_ending_started = true
	
	_hide_gameplay_ui()
	
	var ctx := _build_ctx(ShiftMgr.current_shift)
	
	var cmds:Array[CutsceneCommand]
	if reason == "win":
		cmds = _win_cs_commands()
	else:
		push_error("[CutsceneManager] unknown ending: %s" % reason)
		return
	# TODO: fired 
	# TODO: killed
	# TODO: arrested
		
	await runner.run(cmds, ctx)
	
	
