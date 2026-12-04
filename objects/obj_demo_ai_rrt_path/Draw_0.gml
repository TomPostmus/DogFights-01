// Draw RRT for each player
if (demo_players != undefined) {

	for (var i = 0; i < array_length(demo_players); i ++) {

		var _player = demo_players[i]
		if (!instance_exists(_player.motion_planner))
			continue
			
		_player.motion_planner.draw()
		
		if (instance_exists(_player.character)) {
			
			var _body_x = _player.character.body.trunk.x
			var _body_y = _player.character.body.trunk.y
			var _body_th = _player.character.body.get_rotation()
		
			// Draw offsets
			//draw_text(_body_x, _body_y + 20, $"Center offset: {_player.motion_planner.control_center_offset}")
			//draw_text(_body_x, _body_y + 40, $"Steering offset: {_player.motion_planner.control_steering_offset}")
		
		}
		
	}

}