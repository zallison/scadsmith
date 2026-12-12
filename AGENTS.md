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