event_inherited()

parent = undefined // parent menu which it can go back to
children = ds_map_create() // map from object_index of a obj_menu to the instance created of that object
windows = ds_list_create()

active = false // whether menu can be interacted with

/// @function wake_up()
/// @description Wake up this menu, i.e. activate its windows
/// @context obj_ui_menu
wake_up = function() {
	active = true
	for (var i = 0; i < ds_list_size(windows); i ++)
		windows[|i].active = true
}

/// @description Make menu inactive
/// @context obj_ui_menu
sleep = function() {
	active = false
	for (var i = 0; i < ds_list_size(windows); i ++)
		windows[|i].active = false
}

/// @description Add window to windows list
/// @param {obj_ui_window} window The window to add
/// @context obj_ui_menu
add_window = function(_window) {

	ds_list_add(windows, _window)
	_window.command_pipeline_parent = id // set command pipeline parent

}

/// @description Remove window from windows list
/// @param {obj_ui_window} window The window to remove
/// @context obj_ui_menu
remove_window = function(_window) {

	var _list_i = ds_list_find_index(windows, _window)
	if (_list_i == -1)
		show_error("Could not remove window that is not part of menu's window list.", true)
		
	ds_list_delete(windows, _list_i)

}

/// @function draw()
/// @description Draw the windows belonging to this menu
/// @context obj_ui_menu
draw = function() {
	for (var i = 0; i < ds_list_size(windows); i ++)
		windows[|i].draw()
}