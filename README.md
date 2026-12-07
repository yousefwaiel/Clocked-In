# Clocked In

A debt-payoff clicker. Click **Work** to earn wages, let part of every paycheck pay down your debt, buy upgrades with the rest, and quit for a better job once you're debt-free. Go from Janitor to a debt-free CEO without letting interest bankrupt you.

Design: [docs/gdd.md](docs/gdd.md) · Architecture: [docs/architecture.md](docs/architecture.md) · Postmortem: [docs/postmortem.md](docs/postmortem.md) · Store page: [store/store.md](store/store.md)

## Download and play (no compiler needed)

Get `Clocked-In-macOS.zip` from the [Releases](https://github.com/yousefwaiel/Clocked-In/releases) page, unzip it, open Terminal in the unzipped folder and run `./clocked_in`. The game reads `data/` and `assets/` from the folder you start it in. If macOS blocks it because it's from an unidentified developer, run `xattr -dr com.apple.quarantine .` in that folder once, or right-click the file, choose Open, then Open again.


## Requirements

- [Odin](https://odin-lang.org/docs/install/) compiler (built and tested with `dev-2026-09-nightly`)
- Raylib comes bundled with Odin as `vendor:raylib`, so there's nothing else to install

## Build and run

From the repository root:

```bash
odin run src -out:build/clocked_in
```

Or build once and run the binary:

```bash
mkdir -p build && odin build src -out:build/clocked_in && ./build/clocked_in
```

On Windows, use `-out:build/clocked_in.exe`.

Run the logic tests (no window opens):

```bash
odin test src -out:build/tests
```

## Balancing bots

Run headless playtest bots (no window) and write per-job results to `playtests/sim_<label>.csv`:

```bash
./build/clocked_in --sim mylabel
```

See [docs/balancing.md](docs/balancing.md) for what the bots do and the CP5 results.

## Playtest logging

Off by default. Run `./build/clocked_in --log` to record your own sessions to `playtests/session_<unix time>.csv` (one row per job: time, clicks, upgrades, loans, pauses, collector visits, outcome). Testers' builds record nothing.

## Controls

| Input | Action |
|---|---|
| Click **WORK** / Space | Earn money |
| Click an upgrade / keys 1-5 | Buy that upgrade |
| Click **NEXT JOB** / Q | Move to the next job (only at zero debt) |
| Esc / P | Pause |
| Enter / click | Confirm on title and end screens |

The title screen explains the rules, so you don't need this README to play.

## Tuning without recompiling

All balance values live in `data/`. Edit them and re-run the game; no rebuild needed.

- `data/tuning.json`: interest, payment share, bankrupt limit, loan size, coworker speed, Debt Collector thresholds, volume, and more
- `data/jobs.json`: the job ladder (title, starting debt, wage)
- `data/upgrades.json`: upgrade names, prices, limits and unlock points

Example: set `interest_per_sec` to `0.08` and debt climbs fast enough to bankrupt you in about 10 seconds.

## Code layout

```
src/
  main.odin       game loop: input -> update -> draw
  game.odin       Game struct, game states, all update logic
  entities.odin   Entity data (work button, coworkers, popups, collector) and their update
  collector.odin  Debt Collector state machine and scripted path
  sim.odin        headless balancing bots (--sim)
  session_log.odin  records real playtest sessions to CSV
  economy.odin    job/upgrade/tuning types and the formulas that use them
  data.odin       loads data/*.json at startup
  assets.odin     loads sounds once at startup, plays the ones update asked for
  input.odin      raw keys/mouse -> Actions
  layout.odin     screen rectangles shared by input and render
  render.odin     drawing only; takes the Game by value and never changes it
  game_test.odin  logic tests driven through game_update
data/             tuning, jobs, upgrades (JSON)
assets/sounds/    sound effects (see ATTRIBUTION.md)
playtests/        bot results (CSV) used for balancing
```

**Game states:** Title → Playing ⇄ Paused; Playing → Job_Complete → Playing (next job); Playing → Game_Over / Victory → Title.
