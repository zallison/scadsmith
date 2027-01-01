# Changelog

All notable changes to this project are documented in this file. The project
has no releases yet, so everything lands under `Unreleased`. Each entry maps
to a commit; project folders are independent (see `AGENTS.md`).

## [Unreleased]

### Added

- **`elephant/`** — new project: `cartoony_elephant.scad`, a chubby cartoon
  elephant figurine built entirely from spheres and capsule hulls so the
  export is one watertight solid: big head, big flat ears (`ear_flare` /
  `ear_tilt`), a trunk that hangs and curls forward (`trunk_curl`), stubby
  legs with flat soles and toe nails, optional tusks and a tufted tail.
  Prints standing on four feet cut flat at Z = 0; brim plus supports under
  the belly. `cartoony_elephant.stl` rendered from the defaults (binary,
  verified closed manifold).
- **`README.md`** — top-level README: project tour, usage (GUI, `-D`
  overrides, Makefile), conventions and license.
- **`LICENSE`** — GNU General Public License v3.0.
- **Per-folder `README.md` files** — one for each project subdirectory
  (`bricks/`, `elephant/`, `lib/`, `nameplate/`, `simple/`,
  `snowflake_words/`, `snowflakes/`, `snowman/`, `vent/`): files, knobs and
  print notes; `lamps/` and `xbox-stand/` already carry their own.
- **`simple/simple_box.scad`** — new model: a plain rectangular box with a
  slip-over lid. Hollow shell body (`BOX_W` × `BOX_L` × `HEIGHT`, `WALL`,
  `FLOOR`); the lid is a plate whose skirt ring drops over the body's
  outside (`LID_RIM` overhang per side, `LID_FIT` per-side clearance,
  `LID_SKIRT` overlap depth); `PRINT_PART` = `"body"` / `"lid"` / `"both"`.
  Prints support-free: body upright, lid plate-down with the skirt standing
  up and flipped over the body in use; tune `LID_FIT` if tight or loose.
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
- **`bricks/` renders** — `lego_brick.png` / `.stl` (default rect brick)
  plus the `plate`, `poly` and `circle` footprint variants, each STL with a
  paired PNG preview.
- **`lamps/stl/` snowman lamp renders** — `snowman_lamp_body`,
  `snowman_lamp_base` and `snowman_lamp_print` STL+PNG (the `body` / `base` /
  `print` selectors of `snowman_lamp.scad`).
- **`snowman/` renders** — `snowman_body`, `snowman_base` and `snowman_print`
  STL+PNG from the earlier three-part lamp.
- **`nameplate/` renders** — `nameplate_starfont` (default message "Emi")
  and `nameplate_starfont_leia` ("Leia"), STL+PNG each.
- **`snowflakes/` renders** — `seeded_snowflake` (default plate bed of 9
  flakes, `seed = 42`) and `seeded_snowflake_single`, STL+PNG each.
- **`simple/` box renders** — `simple_box_body` and `simple_box_lid` STL+PNG.
- **`vent/` renders** — `ceiling_vent` (default left/down/right layout) and
  `ceiling_vent_4down` (all slots `down`), STL+PNG each.
- **`elephant/` renders** — `cartoony_elephant.png` (front-3/4) and
  `cartoony_elephant_side.png`, preview renders of the default model.
- **`simple/` — eight new print-friendly jobs**: `simple_tray.scad` (shallow
  rounded-corner tray), `simple_bowl.scad` (tapered round bowl),
  `simple_stacking_bin.scad` (stacking bin: a flush lip ring on the top rim
  registers in a rabbet milled entirely within the floor of the bin above;
  asserts keep the rabbet inside the floor and wall so the bin stays one
  solid), `simple_planter.scad` (tapered pot with drainage hole plus optional
  saucer; `PRINT_PART` = `"pot"` / `"saucer"` / `"both"`), `simple_cup.scad`
  (tumbler with optional side handle), `simple_pen_cup.scad` (pen cup with
  optional cross dividers), `simple_wall_hook.scad` (back plate plus a
  quarter-arc hook that curves up when the plate stands against the wall;
  screw holes via `SCREW_R`) and `simple_cable_clip.scad` (snap-on C-clip;
  the mouth slot runs from the centre outward so its edges never touch the
  inner circle tangentially). All verified watertight single components
  sitting on Z = 0 (the planter's `"both"` export is the intended two
  pieces); a printability audit (45-degree overhang rule plus a vertical-ray
  support test) found them support-free except the cup handle and the hook's
  crook underside, which need a little support — documented per file.
