/// @param display_x_pos
/// @param display_y_pos
// TODO: rename to window to display coordinates? I accidentally renamed it to sc_ui_window_utils
function sc_ui_window_utils() {

	var x_pos = argument[0];
	var y_pos = argument[1];

	var return_tuple = array_create(2)
	return_tuple[0] = (x_pos/window_get_width())*display_get_gui_width()
	return_tuple[1] = (y_pos/window_get_height())*display_get_gui_height()

	return return_tuple


}

//Define macro's
#macro FIELD_ALPHA 0.3
#macro WINDOW_ALPHA 0.6

#macro GREY $FF545454
#macro GREY_HOVER $FF686868
#macro GREY_CLICK $FF444444
#macro GREY_SECBORDER c_gray

#macro WINDOW_RED_COLOUR c_red
#macro WINDOW_RED_PRIMCOLOUR c_red
#macro WINDOW_RED_PRIMCOLOUR_HOVER $FF3F3FFF
#macro WINDOW_RED_PRIMCOLOUR_CLICK $FF0000D3
#macro WINDOW_RED_PRIMSECBORDER $FF7C7CFF
#macro WINDOW_RED_PRIMSECBORDER_HOVER $FFC9C9FF
#macro WINDOW_RED_PRIMSECBORDER_CLICK $FFC9C9FF
#macro WINDOW_RED_SECCOLOUR $FFD64848
#macro WINDOW_RED_SECCOLOUR_HOVER $FFF45858
#macro WINDOW_RED_SECCOLOUR_CLICK $FFB73E3E

#macro WINDOW_GREEN_COLOUR $FF10A348