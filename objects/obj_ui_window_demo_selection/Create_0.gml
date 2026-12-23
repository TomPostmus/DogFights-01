/// @description 

// Inherit the parent event
event_inherited();

title = "Choose a demo"
button_h = 40

// Demos
demo_buttons = ds_list_create()
demo_object_indices = [ // demo list
	obj_demo_engine_layer_ai_astar_path, 
	obj_demo_ai_rrt_path, 
	obj_demo_ai_rrt_grid_path_field, 
	obj_demo_lobby_josephs_farm_teambattle,
	obj_demo_lobby_teambattle_test_room,
	obj_demo_engine_layer_start_spawn_characters,
	obj_demo_ui_element_multi_option
]
demo_names = [ // corresponding names
	"AI player A* path example",
	"AI player RRT path example",
	"RRT path A* path field",
	"Joseph's Farm Teambattle",
	"Test Room Teambattle",
	"Team start spawn",
	"UI Demo multi-option element"
]

// Add buttons for demos
for (var i = 0; i < array_length(demo_object_indices); i ++) {
	
	var _button = add_button() // add button for demo
	_button.text.text = demo_names[i]
	_button.demo_object_index = demo_object_indices[i] // pass demo object index to button
	ds_list_add(demo_buttons, _button)
	
	// Bind callback to button
	if (object_is_ancestor(demo_object_indices[i], obj_demo_ui)) {
		
		_button.clicked_callback = method(_button, function() { // bind callback to button
			
			var _demo = create_ui(0, 0, demo_object_index) // instantiate demo
			emit_command(new UICommandMenuStepIn(obj_ui_menu_demo_ui)) // step into demo ui menu
			_demo.start()
		
		})

	} else if (object_is_ancestor(demo_object_indices[i], obj_demo_lobby)
			|| object_is_ancestor(demo_object_indices[i], obj_demo_engine_layer)) {
			
		_button.clicked_callback = method(_button, function() {
			
			var _demo = create_ui(0, 0, demo_object_index) // instantiate demo
			emit_command(new UICommandMenuNewRoot(obj_ui_menu_demo_overlay)) // initialize new root of menu tree, at new menu type
			_demo.start()
		
		})
		
	}

}