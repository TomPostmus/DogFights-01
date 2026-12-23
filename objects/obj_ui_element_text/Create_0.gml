event_inherited()

text = "Text"
font = ft_normal
h_offset = 0
h_align = fa_center
v_align = fa_middle
v_offset = 0
colour = c_black

/// @function draw()
/// @description Draw the text
/// @param {real} parent_x The x coordinate of the parent, relative to which to draw
/// @param {real} parent_y The y coordinate of the parent, relative to which to draw
/// @context obj_ui_element_text
draw = function(_parent_x, _parent_y) {

	draw_set_font(font)
	draw_set_alpha(alpha)
	draw_set_valign(v_align)
	draw_set_colour(colour)
	draw_set_halign(h_align)
	
	draw_text(ceil(_parent_x + x + width/2 + h_offset), ceil(_parent_y + y + height/2 + v_offset), text)
	
	// Reset to defaults
	draw_set_alpha(1)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)

}