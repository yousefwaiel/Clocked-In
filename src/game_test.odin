package clocked_in

import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"

// odin test src

start_playing :: proc() -> Game {
	g: Game
	game_init(&g)
	game_update(&g, {.Confirm}, 0)
	return g
}

near :: proc(a, b: f64) -> bool {
	return abs(a - b) < 1e-9
}

@(test)
title_starts_the_game :: proc(t: ^testing.T) {
	g: Game
	testing.expect(t, game_init(&g))
	defer game_destroy(&g)
	testing.expect_value(t, g.state, Game_State.Title)
	game_update(&g, {.Confirm}, 0)
	testing.expect_value(t, g.state, Game_State.Playing)
}

@(test)
work_splits_pay_between_debt_and_cash :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	wage := wage_per_click(g)
	game_update(&g, {.Work}, 0)
	testing.expect(t, near(g.cash, wage * 0.5))
	testing.expect(t, near(g.debt, g.starting_debt - wage * 0.5))
}

@(test)
pause_freezes_interest :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	game_update(&g, {.Pause}, 0)
	testing.expect_value(t, g.state, Game_State.Paused)
	debt := g.debt
	game_update(&g, {}, 10)
	testing.expect(t, near(g.debt, debt))
	game_update(&g, {.Pause}, 0)
	testing.expect_value(t, g.state, Game_State.Playing)
}

@(test)
payday_loan_adds_debt_and_raises_pay :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	wage := wage_per_click(g)
	cost := upgrade_cost(g, .Payday_Loan)
	game_update(&g, {.Buy_5}, 0)
	testing.expect_value(t, g.owned[.Payday_Loan], 1)
	testing.expect(t, near(g.debt, g.starting_debt + cost))
	testing.expect(t, near(wage_per_click(g), wage * g.tuning.loan_wage_mult))
}

@(test)
loan_that_would_bankrupt_is_blocked :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	g.debt = bankrupt_limit(g) - 1
	testing.expect_value(t, purchase_status(g, .Payday_Loan), Purchase_Status.Too_Risky)
	game_update(&g, {.Buy_5}, 0)
	testing.expect_value(t, g.owned[.Payday_Loan], 0)
	testing.expect_value(t, g.state, Game_State.Playing)
}

@(test)
cannot_buy_without_cash :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	game_update(&g, {.Buy_1}, 0)
	testing.expect_value(t, g.owned[.Coworker], 0)
}

@(test)
coworker_is_an_entity_and_earns :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	g.cash = 100
	game_update(&g, {.Buy_1}, 0)
	testing.expect_value(t, g.owned[.Coworker], 1)
	testing.expect(t, find_entity(&g, .Coworker) != nil)

	cash := g.cash
	game_update(&g, {}, 1.0)
	testing.expect(t, g.cash > cash)
}

@(test)
interest_bankrupts_you :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	g.debt = bankrupt_limit(g)
	game_update(&g, {}, 0)
	testing.expect_value(t, g.state, Game_State.Game_Over)
}

@(test)
quit_needs_zero_debt_and_keeps_experience :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)

	game_update(&g, {.Quit}, 0)
	testing.expect_value(t, g.state, Game_State.Playing)

	g.debt = 0
	g.cash = 999
	game_update(&g, {.Quit}, 0)
	testing.expect_value(t, g.state, Game_State.Job_Complete)

	game_update(&g, {.Confirm}, 0) // too soon
	testing.expect_value(t, g.state, Game_State.Job_Complete)
	game_update(&g, {}, END_SCREEN_DELAY)
	game_update(&g, {.Confirm}, 0)

	testing.expect_value(t, g.state, Game_State.Playing)
	testing.expect_value(t, g.job_index, 1)
	testing.expect(t, near(g.cash, 0))
	testing.expect(t, near(g.debt, g.jobs[1].starting_debt))
	testing.expect(t, near(xp_multiplier(g), 1.5))
}

@(test)
paying_off_the_last_job_wins :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	start_job(&g, len(g.jobs) - 1)
	g.debt = 0
	game_update(&g, {.Quit}, 0)
	testing.expect_value(t, g.state, Game_State.Victory)
}

