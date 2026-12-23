/// @description Destroy children here instead of Cleanup, to avoid double cleanup when game ends
for (var i = 0; i < ds_list_size(elements); i ++)
	with(elements[|i])
		instance_destroy()