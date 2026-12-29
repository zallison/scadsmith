# Star-font nameplate

The first parametric model in this repo: an oval sign plate (a squashed
cylinder with a recessed face and two mounting holes) carrying two lines of
extruded text in the **Star Jedi** font — the classic Star Wars-style
lettering.

## Files

- `nameplate_starfont.scad` — the sign; knobs at the top of the file in the
  old OpenSCAD customizer comment style (`/*[ group ]*/`, `//[min : max]`).

## Knobs

| Knob | Default | Meaning |
| --- | --- | --- |
| `resolution` | 100 | `$fn` — curve resolution (10–100) |
| `radius` | 90 | horizontal radius of the outer ellipse (60–200) |
| `height` | 3 | total height of the sign; also the text extrusion depth (1–10) |
| `Message` | `"Emi"` | main line (text size 24) |
| `Message2` | `"may the force be with you"` | sub-line (text size 5) |

The font is a system font: install **Star Jedi** or OpenSCAD falls back to a
default font and the lettering changes.

The original file carries its author's (Amarjeet Singh Kapoor) CC0
public-domain dedication; CC0 material may be included in this GPL-3 project
without restriction.