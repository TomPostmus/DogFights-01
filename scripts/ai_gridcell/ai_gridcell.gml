#macro AGRID_CELL_SIZE 16

/// @param {AIGridCell} parent
/// @param {int} i The column (x) position of the grid cell
/// @param {int} j The row (x) position of the grid cell
/// @description Create an AIGridCell element.
function AIGridCell(_parent, _i, _j) : AITreeElement(_parent) constructor {

	i = _i
	j = _j
	th = undefined // orientation of cell
	x = i * AGRID_CELL_SIZE
	y = j * AGRID_CELL_SIZE	
	cx = x + AGRID_CELL_SIZE / 2 // center location of cell
	cy = y + AGRID_CELL_SIZE / 2
	
	p_cost = undefined // path cost of cell if it is part of A* path
	
	draw = function() {
	
		// Draw rectangle
		draw_set_alpha(0.2)
		draw_rectangle(x, y, x + AGRID_CELL_SIZE, y + AGRID_CELL_SIZE, false)
		draw_set_alpha(1)
		
		// Draw P cost
		if (p_cost != undefined) {
			draw_set_halign(fa_center)
			draw_text(cx, cy, round(p_cost))
			draw_set_halign(fa_left)
		}
		
		// Draw connections to children		
		for (var j = 0; j < ds_list_size(children); j ++) { // loop through children
			var _child = children[|j]
			
			var _thickness = 0.5 + 0.5 * ceil(_child.progeny / 6.25) // visualising thickness of edge based on childcount of node
			draw_line_width(cx, cy, (_child.i + 0.5) * AGRID_CELL_SIZE, (_child.j + 0.5) * AGRID_CELL_SIZE, _thickness) // draw line from cell to child
		}
		
		// Draw orientation error
		// TODO: refactor
		//var _r = 5
		//if (_cell.th != undefined)
		//	draw_arrow(_cell_x + AGRID_CELL_SIZE/2, _cell_y + AGRID_CELL_SIZE/2,
		//		_cell_x + AGRID_CELL_SIZE/2 + lengthdir_x(_r, _cell.th), 
		//		_cell_y + AGRID_CELL_SIZE/2 + lengthdir_y(_r, _cell.th), 2)
	
	}
	
}

/// @param {AIGridCell} parent
/// @param {int} i The column (x) position of the grid cell
/// @param {int} j The row (x) position of the grid cell
/// @description Create an AIGridCell element.
function AIGridCell4Neighbours(_parent, _i, _j) : AIGridCell(_parent, _i, _j) constructor {

	g_cost = parent ? parent.g_cost + AGRID_CELL_SIZE : 0

}

/// @param {AIGridCell} parent
/// @param {int} i The column (x) position of the grid cell
/// @param {int} j The row (x) position of the grid cell
/// @description Create an AIGridCell element.
function AIGridCell8Neighbours(_parent, _i, _j) : AIGridCell(_parent, _i, _j) constructor {
	
	if (parent) {
		var _diagonal_bond = _i != parent.i && _j != parent.j // whether bond with parent is diagonal (for 8-neighbors)
		g_cost = parent.g_cost + (_diagonal_bond ? sqrt(sqr(AGRID_CELL_SIZE) + sqr(AGRID_CELL_SIZE)) : AGRID_CELL_SIZE)
	} else 
		g_cost = 0

}