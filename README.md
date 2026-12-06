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

## Development

Desk Stories is an **AI-assisted project developed with [Claude](https://www.anthropic.com/claude)** (Anthropic).

I lead the creative side of the project: the game concept, story and characters, level and mechanic design, and the overall creative direction. Most of the code and the placeholder assets were written by Claude under my direction; I define what gets built, review and playtest every version, and decide what changes.

— **Gizem Ulusoy**, creative director

## Roadmap

- [ ] A new, longer story in development
- [ ] Hand-drawn art direction to replace the placeholder pixel art
- [ ] Relaxed mode: organize freely without puzzles or scoring
- [ ] Prototype of three story desks and playtesting

---

The source code of this project is private and available on request.
