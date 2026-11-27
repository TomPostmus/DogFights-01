/// @description
event_inherited()

// Inputs from player
body_x = undefined // the current x,y position of the player
body_y = undefined
cost_field = undefined // the cost field in which A* Grid should grow

// Output to player
cost_field_rrt = undefined // cost field, meant for the RRT layer, that is based on the current A* path

// Path mode
path_mode = AI_PATH_MODE.DESTINATION_BASED

// Timer
// TODO Issue-011: connect with central scheduler obj_ai_scheduler
tree_update_frames = 1 // set timer lengths
path_update_frames = 30

// State machine
sm_state = "freeze"
sm_h_cost_threshold = AGRID_CELL_SIZE * 2

// A* Grid properties
agrid_cell_size = 16 // TODO: refactor to cell_size
agrid_max_size = 200 // size that the A* Grid can maximally grow to
	// TODO: generic max size for growing or pruning choice in obj_ai_tree_planner?

agrid_grid = ds_grid_create(room_width / AGRID_CELL_SIZE, room_height / AGRID_CELL_SIZE) // grid of A* cells
ds_grid_clear(agrid_grid, undefined) // use undefined as default value (cleaner in code with nullish operator)
		
//agrid_list = ds_list_create() // list of occupied cells
//agrid_list_open = ds_list_create() // list of open cells
//agrid_path_update = false // whether to do a path update, this is set to true be the central AI scheduler object
//agrid_path = ds_list_create() // list of cells representing path to minimal cost node

