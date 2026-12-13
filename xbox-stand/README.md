# Reactor Dock — Sci-fi Xbox Series X Controller Stand

One-piece, FDM-printable stand for an Xbox Series X / Xbox One controller.
Everything lives in [`sci_fi_xbox_stand.scad`](sci_fi_xbox_stand.scad).

## Design

- **One manifold solid.** Single watertight STL, prints as one piece, no
  assembly, no supports (all overhangs ≤ 45°). Verified: 0 non-manifold
  edges, 0 degenerate triangles (`out/check_stl.py out/stand.stl`).
- **Secure hold.** The controller's grip tips drop into rounded notches in
  two grip towers (stops fore/aft and side-to-side movement), small front
  stop-ridges block creeping, and the body leans back against the raked
  back wall so gravity keeps it seated. Lift straight up to remove.
- **Up to 4 colors.** The model is built from four painted zones; paint them
  in your slicer (Bambu Studio / PrusaSlicer paint, or AMS by face) or with
  paint. The colors in the .scad are only a preview guide — the exported
  STL is a single solid.
  | Zone | Suggested color | What it covers |
  |------|-----------------|----------------|
  | A `col_hull`  | dark gunmetal `#23272e` | base slab, back wall, gussets, side pads |
  | B `col_steel` | steel `#4a525e` | grip towers + stop ridges |
  | C `col_cyan`  | glow cyan `#39d0d8` | wall top strip, reactor-core badge |
  | D `col_amber` | amber `#e8b13c` | the two tail fins on the wall top |
- **Sci-fi detailing.** Octagonal armor slab with chamfered edge, swept
  side pads, 45° buttress gussets, engraved reactor core with conduit
  grooves, hex panel recesses in the back lightening pocket, raked fins.
- **Lightweight.** The back wall carries a rounded lightening pocket that
  saves ~100 cm³ of filament while keeping a ≥ 5.5 mm front shell.

## Fit

Controller dimensions vary between batches; tune in the .scad header:

| Parameter | Default | Meaning |
|-----------|---------|---------|
| `grip_span` | 112 | distance between grip tips in the notches |
| `grip_r` | 17 | radius under the grips |
| `fit` | 1.5 | notch clearance |
| `wall_y0` | 24 | back-wall position (smaller = leans back more) |
| `tilt` | 15 | back-wall rake angle |

The preview shows a translucent rough controller proxy (`show_proxy`) to
check the fit; it is never exported.

## Render

```bash
openscad -o out/stand.stl sci_fi_xbox_stand.scad
openscad -o out/stand_preview.png --imgsize=1600,1200 --viewall --autocenter \
    --colorscheme=Tomorrow sci_fi_xbox_stand.scad
openscad -o out/stand_clean.png --imgsize=1600,1200 --viewall --autocenter \
    --colorscheme=Tomorrow -D show_proxy=false sci_fi_xbox_stand.scad
python3 out/check_stl.py out/stand.stl   # manifold check
```

## Print notes

- No supports. 0.4 mm nozzle, 0.2 mm layer, 3 perimeters, 15% infill.
- Footprint 210 × 140 × 118 mm; prints base-down as modelled.
- The proxy grip notches suit grip tips ~34 mm wide; widen `fit` for a
  looser seat.

## Legacy

`xbox_stand.scad` + `out/{base,cradle,accent,fin}.stl` are an older
4-part multi-material experiment (not one piece); kept for reference.