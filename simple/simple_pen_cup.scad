// ================================================================
// SIMPLE PEN / PENCIL CUP - cylinder holder with optional dividers
// Single piece, print-friendly. OpenSCAD: Z is up. Units: mm.
//
// PRINTING
//   Prints as modelled: flat bottom on the bed, open top up, no supports.
//   The optional cross dividers are internal walls that stand on the
//   floor; they print fine upright. A brim helps if the cup is tall.
// ================================================================

// ===== USER SETTINGS (edit these) =====
PEN_R     = 35;    // outer radius in mm
PEN_H     = 95;    // cup height in mm
WALL      = 2;     // wall thickness in mm
FLOOR     = 2;     // solid base thickness in mm

// ===== DIVIDERS (optional) =====
DIVIDERS   = true;   // add a cross (+) of internal dividers
DIVIDER_H  = 70;     // divider height above the floor in mm
DIVIDER_T  = 2;      // divider wall thickness in mm

// ================================================================
// MODULE: cup shell - hollow cylinder, solid floor, open top
// ================================================================
module pen_shell() {
    difference() {
        cylinder(r = PEN_R, h = PEN_H, $fn = 128);
        translate([0, 0, FLOOR])
            cylinder(r = PEN_R - WALL, h = PEN_H - FLOOR + 2, $fn = 128);
    }
}

// ================================================================
// MODULE: cross dividers - two perpendicular internal walls standing
// on the floor. They overlap slightly into the outer wall so the union
// stays watertight.
// ================================================================
module dividers() {
    // Span a little past the inner radius so the walls merge into the shell.
    // Centred in X/Y; the translate puts the base on the floor (z = FLOOR).
    translate([0, 0, FLOOR + DIVIDER_H / 2]) {
        cube([2 * (PEN_R - WALL + 1), DIVIDER_T, DIVIDER_H], center = true);
        cube([DIVIDER_T, 2 * (PEN_R - WALL + 1), DIVIDER_H], center = true);
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(PEN_R > WALL, "PEN_R must be greater than WALL.");
assert(PEN_H > FLOOR, "PEN_H must be greater than FLOOR.");
assert(!DIVIDERS || DIVIDER_H < PEN_H - FLOOR,
       "DIVIDER_H must be less than the usable interior height.");
assert(!DIVIDERS || DIVIDER_T > 0, "DIVIDER_T must be > 0.");

echo(str("Pen cup: r ", PEN_R, ", height ", PEN_H, " mm; wall ", WALL,
         ", floor ", FLOOR));
if (DIVIDERS)
    echo(str("Dividers: cross of ", DIVIDER_T, " mm walls, ", DIVIDER_H,
             " mm tall above the floor"));

// ================================================================
// RENDER
// ================================================================
union() {
    pen_shell();
    if (DIVIDERS)
        dividers();
}