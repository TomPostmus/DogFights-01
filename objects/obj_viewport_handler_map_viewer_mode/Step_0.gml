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
	
	// Check button release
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

// Mouse scroll event
var _scroll_direction = mouse_wheel_up() - mouse_wheel_down()
if (_scroll_direction != 0 && mouse_is_in_viewport()) {

	// Compute zoom delta
	var _camera_w = camera_get_view_width(_gm_camera) // get current camera dimensions
	var _camera_h = camera_get_view_height(_gm_camera)
	var _aspect = _camera_w / _camera_h
	
	var _new_width = _camera_w * (1 + -_scroll_direction * (view_zoom_step_proportion - 1))
	_new_width = max(view_zoom_minimum_width, _new_width) // cap new width at minimum width
	
	var _new_height = _new_width / _aspect
	
	// Update camera zoom
	camera_set_view_size(_gm_camera, _new_width, _new_height)
	
	// Center position around mouse
	var _mouse_viewport_x = display_mouse_get_x() - view_xport[viewport_id] // mouse position in viewport
	var _mouse_viewport_y = display_mouse_get_y() - view_yport[viewport_id]
	
	var _width_delta = _new_width - _camera_w
	var _height_delta = _new_height - _camera_h
	
	_camera_x -= _width_delta * (_mouse_viewport_x / view_wport[viewport_id]) // new position such that mouse remains at same world coordinate
	_camera_y -= _height_delta * (_mouse_viewport_y / view_hport[viewport_id])
	
	camera_set_view_pos(_gm_camera, _camera_x, _camera_y)

}
