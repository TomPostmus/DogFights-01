/// @description Parent object of UI elements
event_inherited()

elements = ds_list_create() // (sub)elements of this element
surface = surface_create(width, height)

/// @description Gets the absolute position element, for example relative to where it is nested
/// @returns [real, real] A tuple (array of size 2) containing x and y position
/// @context obj_ui_element
get_absolute_position = function() {
	
	var _nested_x = 0, _nested_y = 0
	if (instance_exists(pipeline_parent)) {
	
		var _parent_position = pipeline_parent.get_absolute_position()
		_nested_x = _parent_position[0]
		_nested_y = _parent_position[1]
		
	}
	
	return [_nested_x + x, _nested_y + y]
	
}

/// @description Add element to elements list
/// @param {obj_ui_element} element The element to add
/// @context obj_ui_element
add_element = function(_element) {
	
	ds_list_add(elements, _element)
	_element.pipeline_parent = id // set pipeline parent

}

/// @description Remove element from elements list
/// @param {obj_ui_element} element The element to remove
/// @context obj_ui_element
remove_element = function(_element) {

	var _list_i = ds_list_find_index(elements, _element)
	if (_list_i == -1)
		show_error("Could not remove element that is not part of element's element list.", true)
		
	ds_list_delete(elements, _list_i)

}