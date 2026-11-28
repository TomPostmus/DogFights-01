/// @description Draw arrow, grid path and cost variables
if (instance_exists(grid_planner)) {
	grid_planner.draw()
}

// Draw arrow
var _length = 10
var _line_width = 3
draw_line_width(
	mouse_x + lengthdir_x(-_length/2, arrow_orientation),
	mouse_y + lengthdir_y(-_length/2, arrow_orientation),
	mouse_x + lengthdir_x(_length/2, arrow_orientation),
	mouse_y + lengthdir_y(_length/2, arrow_orientation), _line_width
)

var _head_size = 15
draw_arrow(
	mouse_x + lengthdir_x(0, arrow_orientation),
	mouse_y + lengthdir_y(0, arrow_orientation),
	mouse_x + lengthdir_x(_length/2 + _head_size, arrow_orientation),
	mouse_y + lengthdir_y(_length/2 + _head_size, arrow_orientation), _head_size
)

// Annotions to grid path
if (instance_exists(grid_planner) && grid_planner.root) {
	
	draw_set_colour(c_white)	
	draw_set_font(ft_normal)
		
	// Annotate root	
	draw_text(grid_planner.root.x - 20, grid_planner.root.y - 20, "Root")		
	
	// Annotate goal
	if (ds_list_size(grid_planner.path) > 1) {
		var _goal = grid_planner.path[|ds_list_size(grid_planner.path)-1]
		draw_text(_goal.x - 20, _goal.y - 20, "Goal")		
	}
	
	// Draw cost
	var _h_cost = grid_planner.cost_field_rrt(mouse_x, mouse_y, arrow_orientation)
	draw_text(mouse_x - 20, mouse_y - 20, $"H cost: {_h_cost}")
	
	// Draw furthest visible and nearest cells
	var _result = grid_planner.compute_furthest_and_nearest_visible_cell(mouse_x, mouse_y)
	var _furthest_visible_cell = _result[0] ?? grid_planner.root // if no cell is visible from x,y; use root
	var _nearest_cell = _result[1] ?? grid_planner.root
	
	draw_set_colour(c_purple)
	_furthest_visible_cell.draw()
	draw_line(mouse_x, mouse_y, _furthest_visible_cell.cx, _furthest_visible_cell.cy)
	draw_set_colour(c_red)
	_nearest_cell.draw()
	draw_line(mouse_x, mouse_y, _nearest_cell.cx, _nearest_cell.cy)
}