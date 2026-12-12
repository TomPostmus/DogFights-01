command_pipeline_parent = noone // parent node above current node in pipeline
handled_commands = ds_map_create() // contains handler functions for UICommand types that it needs to handle

/// @description Emit a command that bubbles upwards in pipeline (to command_pipeline_parent)
/// @param {UICommand} command The command it needs to emit
/// @context obj_ui_pipeline_node
emit_command = function(_command) {
	
	if (instance_exists(command_pipeline_parent))
		command_pipeline_parent.handle_command(_command)
		
}

/// @description Handle a passing by command and pass on to command_pipeline_parent
/// @param {UICommand} command The command it needs to handle
/// @context obj_ui_pipeline_node
handle_command = function(_command) {
	
	if (ds_map_exists(handled_commands, _command.type)) // if needs to handle command type
		handled_commands[?  _command.type](_command) // execute handler function, passing command with it
		
	emit_command(_command) // bubble up

}