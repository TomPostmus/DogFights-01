event_inherited()

parent = undefined // parent menu which it can go back to
children = ds_map_create() // map from object_index of a obj_menu to the instance created of that object
windows = ds_list_create()

active = false // whether menu can be interacted with

/// @function draw()
/// @description Draw this menu
/// @context obj_ui_menu
draw = function() {
	for (var i = 0; i < ds_list_size(windows); i ++)
		windows[|i].draw()
}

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