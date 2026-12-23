function UIShapeRectangle() constructor {

	draw = function() {
		show_error("Not implemented.", true)
	}
	
	/// @description Query whether a point falls inside shape
	/// @param {real} parent_x The x coordinate of the owning element
	/// @param {real} parent_y The y coordinate of the owning element
	/// @param {real} query_x The x coordinate the query point
	/// @param {real} query_y The y coordinate the query point
	/// @returns True if query point falls inside shape, false otherwise
	/// @context UIShapeRectangleCornersSnipped
	point_inside = function(_xp, _yp) {
		show_error("Not implemented.", true)
	}

}

function UIShapeRectangleCornersSnipped(_width, _height, _outline, _corner_size=0, _lt_snipped=false, _rt_snipped=false, _rb_snipped=false, _lb_snipped=false) constructor {

	width = _width
	height = _height
	outline = _outline
	corner_size = _corner_size
	lt_snipped = _lt_snipped
	rt_snipped = _rt_snipped
	rb_snipped = _rb_snipped
	lb_snipped = _lb_snipped

	compute_vertices = function() {		
		
		vertices = array_create(0) // array of x, y vertices (tuples)
		
		// For outline shape, build border linestrip list
		if (outline) {
	
			if (lt_snipped) { // if left top corner snipped, add two points to create snip
				array_push(vertices, [0, corner_size])
				array_push(vertices, [corner_size, 0])
			} else array_push(vertices, [0, 0]) // else add single point
			if (rt_snipped) { // go in clockwise order
				array_push(vertices, [width - corner_size, 0])
				array_push(vertices, [width, corner_size])
			} else array_push(vertices, [width, 0])
			if (rb_snipped) {
				array_push(vertices, [width, height - corner_size])
				array_push(vertices, [width - corner_size, height])
			} else array_push(vertices, [width, height])
			if (lb_snipped) {
				array_push(vertices, [corner_size, height])
				array_push(vertices, [0, height - corner_size])
			} else array_push(vertices, [0, height])
			if (lt_snipped) array_push(vertices, [0, corner_size-1]) // include start point to close off
			else array_push(vertices, [0, -1])
		
		// For filled shape, build background triangle list (the tricky one)
		} else {
	
			// Drawing happens in three blocks main (center) and left and right block. Sizes depend on if relevant corners are snipped
			var _main_width = width - corner_size * (rt_snipped || rb_snipped) - corner_size * (lt_snipped || lb_snipped) // width of central main block
			var _main_x = corner_size * (lt_snipped || lb_snipped)
			array_push(vertices, [_main_x, 0]) // do main block
			array_push(vertices, [_main_x + _main_width, 0])
			array_push(vertices, [_main_x + _main_width, height])
	
			array_push(vertices, [_main_x, 0])
			array_push(vertices, [_main_x + _main_width, height])
			array_push(vertices, [_main_x, height])
	
			if (lt_snipped || lb_snipped) { // left block
				var _left_height = height - corner_size * (lt_snipped + lb_snipped) // height and y of left block
				var _left_y = corner_size * lt_snipped
	
				array_push(vertices, [0, _left_y]) // do left block
				array_push(vertices, [corner_size, _left_y])
				array_push(vertices, [corner_size, _left_y + _left_height])
	
				array_push(vertices, [0, _left_y])
				array_push(vertices, [corner_size, _left_y + _left_height])
				array_push(vertices, [0, _left_y + _left_height])
			}
	
			if (rt_snipped || rb_snipped) { // right block
				var _right_height = height - corner_size * (rt_snipped + rb_snipped) // height and y of right block
				var _right_y = corner_size * rt_snipped
	
				array_push(vertices, [width - corner_size, _right_y]) // do right block
				array_push(vertices, [width, _right_y])
				array_push(vertices, [width, _right_y + _right_height])
	
				array_push(vertices, [width - corner_size, _right_y])
				array_push(vertices, [width, _right_y + _right_height])
				array_push(vertices, [width - corner_size, _right_y + _right_height])
			}
	
			if (lt_snipped) { // build each corner
				array_push(vertices, [corner_size, 0])
				array_push(vertices, [corner_size, corner_size])
				array_push(vertices, [0, corner_size])
			}
			if (rt_snipped) { 
				array_push(vertices, [width - corner_size, 0])
				array_push(vertices, [width, corner_size])
				array_push(vertices, [width - corner_size, corner_size])
			}
			if (rb_snipped) {
				array_push(vertices, [width - corner_size, height - corner_size])
				array_push(vertices, [width, height - corner_size])
				array_push(vertices, [width - corner_size, height])
			}
			if (lb_snipped) {
				array_push(vertices, [0, height - corner_size])
				array_push(vertices, [corner_size, height - corner_size])
				array_push(vertices, [corner_size, height])
			}
		
		}
	
	}
	
	compute_vertices() // initialisation of vertices upon construction

	draw = function(_xp, _yp) {
		
		draw_primitive_begin(outline ? pr_linestrip : pr_trianglelist)
			
		for (var i = 0; i < array_length(vertices); i ++)
			draw_vertex(_xp + vertices[i][0], _yp + vertices[i][1]) // TODO: does shape have x, y??
		
		draw_primitive_end()
		
	}
	
	/// @description Query whether a point falls inside shape
	/// @param {real} parent_x The x coordinate of the owning element
	/// @param {real} parent_y The y coordinate of the owning element
	/// @param {real} query_x The x coordinate the query point
	/// @param {real} query_y The y coordinate the query point
	/// @returns True if query point falls inside shape, false otherwise
	/// @context UIShapeRectangleCornersSnipped
	point_inside = function(_parent_x, _parent_y, _query_x, _query_y) {
		return point_in_rectangle(_query_x, _query_y, _parent_x, _parent_y, _parent_x + width, _parent_y + height) // TODO: include snipped corners in checking point inclusion? :)
	}

}