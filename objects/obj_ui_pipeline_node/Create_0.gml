pipeline_parent = noone // parent node above current node in pipeline
handled_commands = ds_map_create() // contains handler functions for UICommand types that it needs to handle

/// @description Emit and handle a command that bubbles upwards in pipeline (to pipeline_parent)
/// @param {UICommand} command The command it needs to emit and handle
/// @context obj_ui_pipeline_node
emit_command = function(_command) {
	
	if (!is_instanceof(_command, UICommand))
		show_error("Could not emit struct that is not of type UICommand", true)
	
	if (ds_map_exists(handled_commands, _command.type)) // if needs to handle command type
		handled_commands[?  _command.type](_command) // execute handler function, passing command with it
	
	if (instance_exists(pipeline_parent))
		pipeline_parent.emit_command(_command) // bubble up to parent
		
}

/// @description Gets the absolute position of a pipeline node, for example relative to where it is nested
/// @returns [real, real] A tuple (array of size 2) containing x and y position
/// @context obj_ui_pipeline_node
get_absolute_position = function() {
	show_error("Not implemented here, only in children.", true)
}