- **`simple/simple_jar.scad`** — new model: a plain cylindrical jar with a
  slip-over lid (smooth wall, no pattern, no holes) — the minimal counterpart
  to the decorative `scadsmith_simple_jar.scad`. Lid knobs `LID_T` (plate
  thickness), `LID_SKIRT` (depth over the body), `LID_FIT` (per-side
  clearance) and `LID_OVERHANG`; `PRINT_PART` = `"body"` / `"lid"` /
  `"both"`. Prints support-free: body upright, lid plate-down with the skirt
  standing up and flipped over the body in use.

### Changed

- **`elephant/cartoony_elephant.scad`** — refined toward a more natural,
  less "stick figure" look: the body is now a hull of chest/belly/rump/hip
  spheres (belly bulges low) instead of a plain ellipsoid, a neck hull blends
  the head into the body (no sphere-on-sphere crease), and the legs grow out
  of hip spheres that are part of the body hull — the leg hull is tangent to
  the hip sphere, so the thigh-to-body transition is one smooth surface with
  no visible step. Feet now cut to real flat soles (~9.8 mm across) via a new
  `foot_sink` knob — previously they touched Z = 0 at a single point; the toe
  nails now reach Z = 0 and are cut flat with the feet so every toe sits on
  the bed instead of hanging as an overhang. The head is now an egg (cranium
  hulled with a muzzle mass) instead of a plain sphere, the eyes are shallow
  oval domes set into it rather than protruding balls, and the ears sit on
  the head's forward-upper sides, ahead of the chest's bulk, so they hang as
  free flaps framing the face instead of merging into the body, and each
  ear's outer face is scooped slightly concave (new `ear_concave` knob,
  0 = flat) so they read like real ears. STL re-rendered from the defaults
  (binary, verified closed manifold; ~61 × 87 × 62 mm); the elephant README
  and AGENTS entry updated to match.
- **`AGENTS.md`** — documents the new `simple/simple_box.scad` model: shell
  and slip-over-lid knobs, print orientation; the `simple/` section now
  covers both the jar and the box.
- **`AGENTS.md`** — documents the new `elephant/` project: file path, the
  ear/trunk/extra knobs and print notes.
- **`AGENTS.md`** — documents the new `bricks/` project: file path, stud/
  height model, footprint shapes and the edge-aware stud filter, `stud_top`
  options, side-feature knobs and their auto-sizing, and print/tuning notes.
- **`snowflake_words/snowflake_words.scad`** — default `word` changed from
  `"Holidays"` to `"SARAH"`; `seed` and all other knobs unchanged. Side
  effect: a bare `make` (no `text=`) now renders SARAH into
  `snowflake_words.stl`; pass `text=` (or `-D word=`) to choose the word.
- **`bricks/`** — recorded a verified printer-fit data point in the `.scad`
  header, README and AGENTS entry: an X-Y contour compensation of +0.2 mm and
  an X-Y hole compensation of -0.1 mm (slicer precision settings, e.g. Bambu
  Studio) gave a good fit with real LEGO on the tested printer; printer-
  specific, so re-measure on your own printer.
- **`simple/README.md` and `AGENTS.md`** — the README was rewritten to
  document all eleven `simple/` jobs (knobs and print notes per file, and
  which ones need a little support); the AGENTS `simple/` section now lists
  the eight new jobs and the plain jar (count updated to eleven).