initialize_super = initialize
/// @description Extend initialize function to add gridcell to grid
/// @param {AIGridCell} gridcell The gridcell to add
/// @context obj_ai_grid_planner
initialize = function(_gridcell) {
	
	initialize_super(_gridcell)
	agrid_grid[# _gridcell.i, _gridcell.j] = _gridcell // put gridcell in grid
	
}

add_element_super = add_element
/// @description Extend add element function to add gridcell to grid
/// @param {AIGridCell} gridcell The gridcell to add
/// @context obj_ai_grid_planner
add_element = function(_gridcell) {
	if (agrid_grid[# _gridcell.i, _gridcell.j]) // TODO: remove this condition? By design we are checking whether to be placed location is occupied
		show_error($"Could not add AIGridCell at occupied location {_gridcell.i}, {_gridcell.j}; not allowing AIGridCells to be overwritten.", true)
	
	add_element_super(_gridcell)
	agrid_grid[# _gridcell.i, _gridcell.j] = _gridcell

}

delete_element_super = delete_element
/// @description Extend add element function to remove gridcell from grid
/// @param {AIGridCell} gridcell The gridcell to remove
/// @param {bool} decouple Whether to remove element from its parent's children list. Should only be false in recursive calls on children.
/// @context obj_ai_grid_planner
delete_element = function(_gridcell, _decouple=true) {
	
	delete_element_super(_gridcell, _decouple)
	agrid_grid[# _gridcell.i, _gridcell.j] = undefined // remove gridcell from grid
	
}

compute_path_super = compute_path
/// @description Extend compute path function to also compute path attributes afterwards
/// @param {AIGridCell} destination The destination element to compute path towards
/// @context obj_ai_grid_planner
compute_path = function(_destination) {
	
	compute_path_super(_destination)
	compute_path_attributes()
	
}

compute_path_flow_super = compute_path_flow
/// @description Extend compute path flow function to also compute path attributes afterwards
/// @context obj_ai_grid_planner
compute_path_flow = function() {
	
	compute_path_flow_super()
	compute_path_attributes()
	
}

/// @description Compute orientations and path costs for gridcells that are part of path
/// @context obj_ai_grid_planner
compute_path_attributes = function() {

	var _p_cost_acc = 0
	var _cur_cell, _prev_cell
	var _next_orientation = undefined // orientation from current cell to next cell
	var _prev_orientation = undefined // orientation from previous cell to current cell
	for (var i = ds_list_size(path)-1; i >= 0; i --) { // loop backwards through path
	
		_cur_cell = path[|i]
		_prev_cell = (i - 1 >= 0) ? path[|i-1] : undefined
		_prev_orientation = _prev_cell ? point_direction(_prev_cell.x, _prev_cell.y, _cur_cell.x, _cur_cell.y) : 0
			
		_cur_cell.th = _next_orientation == undefined ? (_prev_orientation ?? 0) : 
			(_next_orientation + angle_difference(_prev_orientation ?? _next_orientation, _next_orientation) / 2) // cell's orientation is angle between next and previous orientation
		_cur_cell.p_cost = _p_cost_acc
		
		_next_orientation = _prev_orientation
		if (_prev_cell)
			_p_cost_acc += point_distance(_prev_cell.x, _prev_cell.y, _cur_cell.x, _cur_cell.y)
						
	}

}


/// @description Explore unoccupied and unobstructed cells 4-neighbours of gridcell (north, east, south, west of gridcell cell)
/// @param {AIGridCell} gridcell The gridcell whose neighbours to explore
/// @context obj_ai_grid_planner
explore_gridcell_4_neighbours = function(_gridcell) {
	
	var _obst_grid = obj_ai_topology.grid // MP grid of obstacles from topology manager
	
	if (_gridcell.i+1 < ds_grid_width(agrid_grid) // if east is in grid range,
	 && mp_grid_get_cell(_obst_grid, _gridcell.i+1, _gridcell.j) != -1 // not occupied by obstacle
	 && !agrid_grid[# _gridcell.i+1, _gridcell.j]) { // and not part of the gridcell tree yet
		var _new_gridcell = new AIGridCell4Neighbours(_gridcell, _gridcell.i+1, _gridcell.j)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost // compute S cost
		add_element(_new_gridcell) // add to tree
	}
	
	if (_gridcell.j+1 < ds_grid_height(agrid_grid)
	 && mp_grid_get_cell(_obst_grid, _gridcell.i, _gridcell.j+1) != -1
	 && agrid_grid[# _gridcell.i, _gridcell.j+1] == undefined) {
		var _new_gridcell = new AIGridCell4Neighbours(_gridcell, _gridcell.i, _gridcell.j+1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
		
	if (_gridcell.i-1 >= 0 
	 && mp_grid_get_cell(_obst_grid, _gridcell.i-1, _gridcell.j) != -1 
	 && agrid_grid[# _gridcell.i-1, _gridcell.j] == undefined) {
		var _new_gridcell = new AIGridCell4Neighbours(_gridcell, _gridcell.i-1, _gridcell.j)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
		
	if (_gridcell.j-1 >= 0 
	 && mp_grid_get_cell(_obst_grid, _gridcell.i, _gridcell.j-1) != -1 
	 && agrid_grid[# _gridcell.i, _gridcell.j-1] == undefined) {
		var _new_gridcell = new AIGridCell4Neighbours(_gridcell, _gridcell.i, _gridcell.j-1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
		
}

/// @description Explore unoccupied and unobstructed cells 8-neighbours of gridcell (north, north-east, east, etc)
/// @param {AIGridCell} gridcell The gridcell whose neighbours to explore
/// @context obj_ai_grid_planner
explore_gridcell_8_neighbours = function(_gridcell) {
	
	var _obst_grid = obj_ai_topology.grid // MP grid of obstacles from topology manager
	
	if (_gridcell.i+1 < ds_grid_width(agrid_grid) // if east is in grid range,
	 && mp_grid_get_cell(_obst_grid, _gridcell.i+1, _gridcell.j) != -1 // not occupied by obstacle
	 && !agrid_grid[# _gridcell.i+1, _gridcell.j]) { // and not part of the gridcell tree yet
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i+1, _gridcell.j)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost // compute S cost
		add_element(_new_gridcell) // add to tree
	}
	
	if (_gridcell.i+1 < ds_grid_width(agrid_grid) && _gridcell.j+1 < ds_grid_height(agrid_grid) // south-east
	 && mp_grid_get_cell(_obst_grid, _gridcell.i+1, _gridcell.j+1) != -1
	 && !agrid_grid[# _gridcell.i+1, _gridcell.j+1]) {
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i+1, _gridcell.j+1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
	
	if (_gridcell.j+1 < ds_grid_height(agrid_grid) // south
	 && mp_grid_get_cell(_obst_grid, _gridcell.i, _gridcell.j+1) != -1
	 && agrid_grid[# _gridcell.i, _gridcell.j+1] == undefined) {
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i, _gridcell.j+1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
	
	if (_gridcell.j+1 < ds_grid_height(agrid_grid) && _gridcell.i-1 >= 0 // south-west
	 && mp_grid_get_cell(_obst_grid, _gridcell.i-1, _gridcell.j+1) != -1
	 && agrid_grid[# _gridcell.i-1, _gridcell.j+1] == undefined) {
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i-1, _gridcell.j+1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
		
	if (_gridcell.i-1 >= 0 // west
	 && mp_grid_get_cell(_obst_grid, _gridcell.i-1, _gridcell.j) != -1 
	 && agrid_grid[# _gridcell.i-1, _gridcell.j] == undefined) {
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i-1, _gridcell.j)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
	
	if (_gridcell.i-1 >= 0 && _gridcell.j-1 >= 0 // nort-west
	 && mp_grid_get_cell(_obst_grid, _gridcell.i-1, _gridcell.j-1) != -1 
	 && agrid_grid[# _gridcell.i-1, _gridcell.j-1] == undefined) {
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i-1, _gridcell.j-1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
		
	if (_gridcell.j-1 >= 0 // north
	 && mp_grid_get_cell(_obst_grid, _gridcell.i, _gridcell.j-1) != -1 
	 && agrid_grid[# _gridcell.i, _gridcell.j-1] == undefined) {
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i, _gridcell.j-1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
	
	if (_gridcell.j-1 >= 0 && _gridcell.i+1 < ds_grid_width(agrid_grid) // north-east
	 && mp_grid_get_cell(_obst_grid, _gridcell.i+1, _gridcell.j-1) != -1 
	 && agrid_grid[# _gridcell.i+1, _gridcell.j-1] == undefined) {
		var _new_gridcell = new AIGridCell8Neighbours(_gridcell, _gridcell.i+1, _gridcell.j-1)
		compute_h_cost(_new_gridcell)
		_new_gridcell.s_cost =_new_gridcell.h_cost + _new_gridcell.g_cost
		add_element(_new_gridcell)
	}
		
}

/// @description Override computation of H cost function for gridcell
/// @param {AIGridCell} gridcell The gridcell to compute H cost for
/// @context obj_ai_grid_planner
compute_h_cost = function(_gridcell) {
	
	if (cost_field) 
		_gridcell.h_cost = cost_field(_gridcell.x, _gridcell.y, _gridcell.th)
	
}

/// @description Insert GM A* path into gridcell tree. Resets tree to single branch which is path.
/// @param {path} path The path to insert. Path is cleaned and unusable after calling this function.
/// @context obj_ai_grid_planner
insert_path = function(_path) {
	
	if (root)
		delete_element(root) // delete tree
	
	// Loop through path points, creating cells on the way
	var _cur_cell = undefined
	for (var i = 0; i < path_get_number(_path); i ++) {
		var _cur_cell_x = path_get_point_x(_path, i) // x, y of point
		var _cur_cell_y = path_get_point_y(_path, i)
		var _cur_cell_i = floor(_cur_cell_x / AGRID_CELL_SIZE) // column, row indices of point
		var _cur_cell_j = floor(_cur_cell_y / AGRID_CELL_SIZE)
		
		if (!_cur_cell) {
			_cur_cell = new AIGridCell8Neighbours(undefined, _cur_cell_i, _cur_cell_j) // create cell at point
			initialize(_cur_cell)
		} else {
			_cur_cell = new AIGridCell8Neighbours(_cur_cell, _cur_cell_i, _cur_cell_j)
			add_element(_cur_cell)
		}
	}
	
	path_delete(_path) // finally delete path
	
	// Compute path along single branch
	compute_path_flow()
				
}

// Constructor for A* cell object
agrid_cell = function(_lyer, _parent, _i, _j) constructor {
	lyer = _lyer // A* grid layer object that cell belongs to
	parent = _parent // parent cell struct
	i = _i
	j = _j
	
	h_cost = lyer.cost_field(i * lyer.agrid_cell_size, j * lyer.agrid_cell_size) // heuristic (H) cost defined by APF layer, updated in step
	g_cost = parent == undefined ? 0 : (parent.g_cost + lyer.agrid_cell_size) // G cost, based on parent G cost plus one cell dimension
	s_cost = h_cost + g_cost // S cost, sum of G and H costs
	
	children = ds_list_create() // list of children cells
	child_count = 0 // how many n-grand-children it has
	orientation = undefined // orientation of cell if it is part of A* path
	p_cost = undefined // path cost of cell if it is part of A* path
	
	// Store in data structures
	if (lyer.agrid_grid[# i, j] != undefined)
		show_error("Not allowing A* Grid cells to be overwritten. Call destroy() first on this cell.", true)
	lyer.agrid_grid[# i, j] = self // put self in grid and list
	ds_list_add(lyer.agrid_list, self)
	mp_grid_clear_cell(lyer.agrid_mp_grid, i, j) // remove forbidden cell at location in MP grid
	
	open = true // whether is open for exploration
	ds_list_add(lyer.agrid_list_open, self) // add to open list
	
	// Explore neighbours of A* cell
	static explore = function() {
		
		// explore open cells to north, east, south, west of chosen cell
		var _obst_grid = obj_ai_topology.grid // MP grid of obstacles from topology manager
		var _agrid_grid = lyer.agrid_grid
		var _agrid_cell = lyer.agrid_cell // constructor method for creating cell
		var _n_children_before = ds_list_size(children) // amount of children before
		if (i+1 < ds_grid_width(_agrid_grid) && mp_grid_get_cell(_obst_grid, i+1, j) != -1 && _agrid_grid[# i+1, j] == undefined) // if east is in grid range, not occupied by obstacle, and not part of the A* grid graph yet
			ds_list_add(children, new _agrid_cell(lyer, self, i+1, j)) // add to children
		if (j+1 < ds_grid_height(_agrid_grid) && mp_grid_get_cell(_obst_grid, i, j+1) != -1 && _agrid_grid[# i, j+1] == undefined)
			ds_list_add(children, new _agrid_cell(lyer, self, i, j+1))
		if (i-1 >= 0 && mp_grid_get_cell(_obst_grid, i-1, j) != -1 && _agrid_grid[# i-1, j] == undefined)
			ds_list_add(children, new _agrid_cell(lyer, self, i-1, j))
		if (j-1 >= 0 && mp_grid_get_cell(_obst_grid, i, j-1) != -1 && _agrid_grid[# i, j-1] == undefined)
			ds_list_add(children, new _agrid_cell(lyer, self, i, j-1))
					
		open = false // no longer open
		var _list_i = ds_list_find_index(lyer.agrid_list_open, self)
		ds_list_delete(lyer.agrid_list_open, _list_i) // remove from open list	
		
		var _n_added = ds_list_size(children) - _n_children_before // how many children were added
		var _cell = self
		while(_cell != undefined) {
			_cell.child_count += _n_added // add number of added children to child count of _cell
			_cell = _cell.parent // propagate upwards through parents
		}
	}
	
	// Destroy A* Grid cell
	static destroy = function(_decouple=true) {
		lyer.agrid_grid[# i, j] = undefined // remove self from grid and list
		var _list_i = ds_list_find_index(lyer.agrid_list, self)
		ds_list_delete(lyer.agrid_list, _list_i)
		mp_grid_add_cell(lyer.agrid_mp_grid, i, j) // mark cell as free again in MP grid
		
		if (open) { // remove from open list, if it is in there
			_list_i = ds_list_find_index(lyer.agrid_list_open, self)
			ds_list_delete(lyer.agrid_list_open, _list_i)
		}
		
		_list_i = ds_list_find_index(lyer.agrid_path, self) // remove self from path if in there
		if (_list_i != -1)
			ds_list_delete(lyer.agrid_path, _list_i)
		
		if (lyer.agrid_curcell = self) // reset current cell variable if equals to self
			lyer.agrid_curcell = undefined
		
		for (var _i = 0; _i < ds_list_size(children); _i ++)
			children[|_i].destroy(false) // destroy children withouth decoupling them from their parents (parents are also destroyed)
		ds_list_destroy(children) // finally destroy children list
			
		if (_decouple && parent != undefined) { // if decouple flag is set and has parent
			_list_i = ds_list_find_index(parent.children, self) // find self in parent links list
			ds_list_delete(parent.children, _list_i) // remove self from list
			if (!parent.open) { // add parent again to open list 
				parent.open = true
				ds_list_add(lyer.agrid_list_open, parent)
			}
			
			var _n_destroyed = child_count + 1 // how many n-grand-children are being removed
			var _cell = parent
			while(_cell != undefined) {
				_cell.child_count -= _n_destroyed // subtract number of destroyed n-grand-children from n-grand-parent
				_cell = _cell.parent // propagate upwards through parents
			}
		}
	}
}

// Cost field for RRT layer
cost_field_rrt = function(_x, _y, _th) { // compute cost based on 3D position
	
	if (!root) // if no grid tree, return zero cost
		return 0
	if (ds_list_size(path) == 0) // if no path, return zero cost
		return 0
	
	var _max_distance = 0
	var _furthest_visible_cell = undefined
	for (var i = 0; i < ds_list_size(path); i ++) {
		var _cell = path[|i]
		
		var _line_collision = true
		for (var j = 0; j < array_length(obj_ai_topology.obstr_objects); j ++) { // check line collision with current node
			if (instance_exists(collision_line(_x, _y, _cell.x, _cell.y, obj_ai_topology.obstr_objects[j], false, false))) {
				_line_collision = false
				break
			}
		}
		
		if (!_line_collision) // TODO: instead of breaking upon first line collision, check every cell (later cells in A* may become unobstructed again)
			break
		
		var _dist = point_distance(_x, _y, _cell.x, _cell.y)
		if (_dist > _max_distance) {
			_max_distance = _dist
			_furthest_visible_cell = _cell
		}
	}
	
	if (_furthest_visible_cell) {
		var _dir = point_direction(_x, _y, _furthest_visible_cell.x, _furthest_visible_cell.y)
		var _orientation_cost = 30 * (1 - dcos(angle_difference(_th, _dir)))
		return _furthest_visible_cell.p_cost + _max_distance + _orientation_cost
	}
	
	var _dir = point_direction(_x, _y, root.x, root.y)
	var _orientation_cost = 30 * (1 - dcos(angle_difference(_th, _dir)))
	var _dist = point_distance(_x, _y, root.x, root.y)
	return root.p_cost + _dist + _orientation_cost // if no cell is visible from x,y; return root's p_cost
	
	//var _least_distance = infinity
	//var _nearest_cell
	//for (var i = 0; i < ds_list_size(path); i ++) {
	//	var _cell = path[|i]
					
	//	var _cell_x = (_cell.i + 0.5) * AGRID_CELL_SIZE // x, y coordinates of center of cell
	//	var _cell_y = (_cell.j + 0.5) * AGRID_CELL_SIZE
					
	//	var _dist = point_distance(_x, _y, _cell_x, _cell_y)
	//	if (_dist < _least_distance) {
	//		_least_distance = _dist
	//		_nearest_cell = _cell
	//	}
	//}
				
	//// compute cost as distance to nearest path cell plus path cost of that cell, plus angle difference with orientation
	//var _orientation_cost = 30 * (1 - dcos(angle_difference(_th, _nearest_cell.th)))
	//return 1 *_least_distance + 1.0 * _nearest_cell.p_cost + _orientation_cost
			
}
		

// Draw A* Grid layer
draw = function(_path_ghost=false) {
	
	var _list = _path_ghost ? path : elements // if path ghost is set, draw only path, otherwise full grid
	
	for (var i = 0; i < ds_list_size(_list); i ++) {
		var _cell = _list[|i]
	
		var _cell_x = _cell.i * AGRID_CELL_SIZE
		var _cell_y = _cell.j * AGRID_CELL_SIZE
		var _cell_cx = _cell_x + AGRID_CELL_SIZE / 2
		var _cell_cy = _cell_y + AGRID_CELL_SIZE / 2
	
		draw_set_colour(
			_cell == root ? c_yellow :
			((_path_ghost || ds_list_find_index(path, _cell) != -1) ? c_lime 
			: c_blue)) //(_cell.open ? c_red : c_blue) TODO: visualize open cells if using open functionality
	
		draw_set_alpha(0.2)
		draw_rectangle(_cell_x, _cell_y, _cell_x + AGRID_CELL_SIZE, _cell_y + AGRID_CELL_SIZE, false)
		draw_set_alpha(1)
		
		if (_cell.p_cost != undefined) {
			draw_set_halign(fa_center)
			draw_text(_cell_cx, _cell_cy, round(_cell.p_cost))
			draw_set_halign(fa_left)
		}
		
		for (var j = 0; j < ds_list_size(_cell.children); j ++) { // loop through children
			var _child = _cell.children[|j]
			
			var _thickness = 0.5 + 0.5 * ceil(_child.progeny / 6.25) // visualising thickness of edge based on childcount of node
			draw_line_width(_cell_cx, _cell_cy, (_child.i + 0.5) * AGRID_CELL_SIZE, (_child.j + 0.5) * AGRID_CELL_SIZE, _thickness) // draw line from cell to child
		}
		
		//var _r = 5
		//if (_cell.th != undefined)
		//	draw_arrow(_cell_x + AGRID_CELL_SIZE/2, _cell_y + AGRID_CELL_SIZE/2,
		//		_cell_x + AGRID_CELL_SIZE/2 + lengthdir_x(_r, _cell.th), 
		//		_cell_y + AGRID_CELL_SIZE/2 + lengthdir_y(_r, _cell.th), 2)
	
	}

}