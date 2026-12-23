if (active && subfocus) {
	
	// Update mouse circles
	for (var i = 0; i < array_length(mouse_circles); i ++) {
		mouse_circles[i].update()
		
		if (mouse_circles[i].destroy_flag) {
			array_delete(mouse_circles, i, 1)
			i --
		}
		
	}
	
	// Check mouse hover and click events
	var _mouse = window_to_gui_coordinates(window_mouse_get_x(), window_mouse_get_y())
	var _absolute_position = get_absolute_position()
	var _mouse_inside = shape_background.point_inside(_absolute_position[0], _absolute_position[1], _mouse[0], _mouse[1])
	
	if (_mouse_inside) {	
		
		var mouse_relative_position = [
			_mouse[0] - _absolute_position[0],
			_mouse[1] - _absolute_position[1]
		]
		
		if (!hover_circle_weak_ref) {
			var _hover_circle = new MouseCircle(
				mouse_relative_position[0], 
				mouse_relative_position[1], 
				id
			)
			hover_circle_weak_ref = weak_ref_create(_hover_circle) // track mouse circle struct
			array_push(mouse_circles, _hover_circle) // add to mouse circles array
			if (array_length(mouse_circles) > 1)
				var j = 0
		}
		
		//if (mouse_check_button(mb_left))
		
		//if (mouse_check_button_released(mb_left))
		//	if (clicked_callback && is_method(clicked_callback))
		//		method_call(clicked_callback)
	}
	
	if (!_mouse_inside && hover_circle_weak_ref) {
		hover_circle_weak_ref.ref.fade()
		hover_circle_weak_ref = undefined // stop tracking hover circle TODO: this removes the struct also from the mouse_circles list for some reason, fix that
	}
	
}