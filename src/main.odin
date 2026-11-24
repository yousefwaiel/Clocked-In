package clocked_in

import "core:os"
import rl "vendor:raylib"

main :: proc() {
	if len(os.args) > 1 && os.args[1] == "--sim" {
		run_sims()
		return
	}

	rl.InitWindow(SCREEN_W, SCREEN_H, "Clocked In")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)
	rl.SetExitKey(.KEY_NULL) // esc = pause

	game: Game
	if !game_init(&game) {
		return
	}
	defer game_destroy(&game)

	// --log records your own sessions to playtests/, off by default
	logging := len(os.args) > 1 && os.args[1] == "--log"
	log: Session_Log
	defer if logging do session_save(&log)

	assets := assets_load()
	defer assets_unload(&assets)
	rl.SetMasterVolume(game.tuning.volume)

	for !rl.WindowShouldClose() && !game.should_exit {
		actions := input_poll()
		prev := game.state
		dt := rl.GetFrameTime()
		game_update(&game, actions, dt)
		if logging do session_track(&log, game, prev, actions, dt)
		play_sounds(assets, game.sounds)

		rl.BeginDrawing()
		game_draw(game)
		rl.EndDrawing()

		free_all(context.temp_allocator)
	}
}
