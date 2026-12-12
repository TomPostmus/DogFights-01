suite(function() {
	
	section("obj_ui_window", function() {
	
		test("memory_contained", function() {
			test_memory_contained(obj_ui_window)
		})
		
		test("add_element_adds_element_and_hooks_to_command_pipeline", function () {
		
			var _window = create(0, 0, obj_ui_window)
			var _element = create(0, 0, obj_ui_element)
			
			expect(ds_list_empty(_window.elements)).toBeTruthy()
			
			expect(_window.add_element, [_element]).never().toThrow()
			expect(ds_list_empty(_window.elements)).toBeFalsy()
			expect(_element.command_pipeline_parent).toBe(_window) // expect window to be hooked to element
			
			instance_destroy(_window)
			instance_destroy(_element)
		
		})
		
		test("remove_element", function () {
		
			var _window = create(0, 0, obj_ui_window)
			var _element = create(0, 0, obj_ui_element)
			_window.add_element(_element)			
			
			expect(_window.remove_element, [_element]).never().toThrow()
			
			expect(ds_list_empty(_window.elements)).toBeTruthy()
			expect(instance_exists(_element)).toBeTruthy() // only removes element, does not destroy
			
			instance_destroy(_window)
			instance_destroy(_element)
		
		})
		
		test("remove_element_outside_list_throws", function () {
		
			var _window = create(0, 0, obj_ui_window)
			var _element = create(0, 0, obj_ui_element)	
			
			expect(_window.remove_element, [_element]).toThrow(
				"Could not remove element that is not part of window's element list.")
			
			instance_destroy(_window)
			instance_destroy(_element)
		
		})
		
		test("destroy_window_destroys_elements", function () {		
			
			var _window = create(0, 0, obj_ui_window)
			var _element1 = create(0, 0, obj_ui_element)
			var _element2 = create(0, 0, obj_ui_element)
			
			_window.add_element(_element1)
			_window.add_element(_element2)
			
			instance_destroy(_window)
			
			expect(instance_exists(_element1)).toBeFalsy()
			expect(instance_exists(_element2)).toBeFalsy()
		
		})
	
	})

})