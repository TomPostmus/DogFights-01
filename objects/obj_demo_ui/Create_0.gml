/// @description This demo parent object creates a UI demo

// Inherit the parent event
event_inherited();

menu = undefined // the demo menu

/// @function start()
/// @description 
/// @context obj_demo_ui
function start() {

	obj_ui_menu_tree.notify_on_step_in(obj_ui_menu_demo) // step into demo menu
	menu = obj_ui_menu_tree.menu

}