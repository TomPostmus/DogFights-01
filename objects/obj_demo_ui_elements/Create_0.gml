// Inherit the parent event
event_inherited();

// TODO: this does not work currently. We need a reference to menu here, in the UI demos
// The framework for UI demos needs to be thought through a bit better probably
window = create_ui(0, 0, obj_ui_window_demo_ui_elements)
obj_ui_menu_demo_ui.add_window(window)