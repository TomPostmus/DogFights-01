/// @description This object handles the map mode for a given viewport

mouse_hold = false
mouse_previous_x = 0
mouse_previous_y = 0

view_speed_x = 0
view_speed_y = 0
view_zoom_step_proportion = 1.09
view_zoom_minimum_width = 30

/// @description Check if the mouse position is within viewport bounds
/// @context obj_viewport_handler_map_viewer_mode
mouse_is_in_viewport = function() {
	
	return point_in_rectangle(
		display_mouse_get_x(), 
		display_mouse_get_y(),
		view_xport[viewport_id], 
		view_yport[viewport_id],
		view_xport[viewport_id] + view_wport[viewport_id], 
		view_yport[viewport_id] + view_hport[viewport_id]
	)
	
}

/// @description Convert display coordinates to world coordinates of the camera
/// @param {real} display_x The x coordinate on the display
/// @param {real} display_y The y coordinate on the display
/// @context obj_viewport_handler_map_viewer_mode
display_to_world_coordinates = function(_display_x, _display_y) {
	
	var _gm_camera = view_get_camera(viewport_id);

	return [
		_display_x / view_wport[viewport_id] * camera_get_view_width(_gm_camera),
		_display_y / view_hport[viewport_id] * camera_get_view_height(_gm_camera),
	]
	// note that this function does not account for viewport offset and camera position yet

}