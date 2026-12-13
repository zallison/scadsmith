# scadsmith

A collection of parametric OpenSCAD models for 3D printing. Each subfolder is an
**independent project**: a single self-contained `.scad` file with no shared
libraries, no `use`/`include` between folders, and no dependency on any other
project.

## Conventions

- Units: millimeters. Z axis is up (OpenSCAD standard).
- Each project is one self-contained `.scad` file. All user-editable settings
  live at the top of the file.
- No cross-project imports or shared modules. If two projects need the same
  code, duplicate it rather than extracting a shared library.
- Print orientation, assembly steps, and tuning notes are in each file's header
  comment; read them before changing geometry.
- A change to one project must never require touching another.

## Projects

### `lamps/` — Snowman LED lamp

- **File:** `lamps/snowman_lamp.scad`
- Lamp shade and puck cup for the Bambu Lab LED Lamp Kit 001 puck: shelled
  snowman body with pin-hole light pattern and recessed glow spots, plus a
  base cup the puck drops into (pocket opens upward, no bridging).
- **Selector:** `part` — `"assembly"`, `"body"`, `"base"`, `"print"` (both
  parts on one bed), `"preview_with_puck"`, `"section"`.
- Prints upright, no supports; use a brim on the body. White/natural PLA
  glows best; lower `wall`/`glow_wall` toward 1.2 for more light transmission.

### `simple/` — Circular jar with lid

- **File:** `simple/scadsmith_simple_jar.scad`
- Parametric circular container with lid: diamond-pattern wall, optional side
  hole, optional hole in the lid.
- **Selector:** `PRINT_PART` — `"body"`, `"lid"`, or `"both"`.
- Size via `RADIUS`, `HEIGHT`, `WALL`, `FLOOR`; pattern via `ROWS`,
  `COLS_PER_ROW`, `ELEMENT_SIZE`; holes via `LID_HOLE_*` / `SIDE_HOLE_*`.

### `vent/` — Ceiling vent cover plate

- **File:** `vent/ceiling_vent.scad`
- Parametric ceiling vent cover: perimeter frame with slot dividers and a seat
  rib, snap-in louver blades with detents, and optional blank panels for
  closed slots (engravable, fused or drop-in).
- **Selector:** `view` — `"assembly"` or `"print_plate"`. Slot layout is set
  by `n_parts` and per-slot settings; each slot is independently settable
  (left / right / down / closed).
- `Z = 0` is the room-side face; the plate grows in +Z toward the ceiling.
  Mounts flush in a cutout of `(BW + cutout_clear) x (BD + cutout_clear)` mm;
  the room-side brim (when `brim_on`) is screwed down around the cutout.
  The file echoes cutout size, screw-hole layout, and piece counts at render.

### `snowflake_words/` — Words spelled with procedural snowflakes

- **File:** `snowflake_words/snowflake_words.scad`
- Spells any word as clusters of six-armed snowflakes: each ON pixel of an
  embedded 5x7 font becomes one seeded snowflake, so the same word always
  grows the same arrangement.
- **Settings:** `word` (A–Z, 0–9, spaces; case-insensitive), `seed`, `arms`,
  `branches`, `flake_fill`, `jitter`, `cell`, `char_gap`, `thickness`,
  `centered`.
- Prints flat as extruded relief, no supports; brim advised. Echoes flake
  count and size; unknown characters are skipped with a warning. Uses
  `rands()` for seeding (needs OpenSCAD 2021.01 or newer).

### `snowflakes/` — Seeded snowflake ornaments

- **File:** `snowflakes/seeded_snowflake.scad`
- Grows unique, flat, FDM-printable snowflake ornaments: a hex hub, tapered
  spines and seeded side branches with optional sub-branches, so every seed
  gives a different flake while the same seed always reproduces the identical
  one (pure `rands()`, no libraries, no time).
- **Selector:** `part` — `"single"` (one flake) or `"plate"` (a bed of
  `plate_count` unique flakes, seeds `seed`..`seed+plate_count-1`).
- **Settings:** `seed`, `n_arms` (fixed count >= 3, default 6, or the word
  `"random"` for a seeded 4..12 draw per flake), `mirror_sides`,
  `hang_style` (`"loop"` | `"hole"`), `plate_count`, `thickness`,
  `min_width`.
- Prints flat on the bed, no supports; brim advised for large diameters.
  Echoes the chosen arm count (and per-flake counts in plate mode) at render.