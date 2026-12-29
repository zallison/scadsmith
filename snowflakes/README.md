# Seeded snowflake ornaments

Grow unique, flat, FDM-printable snowflake ornaments: a hex hub, tapered
spines and seeded side branches with optional sub-branches. Every seed gives
a different flake, while the same seed always reproduces the identical one
(pure `rands()` — no libraries, no time).

## Knobs

- `part` — `"single"` (one flake) or `"plate"` (a bed of `plate_count`
  unique flakes, seeds `seed`..`seed+plate_count-1`).
- `seed` — a fixed number, or `"random"` for a fresh random seed each render
  (echoed so you can pin it).
- `n_arms` — fixed count ≥ 3 (default 6), or `"random"` for a seeded 4–12
  draw per flake.
- `mirror_sides`, `hang_style` (`"loop"` | `"hole"`), `plate_count`,
  `thickness`, `min_width`.

## Printing

Prints flat on the bed, no supports; brim advised for large diameters. The
render echoes the chosen arm count (and per-flake counts in plate mode).