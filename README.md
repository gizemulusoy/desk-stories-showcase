# Desk Stories

> Tidy up other people's desks, and discover the stories hidden in their things.

**Desk Stories** is a cozy puzzle game about organizing desks, light point-and-click discovery and environmental storytelling, built with **Godot 4** and **GDScript**. You drag and sort objects, open drawers and notebooks, and decide what to keep, archive or throw away. Letters, photos and keys you find connect the desks to one another.

![Gameplay](media/gameplay.gif)

> **Status:** Early prototype, in active development. *Desk Stories* is a working title. All art and music in this prototype are placeholders generated with code; the final game will use a new, hand-drawn art direction and a new story.

## Features

- **Drag-and-drop organizing on a 3/4 desk:** objects snap into logical places and actually sit *inside* containers (pens in the pen cup, candles on the candle plate, magazines in the basket).
- **Playable drawers:** close-up drawer views with organizer cells, stuck and locked drawers, and secret compartments. Objects can be moved between the desk and drawers.
- **Decisions that matter:** keep, archive or trash. Each choice affects the score, and archived items can be brought back on later desks.
- **Small mechanics per desk:** rubbing stains away with a napkin, developing film in a darkroom, a hole punch and stapler, a password-protected old computer, a torn drawing puzzle, a piggy bank you shake open.
- **My Desk:** a personal hub where archived objects are combined to uncover secrets.
- **Progression:** 1–5 star scoring, badges (some hidden), a stamp collection and a chapter map.
- **Two languages:** English by default, Turkish selectable in the settings.

## Screenshots

| Desk | Drawer close-up |
|---|---|
| ![Level 1](media/level1.png) | ![Drawer](media/drawer.png) |

| Darkroom | Old office |
|---|---|
| ![Level 4](media/level4.png) | ![Level 5](media/level5.png) |

| Password-protected computer | Children's desk |
|---|---|
| ![Computer](media/computer.png) | ![Level 6](media/level6.png) |

| Secret uncovered in My Desk | Chapter map |
|---|---|
| ![Secret](media/secret.png) | ![Map](media/map.png) |

## Technical overview

- **Engine:** Godot 4.7, GDScript, GL Compatibility renderer. About 5,000 lines of GDScript.
- **Data-driven levels:** each desk is a plain data file describing zones, objects, drawers, hidden items and discoveries. The engine reads properties such as `zones`, `accepts`, `process`, `unlocks` or `stain`, so new mechanics are added once and reused across desks.
- **Interaction system:** custom drag-and-drop with magnet snapping, logical drop zones, container seating, layered "front" sprites so objects appear inside containers, and hints after repeated wrong drops.
- **State and saving:** an autoloaded game state handles progress, badges, the cross-level archive, collections, secrets and settings, saved as JSON.
- **Localization pipeline:** Python tools extract every in-game string, check for missing translations and build the translation file the game loads at runtime.
- **Procedural placeholder content:** Python scripts generate 600+ sprites (Pillow) and a lo-fi music loop (NumPy), and sound effects are synthesized at runtime. Every asset is loaded by name, so final art can replace placeholders without code changes.
- **Testing:** scripted playthroughs run every level end to end and capture screenshots automatically.
- **Builds:** Windows and macOS (universal) exports.

## How to play

| Action | Control |
|---|---|
| Move an item | Drag and drop |
| Open a notebook or box, inspect an item | Click |
| Open a drawer (click a few times if it is stuck) | Click a drawer on the front of the desk |
| Put an item in a drawer | Drag it onto a closed drawer |
| Take an item out of a drawer | Drag it onto **Move to desk** in the drawer view |
| Leave the drawer view | **Close drawer**, click outside, or Esc |
| Clean | Rub a napkin or rag back and forth over a stain or a dirty brush |
| Process | Drop an item on a station (developing tray, lightbox, hole punch, stapler, stamp) |
| Attach / combine | Drop one item on another (film → camera, piece → frame, key → lock) |
| Trash / archive | Drag onto **Trash** / **Archive** on the right |
| Undo | Click Trash or Archive, then restore the item or take it out |
| Finish the level | The **Finish** button appears bottom right once 75% of the items are handled |

## Running the project

