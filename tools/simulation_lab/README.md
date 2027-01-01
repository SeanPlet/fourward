# Fourward simulation lab

Plays Fourward championships without Godot, at roughly 2,500 four-player races a second on four cores, so that ideas can be tried before anybody builds them.

The movement and FLOW rules are an exact port of the game's GDScript, and the lab reads the game's own `.tres` files. Cards, rivals, championships and the network do not exist in the game yet, so the lab models them from the design pack. [docs/ASSUMPTIONS.md](docs/ASSUMPTIONS.md) says what is exact, what is a model and what is a guess about people. Read it before quoting a number.

## Results

| File | What it holds |
|---|---|
| `reports/dashboard.html` | Every chart, with a 2D replay of single races. Open it in a browser. |
| `reports/BALANCE.md` | Skill, comebacks, match formats, ways to cheat |
| `reports/POWER_UPS.md` | What each card is worth, and the new settings |
| `reports/TRACKS.md` | Sections, the Metro Madness shortcut, rules for future tracks |
| `reports/ONLINE.md` | Latency, dropouts, advice for Godot and Steam |
| `reports/AI_AND_COMPANION.md` | How to build the rivals, difficulty, the companion idea |
| `reports/PLAYTEST_PLAN.md` | What only people can answer, and how to ask them |
| `reports/BACKLOG.md` | What to build, in order |
| `reports/HQ_AND_WORKSHOP.md` | Text to paste into Broken Robot HQ and the Workshop |
| `export/current.json`, `export/recommended.json` | Today's design and the proposal, in the game's own property names |

## Running it

Needs Python 3 with numpy and a C++17 compiler. The engine compiles itself on first use. Run from this folder.

| Command | What it does |
|---|---|
| `python3 tests/run_all.py` | Self-tests. Exit code 1 on failure. |
| `python3 -m lab.parity` | Replays the 46 recorded Godot runs and compares every result |
| `python3 -m lab.experiments E07 --scale 0.3` | One experiment, at 30% of its full size |
| `python3 -m lab.full 0.5` | Everything from nothing, in about 20 minutes |
| `python3 -m lab.cycle 4` | The loop that proposes, tests and keeps or drops changes by itself, for 4 minutes |
| `python3 -m lab.evolve 1.5` | Evolves better decisions for the AI players |
| `python3 -m lab.regress save`, later `check` | Lists every measure that moved since the saved reference. Exit code 1 if any did. |
| `python3 -m lab.export`, `python3 -m lab.dashboard` | Rebuilds the JSON exports and the dashboard |

## Changing something

- **A game number:** change the game's `.tres` file, or pass it in `tun` for one experiment. Names that start with `x_` belong to the lab and have no counterpart in the game yet; they are listed at the end of `engine/tunables.hpp`.
- **A kind of player:** `configs/archetypes.json`.
- **A card:** `configs/cards.json` for rarity and stack, `engine/sim.hpp` for what it does.
- **Match rules:** `rules_text()` in `lab/engine.py`: target, points, draft offers, odds, card pool.
- **A track:** `random_track()` and `build()` in `lab/tracks.py`, or any `.tres` course of the game.
- **A new question:** a function with `@experiment` in `lab/experiments_more.py`. It runs twice, on seeds and tracks used for tuning and on ones that never are.

After any change to the engine, run the self-tests and the parity check first. When the game's own movement code changes, parity fails until the port follows it.

## Using it from Godot

`export/godot/lab_config.gd` reads the exported JSON. **It has never been run in Godot**, because Godot was not available where the lab was built. Nothing in the game loads it yet.

The link between the two is already tested in the other direction: the game records runs as evidence, and `lab.parity` checks the lab against them. To extend it, record a race with slipstream, a major crash, a fall and a moving train. Those four have no usable recording today.
