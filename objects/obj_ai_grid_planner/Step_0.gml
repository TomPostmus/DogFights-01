if (sm_state != "freeze" && body_x != undefined && body_y != undefined && cost_field != undefined && root) { // check if received inputs from player
	
	// Check if still has line collision with root
	var _line_collision = true
	for (var j = 0; j < array_length(obj_ai_topology.obstr_objects); j ++) { // check line collision with current node
		if (instance_exists(collision_line(root.x, root.y, body_x, body_y, obj_ai_topology.obstr_objects[j], false, true))) {
			_line_collision = false
			delete_element(root) // if no line collision, destroy root, rebuild A* grid
			break
		}
	}
	
	// Move through path
	if (_line_collision && ds_list_size(path) > 1) { // if path is set, and at least 2 long
		
		var _cur_dist = point_distance(root.x, root.y, body_x, body_y) // distance from player to current cell
		
		var _next_cell = undefined
		for (var i = 1; i < ds_list_size(path); i ++) { // loop through cells in path that are not current cell
			
			var _gridcell = path[|i]
			
			var _dist = point_distance(_gridcell.x, _gridcell.y, body_x, body_y) // compute distance
			
			_line_collision = true
			for (var j = 0; j < array_length(obj_ai_topology.obstr_objects); j ++) { // compute line collision
				if (instance_exists(collision_line(_gridcell.x, _gridcell.y, body_x, body_y, obj_ai_topology.obstr_objects[j], false, true))) {
					_line_collision = false
					break
				}
			}
			
			if (_line_collision && _dist < _cur_dist) { // if found cell in path that has line collsion with body and that is closer to player than current cell
				_next_cell = _gridcell // set as next and break
				break
			}
		}
		
		if (_next_cell != undefined) { // if found closer cell
			
			reroot_at_cut(_next_cell) // reroot at that cell
				
		}
	}
}