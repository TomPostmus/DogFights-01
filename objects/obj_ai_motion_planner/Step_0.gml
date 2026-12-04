// TODO: reduce cognitive complexity of this script (e.g. with more function calls, seperate controller script)
// Compute movement
move_input = 0 // reset movement inputs
turn_input = 0 
	
if (sm_state == "explore" || sm_state == "optimize" || sm_state == "freeze") {

	if (body_x != undefined && body_y != undefined && body_th != undefined && root) {
			
		// Compute steering and center offsets and completion parameters
		control_steering_offset = 0
		control_center_offset = 0
		var _line_completion = 0 // distance walked over line/arc
		var _line_length = 0 // length of straight or arc
		var _angular_completion = 0
		var _angular_length = 0 // length of turn element in degrees
		
		if (root.type == RRT_TYPE.TURN) {
			
			control_center_offset = point_distance(body_x, body_y, root.x_begin, root.y_begin)
			
			_angular_completion = root.steering * angle_difference(body_th, root.th_begin)
			_angular_length = root.turn_ang_len
			
		} else if (root.type == RRT_TYPE.STRAIGHT) {
			
			var _to_player_dir = point_direction(root.x_begin, root.y_begin, body_x, body_y) // direction and distance from line base to player
			var _to_player_dist = point_distance(root.x_begin, root.y_begin, body_x, body_y)
			
			control_steering_offset = angle_difference(body_th, root.th)
			control_center_offset = -lengthdir_y(_to_player_dist, angle_difference(_to_player_dir, root.th)) // offset of player from line (treat this lengthdir_y as a sin())
			
			_line_completion = root.gear * lengthdir_x(_to_player_dist,  angle_difference(_to_player_dir, root.th)) // progression on line (treat this lengthdir_x as cosine)
			_line_length = root.length
			
		} else if (root.type == RRT_TYPE.ARC) {		
			
			var _center_to_player_dist = point_distance(root.center_x, root.center_y, body_x, body_y) // distance and direction from arc center to player
			var _center_to_player_dir =  point_direction(root.center_x, root.center_y, body_x, body_y)
			
			control_steering_offset = angle_difference(body_th, _center_to_player_dir + root.gear * root.steering * 90)
			control_center_offset = (root.arc_radius - _center_to_player_dist) * root.gear * root.steering
			
			var _completed_arc_angle = root.steering * angle_difference(_center_to_player_dir, root.th_begin - root.gear * root.steering * 90) // the angular portion of the arc it has completed
			_line_completion = degtorad(_completed_arc_angle) * root.arc_radius // completion over arc
			_line_length = degtorad(root.arc_length) * root.arc_radius
			
		}
	
		// Check abortion conditions
		var _abort = false // abort flag for aborting RRT, e.g. in case player has drifted too far from the tree
	
		// Check timer for completing element
		if (control_walk_timer_enabled) {
			if (control_walk_timer <= 0)
				_abort = true // maximal time for completing element elapsed, abort RRT tree
			else 
				control_walk_timer --
		}
		
		// Check arbortion tolerance thresholds for center and steering offsets
		var _center_offset_tolerance = 10 // center offset threshold over which to abort path
		if (control_center_offset_abortion && abs(control_center_offset) > _center_offset_tolerance)
			_abort = true
			
		var _steering_offset_tolerance = 20 // steering offset threshold
		if (control_steering_offset_abortion && abs(control_steering_offset) > _steering_offset_tolerance)
			_abort = true
			
		// Check abortion tolerance threshold for negative line completion
		if (_line_completion < -_center_offset_tolerance) // in case line completion goes negative, and is below center offset tolerance
			_abort = true
	
		// Check if abort flag was raised
		if (_abort) {
			delete_element(root) // destroy RRT
		} else {		
		
			// Control
			if (!rrt_branch_completed) {
		
				// Base input		
				move_input = root.gear
				turn_input = root.steering
		
				// Basic P control
				if (root.type == RRT_TYPE.STRAIGHT || root.type == RRT_TYPE.ARC) {
					var _error = -(control_steering_offset * 1.0 + root.gear * control_center_offset * 1.0) * 0.1
					turn_input = clamp(round(_error), -1, 1)
				}
		
			}
		
			// Check completion threshold for positive completion
			if (root.type == RRT_TYPE.STRAIGHT || root.type == RRT_TYPE.ARC) {
			
				var _line_completion_tolerance = 5
				if (_line_completion > _line_length - _line_completion_tolerance)
					rrt_branch_completed = true
			
			} else if (root.type == RRT_TYPE.TURN) {
		
				var _angular_completion_tolerance = 5
				if (_angular_completion > _angular_length - _angular_completion_tolerance)
					rrt_branch_completed = true
			
		
			} else if (root.type == RRT_TYPE.ROOT) {
				rrt_branch_completed = true
			}
		
			// Upon completion, try going to next branch
			if (rrt_branch_completed) {
		
				// Update state machine
				event_perform(ev_alarm, 1) // perform state machine update event
			
				// Choose next branch from the path as current branch
				if (ds_list_size(path) > 1) { // if more elements in path than element we just completed
			
					var _next_branch = path[|1] // next branch in path
					reroot_at_cut(_next_branch) // reroot at next branch
				
					// Lower completion flag, reset timer
					rrt_branch_completed = false 
					control_walk_timer = control_walk_maxtime
			
				}		
	
			}
		
		}

	}

}