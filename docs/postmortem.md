# Clocked In: Postmortem

**Yousef Waiel Said** · 100857349 · CSCI 4160U Game Development · Fall 2026

Clocked In is a debt-payoff clicker. Every click pays you and your debt at the same time. You can borrow to go faster, but interest and the Debt Collector punish you for borrowing too much. You work your way from Janitor ($100 of debt) to a debt-free CEO ($2M), and a full run takes about ten minutes.

I scoped the game at CP2 and locked it there. Everything on the must-have list shipped: six jobs, five upgrades, Payday Loans, interest, bankruptcy, the Experience multiplier, the Debt Collector, sound, a title screen that teaches the game, and win and lose screens. I declared feature freeze at CP6, and since then I've only changed balance values, labels and bug fixes.

This document covers three things that went well, three that didn't, the known bugs, and how I used AI.

## What went well

### 1. I balanced the game on data, not on feel

Before CP5 I had played the game myself many times and thought it felt about right. That told me almost nothing, because I knew every number and I always played the same way. So I wrote headless balancing bots (`src/sim.odin`). Sixteen bots play the real game with no window: four strategies (Saver, Steady, Bold, Reckless) at four click speeds. Each one writes a row per job to a CSV in `playtests/`.

The first run (`sim_baseline.csv`) showed problems I hadn't seen myself:

- A reckless player could go bankrupt in **one second**, by pressing the loan key twice as a Janitor.
- Loans were never worth taking. Every borrowing strategy was slower than just saving, so the game's main decision wasn't a decision.
- Runs were too short: 4.5 to 6.5 minutes at a normal click speed, instead of the 10 I was aiming for.

So I blocked any loan that would bankrupt you (the loan guard), made loans cheaper, added a late fee so being broke isn't a safe hiding place from the Debt Collector, and raised the debts. After CP5, borrowing a sensible amount was the fastest way to play, borrowing everything still bankrupts you, and runs landed around ten minutes. The before/after values are in `docs/balancing.md`.

The part I'm happiest with is that none of these changes needed a recompile. Every balance number lives in `data/tuning.json`, `data/jobs.json` and `data/upgrades.json`, so each tuning pass was a JSON edit and a re-run of the bots. That's the reason I moved the values into data files at CP3, and it paid off at CP5 and CP6.

### 2. The architecture kept the rules in one place

The game is one loop: `input_poll` turns keys and clicks into a set of Actions, `game_update` applies every rule, and `game_draw` draws. `game_update` is the only place the game state ever changes. The renderer takes the `Game` by value, so drawing literally can't modify anything, and sounds are loaded once at startup in `assets_load`. Update only adds flags to a bit_set, and `main` plays them after the update. See `docs/architecture.md` for the diagram.

The patterns I leaned on were Game Loop and Update Method, State (for the game screens and for the Debt Collector), and Type Object (jobs and upgrades are defined in JSON, not in code). Turning input into an Actions set also works like Command, because the game never reads Raylib input directly.

The real payoff was that the rules don't need a window. My 19 logic tests (`src/game_test.odin`) and all 16 balancing bots call the exact same `game_update` the player does. When a bot found a problem, it was a problem in the real game, not in a copy of it. And when I fixed the loan label at CP6, I added a test (`loan_label_matches_tuning`) that fails if the label and the real value ever disagree again.

### 3. The Debt Collector is a danger meter you can read

The Debt Collector is my enemy AI. He's a four-state machine: Away, Approaching, Collecting and Leaving (`src/collector.odin`). He starts walking in once your debt reaches 115% of the job's starting debt. How far he gets follows your debt, and at 160% he reaches your cash and takes a quarter of it every second. If you're broke, he adds a late fee instead.

I chose scripted movement instead of steering or pathfinding, and cleared that with my TA and the professor at CP4. The office is one fixed screen with nothing to route around, so A* would find the same path every time. With steering, his position would depend on physics. I wanted it to depend on your debt, so how far he's walked tells you how much trouble you're in at a glance.

He walks in at 115% but only leaves below 105%. That gap is hysteresis: with a single threshold he flickered in and out whenever the debt sat right on the line. It's a small detail, but it's the difference between an enemy that feels deliberate and one that feels broken.

## What didn't go well

### 1. The tutorial is a wall of text

The title screen explains all seven rules at once, before you've clicked anything. Both of my CP6 playtesters skimmed it. Omar called it "a wall of 8 lines", and Sara read about three lines, started playing, and had to come back to it later to understand what she was doing.

If I started again, I'd teach as you go: one short tip the first time each thing matters. The first click, when Budget App unlocks, the first loan, and the first time the Debt Collector moves. I found this problem at the CP6 playtest, after I had declared feature freeze. A tutorial system is a new feature, so I listed it as a known issue instead of adding it in the last two weeks.

### 2. I trusted my bots for too long

The bots were great at finding broken numbers, but they're not people. My reckless bot, the one that takes every loan, went bankrupt every single time. Then Omar took every loan and won in about eight minutes. A human stops buying and pays the debt off when it starts to get scary. My bot never did. The two testers also read the same Payday Loan button in opposite ways: Omar saw "free money" and Sara saw "a trap".

Humans also caught things a bot can't. The loan button still said ×1.5 after I'd changed the real boost to ×1.4 at CP5, because no bot reads labels. Both testers barely saw the Debt Collector in a normal run, which means my enemy is mostly invisible unless you borrow a lot.

Next time I'd put one real person in front of the game at every checkpoint from CP4 on, next to the bots, not only at the end. I'd also build UI text from the data instead of typing numbers into labels.

### 3. I committed in checkpoint-sized chunks

My repository has very few commits, roughly one or two per checkpoint, and the CP2 commit alone is about 1,150 lines. I worked through a whole milestone and then saved it all at once. That means my history shows that something got done, but not how it was built, and if something had broken there was no small step to go back to.

Next time I'd make one commit per working change, like "collector walks the path" or "add late fee". Small commits are easier to read, revert or bisect, and they're a more honest record of the work.

## Known bugs and issues

- **The tutorial is front-loaded.** All the rules are on the title screen at once. (Design issue, see above.)
- **The Debt Collector rarely appears in careful play.** If you never borrow, he almost never walks in.
- **Loan balance needs more testing.** After the CP6 change to the CEO debt, the fastest reckless bot (7 clicks per second) can now win. That matches what Omar did, but I'd want more players before retuning it.
- **Number keys can buy upgrades by accident.** Sara bought Refinance once by pressing 4 without meaning to.
- **No replay goal after winning.** There's no best time, harder mode or anything else to chase after you become CEO.
- **Fixed window size.** The game runs in a 960×600 window and doesn't resize.

## AI disclosure

- **ChatGPT** rephrased and proofread the first GDD draft (CP1).
- **Claude Code** helped me write most of the code across CP2 to CP6 (game loop, states, economy, data loading, sound, the Debt Collector, the balancing bots, the session logger and the logic tests), and drafted parts of the GDD, `balancing.md` and the playtest template. The details are in `ATTRIBUTION.md`.
- **Claude** drafted this postmortem, my final presentation slides, `docs/architecture.md` and `store/store.md`, working from my repository, my playtest notes and my bot data. My professor agreed to this as long as I disclosed it. The design decisions, the playtest findings and the reasoning behind what I changed and didn't change are mine, and I reviewed and edited this document.
