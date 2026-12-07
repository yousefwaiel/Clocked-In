# Architecture

![Clocked In architecture](architecture.png)

Source: [architecture.dot](architecture.dot) (Graphviz). Regenerate with `dot -Tpng -Gdpi=150 docs/architecture.dot -o docs/architecture.png`.

## One frame

`main.odin` runs the same three steps every frame at 60 FPS:

1. **Input:** `input_poll()` (`input.odin`) turns keys and mouse clicks into an `Actions` bit_set. The rest of the game never reads Raylib input directly.
2. **Update:** `game_update(&game, actions, dt)` (`game.odin`) is the only place the `Game` changes. It switches on the game state (Title, Playing, Paused, Job_Complete, Game_Over, Victory) and, while Playing, runs the economy, the entities and the Debt Collector.
3. **Output:** `game_draw(game)` (`render.odin`) gets the `Game` **by value**, so drawing can't change state. Update only adds sound flags to a bit_set, and `play_sounds()` (`assets.odin`) plays them afterwards.

## Startup

- `load_data()` (`data.odin`) reads `data/tuning.json`, `data/jobs.json` and `data/upgrades.json` once. Every balance value lives there, so tuning never needs a recompile.
- `assets_load()` (`assets.odin`) loads every sound once, and they're shared from then on.

## Patterns used

| Pattern | Where | Why |
|---|---|---|
| Game Loop, Update Method | `main.odin`, `game_update`, `update_entities` | One fixed order each frame: input, update, draw |
| State | Game screens in `game.odin`; Debt Collector in `collector.odin` | Every screen and every enemy behaviour has named states and testable transitions |
| Type Object | Jobs and upgrades defined in `data/*.json` | New jobs or upgrade values without code changes |
| Command (input as data) | `Actions` bit_set from `input.odin` | Gameplay doesn't depend on Raylib, so tests and bots can feed it actions |

## Headless callers

Because the rules don't need a window, the same `game_update` is driven by:

- **`game_test.odin`:** 19 logic tests (`odin test src -out:build/tests`)
- **`sim.odin`:** 16 balancing bots (`./build/clocked_in --sim <label>`), which write `playtests/sim_<label>.csv`
