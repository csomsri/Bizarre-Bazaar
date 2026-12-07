class_name WallClock
extends Node3D

signal press_finished
signal receipt_printed

var press_depth:float

# duration of single print, pause after single print, and read pause at the end of print recipt
var receipt_line_time:float
var receipt_line_pause:float
var receipt_read_time:float

# to reset positions after press
var _rest_positions := {}

#clock
var clock_display:Label3D
var clock_in_button:MeshInstance3D
var clock_out_button:MeshInstance3D

# clock blinking(win cutscene)
var _blinking :=false
var _default_color:Color
@export var _blink_color:Color = Color(1.0, 0.25,0.15)

#receipt
var receipt:Node3D
var receipt_text:Label3D

#sounds
var punch_sound: AudioStreamPlayer3D 
var printer_sound: AudioStreamPlayer3D


func _ready() -> void:
	clock_display = $Display
	clock_in_button = $InButton
	clock_out_button = $OutButton
	punch_sound = $PunchSound
	printer_sound = $PrinterSound
	
	ShiftMgr.time_changed.connect(_on_time_changed)
	_on_time_changed(ShiftMgr.get_hour(), ShiftMgr.get_minute()) 
	
	# store initial clock in/out button positions
	_rest_positions[clock_in_button] = clock_in_button.position
	_rest_positions[clock_out_button] = clock_out_button.position
	
	receipt = $Receipt
	receipt_text = $Receipt/Text
	_rest_positions[receipt] = receipt.position
	
	# read settings from the json file
	press_depth = GameSettings.get_value("clock", "press_depth")
	receipt_line_time = GameSettings.get_value("clock", "receipt_line_time")
	receipt_line_pause = GameSettings.get_value("clock", "receipt_line_pause")
	receipt_read_time = GameSettings.get_value("clock","receipt_hold_time")
	
	hide_receipt()

	
# display time on the clock
func _on_time_changed(_hour:int, _minute:int) -> void:
	if not _blinking:
		clock_display.text = ShiftMgr.get_time_str()

# for pressed button, smoothly move/change its x position
func press(btn:String) -> void:
	var button := _get_button(btn)
	var rest:Vector3 = _rest_positions[button]
	var pushed := rest - Vector3(-press_depth, 0, 0, )

	punch_sound.play()
	
	# smooth press
	var tween := create_tween()
	tween.tween_property(button, "position", pushed, 0.25)
	tween.tween_property(button, "position", rest, 0.3)
	await tween.finished

	press_finished.emit()
	
# move x cord of the button
func set_pressed_state(btn: String) -> void:
	var button := _get_button(btn)
	button.position = _rest_positions[button]

# maps string to an actual button, maybe do via Dict
func _get_button(btn: String) -> MeshInstance3D:
	if btn == "OUT":
		return clock_out_button
	return clock_in_button
	
func print_receipt(text: Array[String], credits: Array[String] =[], with_sound:bool=true) ->void:
	# reset
	hide_receipt()
	receipt_text.text = "\n".join(text) 
	receipt.visible = true
	
	# calculate the slide step based on the heigh of the recipt paper
	var paper_height:float = ($Receipt/Paper.mesh as BoxMesh).size.y
	var down: Vector3 = receipt.transform.basis.y * -1.0
	var slide_step := down * paper_height / text.size()
	
	if with_sound:
		printer_sound.play()
		
	# in reverse order (bottom up) add and print lines to the receipt and 'print' it out
	for i in range(text.size() -1, -1, -1):
		#receipt_text.text = text[i] + "\n" + receipt_text.text
		var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(receipt, "position", receipt.position + slide_step, receipt_line_time)
		tween.tween_interval(receipt_line_pause)
		await tween.finished
	
	
	printer_sound.stop()
	
	# instant didnt work, added time to read
	await get_tree().create_timer(receipt_read_time).timeout
	
	if not credits.is_empty():
		await _glitch_credits(credits)
		await get_tree().create_timer(receipt_read_time/2).timeout
	
	receipt_printed.emit()
	hide_receipt()
	
	
func hide_receipt() -> void:
	receipt.visible = false
	receipt.position = _rest_positions[receipt]
	receipt_text.text =""
	
	printer_sound.stop()
	
# clock display blinking and alternating text 
func start_blink(display_text:Array[String], interval:float=0.3) ->void:
	if _blinking:
		return
	_blinking = true
	
	
	_default_color = clock_display.modulate
	clock_display.modulate = _blink_color
	var txt_no := 0
	
	# similar to logo blink
	while is_inside_tree() and _blinking:
		clock_display.text = display_text[txt_no]
		txt_no +=1
		if txt_no > len(display_text)-1:
			txt_no = 0
			
		await get_tree().create_timer(interval).timeout
		
		# stutter
		clock_display.modulate.a = 0
		await get_tree().create_timer(interval).timeout
		
		# turingin it off
		clock_display.modulate.a = 1.0

	#cleanup
	clock_display.modulate = _default_color
	clock_display.text = ShiftMgr.get_time_str()
	
func end_blink() ->void:
	if not _blinking:
		return
	_blinking = false
	
func _glitch_credits(credits:Array[String]=[]) -> void:
	if credits.is_empty():
		return
	
	# stutter: a few quick on/off blinks
	for i in randi_range(3, 5):
		receipt.visible = false
		await get_tree().create_timer(randf_range(0.04, 0.12)).timeout
		receipt.visible = true
		await get_tree().create_timer(randf_range(0.05, 0.2)).timeout
	
	# switch while it's hidden, so it pops back already changed
	receipt.visible = false
	
	var black_paper := StandardMaterial3D.new()
	black_paper.albedo_color = Color.BLACK
	$Receipt/Paper.material_override = black_paper
	
	receipt_text.text = "\n".join(credits)
	receipt_text.modulate = Color.WHITE
	
	await get_tree().create_timer(0.15).timeout
	receipt.visible = true
	
	# give the player time to read the credits
	await get_tree().create_timer(receipt_read_time * 2.0).timeout

# Clockout during closing time	
func can_pickup() -> bool:
	return ShiftMgr.clock_running and ShiftMgr.is_closing


# Warn players of customers remaining
func get_interaction_prompt() -> String:
	var customers_left := get_tree().get_node_count_in_group("store_customers")

	if customers_left > 0:
		return "CUSTOMERS REMAINING: %d" % customers_left

	return "Clock Out"


# Clock out and end shift
func clock_out() -> void:
	if not can_pickup():
		return

	if get_tree().get_node_count_in_group("store_customers") > 0:
		return

	ShiftMgr.end_shift()
	
