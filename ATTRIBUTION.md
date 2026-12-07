# Attribution

Inspired by Cookie Clicker.

All code and design are by Yousef Waiel Said, with the AI help listed below.

## AI Use

- **ChatGPT:** rephrased and proofread the first GDD draft (CP1).
- **Claude Code:** restructured and extended the GDD for CP2 (design pillars, goal/opposition/decisions/rules, ranked scope with cut line, lose condition, Debt Collector plan). Helped to write the CP2 code in `src/` (game loop, game states, entity collection, input-to-actions, economy, rendering) and the logic tests in `src/game_test.odin`. For CP3, helped move the tuning, job and upgrade values into `data/*.json` with a loader (`src/data.odin`), and add sound loading/playback (`src/assets.odin`). Also used to find CC0 sound effects. For CP4, helped build the Debt Collector (`src/collector.odin`: state machine, scripted path, rendering) and its tests. For CP5, helped write the balancing bots (`src/sim.odin`), the loan guard and late fee, and run the tuning passes recorded in `docs/balancing.md`. Drafted the analysis text in `docs/balancing.md`, which was then rephrased into my wording with grammar fixes by AI. For CP6, helped write an optional session logger for my own runs (`src/session_log.odin`, `--log`) and drafted the tester instructions and the template in `docs/playtest.md`, compiled the Testers and Findings tables from my testers' forms, and applied the CP6 changes. The "What surprised me" and "changes made / not made" reasoning in `docs/playtest.md` is my own writing.
- **Claude (final submission):** drafted `docs/postmortem.md`, `docs/architecture.md` and the architecture diagram, `store/store.md`, and my final presentation slides and script, working from this repository, my playtest notes and my bot data. My professor agreed to this as long as it was disclosed. The design decisions, playtest findings and the reasoning behind my changes are mine, and I reviewed and edited these documents.
- **Claude Code (final submission):** made the store screenshots and the trailer by recording the balancing bots playing the unmodified game (with the game's own sound effects), built the release zip and tagged the final commit.

## Assets

All visuals are Raylib shapes drawn in code. Text uses Raylib's built-in default font (part of Raylib, zlib/libpng licence).

### Sounds

All sound effects are by Kenney (www.kenney.nl), licensed **CC0 1.0** (public domain): https://creativecommons.org/publicdomain/zero/1.0/

| File | Used for | Pack |
|---|---|---|
| `assets/sounds/click_001.ogg` | Work click | [Interface Sounds](https://kenney.nl/assets/interface-sounds) |
| `assets/sounds/error_004.ogg` | Can't buy upgrade; Debt Collector starts collecting | [Interface Sounds](https://kenney.nl/assets/interface-sounds) |
| `assets/sounds/confirmation_002.ogg` | Quit job / retire | [Interface Sounds](https://kenney.nl/assets/interface-sounds) |
| `assets/sounds/error_006.ogg` | Bankrupt | [Interface Sounds](https://kenney.nl/assets/interface-sounds) |
| `assets/sounds/handleCoins2.ogg` | Buy upgrade | [RPG Audio](https://kenney.nl/assets/rpg-audio) |
| `assets/sounds/handleCoins.ogg` | Take Payday Loan | [RPG Audio](https://kenney.nl/assets/rpg-audio) |
