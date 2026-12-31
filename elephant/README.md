# Cartoony elephant

A chubby cartoon elephant figurine: an organic body (a hull of chest, belly,
rump and hip spheres, the belly bulging low), an egg-shaped head (cranium
hulled with a muzzle mass) blended into the body by a neck hull, big flat ears on
the head's forward-upper sides that hang as free flaps framing the face,
shallow oval eyes, a trunk that hangs down and curls forward, and legs that grow smoothly out of the body's hips down to flat
soles and toe nails, plus optional tusks and a tufted tail. Built entirely
from spheres and capsule hulls, so the export is one closed watertight solid —
no assembly.

## Files

- `cartoony_elephant.scad` — the model; every knob lives at the top of the
  file.
- `cartoony_elephant.stl` — rendered from the defaults (binary STL; verified
  closed manifold: every edge shared by exactly two triangles, Euler
  characteristic 2).
- `cartoony_elephant.png` / `cartoony_elephant_side.png` — preview renders
  of the default model (front-3/4 and side).

## Knobs (mm)

| Group | Knobs |
| --- | --- |
| Body / head / legs | `body_r` + `body_sx` / `body_sy` / `body_sz` scales, `head_r`, `leg_r`, `leg_h`, `leg_span`, `leg_gauge`, `foot_sink` (sole flatness) |
| Ears | `ear_r`, `ear_w` / `ear_t` / `ear_h` scales, `ear_flare` (swing out and back), `ear_tilt` (tops lean outward), `ear_concave` (dish depth in the outer face, 0 = flat) |
| Trunk | `trunk_base_r`, `trunk_tip_r`, `trunk_curl` (0 hangs straight down, 1 curls the tip forward and up) |
| Extras | `with_tusks` + `tusk_r`, `with_toenails` + `toenail_r`, `with_tail` |

The elephant faces +Y; Z = 0 is the ground.

## Printing

Prints standing on four flat feet cut flat at Z = 0 (`foot_sink` sets how
wide the soles are — about 9.8 mm across at the defaults); the toe nails
reach Z = 0 as well and are cut flat with the feet, so every toe sits on the
bed: brim on the feet, supports under the belly and between the legs. The ear undersides and the
trunk are short overhangs that usually print acceptably at this scale; add
supports if your printer struggles. About 61 × 87 × 62 mm at the defaults —
scale it in your slicer for a different size. The render echoes the
approximate overall size and sole width.