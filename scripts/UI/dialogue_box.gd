class_name DialogueBox
extends PanelContainer

signal continue_pressed

var dialogue_name:Label
var dialogue_text:Label


func _ready() -> void:
	dialogue_name = $VBox/NameTag
	dialogue_text = $VBox/Text
	
	self.visible = false

func show_box() -> void:
	self.visible = true
	

func hide_box() -> void:
	self.visible = false

func show_line(name_tag_in:String, text_in:String) -> void:
	dialogue_name.text = name_tag_in
	dialogue_text.text = text_in
	
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not event.is_action_pressed("interact"):
		return
	
	# only one script hadnling input (prvent player script also handling it)
	get_viewport().set_input_as_handled()
	
	continue_pressed.emit()
