function UIButtonStyle() constructor {

	border_colour = c_black
	border_inner_colour = c_grey
	background_colour_ = c_white
	text_colour = c_black
	hover_colour = c_white
	hover_alpha = 0.2
	hover_shape = "circle"
	click_colour = c_white
	click_alpha = 0.2
	click_shape = "circle"

}

function UIButtonStyleLight(_colour_palette) : UIButtonStyle() constructor {

	border_colour = _colour_palette.line_colour
	border_inner_colour = _colour_palette.secondary_colour
	background_colour_ = _colour_palette.primary_colour
	text_colour = _colour_palette.line_colour
	hover_colour = c_black
	click_colour = c_black

}

function UIButtonStyleDark(_colour_palette) : UIButtonStyle() constructor {

	border_colour = _colour_palette.line_colour
	border_inner_colour = _colour_palette.secondary_colour
	background_colour_ = _colour_palette.secondary_colour
	text_colour = _colour_palette.line_colour
	hover_colour = c_white
	click_colour = c_white

}