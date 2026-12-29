# scadsmith

A collection of parametric [OpenSCAD](https://openscad.org/) programs to
generate 3D-printable objects exactly how you want them. Every project is a
self-contained `.scad` file with all the knobs — sizes, patterns, options —
at the top: edit a value, render, and export an STL.

Requires OpenSCAD 2021.01 or newer (the snowflake projects seed geometry with
`rands()`).

## Projects

| Folder | What it is |
| --- | --- |
| `bricks/` | LEGO-compatible brick: footprint in whole studs, height in brick multiples; rect / polygon / circle shapes with an edge-aware stud filter, top and side studs or sockets (`lego_brick.scad`) |
| `elephant/` | Chubby cartoon elephant figurine — big ears, curling trunk, stubby legs with toe nails; exports as one watertight solid (`cartoony_elephant.scad`) |
| `lamps/` | LED lamp shades and puck cups for the Bambu Lab LED Lamp Kit 001: snowman, ripple and halo (`snowman_lamp.scad`, `ripple.scad`, `halo.scad`; shared params in `led001_params.scad`; rendered STLs in `stl/`) |
| `nameplate/` | The first parametric model here: a star-font nameplate (`nameplate_starfont.scad`) |
| `simple/` | Circular jar with a diamond-pattern wall and lid (`scadsmith_simple_jar.scad`); plain rectangular box with a slip-over lid (`simple_box.scad`) |
| `snowflake_words/` | Spell any word as clusters of seeded dendritic snowflakes, linked into one printable piece (`snowflake_words.scad`, with a `Makefile`) |
| `snowflakes/` | Seeded snowflake ornaments — every seed grows a different flake, the same seed always reproduces the identical one (`seeded_snowflake.scad`) |
| `snowman/` | An earlier three-part snowman LED lamp for the same puck: body, base and print layout (`snowman.scad`) |
| `vent/` | Parametric ceiling vent cover plate: slot dividers, snap-in louver blades with detents, optional blank panels (`ceiling_vent.scad`) |
| `xbox-stand/` | Sci-fi Xbox Series X controller stand — single-solid and multi-part variants (`sci_fi_xbox_stand.scad`, `xbox_stand.scad`; own README, renders in `out/`) |
| `lib/` | Shared OpenSCAD helpers used by the lamp projects: engraving text fitting, the LED 001 puck cup, radial placements |

## Usage

Open a file in OpenSCAD, tweak the settings at the top, press F6 and export
STL — or work from the command line, overriding any knob with `-D`:

```bash
openscad -o out.stl elephant/cartoony_elephant.scad
openscad -D 'part="print"' -o out.stl lamps/snowman_lamp.scad
openscad -D 'word="Holidays"' -o out.stl snowflake_words/snowflake_words.scad
```

Most files expose a selector (`part`, `view`, `PRINT_PART`) that chooses what
to render — body, lid, plate, and so on. `snowflake_words/` also has a
Makefile: `make -C snowflake_words text="Holidays"` renders `Holidays.stl`.

Every render echoes notes — sizes, part counts, cutout dimensions — so you can
check a configuration before slicing.

## Conventions

- Units are millimetres; Z is up (OpenSCAD standard).
- One self-contained `.scad` per project; all user-editable settings live at
  the top of the file.
- The header comment of each file carries the print orientation, assembly
  steps and tuning notes — read it before changing geometry.
- Rendered STLs, where present, are committed to the repo — mostly next to
  their `.scad` file (`lamps/` keeps them in `stl/`). On OpenSCAD 2021.01
  the CLI writes ASCII STL by default — pass `--export-format=binstl` for
  the binary convention.
- Each project folder carries its own `README.md` covering its files, knobs
  and print notes.

## License

GNU General Public License v3.0 — see [LICENSE](LICENSE).