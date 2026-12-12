/// @description This object controls the central behaviour of the windows

/// @function center_window(window)
/// @description Center a given window in the GUI layer
/// @param {obj_window} window The window to be centered
/// @context obj_ui_window_controller
function center_window(_window) {

	_window.x = display_get_gui_width() / 2 - _window.width / 2
	_window.y = display_get_gui_height() / 2 - _window.height / 2

}