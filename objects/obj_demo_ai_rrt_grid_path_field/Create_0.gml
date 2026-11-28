/// @description

// Inherit the parent event
event_inherited();

grid_planner = noone
arrow_orientation = 0 // orientation of arrow at cursor

/// @function start()
/// @description Starts demo
/// @context obj_demo_ai_rrt_grid_path_field
function start() {
	start_engine(rm_ai_demo_rrt_grid_path_field)
}


notify_on_engine_room_start = function() {

	grid_planner = create_controllers(obj_ai_grid_planner)
	grid_planner.sm_state = "freeze"
	
	var _path = path_add()
	if (mp_grid_path(obj_ai_topology.grid, _path, 
		obj_marker_spawn_player.x, obj_marker_spawn_player.y, 
		obj_ai_path_point.x, obj_ai_path_point.y, true)) {
		
		grid_planner.insert_path(_path)
		
	} else {
		show_error("Could not compute path.", true)
	}
	
	obj_viewport_controller.set_viewport_overview_mode(0) // set overview mode of viewport

}