# Shared OpenSCAD helpers

Utility modules imported from project files (currently the lamp projects).
Functions/modules only, no variables, no top-level state — callers pass their
own parameters and keep full control of size, orientation and count.

Import from a project folder with `use <../lib/…>`:

- `engraving.scad` — 2D engraving helpers: auto-fitted text
  (`fit_text_size(txt, avail_w, avail_h, cap, min_size, factor)` — a
  width-per-char heuristic floored at `min_size` so tiny panels never get
  unreadable text) plus engraving patterns.
- `led001_base.scad` — reusable puck cup for the Bambu Lab LED Lamp Kit 001:
  the pocket opens upward, so the puck drops straight in — no bridging, no
  supports. Origin: cup bottom center, z = 0 on the bed, cup grows +Z.
  Optional cable pass-through notch in the back wall (−Y), from the pocket
  floor up (`cable_w = 0` disables). Prints upright as modeled; white /
  natural PLA looks best.
- `placements.scad` — placement helpers for repeating elements: geometry
  comes from `children()`, so callers control the element; the file only
  places it (e.g. `n` copies around the Z axis at a phase, radius and
  height).