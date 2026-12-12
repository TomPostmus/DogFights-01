enum UICOMMAND_TYPE {
	MENU_STEP_IN,
	NONE
}

function UICommand() constructor {
	type = UICOMMAND_TYPE.NONE
}

function UICommandMenuStepIn(_menu_child_index) constructor {
	type = UICOMMAND_TYPE.MENU_STEP_IN
	menu_child_index = _menu_child_index
}