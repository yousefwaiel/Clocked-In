# CP6 Playtest

> **AI disclosure:** Claude Code drafted the tester instructions and this template. It also compiled the Testers and Findings tables and "What surprised me" from my testers' forms. The "Changes I'm making" and "What I'm not changing, and why" sections are written by me. The testers' original forms are in [playtest_feedback/](playtest_feedback/).

## Script

The playtest was remote. Each tester got the game as a zip with [tester_instructions.txt](tester_instructions.txt) as "READ ME FIRST":

- Don't read anything else or look anything up. The title screen should teach the game.
- No questions to me while playing.
- Play at least 10 minutes, or until you win or lose.
- Jot down notes with rough timestamps the moment you think something (confused, bored, surprised, unfair, fun).
- Fill in the feedback form right after: background, the session, understanding, the Debt Collector, loans, what happens at $0 debt, upgrades, boredom and fairness, 1–5 ratings, and "change one thing".
- Two different people, playing separately, each filling in their own form.

The game build recorded nothing. All evidence comes from the testers' own forms and notes.

## Testers

| Tester | Who | Gaming background | Played for | How it ended | Helped? |
|---|---|---|---|---|---|
| 1 | Omar (friend) | Plays often; has played Cookie Clicker, Adventure Capitalist, Universal Paperclips | ~20 min, 2 runs | Run 1: won (Debt-Free CEO, ~8 min). Run 2: went bankrupt on purpose at Cubicle Drone | No |
| 2 | Sara (friend) | Plays sometimes, mostly phone games; never played a clicker | ~13 min, 1 run | Won (Debt-Free CEO) | No |

The two testers cover different perspectives: a clicker veteran who pushed the systems, and a newcomer who played it safe.

## Findings

| # | What happened | Tester(s) | Evidence |
|---|---|---|---|
| 1 | The Payday Loan label says "Pay x1.5" but the real boost is x1.4 (changed in CP5, label never updated) | Omar | "says 'Pay x1.5' but the boost felt smaller than 50%" |
| 2 | "Quit" reads as ending the game; neither tester knew upgrades reset when you change jobs | Both | Sara: "I thought quit = end the game and lose everything." Omar: "Didn't know if quitting a job keeps my upgrades" |
| 3 | The CEO job drags | Both | Omar: "took about as long as all the other jobs combined." Sara: "felt like it would never go down" |
| 4 | The Debt Collector barely shows up in a normal run | Both | Omar: "mostly a guy who walks in and leaves." Sara: "I never really saw him" |
| 5 | Loans split the testers: Omar took every one, Sara took none | Both, opposite | Omar: "They're free money." Sara: "'Adds debt' sounded like a trap" |
| 6 | "Interest 0.30%/s" and "Interest rate x0.7" don't say why you should care | Sara | "I don't know what that means in practice. Is that a lot?" |
| 7 | The title screen is too much text at once | Both | Omar: "a wall of 8 lines." Sara read the first 3 lines, then came back later |
| 8 | Nothing to do after winning; wants more jokes and per-job progress | Omar, Sara | Omar: "a 'best time' or a harder mode would make me replay." Sara: "lean into the jokes more" |
| 9 | Bought Refinance by accident with a key press | Sara | "Bought Refinance once by accident (pressed 4?)" |
| 10 | Bankruptcy felt sudden after taking every loan | Omar | "One second I'm fine, next second game over" |

Both testers gave Fun 3/5, Difficulty 2/5 (slightly too easy) and Would play again 2/5. Their favourite moments matched too: Coworkers working on their own, and the "Experience is now x…" payoff after a job.

**What surprised me:** in CP5, the bot that took every loan always went bankrupt, but Omar took loans aggressively and won in about 8 minutes. A human stops buying and pays the debt down; the bot never does. The two testers also read the same Payday Loan button in opposite ways: one saw free money, the other a trap.

## Changes I'm making

* Loan label ×1.5 → ×1.4. This is a plain bug. I changed the boost in CP5 and forgot the label. A button that lies about its own number is the cheapest thing to fix and the worst thing to ship.
* "Quit" → "Next job (Q)", plus what you keep and lose. "Quit" sounds like you're ending the game, and the same word means "back to title" in the pause menu. Players shouldn't hesitate at the moment they're being rewarded. They also shouldn't find out afterwards that their upgrades are gone.
* CEO debt $3M → about $2M. The last job takes nearly half the run and adds no new mechanic, so it's the same loop just longer. Cutting the debt shortens the drag without touching anything else. I'll re-run the sim to check the run still lands around 10 minutes.
* Label the yellow tick "Collector". The marker is already there, it just isn't labelled. If people can see where he shows up, he becomes something to play around instead of a random guy who walks in.
* Refinance → "Debt grows 30% slower". "Interest rate x0.7" makes you do the math. The new text tells you why you'd want it.

## What I'm not changing, and why

* Loan balance. The evidence points different ways, and the sim shows borrowing can already bankrupt you when it's pushed too far. I'd rather see more real players before retuning the main risk in the game.
* Teaching as you go instead of one title screen. That's a tutorial system, which is a new feature, and we're past the freeze.
* Post-game, best time, hard mode, boss jokes. All new features. Good ideas for later, not for now.
* The accidental Refinance purchase. It happened once and didn't hurt anyone. Not worth a change on its own.

## Result of the changes

- **Bug fix guarded:** a new test (`loan_label_matches_tuning`) fails if the loan label stops matching the real value in `data/tuning.json`.
- **Sim re-run** (`playtests/sim_cp6.csv`, 5 clicks/sec): Saver 10m 15s → 8m 38s, Bold 9m 14s → 7m 42s. The CEO job went from about 37% of the run to about 25%.
- **Human runs:** both testers were slower than the bots (Sara took ~13 min on the old values), so real runs should still land around 10 minutes.
- **Side effect:** the fastest reckless bot (7 clicks/sec) now survives to win. That supports Omar's point about loans and is a reason to watch loan balance in future playtests.

## Feature freeze

Declared at the CP6 lab (week of Nov 23, 2026). After this, only bug fixes, balance values in `data/` and polish. No new features.
