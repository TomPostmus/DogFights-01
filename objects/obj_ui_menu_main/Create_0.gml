// Inherit the parent event
event_inherited();

// Create main window
window = create_ui(0, 0, obj_ui_window_menu_buttons_list)
window.title = "DogFights"
obj_ui_window_controller.center_window(window)
add_window(window) // add main menu window to windows

// Add buttons
var _button_start_game = window.add_button()
_button_start_game.text.text = "Start game"

var _button_demos = undefined
if (obj_init.debug) { // if game runs in debug mode
	_button_demos = window.add_button() // demos become visible
	_button_demos.text.text = "Demos"
	_button_demos.clicked_callback = function() {emit_command(new UICommandMenuStepIn(obj_ui_menu_demo_selection))}
}

var _button_settings = window.add_button()
_button_settings.text.text = "Settings"

var _button_exit = window.add_button()
_button_exit.text.text = "Exit"
_button_exit.clicked_callback = function() {game_end()}