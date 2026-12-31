extends Node2D

enum GameState {
	PLAYING,
	BETWEEN_ROUNDS,
	PAUSED
}

var winning_team: String = "test"
var game_state: GameState = GameState.BETWEEN_ROUNDS

const TIME_UNTIL_DESTROYED = 0.5
const AFTER_WINNING_GLOAT_TIME = 1.2 
@warning_ignore("unused_signal") signal snail_crossed_finish(team: String)
@warning_ignore("unused_signal") signal snail_win(team: String)
@warning_ignore("unused_signal") signal score_berry(team: String)
@warning_ignore("unused_signal") signal kill_player(team: String)
@warning_ignore("unused_signal") signal berry_win(team: String)
@warning_ignore("unused_signal") signal military_win(team: String)
@warning_ignore("unused_signal") signal set_over(team: String)
@warning_ignore("unused_signal") signal pause_game(player_id: int)
@warning_ignore("unused_signal") signal round_start()
@warning_ignore("unused_signal") signal replay_finished()
