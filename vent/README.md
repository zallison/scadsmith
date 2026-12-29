# Ceiling vent cover plate

Parametric ceiling vent cover: perimeter frame with slot dividers and a seat
rib, snap-in louver blades with detents, and optional blank panels for closed
slots (engravable, fused or drop-in). No flange, plenum box or duct collar —
just the cover.

## Parts and views

- `view` = `"assembly"` or `"print_plate"`.
- `cover_plate` — frame + dividers + seat rib + bearings; prints face-down.
- `blades` — `n_parts` × `blades_per_slot` louvers; print flat.
- `panels` — optional blank panels for closed slots; engravable via
  `blank_style`.

## Layout and mounting

- Z = 0 is the room-side face; the plate grows in +Z toward the ceiling.
- Slot layout is set by `n_parts` and per-slot settings; each slot is
  independently settable (left / right / down / closed).
- `closed_style` = `"panel"` | `"blade"`; `panel_fused = true` (default)
  prints the panels integrally with the plate — no drop-in, no gaps; `false`
  drops a separate panel onto the seat rib; `"blade"` keeps the horizontal
  interlocking louvers.
- Mounts flush in a cutout of `(BW + cutout_clear)` × `(BD + cutout_clear)`
  mm; the room-side brim (when `brim_on`) is screwed down around the cutout.

## Assembly

1. Drop each blade into its slot: axle stubs pass down the keyhole slots in
   the front/back walls and snap into the round bearing pockets.
2. Set each blade angle with a coin in the stub slots; detent dimples click
   at 0 / ±deflect / 90 degrees (tune `retention`, `detents`).
3. Closed slots take a blank panel (fused or drop-in).

The file echoes cutout size, screw-hole layout and piece counts at render.