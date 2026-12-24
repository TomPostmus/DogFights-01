enum UICOMMAND_TYPE {
	MENU_STEP_IN,
	MENU_GO_BACK,
	MENU_NEW_ROOT,
	NONE
}

function UICommand() constructor {
	type = UICOMMAND_TYPE.NONE
}

/// @description Construct command to step into a menu with a certain object_index
/// @param {int} menu_child_index The object_index of the menu to step into
function UICommandMenuStepIn(_menu_child_index) : UICommand() constructor {
	type = UICOMMAND_TYPE.MENU_STEP_IN
	menu_child_index = _menu_child_index
}

/// @description Construct command to go back to parent menu
function UICommandMenuGoBack() : UICommand() constructor {
	type = UICOMMAND_TYPE.MENU_GO_BACK
}

/// @description Construct command to step into a new root menu with a certain object_index
/// @param {int} menu_child_index The object_index of the menu to step into
function UICommandMenuNewRoot(_menu_child_index) : UICommand() constructor {
	type = UICOMMAND_TYPE.MENU_NEW_ROOT
	menu_child_index = _menu_child_index
}

// TODO: idea: make start demo command such that demo can be started from menu?
// Work out the framework for UI demos a bit better perhaps
function UICommandStartDemo(_demo_object_index) : UICommand() constructor {
	type = UICOMMAND_TYPE.MENU_STEP_IN // TODO: define type
	demo_object_index = _demo_object_index
}