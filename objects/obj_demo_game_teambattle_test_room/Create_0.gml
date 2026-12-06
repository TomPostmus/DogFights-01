// Inherit the parent event
event_inherited();

lobby_configuration.lives_init = 6
lobby_configuration.game_mode_object_index = obj_game_teambattle
lobby_configuration.map_room = rm_test
lobby_configuration.teams_number = 2
lobby_configuration.num_human_players = 2
lobby_configuration.num_ai_players = 0

// TODO: remove
notify_on_engine_room_start = function() {
	alarm[0] = 100
}