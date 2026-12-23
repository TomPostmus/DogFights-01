/// @description
event_inherited()

// Attributes
style_groups = ["button", "italian"]
attributes = {

	border_colour: c_black,
	border_inner_colour: c_grey,
	background_colour_: c_white,
	text_colour: c_black,
	hover_colour: c_white,
	hover_alpha: 0.2,
	hover_shape: "circle",
	click_colour: c_white,
	click_alpha: 0.2,
	click_shape: "circle"

}
// TODO: this does not do anything yet, remove for now?

shape_border = new UIShapeRectangleCornersSnipped(width-1, height-1, true, corner_size, lt_snipped, rt_snipped, rb_snipped, lb_snipped)
shape_inner_border = new UIShapeRectangleCornersSnipped(width-3, height-3, true, corner_size-1, lt_snipped, rt_snipped, rb_snipped, lb_snipped)
shape_background = new UIShapeRectangleCornersSnipped(width-1, height-1, false, corner_size, lt_snipped, rt_snipped, rb_snipped, lb_snipped)

MouseCircle = function(_x, _y, _button_context) constructor {
	
	alpha = 0
	radius = 10
	x = _x
	y = _y
	
	state = "grow"
	radius_max = sqrt(sqr(_button_context.width) + sqr(_button_context.height))
	alpha_max = _button_context.attributes.hover_alpha
	destroy_flag = false // flag if circle has faded and can be cleaned up
	
	// TODO: add JSDoc
	update = function() {
		
		radius += 3
		radius = min(radius, radius_max)
		
		if (state == "grow") {
			alpha += 0.01
			alpha = min(alpha, alpha_max)
		} else if (state == "fade") {
			alpha -= 0.01
			alpha = max(0, alpha)
			
			if (alpha == 0)
				destroy_flag = true
		}
		
	}
	
	draw = function() {
		draw_set_alpha(alpha)
		draw_circle(x, y, radius, false)	
		draw_set_alpha(1)	
	}
	
	fade = function() {
		state = "fade"
	}
	
}

mouse_circles = []
hover_circle_weak_ref = undefined // current hover circle we are tracking

active = true
subfocus = true
clicked_callback = undefined

border_alpha = 1
secborder_alpha = 1
text_alpha = 1

border_colour = c_black
border_hover_colour = c_black
border_click_colour = c_black
border_inactive_colour = c_dkgray

secborder_colour = c_gray
secborder_hover_colour = c_ltgray
secborder_click_colour = c_aqua
secborder_inactive_colour = c_gray

colour = c_ltgray
colour_hover = c_white
colour_click = c_gray
colour_inactive = c_gray

text = create_ui(0, 0, obj_ui_element_text, {
	width: other.width,
	height: other.height
})
add_element(text)
text_colour = c_black
text_hover_colour = c_black
text_click_colour = c_black
text_inactive_colour = c_black

/// @function draw()
/// @description Draw the button
/// @param {real} parent_x The x coordinate of the parent, relative to which to draw
/// @param {real} parent_y The y coordinate of the parent, relative to which to draw
/// @context obj_ui_element_button
draw = function(_parent_x, _parent_y) {

	//States
	//var _border_colour, _backg_colour, _text_colour, _secborder_colour;
	//if (!active) {
	//	_backg_colour = colour_inactive
	//	_border_colour = border_inactive_colour
	//	_text_colour = text_inactive_colour
	//	_secborder_colour = secborder_inactive_colour
	//} else if (click) {
	//	_backg_colour = colour_click
	//	_border_colour = border_click_colour
	//	_text_colour = text_click_colour
	//	_secborder_colour = secborder_click_colour
	//} else if (hover) {
	//	_backg_colour = colour_hover
	//	_border_colour = border_hover_colour
	//	_text_colour = text_hover_colour
	//	_secborder_colour = secborder_hover_colour
	//} else {
	//	_backg_colour = colour
	//	_border_colour = border_colour
	//	_text_colour = text_colour
	//	_secborder_colour = secborder_colour
	//}	
	
	// Draw to button surface
	if (!surface_exists(surface))
		surface = surface_create(width, height) // recreate if doesn't exist

	surface_set_target(surface)

		draw_clear_alpha(c_white, 0) // clear surface
	
		// Draw background
		draw_set_colour(colour)
		shape_background.draw(0, 0)
	
		// Draw mouse circles
		for (var i = 0; i < array_length(mouse_circles); i ++)
			mouse_circles[i].draw()
	
		// Draw borders
		draw_set_colour(secborder_colour)
		shape_inner_border.draw(2, 2)
		draw_set_colour(border_colour)
		shape_border.draw(1, 1)
		
	surface_reset_target()
	
	// Draw button surface
	draw_surface(surface, _parent_x + x, _parent_y + y)
	
	// Draw text
	text.draw(_parent_x + x, _parent_y + y)

}

