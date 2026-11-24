package clocked_in

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

// records playtests when run with --log, one row per job attempt
// saved to playtests/session_<unix time>.csv after every job and on close

Session_Row :: struct {
	run:        int, // new career = new run
	job:        int,
	title:      string,
	seconds:    f32,
	outcome:    string,
	clicks:     int,
	upgrades:   int,
	loans:      int,
	pauses:     int,
	visits:     int,
	collected:  f64,
	peak_ratio: f64,
}

Session_Log :: struct {
	rows:           [dynamic]Session_Row,
	cur:            Session_Row,
	in_job:         bool,
	run:            int,
	last_collector: Collector_State,
	path:           string, // picked on first save
}

session_track :: proc(l: ^Session_Log, g: Game, prev: Game_State, actions: Actions, dt: f32) {
	if prev == .Title && g.state == .Playing {
		l.run += 1
	}
	if !l.in_job {
		if g.state != .Playing do return
		l.cur = Session_Row{run = l.run, job = g.job_index, title = current_job(g).title, peak_ratio = 1}
		l.in_job = true
		l.last_collector = .Away
	}

	c := &l.cur
	if prev == .Playing {
		c.seconds += dt
		if .Work in actions do c.clicks += 1
	}
	if prev == .Playing && g.state == .Paused {
		c.pauses += 1
	}

	c.loans = g.owned[.Payday_Loan]
	c.upgrades = 0
	for kind in Upgrade_Kind {
		if !g.upgrades[kind].is_loan do c.upgrades += g.owned[kind]
	}
	c.peak_ratio = max(c.peak_ratio, debt_ratio(g))
	c.collected = g.cash_collected

	state := collector_state(g)
	if state == .Collecting && l.last_collector != .Collecting {
		c.visits += 1
	}
	l.last_collector = state

	#partial switch g.state {
	case .Job_Complete, .Victory:
		session_end_job(l, "quit")
	case .Game_Over:
		session_end_job(l, "bankrupt")
	case .Title:
		session_end_job(l, "gave_up") // quit to title from pause
	case:
		return
	}
	session_write(l) // in case the window gets killed later
}

session_end_job :: proc(l: ^Session_Log, outcome: string) {
	l.cur.outcome = outcome
	append(&l.rows, l.cur)
	l.in_job = false
}

session_save :: proc(l: ^Session_Log) {
	defer delete(l.rows)
	if l.in_job {
		session_end_job(l, "closed")
	}
	if session_write(l) {
		fmt.println("playtest saved to", l.path)
	}
}

session_write :: proc(l: ^Session_Log, dir := "playtests") -> bool {
	if len(l.rows) == 0 do return false

	b := strings.builder_make()
	defer strings.builder_destroy(&b)
	fmt.sbprintln(&b, "run,job,title,seconds,outcome,clicks,upgrades,loans,pauses,collector_visits,cash_collected,peak_debt_ratio")
	for r in l.rows {
		fmt.sbprintfln(&b, "%d,%d,%s,%.1f,%s,%d,%d,%d,%d,%d,%.2f,%.3f",
			r.run, r.job + 1, r.title, r.seconds, r.outcome, r.clicks,
			r.upgrades, r.loans, r.pauses, r.visits, r.collected, r.peak_ratio)
	}

	if l.path == "" {
		os.make_directory_all(dir)
		l.path = fmt.aprintf("%s/session_%d.csv", dir, time.time_to_unix(time.now()))
	}
	if err := os.write_entire_file(l.path, strings.to_string(b)); err != nil {
		fmt.eprintfln("can't write %s (%v)", l.path, err)
		return false
	}
	return true
}
