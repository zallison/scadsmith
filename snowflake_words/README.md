# Words spelled with procedural snowflakes

Spell any word (A–Z, 0–9, spaces; case-insensitive) as clusters of
snowflakes: each ON pixel of an embedded 5×7 font becomes one seeded
dendritic flake — seeded arm count, side-branch count/angles/lengths,
probabilistic sub-branches and a whole-flake spin — scaled and radially
clamped to the letter cell so letters stay legible. Link bars join every ON
pixel to its ON 8-neighbours centre-to-centre, so each letter prints as
exactly one connected piece for any seed. The same word + seed reproduces
the identical word.

## Knobs

`word`, `seed`, `arms` (fixed count ≥ 3, default 6, or `"random"` for a
seeded 4–12 draw per flake), `branch_min` / `branch_max`, `branch_angle`,
`branch_len`, `length_taper`, `sub_prob`, `max_depth`, `flake_fill`,
`min_width`, `link_width` (0 = `min_width`), `cell`, `char_gap`,
`thickness`, `centered`.

## Makefile

```bash
make -C snowflake_words text="Holidays" arms="random"   # renders Holidays.stl
make png text="Holidays"                                # preview PNG
make clean                                              # remove outputs
```

Knobs mirror the .scad settings (`text` maps to `word`); unpassed knobs keep
the file defaults.

## Printing

Prints flat as extruded relief, no supports; brim advised. The render echoes
flake count and size; the `isolated=` count flags pixels that could never be
linked; unknown characters are skipped with a warning. Uses `rands()` —
needs OpenSCAD 2021.01 or newer.