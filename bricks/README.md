# LEGO-compatible bricks

Parametric LEGO-compatible brick (a.k.a. "stub" brick). The footprint is
chosen in whole studs on an 8.0 mm pitch grid — one stud per cell — and the
height in whole-brick multiples, so any two of these bricks couple together
the way real LEGO does.

## Files

- `lego_brick.scad` — the brick; every knob lives at the top of the file.

## Knobs (mm)

| Knob | Meaning |
| --- | --- |
| `studs_w` / `studs_l` | footprint in whole studs |
| `height` | 0 = flat plate (3.2 mm), 1 = one brick (9.6 mm, default), 2 = two bricks (19.2 mm) |
| `shape` | `"rect"` (usual stud grid), `"poly"` (regular `poly_sides`-gon, point along the long axis), `"circle"` (radius = half the shorter side) |
| `edge_gap` | studs whose whole circle doesn't lie this far inside a `"poly"`/`"circle"` edge — and their underside recesses — are dropped; default 0.5 mm |
| `stud_top` | `"out"` (a stud standing up per kept cell, default), `"in"` (recessed socket), `"off"` (flat top) |
| `stud_front` / `stud_back` / `stud_left` / `stud_right` | per face: `"off"` / `"out"` / `"in"`, one feature per stud cell; `"rect"` footprint only, ignored with a note on `"poly"`/`"circle"` |
| `side_stud_dia` | 0 = auto-size to the LEGO stud dia clamped to the face height (a 1-plate gets 3.2 mm features, a brick gets the full 4.8 mm); set explicitly to override |
| `fit` | per-side clearance |

The top sockets reuse the underside-recess diameter and depth, so on a body
shorter than twice the recess depth (a plate) they break through into the
recesses — the render echoes a note. A narrow `"poly"`/`"circle"` brick can
end up with zero kept studs; the render echoes the kept count and warns when
it is 0 (lower `edge_gap`, raise `poly_sides`, or use a bigger brick).

## Printing

Print bottom-face-down, no supports; the underside recesses are short
(~5 mm) bridges. Brim advised for tall/thin bricks. Tune `fit` if bricks bind
(increase it, 0.15–0.25) or sit loose (decrease it, 0.05). White or natural
PLA looks most LEGO-like. The render echoes body size, polygon/circle size,
kept-stud count and side-stud settings.

Printer fit data point: on the tested printer, an X-Y contour compensation of
+0.2 mm and an X-Y hole compensation of -0.1 mm (slicer precision settings,
e.g. Bambu Studio) gave a good fit with real LEGO. Printer-specific —
re-measure on your own printer.