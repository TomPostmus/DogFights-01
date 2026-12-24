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
		
		// Create hover shape on hover
		if (!hover_circle) {
			hover_circle = new MouseShape(
				mouse_relative_position[0], 
				mouse_relative_position[1], 
				id,
				attributes.hover_colour,
				attributes.hover_alpha
			) // track mouse circle struct
			hover_circle.alpha = 0.2 // give a little headstart in alpa
			array_push(mouse_circles, hover_circle) // add to mouse circles array
		}
		
		// Create click shape on click
		if (mouse_check_button_pressed(mb_left) && !click_circle) {
			click_circle = new MouseShape(
				mouse_relative_position[0], 
				mouse_relative_position[1], 
				id,
				attributes.click_colour,
				attributes.click_alpha
			)
			array_push(mouse_circles, click_circle) // add to mouse circles array
		}
		
		if (mouse_check_button_released(mb_left))
			if (clicked_callback && is_method(clicked_callback))
				method_call(clicked_callback)
	} else {
	
		if (hover_circle) {
			hover_circle.fade()
			hover_circle = undefined // stop tracking hover circle
		}
		
		if (click_circle && !mouse_check_button(mb_left)) {
			click_circle.fade()
			click_circle = undefined
		}
		
	}
	
}