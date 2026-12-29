# Changelog

All notable changes to this project are documented in this file. The project
has no releases yet, so everything lands under `Unreleased`. Each entry maps
to a commit; project folders are independent (see `AGENTS.md`).

## [Unreleased]

### Added

- **`bricks/`** — new project: `lego_brick.scad`, a parametric
  LEGO-compatible brick. Footprint is chosen in whole studs
  (`studs_w` × `studs_l`) and height in whole-brick multiples (0 = flat
  plate, 3.2 mm; 1 = one brick, 9.6 mm; 2 = two bricks, 19.2 mm). One stud
  per cell on an 8.0 mm pitch grid with a matching underside recess, so any
  two bricks couple the way real LEGO does. Footprint shapes: `rect`, `poly`
  (regular `poly_sides`-gon) and `circle`, with an edge-aware stud filter
  (`edge_gap`) that drops studs and their recesses near the rim so stacking
  still couples; the render echoes the kept count and warns when it is 0.
  Top face `stud_top` = `off` / `out` / `in` (sockets reuse the recess
  diameter/depth and break through on a plate, with an echoed note).
  Optional side stud/socket rows on the four rectangular faces
  (`stud_front` / `stud_back` / `stud_left` / `stud_right`);
  `side_stud_dia = 0` auto-sizes to the LEGO stud dia clamped to the face
  height so features never hang past the top or bottom. Prints
  bottom-face-down, no supports; the underside recesses are short (~5 mm)
  bridges. Tune `fit` (per-side clearance) if bricks bind or sit loose.
- **`CHANGELOG.md`** — this file.
- **`snowflake_words/sarah_snowflake_words.stl`** — STL rendered from the
  current defaults (`word = "SARAH"`, `seed = 42`), alongside the existing
  `Holidays.stl` and `snowflake_words.stl` renders.

### Changed

- **`AGENTS.md`** — documents the new `bricks/` project: file path, stud/
  height model, footprint shapes and the edge-aware stud filter, `stud_top`
  options, side-feature knobs and their auto-sizing, and print/tuning notes.
- **`snowflake_words/snowflake_words.scad`** — default `word` changed from
  `"Holidays"` to `"SARAH"`; `seed` and all other knobs unchanged. Side
  effect: a bare `make` (no `text=`) now renders SARAH into
  `snowflake_words.stl`; pass `text=` (or `-D word=`) to choose the word.