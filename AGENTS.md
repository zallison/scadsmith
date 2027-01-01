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

### `simple/` — Simple print-friendly jobs

Eleven self-contained jobs in `simple/` (full knob list in `simple/README.md`);
almost all print without supports as modelled.

- **Files:** `scadsmith_simple_jar.scad` (decorative circular jar with lid,
  diamond wall, optional holes) and `simple_box.scad` (rectangular box with
  slip-over lid) both take `PRINT_PART` = `"body"` / `"lid"` / `"both"`.
- `simple_jar.scad` — plain cylindrical jar with a slip-over lid: smooth
  wall, no pattern (`LID_T`, `LID_SKIRT`, `LID_FIT`, `LID_OVERHANG`); the
  minimal counterpart to the decorative jar above.
- `simple_tray.scad` — shallow rounded-corner tray (`TRAY_W/L/H`, `WALL`,
  `FLOOR`, `CORNER_R`).
- `simple_bowl.scad` — round bowl with an outward taper (`BOWL_TOP_R`,
  `BOWL_H`, `TAPER`, 0 = straight wall).
- `simple_stacking_bin.scad` — stacking bin: a flush raised lip ring on the
  top rim (`STACK_LIP` radial width, `STACK_H` proud) registers in a rabbet
  milled entirely within the floor of the bin above. Asserts keep the rabbet
  inside the floor and inside the wall, so the wall-to-floor joint is never
  cut and the bin stays one solid; tune `STACK_FIT`.
- `simple_planter.scad` — tapered pot with drainage hole plus optional
  saucer; `PRINT_PART` = `"pot"` / `"saucer"` / `"both"`.
- `simple_cup.scad` — straight-walled tumbler with an optional side handle
  (`HANDLE`, `HANDLE_R`, `HANDLE_TUBE`); the loop's underside needs a
  little support.
- `simple_pen_cup.scad` — pen cup with an optional cross of internal
  dividers (`DIVIDERS`, `DIVIDER_H`, `DIVIDER_T`).
- `simple_wall_hook.scad` — back plate plus a quarter-arc hook that curves up
  when the plate stands against the wall; prints plate-down, but the crook's
  underside needs a little support (`SCREW_R` = screw-hole radius, 0 = none).
- `simple_cable_clip.scad` — snap-on C-clip (`CABLE_D`, `CLIP_W`, `CLIP_T`,
  `CLIP_GAP`); the mouth slot runs from the centre outward so its edges never
  touch the inner circle tangentially; print in PETG/TPU so it flexes.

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
- **Makefile:** `make -C snowflake_words text="Holidays" arms="random"`
  renders `Holidays.stl`; `make png text=...` for a preview, `make clean`
  removes outputs. Knobs mirror the .scad settings (`text` maps to `word`);
  unpassed knobs keep file defaults.
- Spells any word as clusters of snowflakes: each ON pixel of an embedded
  5x7 font becomes one seeded dendritic flake — the generator core is
  duplicated from `snowflakes/seeded_snowflake.scad` (repo rule: no
  cross-project includes), scaled and radially clamped to the letter cell
  so letters stay legible. Every flake is a different design: seeded arm
  count, side-branch count/angles/lengths, probabilistic sub-branches and a
  whole-flake spin; the same word + seed reproduces the identical word.
- Link bars join every ON pixel to its ON 8-neighbours centre-to-centre
  (knob `link_width`, 0 = `min_width`), so each letter prints as exactly one
  connected piece for any seed; the render echo's `isolated=` count flags
  pixels that could never be linked.
- **Settings:** `word` (A–Z, 0–9, spaces; case-insensitive), `seed`,
  `arms` (fixed count >= 3, default 6, or the word `"random"` for a seeded
  4..12 draw per flake), `branch_min`/`branch_max`, `branch_angle`,
  `branch_len`, `length_taper`, `sub_prob`, `max_depth`, `flake_fill`,
  `min_width`, `link_width`, `cell`, `char_gap`, `thickness`, `centered`.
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
- **Settings:** `seed` (fixed number or `"random"` for a fresh random seed
  each render, echoed for pinning), `n_arms` (fixed count >= 3, default 6,
  or the word `"random"` for a seeded 4..12 draw per flake), `mirror_sides`,
  `hang_style` (`"loop"` | `"hole"`), `plate_count`, `thickness`,
  `min_width`.
- Prints flat on the bed, no supports; brim advised for large diameters.
  Echoes the chosen arm count (and per-flake counts in plate mode) at render.

