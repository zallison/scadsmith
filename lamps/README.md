# LED Lamp Kit 001 (MH001) puck lamps — Ripple & Halo

Printed shades for the Bambu Lab **LED Lamp Kit 001** puck: Ø59 × 8 mm,
DC 5 V / 3 W warm white, 1.5 m USB cable with inline switch.
Mount style: printed press-fit pocket with a snap throat. The kit's
self-tapping screws and adhesive pad are **not** used.

## Files

| File | Contents |
|---|---|
| `led001_params.scad` | shared hardware model: `puck_cavity()`, `ghost_puck()`, `ghost_cable()` |
| `ripple.scad` | Ripple lamp — `part = "base" \| "disc0".."disc4" \| "all"` |
| `halo.scad` | Halo lamp — `part = "ring" \| "pedestal" \| "cover" \| "all"` |

## Puck pocket (shared)

- bore Ø59.4 × 8.6 deep (0.4 mm diametral clearance)
- snap throat Ø57.2 → 0.9 mm interference per side; 1.0 mm lead-in chamfer
- cable notch 7 × 4 mm at +X; vent ring of 12 × 3 mm pill slots every
  45° (`vent_every`, cable sector skipped; `vent_every = 0` → single
  vent at 180°, `vent_round = false` → square slot ends)
- pocket mouth at the insertion face; cavity runs 9.8 mm from the mouth

## Print settings

0.2 mm layers, ≥2 perimeters (3 on pins), 15% infill, **no supports**.

| Part | Orientation | Filament |
|---|---|---|
| ripple base | as modeled, cavity mouth on bed, pins up | opaque (black) |
| ripple disc0–4 | as modeled, plate down, pins up | opaque or translucent white |
| halo ring | as modeled, emitter face on bed (smooth glowing face) | translucent white |
| halo pedestal | as modeled, cavity mouth on bed | opaque |
| halo cover | exported already flipped (plug up) | opaque |

## Assembly

**Ripple** — snap the puck into the base from below (cable exits the +X
notch). Stack discs 0→4 onto the three alignment pins (slip fit, 0.2 mm);
each disc's holes are pre-offset to follow the spiral drift. Light rises
through the Ø40 base channel and continues up a matching Ø40 shaft cut
through every disc, so each 16 mm gap between the spiral-drifting discs
gets direct light and glows as its own halo. Discs can stay opaque.

**Halo** — snap the puck into the pedestal from below. Drop the ring into
the cradle between the ears, then press the cover into the back chamber.
Light enters the ring's bottom notch through the Ø40 pedestal channel —
the notch starts behind the emitter face, so the face stays one full
glowing annulus — and fills the chamber behind the 1.6 mm translucent
face. The hardware stays hidden.

## Previews & exports

- `part="all"` with `-D cutaway=true -D show_ghost=true` gives a half-cut
  view with the ghost puck and cable for fit checks. The cut removes y>0,
  so view the check from the cut side (camera rz ≈ 195–200).
- Export STLs per part only (`part=` individual); the ghost/cutaway flags
  only affect the `"all"` preview.

```bash
openscad -o stl/ripple_base.stl -D 'part="base"' ripple.scad
openscad -o stl/halo_ring.stl   -D 'part="ring"' halo.scad
openscad -o preview.png --imgsize=1200,900 --viewall --autocenter \
         --camera=0,0,0,70,0,200,0 -D 'part="all"' -D cutaway=true \
         -D show_ghost=true ripple.scad   # cut-side fit check
```