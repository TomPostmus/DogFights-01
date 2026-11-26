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
		} else if (!_player.motion_planner.root) {
		
			linear_path_respawn_timers[i] ++
			if (linear_path_respawn_timers[i] >= linear_path_respawn_frames) {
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
		
			//motion_planner_update_cyclic_path(_player.motion_planner, _path)
		
		}
	
	}
	
	//instance_exists(demo_player.character) && instance_exists(demo_player.character.body) && instance_exists(demo_player.motion_planner)
	//for (var i = 0; i < number_of_paths; i ++) {
		
	//	if (!instance_exists(demo_players[i].motion_planner) || !instance_exists(demo_players[i].character))
	//		continue
		
	//	if (cyclic_paths[i] == undefined) {
	
	//		var _body_x = demo_players[i].character.body.trunk.x
	//		var _body_y = demo_players[i].character.body.trunk.y
	//		var _body_th = demo_players[i].character.body.get_rotation()	
		
	//		//demo_players[i].motion_planner.sm_state = "freeze" // freeze layer, such that growing is disabled
		
	//		cyclic_paths[i] = method_call(cyclic_path_generators[i], [_body_x, _body_y, _body_th]) // generate path from x, y, th position
	//		motion_planner_insert_rrt_path(demo_players[i].motion_planner, cyclic_paths[i])	
		
	//	} else if (demo_players[i].motion_planner.root) { // if cyclic path was generated and motion planner tree has not been canceled
		
	//		//motion_planner_update_cyclic_path(demo_players[i].motion_planner, cyclic_paths[i]) // update cyclic path
		
	//	}
		
	//}
	
}