# Jar and box with lid

Two print-friendly containers, each with a removable lid. Both files take
`PRINT_PART` = `"body"`, `"lid"` or `"both"`.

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

## `simple_box.scad` — rectangular box

Plain rectangular box with a slip-over lid: hollow shell body (`BOX_W` ×
`BOX_L` × `HEIGHT`, `WALL`, `FLOOR`); the lid is a plate whose skirt ring
drops over the body's outside (`LID_RIM` overhang per side, `LID_FIT`
per-side clearance, `LID_SKIRT` overlap depth).

## Printing

- Jar: body prints upright as modeled; lid prints as modeled. The diamond
  wall and bands are relief features.
- Box: body prints upright, no supports; the lid prints plate-down with the
  skirt standing up, no supports — then it flips over the body in use.
- Tune `LID_FIT` (box) if the lid is tight (lower it) or loose (raise it).