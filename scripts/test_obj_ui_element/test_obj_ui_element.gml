suite(function() {
	
	section("obj_ui_element", function() {
	
		test("memory_contained", function() {
			test_memory_contained(obj_ui_element)
		})
		
		test("add_element_adds_element_and_hooks_to_command_pipeline", function () {
		
			var _element1 = create(0, 0, obj_ui_element)
			var _element2 = create(0, 0, obj_ui_element)
			
			expect(ds_list_empty(_element1.elements)).toBeTruthy()
			
			expect(_element1.add_element, [_element2]).never().toThrow()
			expect(ds_list_empty(_element1.elements)).toBeFalsy()
			expect(_element2.command_pipeline_parent).toBe(_element1) // expect element1 to be hooked to element2
			
			instance_destroy(_element1)
			instance_destroy(_element2)
		
		})
		
		test("remove_element", function () {
		
			var _element1 = create(0, 0, obj_ui_element)
			var _element2 = create(0, 0, obj_ui_element)
			_element1.add_element(_element2)			
			
			expect(_element1.remove_element, [_element2]).never().toThrow()
			
			expect(ds_list_empty(_element1.elements)).toBeTruthy()
			expect(instance_exists(_element2)).toBeTruthy() // only removes element, does not destroy
			
			instance_destroy(_element1)
			instance_destroy(_element2)
		
		})
		
		test("remove_element_outside_list_throws", function () {
		
			var _element1 = create(0, 0, obj_ui_element)
			var _element2 = create(0, 0, obj_ui_element)	
			
			expect(_element1.remove_element, [_element2]).toThrow(
				"Could not remove element that is not part of element's element list.")
			
			instance_destroy(_element1)
			instance_destroy(_element2)
		
		})
		
		test("destroy_element_destroys_subelements", function () {		
			
			var _element = create(0, 0, obj_ui_element)
			var _element1 = create(0, 0, obj_ui_element)
			var _element2 = create(0, 0, obj_ui_element)
			
			_element.add_element(_element1)
			_element.add_element(_element2)
			
			instance_destroy(_element)
			
			expect(instance_exists(_element1)).toBeFalsy()
			expect(instance_exists(_element2)).toBeFalsy()
		
		})
	
	})

})