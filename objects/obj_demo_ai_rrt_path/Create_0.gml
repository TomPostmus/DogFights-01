// Inherit the parent event
event_inherited();

/// @description Returns a deep copy of WholeState, where children is a unique list with unique branches
/// @returns {AIRRTBranch} The deep copied RRT branch
/// @context obj_demo_ai_rrt_path
function rrt_branch_copy(_branch, _parent) {
	var _branch_copy = variable_clone(_branch) // clone all fields
	_branch_copy.parent = _parent // link parent
	_branch_copy.children = ds_list_create() // create new list
	for (var i = 0; i < ds_list_size(_branch.children); i ++)
		ds_list_add(_branch_copy.children, rrt_branch_copy(_branch.children[|i], _branch_copy)) // fill list with copied children
			
	return _branch_copy
}

/// @description Insert a path into motion planner, based on a generator path
/// @param {obj_ai_motion_planner} motion_planner The motion planner to insert path in
/// @param {AIRRTBranch[]} path_generator Array of RRT elements that generates the path
/// @context obj_demo_ai_rrt_path
function motion_planner_insert_rrt_path(_motion_planner, _path_generator) {

	// Build tree from path
	_motion_planner.initialize(rrt_branch_copy(_path_generator[0], undefined))
	for (var i = 1; i < array_length(_path_generator); i ++)
		_motion_planner.add_element(rrt_branch_copy(_path_generator[i], _motion_planner.elements[|i-1]))
	
	_motion_planner.compute_path_flow() // compute path as single branch

}

/// @description Append copies of traversed branches to end of motion planner path to keep path cyclic
/// @param {obj_ai_motion_planner} motion_planner The motion planner to insert path in
/// @param {AIRRTBranch[]} path_generator Array of RRT elements that generates the path
/// @context obj_demo_ai_rrt_path
// TODO: refactor for array-based generator path
function motion_planner_update_cyclic_path(_motion_planner, _path_generator) {
	
	var _generator_length = array_length(_path_generator)
	var _current_length = ds_list_size(_motion_planner.elements)
	var _branches_to_add = _generator_length - _current_length

	if (_branches_to_add > 0) {
		
		for (var i = 0; i < _branches_to_add; i ++) {
			var _index = _current_length + i mod _generator_length // index in generator path
			_motion_planner.add_element(rrt_branch_copy(_path_generator[_index], _motion_planner.elements[|_index-1]))
		}
		
		_motion_planner.compute_path_flow() // compute path as single branch
		
	}

}

linear_path_generators = array_create(0) // array of arrays that represent paths, used as generators in above functions
cyclic_path_generators = array_create(0)

// Single-element paths
var _straight_forward =  [new AIRRTBranchRoot(128, 64, 0)]
_straight_forward[1] = new AIRRTBranchStraight(_straight_forward[0], RRT_GEAR_FORWARD, 64)
array_push(linear_path_generators, _straight_forward)

var _straight_backward =  [new AIRRTBranchRoot(128, 128, 0)]
_straight_backward[1] = new AIRRTBranchStraight(_straight_backward[0], RRT_GEAR_BACKWARD, 64)
array_push(linear_path_generators, _straight_backward)

var _arc_left_forward = [new AIRRTBranchRoot(64, 256, 0)]
_arc_left_forward[1] = new AIRRTBranchArc(_arc_left_forward[0], RRT_GEAR_FORWARD, RRT_STEERING_LEFT, 90)
array_push(linear_path_generators, _arc_left_forward)

var _arc_right_forward = [new AIRRTBranchRoot(64, 320, 0)]
_arc_right_forward[1] = new AIRRTBranchArc(_arc_right_forward[0], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT, 90)
array_push(linear_path_generators, _arc_right_forward)

var _arc_right_backward = [new AIRRTBranchRoot(192, 256, 0)]
_arc_right_backward[1] = new AIRRTBranchArc(_arc_right_backward[0], RRT_GEAR_BACKWARD, RRT_STEERING_RIGHT, 90)
array_push(linear_path_generators, _arc_right_backward)

var _arc_left_backward = [new AIRRTBranchRoot(192, 320, 0)]
_arc_left_backward[1] = new AIRRTBranchArc(_arc_left_backward[0], RRT_GEAR_BACKWARD, RRT_STEERING_LEFT, 90)
array_push(linear_path_generators, _arc_left_backward)

var _turn_left =  [new AIRRTBranchRoot(320, 64, 0)]
_turn_left[1] = new AIRRTBranchTurn(_turn_left[0], 90)
array_push(linear_path_generators, _turn_left)

