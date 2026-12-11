# tutorial_panel.gd
# UI/Interactions

extends Control

@onready var page_title: Label = $CenterContainer/TutorialBox/ContentLayout/PageTitle
@onready var page_text: Label = $CenterContainer/TutorialBox/ContentLayout/PageText
@onready var page_indicator: Label = $CenterContainer/TutorialBox/ContentLayout/PageIndicator
@onready var continue_button: Button = $CenterContainer/TutorialBox/ContentLayout/ContinueButton

# Tutorial Page Contents
var pages := [
	{
		"title": "WELCOME, EMPLOYEE!",
		"text": "Your job is to keep the store running smoothly. Restock shelves, check out customers, and keep an eye out for thieves."
	},
	{
		"title": "KEEP SHELVES FULL!",
		"text": "Customers come in looking for specific items. Restock shelves when supplies run low so customers can find what they need."
	},
	{
		"title": "KEEP YOUR EYES OPEN!",
		"text": "Thieves may want to rob the store. Protect the store. Decide how to handle these thieves."
	},
	{
		"title": "MAKE YOUR BOSS PROUD",
		"text": "Your actions have an affect on Boss Trust. Keep customers happy, manage the store, and handle thieves carefully. Good luck, employee!"
	}
	
]

var current_page := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	continue_button.pressed.connect(_on_continue_pressed)
	hide()

# Start the tutorial from the first page
func start_tutorial() -> void:
	current_page = 0
	show()
	show_page()


# Display the current page
func show_page() -> void:
	var page = pages[current_page]

	page_title.text = page["title"]
	page_text.text = page["text"]
	page_indicator.text = "PAGE %d / %d" % [current_page + 1, pages.size()]

	if current_page == pages.size() - 1:
		continue_button.text = "FINISH"
	else:
		continue_button.text = "CONTINUE"

# Advance to the next page or close the tutorial.
func _on_continue_pressed() -> void:
	if current_page < pages.size() - 1:
		current_page += 1
		show_page()
	else:
		hide()