// TODO: remove this once multiple shapes (e.g. triangles) can be draw in new code
icon = -1
draw_old = function() {
	
	var _border_colour, _backg_colour, _text_colour, _secborder_colour;

	var x1 = x, y1 = y, x2 = x + width, y2 = y + height;

	//States
	if (!active) {
		_backg_colour = colour_inactive
		_border_colour = border_inactive_colour
		_text_colour = text_inactive_colour
		_secborder_colour = secborder_inactive_colour
	} else if (click) {
		_backg_colour = colour_click
		_border_colour = border_click_colour
		_text_colour = text_click_colour
		_secborder_colour = secborder_click_colour
	} else if (hover) {
		_backg_colour = colour_hover
		_border_colour = border_hover_colour
		_text_colour = text_hover_colour
		_secborder_colour = secborder_hover_colour
	} else {
		_backg_colour = colour
		_border_colour = border_colour
		_text_colour = text_colour
		_secborder_colour = secborder_colour
	}

	//Draw
	if (shape =="rectangle") {
		draw_set_alpha(alpha)
		draw_set_colour(_backg_colour)
		draw_rectangle(x1, y1, x2, y2, false)
		draw_set_alpha(border_alpha)
		draw_set_colour(_border_colour)
		draw_rectangle(x1, y1, x2, y2, true)
		draw_set_alpha(secborder_alpha)
		draw_set_colour(_secborder_colour)
		draw_rectangle(x1+1, y1+1, x2-1, y2-1, true)
	} else if (shape = "one_corner") {
		draw_set_alpha(alpha)
		draw_set_colour(_backg_colour)
		draw_primitive_begin(pr_trianglelist)
		draw_vertex(x1, y1)
		draw_vertex(x2, y1)
		draw_vertex(x2, y2)
	
		draw_vertex(x1, y1)
		draw_vertex(x1, y2 - corner_size)
		draw_vertex(x2, y2)
	
		draw_vertex(x1, y2 - corner_size)
		draw_vertex(x1 + corner_size, y2)
		draw_vertex(x2, y2)
		draw_primitive_end()
	
		draw_set_colour(_border_colour)
		draw_set_alpha(border_alpha)
		draw_primitive_begin(pr_linestrip)
		draw_vertex(x1-1, y1)
		draw_vertex(x2, y1)
		draw_vertex(x2, y2)
		draw_vertex(x1 + corner_size, y2)
		draw_vertex(x1, y2 - corner_size)
		draw_vertex(x1, y1)
		draw_primitive_end()
	
		draw_set_colour(_secborder_colour)
		draw_set_alpha(secborder_alpha)
		draw_primitive_begin(pr_linestrip)
		draw_vertex(x1+1, y1+1)
		draw_vertex(x2-1, y1+1)
		draw_vertex(x2-1, y2-1)
		draw_vertex(x1 + corner_size, y2-1)
		draw_vertex(x1+1, y2 - corner_size)
		draw_vertex(x1+1, y1)
		draw_primitive_end()
	} else if (shape = "one_corner_topleft") {
		draw_set_alpha(alpha)
		draw_set_colour(_backg_colour)
		draw_primitive_begin(pr_trianglelist)
		draw_vertex(x2, y1)
		draw_vertex(x2, y2)
		draw_vertex(x1, y2)
	
		draw_vertex(x2, y1)
		draw_vertex(x1 + corner_size, y1)
		draw_vertex(x1, y2)
	
		draw_vertex(x1 + corner_size, y1)
		draw_vertex(x1, y1 + corner_size)
		draw_vertex(x1, y2)
		draw_primitive_end()
	
		draw_set_colour(_border_colour)
		draw_set_alpha(border_alpha)
		draw_primitive_begin(pr_linestrip)
		draw_vertex(x1 + corner_size, y1)
		draw_vertex(x2, y1)
		draw_vertex(x2, y2)
		draw_vertex(x1, y2)
		draw_vertex(x1, y1 + corner_size)
		draw_vertex(x1 + corner_size, y1)
		draw_primitive_end()
	
		draw_set_colour(_secborder_colour)
		draw_set_alpha(secborder_alpha)
		draw_primitive_begin(pr_linestrip)
		draw_vertex(x1+1 + corner_size, y1+1)
		draw_vertex(x2-1, y1+1)
		draw_vertex(x2-1, y2-1)
		draw_vertex(x1+1, y2-1)
		draw_vertex(x1+1, y1+1 + corner_size)
		draw_vertex(x1+1 + corner_size, y1+1)
		draw_primitive_end()
	} else if (shape = "triangle_up") {
		draw_set_alpha(alpha)
		draw_set_colour(_backg_colour)
		draw_triangle(x, y + height, x + width, y + height, x + width/2, y, false)
		draw_set_alpha(secborder_alpha)
		draw_set_colour(_secborder_colour)
		draw_triangle(x+1, y + height-1, x + width-1, y + height-1, x + width/2, y+1, true)
		draw_set_alpha(border_alpha)
		draw_set_colour(_border_colour)
		draw_triangle(x, y + height, x + width, y + height, x + width/2, y, true)
	} else if (shape = "triangle_down") {
		draw_set_alpha(alpha)
		draw_set_colour(_backg_colour)
		draw_triangle(x, y, x + width, y, x + width/2, y + height, false)
		draw_set_alpha(secborder_alpha)
		draw_set_colour(_secborder_colour)
		draw_triangle(x+1, y+1, x + width-1, y+1, x + width/2, y + height-1, true)
		draw_set_alpha(border_alpha)
		draw_set_colour(_border_colour)
		draw_triangle(x, y, x + width, y, x + width/2, y + height, true)
	}

	if (!active) {
		shader_set(sh_black_and_white)
	}

	draw_set_font(text_font)
	draw_set_alpha(text_alpha)
	draw_set_valign(fa_middle)
	if (icon == -1) {
		draw_set_colour(_text_colour)
		draw_set_halign(fa_center)
		draw_text(ceil(x1 + width/2 + text_h_offset), ceil(y1 + height/2 + text_v_offset), text)
		draw_set_halign(fa_left)
	} else if (text != "" && sprite_exists(icon)) {
		draw_set_colour(_text_colour)
		draw_text(ceil(x1 + height/2 + text_h_offset), ceil(y1 + height/2 + text_v_offset), text)
		draw_sprite(icon, 0, ceil(x2 - height/2), ceil(y1 + height/2 + text_v_offset))
	} else if (sprite_exists(icon)) {
		draw_sprite(icon, 0, ceil(x1 + width/2), ceil(y1 + height/2 + text_v_offset))
	}

	shader_reset()

	draw_set_alpha(1)
	draw_set_valign(fa_top)


}