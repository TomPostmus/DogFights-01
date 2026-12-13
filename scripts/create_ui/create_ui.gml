/// @param x
/// @param y
/// @param object_index
function create_ui(_xp, _yp, _object_index, _vars={}) {

	if (!layer_exists("UI")) {
		layer_create(-100, "UI")
	}

	return instance_create_layer(_xp, _yp, "UI", _object_index, _vars)


}
