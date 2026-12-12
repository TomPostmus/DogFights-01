suite(function() {
	
	section("obj_ui_menu", function() {
	
		test("memory_contained", function() {
			test_memory_contained(obj_ui_menu)
		})
		
		test("add_window_adds_window_and_hooks_to_command_pipeline", function () {
		
			var _menu = create(0, 0, obj_ui_menu)
			var _window = create(0, 0, obj_ui_window)
			
			expect(ds_list_empty(_menu.windows)).toBeTruthy()
			
			expect(_menu.add_window, [_window]).never().toThrow()
			expect(ds_list_empty(_menu.windows)).toBeFalsy()
			expect(_window.command_pipeline_parent).toBe(_menu) // expect menu to be hooked to window
			
			instance_destroy(_menu)
			instance_destroy(_window)
		
		})
		
		test("remove_window", function () {
		
			var _menu = create(0, 0, obj_ui_menu)
			var _window = create(0, 0, obj_ui_window)
			_menu.add_window(_window)			
			
			expect(_menu.remove_window, [_window]).never().toThrow()
			
			expect(ds_list_empty(_menu.windows)).toBeTruthy()
			expect(instance_exists(_window)).toBeTruthy() // only removes window, does not destroy
			
			instance_destroy(_menu)
			instance_destroy(_window)
		
		})
		
		test("remove_window_outside_list_throws", function () {
		
			var _menu = create(0, 0, obj_ui_menu)
			var _window = create(0, 0, obj_ui_window)	
			
			expect(_menu.remove_window, [_window]).toThrow(
				"Could not remove window that is not part of menu's window list.")
			
			instance_destroy(_menu)
			instance_destroy(_window)
		
		})
		
		test("destroy_menu_destroys_windows", function () {		
			
			var _menu = create(0, 0, obj_ui_menu)
			var _window1 = create(0, 0, obj_ui_window)
			var _window2 = create(0, 0, obj_ui_window)
			
			_menu.add_window(_window1)
			_menu.add_window(_window2)
			
			instance_destroy(_menu)
			
			expect(instance_exists(_window1)).toBeFalsy()
			expect(instance_exists(_window2)).toBeFalsy()
		
		})
	
	})

})