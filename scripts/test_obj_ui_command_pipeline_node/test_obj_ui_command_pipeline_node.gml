suite(function() {
	
	section("obj_ui_command_pipeline_node", function() {
	
		test("memory_contained", function() {
			test_memory_contained(obj_ui_command_pipeline_node)
		})
		
		test("emit_command_calls_handler_function", function () {
			
			var _node = create(0, 0, obj_ui_command_pipeline_node)
			_node.handler_spy = spy(function () {return;}) // spy around empty function
			
			_node.handled_commands[? UICOMMAND_TYPE.NONE] = method(_node, function() { // bind handler function to node that calls spy
				handler_spy.call() // call spy as handler function
			})
			
			expect(_node.emit_command, [new UICommand()]).never().toThrow()
			expect(_node.handler_spy).toHaveBeenCalledTimes(1)
			
			instance_destroy(_node)
			
		})
		
		test("emit_command_passes_command_to_parent", function () {
			// Arrange
			var _node_lower = create(0, 0, obj_ui_command_pipeline_node)
			var _node_upper = create(0, 0, obj_ui_command_pipeline_node) // node higher up the pipeline
			_node_lower.command_pipeline_parent = _node_upper
			
			_node_upper.emit_command_spy = spy(function () {return;}) // spy around empty function
			_node_upper.emit_command = method(_node_upper, function (_command) { // override emit_command() of upper node with func that calls spy with command
				emit_command_spy.call([_command])
			})
			
			var _command = new UICommand()
			
			// Act
			_node_lower.emit_command(_command)
			
			// Assert
			expect(_node_upper.emit_command_spy).toHaveBeenCalledTimes(1)
			expect(_node_upper.emit_command_spy).toHaveBeenCalledWith([_command])
			
			// Cleanup
			instance_destroy(_node_lower)
			instance_destroy(_node_upper)
		
		})
		
		test("emit_command_accepts_UICommand_implementation", function () {
			
			var _node = create(0, 0, obj_ui_command_pipeline_node)		
			var _UITestCommand = function() : UICommand() constructor {
				type = UICOMMAND_TYPE.NONE
			}
			
			expect(_node.emit_command, [new _UITestCommand()]).never().toThrow()
		
			instance_destroy(_node)
			
		})
		
		test("emit_command_does_not_accept_struct_of_non_UICommand_type", function () {
			
			var _node = create(0, 0, obj_ui_command_pipeline_node)		
			var _RandomStruct = function() constructor {
				type = 2 // random number
			}
			
			expect(_node.emit_command, [new _RandomStruct()]).toThrow(
				"Could not emit struct that is not of type UICommand")
		
			instance_destroy(_node)
			
		})
		
	})
	
})