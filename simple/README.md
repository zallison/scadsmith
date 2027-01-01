# Simple print-friendly jobs

Simple, parametric models for everyday prints. Each file is self-contained
with all settings at the top; units are mm and Z is up. Most of these print
without supports; the cup handle and the wall hook's crook need a little
support (noted per file) — brim where noted. Tune the fit clearances
(`LID_FIT`, `STACK_FIT`, `CLIP_GAP`, `SAUCER_FIT`) for your printer.

## `scadsmith_simple_jar.scad` — circular jar

Parametric circular container with a diamond-pattern wall, optional side
hole and optional lid hole. A rendered STL (`scadsmith_simple_jar.stl`) sits
alongside.

Knobs: `RADIUS`, `HEIGHT`, `WALL`, `FLOOR`, `LID_H`, `RIM` (lid rim overlap
beyond the body); pattern via `ROWS`, `COLS_PER_ROW`, `ELEMENT_SIZE`,
`ELEMENT_DEPTH`; bands via `BAND_H`, `BAND_DEPTH`, `PATTERN_Z0`; holes via
`LID_HOLE_R` / `LID_HOLE_X` / `LID_HOLE_Y` and `SIDE_HOLE_R` /
`SIDE_HOLE_Z` / `SIDE_HOLE_ANGLE` (radius 0 = no hole; the side-hole angle
runs around Z, 0 = +X, 90 = +Y, 180 = −X, 270 = −Y).

## `simple_jar.scad` — plain jar

The minimal jar: a smooth cylinder with a plain slip-over lid — no pattern,
no holes, no bands. `RADIUS`, `HEIGHT`, `WALL`, `FLOOR`; lid via `LID_T`
(plate thickness), `LID_SKIRT` (how deep it drops over the body), `LID_FIT`
(per-side clearance), `LID_OVERHANG` (how far the plate reaches past the
body radius). **Selector:** `PRINT_PART` = `"body"`, `"lid"` or `"both"`.
Body prints upright; the lid prints plate-down with the skirt standing up
and flips over the body in use — no supports either way. This is the plain
counterpart to the decorative `scadsmith_simple_jar.scad` above, which keeps
the diamond wall, bands and optional holes.

## `simple_box.scad` — rectangular box

Plain rectangular box with a slip-over lid: hollow shell body (`BOX_W` ×
`BOX_L` × `HEIGHT`, `WALL`, `FLOOR`); the lid is a plate whose skirt ring
drops over the body's outside (`LID_RIM` overhang per side, `LID_FIT`
per-side clearance, `LID_SKIRT` overlap depth).

## `simple_tray.scad` — shallow tray

Flat-bottomed rounded-corner tray for small items. `TRAY_W`, `TRAY_L`,
`TRAY_H`, `WALL`, `FLOOR`, `CORNER_R` (0 = square corners). Prints as
modelled, open side up, no supports; a brim helps if tall/thin.

## `simple_bowl.scad` — round bowl

Tapered round bowl (wider at the top). `BOWL_TOP_R`, `BOWL_H`, `WALL`,
`FLOOR`, `TAPER` (how much narrower the bottom is; 0 = straight wall). The
shallow outward slope needs no supports; prints as modelled.

## `simple_stacking_bin.scad` — stacking bin

Open rectangular bin whose top-rim lip stacks: a flush raised lip ring
(`STACK_LIP` radial width, `STACK_H` proud of the rim) registers in a rabbet
milled entirely within the floor of the bin above. `BIN_W`, `BIN_L`, `BIN_H`,
`WALL`, `FLOOR`, `STACK_FIT`. Asserts keep the rabbet inside the floor
(`RAB_H < FLOOR`) and inside the wall (`RAB_IN < WALL`), so the wall-to-floor
joint is never cut and the bin stays one solid. Prints flat bottom on the bed,
no supports — the rabbet leaves a narrow ledge of floor (`STACK_LIP +
STACK_FIT` mm wide) overhanging the notch, short enough to print unsupported;
tune `STACK_FIT` if bins bind or wobble.

## `simple_planter.scad` — planter pot + saucer

Tapered pot with a drainage hole and an optional matching saucer whose recess
the pot foot sits in. Pot: `POT_TOP_R`, `POT_BOT_R`, `POT_H`, `WALL`,
`FLOOR`, `DRAIN_R` (0 = no hole). Saucer: `SAUCER_ON`, `SAUCER_H`,
`SAUCER_FIT`. **Selector:** `PRINT_PART` = `"pot"`, `"saucer"` or `"both"`
(both pieces side by side on the bed). Prints upright as modelled, no
supports; a brim helps if the pot is tall.

## `simple_cup.scad` — tumbler / cup

Straight-walled drinking cup with an optional side handle: `CUP_R`, `CUP_H`,
`WALL`, `FLOOR`, `HANDLE`, `HANDLE_R`, `HANDLE_TUBE` (loop swept from
hull'd spheres on the +X side). Prints as modelled; the body needs no
supports, but the loop's underside and the roof over the handle hole
overhang past 45° — add a little support under the loop, or keep `HANDLE_R`
modest and accept minor sag. A brim helps if tall.

## `simple_pen_cup.scad` — pen / pencil cup

Cylinder holder with an optional cross (+) of internal dividers: `PEN_R`,
`PEN_H`, `WALL`, `FLOOR`, `DIVIDERS`, `DIVIDER_H` (above the floor),
`DIVIDER_T`. Prints as modelled, no supports; the dividers stand on the floor
and merge into the shell.

## `simple_wall_hook.scad` — wall hook

Back plate plus a quarter-arc hook that curves up once the plate stands
against the wall. `PLATE_W`, `PLATE_H`, `PLATE_T`, `HOOK_R`, `HOOK_TUBE`,
`SCREW_R` (0 = no holes; ~M4 clearance by default). Prints back-plate-down
on the bed; the plate, screw holes and hook base are support-free, but the
crook's underside (inner side of the curve, from mid-curve to the tip)
overhangs past 45° — print with a little support under the hook. In use,
stand the plate upright and screw it to the wall.

## `simple_cable_clip.scad` — cable clip

Open C-clip that snaps over a cable: `CABLE_D` (grip diameter), `CLIP_W`
(extrusion depth), `CLIP_T` (wall), `CLIP_GAP` (mouth opening). The mouth
slot runs from the centre outward so its edges never touch the inner circle
tangentially (a tangent edge is a degenerate boolean). Sits on the bed
(z = 0), prints flat, no supports; use a tough filament (PETG/TPU) so the
clip flexes — PLA can snap. Tune `CLIP_GAP` for a snug grip.

## Printing notes

- Jar: body prints upright as modeled; lid prints as modeled. The diamond
  wall and bands are relief features.
- Box: body prints upright, no supports; the lid prints plate-down with the
  skirt standing up, no supports — then it flips over the body in use.
- Tune `LID_FIT` (box) if the lid is tight (lower it) or loose (raise it).