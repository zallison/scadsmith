# Snowman LED lamp (earlier take)

A self-contained three-part snowman lamp for the Bambu Lab LED Lamp Kit 001
puck. An earlier sibling of the documented snowman lamp in `lamps/` (which
builds on the shared `lib/` helpers); kept for reference.

## Files

- `snowman.scad` — the lamp; knobs at the top of the file.

## Parts

`part` = `"print"` (body and base, separated and ready to print), `"body"`
(the snowman: 3 shelled spheres, open bottom chamber, decorations, fused
knit beanie hat), `"base"` (the puck cup: pocket opens upward, so the puck
drops straight in — no bridging, no supports).

## Assembly

1. Print both parts (white / natural PLA glows best; lower `wall` or
   `glow_wall` toward 1.2 for more light transmission).
2. Drop the LED 001 puck (lens up) into the base cup pocket; run the USB
   cable out through the rectangular notch in the cup wall.
3. Set the snowman body on the cup: its flat rim rests on the cup rim and
   the open chamber sits directly over the puck, light fills the body.
   Gravity + rim-on-rim contact holds it; a dot of glue makes it permanent.

## Printing

Body prints upright on its flat cut rim — a brim is recommended (narrow
annular foot); the hat needs no supports. Base prints as modeled. 0.4 mm
nozzle, ≥ 2 perimeters on the chamber wall, no supports.