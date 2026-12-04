/// @description RRT update
event_inherited();

if (sm_state != "explore" && sm_state != "optimize")
	exit // only grow tree in explore and optimize states

if (!root && body_x != undefined && body_y != undefined && body_th != undefined) {
	initialize(new AIRRTBranchRoot(body_x, body_y, body_th))
	compute_h_cost(root) // TODO: refactor such that costs are computed automatically upon adding to tree?
	root.compute_s_cost()
}

// Decrement vitality for each element
for (var i = 0; i < ds_list_size(elements); i ++)
	elements[|i].vitality = max(0, elements[|i].vitality - 0.25)
	
// Grow or prune
repeat(3) {
	
	// choose whether to grow or prune
	var _agrid_size = ds_list_size(elements)
	var _prune_chance = max(0, (_agrid_size / rrt_max_size - 0.75) * 4) // random chance for pruning
	var _grow = _agrid_size < rrt_max_size || !irandom(100 * (1 - _prune_chance)) == 0 // whether to prune grid
		// TODO: refactor prune chance event to be more readable
	
	// chose element to grow from, or prune, by powerlaw weighting
	var _chosen = ai_powerlaw_weighting(elements, _grow, 4)
	
	// grow or prune
	if (_chosen != undefined) {
	
		if (_grow) { // if grow
			
			explore_branch(_chosen)
			
		} else { // if prune
			
			//if (ds_list_find_index(path, _chosen) != -1) // if path of path, show effect
			//	effect_create_layer("Ground_High", ef_explosion, _chosen.x, _chosen.y, 1, c_white)
			
			delete_element(_chosen)
			
		}
	
	}
}