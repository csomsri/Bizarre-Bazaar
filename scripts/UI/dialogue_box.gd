# UI Logic: 
# This Class handles dialogue 
# Lets it be easier to call and create dialogue
class_name DialogueBox
extends Control

const CHARS_PER_SEC := 40

signal continue_pressed

var dialogue_name:Label # e.g. BOSS
var dialogue_text:Label # e.g. 'How you doing?'
var dialogue_hint:Label # e.g. 'press E to...'

# to prevent interact during typing tween
var typing_tween:Tween


func _ready() -> void:
	dialogue_name = $NameTag/Name
	dialogue_text = $Panel/VBox/Text
	dialogue_hint = $Panel/VBox/Hint
	
	self.visible = false
	dialogue_hint.visible = false


func show_box() -> void:
	self.visible = true
	

func hide_box() -> void:
	self.visible = false
	$TypingSound.stop()


func show_line(name_tag_in:String, text_in:String) -> void:
	dialogue_name.text = name_tag_in
	dialogue_text.text = text_in
	
	# play typing sound
	var typing: AudioStreamPlayer = $TypingSound
	typing.play(randf()*typing.stream.get_length())
	
	# how much of the text is visible
	dialogue_text.visible_ratio = 0.0
	typing_tween = create_tween()
	
	# make interact  button visible once typing is done
	typing_tween.finished.connect(_on_typing_done)
	
	# creates a typing effect over a period of time
	typing_tween.tween_property(dialogue_text, "visible_ratio", 1.0, 2.0) 
	
	await typing_tween.finished


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if typing_tween.is_running():
		return
	if not event.is_action_pressed("interact"):
		return
	
	# only one script hadnling input (prvent player script also handling it)
	get_viewport().set_input_as_handled()
	
	continue_pressed.emit()
	
	
func _on_typing_done() -> void:
	dialogue_hint.visible = true
	$TypingSound.stop()
