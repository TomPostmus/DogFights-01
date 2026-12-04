/// @description Update arrow orientation

arrow_orientation += 2 * (keyboard_check(ord("A")) - keyboard_check(ord("D")))

// Advance root which space bar
if (keyboard_check(vk_space)) {

	if (instance_exists(grid_planner)) {
		
		if (ds_list_size(grid_planner.path) > 1) {
			var _next_cell = grid_planner.path[|1]
			grid_planner.reroot_at_cut(_next_cell)		
		}
	
	}

}