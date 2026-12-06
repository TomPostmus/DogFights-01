// Mouse clicks in viewport event
if (mouse_check_button_pressed(mb_left) && mouse_is_in_viewport()) {
	
	mouse_hold = true
	mouse_previous_x = display_mouse_get_x()
	mouse_previous_y = display_mouse_get_y()

// Mouse holds event
} else if (mouse_hold) {
		
	// Compute delta of mouse
	var _mouse_delta_x = display_mouse_get_x() - mouse_previous_x
	var _mouse_delta_y = display_mouse_get_y() - mouse_previous_y
		
	var _result = display_to_world_coordinates(_mouse_delta_x, _mouse_delta_y)
	var _mouse_delta_x_w = _result[0] // to world coordinates
	var _mouse_delta_y_w = _result[1]
	
	// Set speed
	view_speed_x = -_mouse_delta_x_w
	view_speed_y = -_mouse_delta_y_w
		
	// Update previous variables
	mouse_previous_x = display_mouse_get_x()
	mouse_previous_y = display_mouse_get_y()
	
	if (!mouse_check_button(mb_left))
		mouse_hold = false

}

// Speed dampening out physical behaviour
view_speed_x *= 0.9
view_speed_y *= 0.9

// Update camera position
var _gm_camera = view_get_camera(viewport_id);
var _camera_x = camera_get_view_x(_gm_camera) // get current camera position
var _camera_y = camera_get_view_y(_gm_camera)
		
camera_set_view_pos(_gm_camera, _camera_x + view_speed_x, _camera_y + view_speed_y)
