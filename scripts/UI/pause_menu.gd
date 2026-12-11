# pause_menu.gd
# UI/Interactions

# Pause Menu with Resume, How to Play, and Quit BUttons

extends Control

# Button References
@onready var resume_button: Button = $CenterContainer/MenuPanel/MenuLayout/ResumeButton
@onready var how_to_play_button: Button = $CenterContainer/MenuPanel/MenuLayout/HowToPlayButton
@onready var quit_button: Button = $CenterContainer/MenuPanel/MenuLayout/QuitButton

# Player Crosshair Reference
@onready var crosshair: Label = get_node("../Player2/CanvasLayer/CenterContainer/Label")

# INteraction Prompts Reference
@onready var interaction_prompt: Control = get_node("../GameplayHUD/HUDRoot/InteractionPrompt")

# Tutorial Reference
@onready var tutorial_panel: Control = get_node("../TutorialPanel")

func _ready() -> void:
	# Keep the pause menu even when game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Connect menu buttons.
	resume_button.pressed.connect(resume_game)
	how_to_play_button.pressed.connect(open_how_to_play)
	quit_button.pressed.connect(quit_game)
	
	# Hide the menu whtn the the game first starts
	hide()


# Toggle pause with Escape
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if visible:
			resume_game()
		else:
			pause_game()
		
		get_viewport().set_input_as_handled()


# Pause game and show menu
func pause_game() -> void:
	show()
	get_tree().paused = true
	# Release mouse so cursor is visible and player can click buttons
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	crosshair.hide()
	interaction_prompt.hide()

# Close the menu and resume gameplay
func resume_game() -> void:
	hide()
	get_tree().paused = false
	# Mousse back to gameplay
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	crosshair.show()
	interaction_prompt.show()

# Tutorial pages (added soon)
func open_how_to_play() -> void:
	tutorial_panel.start_tutorial()

# Exit the game
func quit_game() -> void:
	get_tree().quit()