### `bricks/` — LEGO-compatible brick

- **File:** `bricks/lego_brick.scad`
- Parametric LEGO-compatible brick: footprint chosen in whole studs
  (`studs_w` × `studs_l`), and `height` in whole-brick multiples — 0 = flat
  plate (3.2 mm), 1 = one standard brick (9.6 mm, the default), 2 = two
  bricks (19.2 mm). One stud per cell on an 8.0 mm pitch grid, with a matching
  recess under every stud, so any two bricks couple together the way real
  LEGO does.
- **Footprint shape:** `shape` = `"rect"` (the usual rectangular stud grid),
  `"poly"` (a regular `poly_sides`-gon, point along the long axis, centred,
  sized to fit inside the stud footprint — bounded by the shorter side, so the
  long axis can have empty ends), or `"circle"` (a centred circle of radius half
  the shorter side, so it fits inside the stud footprint). For `"poly"`/`"circle"`
  only the studs whose whole circle lies `edge_gap` (default 0.5 mm) inside the
  footprint edge are kept; the rest and their underside recesses are dropped, so
  stacking still couples. A narrow brick can end up with zero kept studs — the
  render echoes the kept count and warns when it is 0 (lower `edge_gap`, raise
  `poly_sides`, or use a bigger brick).
- **Top face:** `stud_top` takes the same `"off"` / `"out"` / `"in"` options as
  the side faces: `"out"` (default) stands one stud up per kept cell, `"in"`
  cuts one recessed socket into the top face per kept cell, `"off"` leaves a
  flat top. The top sockets reuse the underside-recess diameter and depth, so
  on a body shorter than twice the recess depth (a plate) they break through
  into the recesses — the render echoes a note when that happens.
- **Optional side features:** `stud_front` / `stud_back` / `stud_left` /
  `stud_right` each take `"off"` / `"out"` (a row of horizontal studs
  protruding from that face) / `"in"` (a row of recessed sockets cut into
  that face), one per stud cell. They attach to the rectangular footprint's
  axis-aligned faces, so they apply to `shape = "rect"` only and are ignored
  (with a note) on `"poly"`/`"circle"`. `side_stud_dia = 0` auto-sizes to the
  LEGO stud dia clamped to the face height — a 1-plate (3.2 mm) gets 3.2 mm
  features, a brick gets the full 4.8 mm — so they never hang past the top or
  bottom; set it explicitly to override.
- Prints bottom-face-down, no supports; the underside recesses are short
  (~5 mm) bridges. Tune `fit` (per-side clearance) if bricks bind or sit
  loose. Echoes body size, polygon/circle size, kept-stud count, and side-stud
  settings at render.
- Verified printer-fit data point: an X-Y contour compensation of +0.2 mm and
  an X-Y hole compensation of -0.1 mm (slicer precision settings, e.g. Bambu
  Studio) gave a good fit with real LEGO on the tested printer; printer-
  specific, so re-measure on your own printer.

### `elephant/` — Cartoony elephant figurine

- **File:** `elephant/cartoony_elephant.scad`
- Chubby cartoon elephant built entirely from spheres and capsule hulls, so
  the export is one watertight solid: an organic body (hull of chest/belly/
  rump/hip spheres, belly bulging low), an egg-shaped head (cranium hulled
  with a muzzle mass) blended in by a neck hull, big slightly concave ears
  on the head's forward-upper sides (ahead of the chest's bulk, hanging as
  free flaps),
  shallow oval eyes, a trunk that hangs down and curls forward
  (quadratic Bezier chain of hull'd spheres), legs that grow out of the
  body's hip spheres (tangent hulls, so the thigh-to-body blend is one smooth
  surface) down to flat soles and toe nails, plus optional tusks and a
  tufted tail.
- **Settings:** `body_r` / `head_r` / `leg_r` and the body scale factors;
  `foot_sink` (how flat/wide the soles are); `ear_*` (`ear_flare` /
  `ear_tilt` swing and lean the ears, `ear_concave` dishes the outer face,
  0 = flat); `trunk_base_r` / `trunk_tip_r` /
  `trunk_curl` (0 hangs straight down, 1 curls the tip forward);
  `with_tusks` / `with_toenails` / `with_tail` toggles.
- Prints standing on four flat feet cut at Z = 0 (soles ~9.8 mm across at
  the defaults); the toe nails reach Z = 0 and are cut flat too, so every
  toe sits on the bed: brim on the feet, supports under the belly. The render
  echoes the approximate overall size and sole width.