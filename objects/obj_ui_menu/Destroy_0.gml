/// @description Destroy children here instead of Cleanup, to avoid double cleanup when game ends
for (var i = 0; i < ds_list_size(windows); i ++)
	with (windows[|i])
		instance_destroy()
	
var _keys = ds_map_keys_to_array(children)
for (var i = 0; i < array_length(_keys); i ++)
	with (children[?_keys[i]])
		instance_destroy()
