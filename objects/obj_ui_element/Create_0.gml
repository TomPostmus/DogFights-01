/// @description Parent object of UI elements
event_inherited()

persistent = true

elements = ds_list_create() // (sub)elements of this element

/// @description Add element to elements list
/// @param {obj_ui_element} element The element to add
/// @context obj_ui_element
add_element = function(_element) {
	
	ds_list_add(elements, _element)
	_element.command_pipeline_parent = id // set command pipeline parent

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