@(test)
upgrades_unlock_as_debt_is_paid :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	testing.expect(t, !g.unlocked[.Refinance])
	g.debt = g.starting_debt * 0.5
	game_update(&g, {}, 0)
	testing.expect(t, g.unlocked[.Refinance])
}

@(test)
data_loads_from_files :: proc(t: ^testing.T) {
	g: Game
	testing.expect(t, game_init(&g))
	defer game_destroy(&g)
	testing.expect_value(t, len(g.jobs), 6)
	testing.expect_value(t, g.jobs[0].title, "Janitor")
	testing.expect(t, g.upgrades[.Payday_Loan].is_loan)
	testing.expect(t, g.tuning.interest_per_sec > 0)
}

run_for :: proc(g: ^Game, seconds: f32) {
	for _ in 0 ..< int(seconds * 60) {
		game_update(g, {}, 1.0 / 60)
	}
}

@(test)
collector_stays_away_at_starting_debt :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	run_for(&g, 1)
	testing.expect_value(t, collector_state(g), Collector_State.Away)
}

@(test)
collector_walks_in_as_debt_rises :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	g.debt = g.starting_debt * 1.3
	run_for(&g, 3)
	c := find_entity(&g, .Collector)
	testing.expect_value(t, c.collector, Collector_State.Approaching)
	testing.expect(t, c.progress > 0 && c.progress < 1) // stops partway, matching the debt
}

@(test)
collector_takes_cash :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	g.debt = g.starting_debt * 1.8
	g.cash = 100
	run_for(&g, 4)
	testing.expect_value(t, collector_state(g), Collector_State.Collecting)
	testing.expect(t, g.cash < 100)
}

@(test)
collector_leaves_when_debt_is_paid :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	g.debt = g.starting_debt * 1.8
	run_for(&g, 4)
	g.debt = g.starting_debt * 0.5
	game_update(&g, {}, 1.0 / 60)
	testing.expect_value(t, collector_state(g), Collector_State.Leaving)
	run_for(&g, 4)
	testing.expect_value(t, collector_state(g), Collector_State.Away)
}

@(test)
collector_adds_late_fee_when_broke :: proc(t: ^testing.T) {
	g := start_playing()
	defer game_destroy(&g)
	g.debt = g.starting_debt * 1.7
	run_for(&g, 3)
	testing.expect_value(t, collector_state(g), Collector_State.Collecting)
	debt := g.debt
	run_for(&g, 1)
	interest_only := debt * (1 + interest_rate(g))
	testing.expect(t, g.debt > interest_only)
}

step :: proc(g: ^Game, l: ^Session_Log, actions: Actions, dt: f32) {
	prev := g.state
	game_update(g, actions, dt)
	session_track(l, g^, prev, actions, dt)
}

@(test)
session_log_records_each_job :: proc(t: ^testing.T) {
	g: Game
	game_init(&g)
	defer game_destroy(&g)
	l := Session_Log{path = "build/test_session.csv"} // keep test files out of playtests/
	defer delete(l.rows)

	step(&g, &l, {.Confirm}, 0)
	step(&g, &l, {.Work}, 0.1)
	step(&g, &l, {.Work}, 0.1)
	g.debt = 0
	step(&g, &l, {.Quit}, 0.1)

	step(&g, &l, {}, END_SCREEN_DELAY)
	step(&g, &l, {.Confirm}, 0)
	g.debt = bankrupt_limit(g)
	step(&g, &l, {}, 0.1)

	testing.expect_value(t, len(l.rows), 2)
	testing.expect_value(t, l.rows[0].outcome, "quit")
	testing.expect_value(t, l.rows[0].clicks, 2)
	testing.expect_value(t, l.rows[1].job, 1)
	testing.expect_value(t, l.rows[1].outcome, "bankrupt")
	testing.expect(t, os.exists(l.path)) // saved without closing the game
}

@(test)
loan_label_matches_tuning :: proc(t: ^testing.T) {
	g: Game
	game_init(&g)
	defer game_destroy(&g)
	want := fmt.tprintf("x%v", g.tuning.loan_wage_mult)
	testing.expect(t, strings.contains(g.upgrades[.Payday_Loan].blurb, want))
}