var _turn_right =  [new AIRRTBranchRoot(320, 128, 0)]
_turn_right[1] = new AIRRTBranchTurn(_turn_right[0], -90)
array_push(linear_path_generators, _turn_right)

var _slalom = [new AIRRTBranchRoot(320, 192, 0)]
repeat(6) {
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_LEFT))
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_LEFT))}
array_push(linear_path_generators, _slalom)

_slalom = [new AIRRTBranchRoot(320, 256, 0)]
repeat(6) {
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_LEFT))
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
array_push(_slalom, new AIRRTBranchArc(_slalom[array_length(_slalom)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))}
array_push(linear_path_generators, _slalom)

// Slalom
//array_push(cyclic_path_generators, function (_body_x, _body_y, _body_th) {
	
//	var _path = ds_list_create()
//	ds_list_add(_path, new AIRRTBranchRoot(_body_x, _body_y, _body_th))
	
//	ds_list_add(_path, new AIRRTBranchStraight(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD))
	
//	repeat(8) {
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_LEFT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_LEFT))
//	}

//	return _path
	
//})

// Straight, U-turn, Straight, U-turn
//array_push(cyclic_path_generators, function(_body_x, _body_y, _body_th) {
	
//	var _path = ds_list_create()
//	ds_list_add(_path, new AIRRTBranchRoot(_body_x, _body_y, _body_th))
	
//	repeat(2) {
//		ds_list_add(_path, new AIRRTBranchStraight(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD)) // straight
//		ds_list_add(_path, new AIRRTBranchStraight(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD))
//		ds_list_add(_path, new AIRRTBranchStraight(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD))
//		ds_list_add(_path, new AIRRTBranchStraight(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD))
	
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT)) // U-turn
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//		ds_list_add(_path, new AIRRTBranchArc(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD, RRT_STEERING_RIGHT))
//	}
	
//	return _path

//})

var _rectangle = [new AIRRTBranchRoot(320, 320, 0)]
repeat(4) {
array_push(_rectangle, new AIRRTBranchStraight(_rectangle[array_length(_rectangle)-1], RRT_GEAR_FORWARD, 40))
array_push(_rectangle, new AIRRTBranchTurn(_rectangle[array_length(_rectangle)-1], _rectangle[array_length(_rectangle)-1].th-90))}
array_push(cyclic_path_generators, _rectangle)

//// Rectangle
//array_push(cyclic_path_generators, function(_body_x, _body_y, _body_th) {
	
//	var _path = ds_list_create()
//	ds_list_add(_path, new AIRRTBranchRoot(_body_x, _body_y, _body_th))
	
//	repeat(4) {
//		ds_list_add(_path, new AIRRTBranchStraight(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD))
//		ds_list_add(_path, new AIRRTBranchStraight(_path[|ds_list_size(_path)-1], RRT_GEAR_FORWARD))
//		ds_list_add(_path, new AIRRTBranchTurn(_path[|ds_list_size(_path)-1], _path[|ds_list_size(_path)-1].th-90))	
//	}
	
	
//	return _path
//})

number_of_paths = array_length(linear_path_generators) + array_length(cyclic_path_generators)
cyclic_paths = array_create(0)

// Linear path respawn
linear_path_respawn_timers = array_create(array_length(linear_path_generators), 0) // respawn timer after completing linear path
linear_path_respawn_frames = 120 // after how many frames to respawn character

/// @function start()
/// @description Starts demo
/// @context obj_demo_ai_astar_path
function start() {
	demo_players = array_create(number_of_paths)
	for (var i = 0; i < number_of_paths; i ++)
		demo_players[i] = create_controllers(obj_player_ai_only_rrt)
	
	start_engine(rm_ai_demo_rrt_path)
}

/// @description Spawn player on startup
/// @context obj_demo_ai_astar_path
notify_on_engine_room_start = function() {
	
	linear_path_respawn_timers = array_create(array_length(linear_path_generators), 0)
	
	//cyclic_paths = array_create(number_of_paths, undefined) // list of cyclic (reference) paths generated
	
	// Spawn demo players on spawn markers
	//for (var i = 0; i < number_of_paths; i ++) {
		
	//	var _marker = instance_find(obj_marker_spawn_player, i)
		
	//	if (instance_exists(_marker)) {
	//		var _character = obj_spawns_controller.spawn_character(_marker.x, _marker.y, _marker.image_angle)
	//		demo_players[i].character = _character // assign to player
	//	}
		
	//}
	
	obj_viewport_controller.set_viewport_overview_mode(0) // set overview mode of viewport
	
}