// Insert RRT paths into motion planning layer of players
if (demo_players != undefined) {
	
	// Spawn players for linear paths
	for (var i = 0; i < array_length(linear_path_generators); i ++) {
	
		var _player = demo_players[i]
		if (!instance_exists(_player.motion_planner))
			continue
			
		var _path = linear_path_generators[i]
		
		// Spawn character at begin of path
		if (!instance_exists(_player.character)) {
		
			var _character = obj_spawns_controller.spawn_character(
				_path[0].x_begin, _path[0].y_begin, _path[0].th_begin)
			_player.character = _character // assign to player
			
			motion_planner_insert_rrt_path(_player.motion_planner, _path) // insert path into player's motion planner	
		
		// Check completion of path
		} else if (!_player.motion_planner.root ||
				  (ds_list_size(_player.motion_planner.elements) == 1 && _player.motion_planner.rrt_branch_completed)) {
		
			linear_path_respawn_timers[i] ++
			if (linear_path_respawn_timers[i] >= linear_path_respawn_frames) {
				if (_player.motion_planner.root)
					_player.motion_planner.delete_element(_player.motion_planner.root) // reset tree
				
				instance_destroy(_player.character) // despawn
				linear_path_respawn_timers[i] = 0 // reset timer
			}
		
		}
	
	}
	
	// Spawn players for cyclic paths
	for (var i = 0; i < array_length(cyclic_path_generators); i ++) {
		
		var _player = demo_players[array_length(linear_path_generators)+i]
		if (!instance_exists(_player.motion_planner))
			continue
			
		var _path = cyclic_path_generators[i]
		
		// Spawn character at begin of path
		if (!instance_exists(_player.character)) {
		
			var _character = obj_spawns_controller.spawn_character(
				_path[0].x_begin, _path[0].y_begin, _path[0].th_begin)
			_player.character = _character // assign to player
			
			motion_planner_insert_rrt_path(_player.motion_planner, _path) // insert path into player's motion planner	
		
		// Continuously update cyclic path
		} else if (_player.motion_planner.root) {
		
			motion_planner_update_cyclic_path(_player.motion_planner, i)
		
		}
	
	}
	
}