1. Download [Godot 4.7](https://godotengine.org/) (standard version, .NET is not needed).
2. In Godot, choose **Import** and select `project.godot` in this folder.
3. Press **F5** to run (the game starts at the main menu).

From the command line:

```bash
godot --path .
```

## Project structure

```
desk_stories/
├── project.godot
├── scenes/            menu.tscn (main scene), level.tscn, my_desk.tscn
├── scripts/
│   ├── game_state.gd  progress, badges, archive, collections, My Desk, secrets, settings, saving (autoload)
│   ├── sfx.gd         sound effects, music and audio buses (autoload)
│   ├── level.gd       level scene: drag-and-drop, drawers, cleaning, stations, scoring, effects
│   ├── my_desk.gd     My Desk: combining archived items to uncover secrets
│   ├── desk_object.gd a single object on the desk
│   ├── ui.gd          panels, badge celebrations, chapter map, settings, computer screen
│   ├── menu.gd        main menu
│   ├── fx.gd          pixel particle effects
│   └── levels/        level_01.gd … level_06.gd (level data)
├── assets/
│   ├── sprites/       pixel-art PNGs (1x; scaled 3x in game)
│   ├── audio/         music loop
│   └── i18n/          translation files
├── tools/             sprite, music and translation tools (Python)
└── media/             README images
```

### Adding a level

Copy `scripts/levels/level_01.gd` as a starting point and add the new file to the `LEVELS` list in `game_state.gd`. A level file defines its title and intro text, the room sprite (`ROOM`), zones (`zones`), decor, objects (`objects`), items revealed when something is opened (`hidden`) and its list of discoveries.

The main properties available in object definitions:

| Property | Purpose |
|---|---|
| `zones`, `scores` | Logical zones; per-action score for decision items |
| `drawer`, `organizer`, `cells`, `items`, `stuck`, `locked`, `secret` | Drawers and their contents |
| `dirty`, `sprite_dirty` / `cleaner`, `sprite_used` / `stain` | Dirty item / napkin / stain on the desk |
| `process`, `processed`, `process_outputs` + `station` on a zone | Processing at a station (can be chained) |
| `accepts`, `need`, `sprite_steps`, `complete`, `complete_outputs` | Attaching items / assembling pieces |
| `shakes`, `shake_outputs` | Item shaken by clicking (piggy bank) |
| `toy` | Moves when clicked |
| `computer`, `password`, `files` | Password-protected computer |
| `unlocks` | Key: which lock it opens |

The secrets of My Desk are defined in the `RECIPES` list in `game_state.gd`.

### Languages and translations

Text is written in **English** in the code (the source language) and translated at runtime. Turkish translations live in `tools/translations_tr.py`, and the game loads them from `assets/i18n/tr.json`. After adding or changing text:

```bash
python tools/extract_strings.py   # collects the in-game text
# add the missing Turkish translations to tools/translations_tr.py
python tools/build_i18n.py        # writes tr.json and lists missing translations
```

To add another language, add its code to `GameState.LANGUAGES` and produce `assets/i18n/<code>.json` the same way. The export presets already include `assets/i18n/*.json`.

### Replacing art and music

The game loads sprites **by name**. Putting an artist's PNG into `assets/sprites/` under the same name is enough; no code changes are needed. To regenerate the placeholders:

```bash
python tools/make_sprites.py
python tools/make_music.py
```

## My role

**Gizem Ulusoy** — game designer and project lead

Desk Stories is an **AI-assisted project developed with [Claude](https://www.anthropic.com/claude)** (Anthropic). I led the whole development process end to end, working with Claude as my implementation partner:

- **Game design:** the concept, core loop and mechanics (organizing, drawers, keep / archive / trash decisions, cleaning, stations, My Desk secrets), scoring and progression, badges and collections.
- **Story and level design:** the characters, the story across the desks, and what each desk contains and teaches the player.
- **Creative and art direction:** the 3/4 desk angle, color palette, UI style, effects and the overall tone of the game.
- **Product and project management:** setting priorities and scope, breaking the work into versions, and deciding what to build next and what to cut.
- **Playtesting and iteration:** playing every version, finding what felt wrong (items not sitting in containers, cleaning that made no sense, drawers that didn't match the desk) and turning it into concrete changes.
- **Release management:** versioning and tagging releases, localization (English with a Turkish option), and Windows and macOS builds for playtesters.

Claude wrote most of the code, tools and placeholder assets based on my designs and feedback. I reviewed and tested every change, and every design decision in the game is mine.

## Roadmap

- [ ] A new, longer story in development
- [ ] Hand-drawn art direction to replace the placeholder pixel art
- [ ] Relaxed mode: organize freely without puzzles or scoring
- [ ] Prototype of three story desks and playtesting

## Versions

| Version | Notes |
|---|---|
| `v0.6.0` | English is the source language in code, comments and tools; Turkish is a translation |
| `v0.5.2` | Themed drawers per desk, mugs only on Deniz's desk, mug cleaning and the effects setting removed |
| `v0.5.1` | Handling 75% of the items is enough to finish a level; the counter turns gold at the threshold |
| `v0.5.0` | English as the default language, Turkish as an option (settings and main menu) |
| `v0.4.0` | 6 levels, My Desk and secrets, taking items out of the archive, drawer ↔ desk transfer, napkin cleaning, stations, items seated in containers |
| `v0.3.0` | 3/4 desk angle, playable drawers, ~50 items per level, new effects, colorful palette and UI |
| `v0.2.0` | 3 levels, code-generated pixel art, menu / settings / music, top-down view |

---

Copyright © 2026 Gizem Ulusoy. All rights reserved. The source code is published for portfolio purposes only; no license is granted to use, copy, modify or distribute it.
