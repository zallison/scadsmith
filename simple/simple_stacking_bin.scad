// ================================================================
// SIMPLE STACKING BIN - open rectangular bin with a stacking lip
// Several bins stack: a flush lip on one bin's top rim registers in
// the rabbet milled into the bottom of the bin above it. Single
// piece, print-friendly.
// OpenSCAD: Z is up, X/Y are horizontal. Units: mm.
//
// PRINTING
//   Prints as modelled: flat bottom on the bed, open side up, no
//   supports. The lip is flush with the outer wall, so it adds no
//   overhang; the bottom rabbet leaves a narrow ledge of floor
//   (STACK_LIP + STACK_FIT mm wide) overhanging the notch - short
//   enough to print unsupported. Tune STACK_FIT if bins bind or wobble.
// ================================================================

// ===== USER SETTINGS (edit these) =====
BIN_W      = 60;    // outer width  (X) in mm
BIN_L      = 60;    // outer length (Y) in mm
BIN_H      = 50;    // body height in mm
WALL       = 2.5;   // wall thickness in mm
FLOOR      = 4;     // solid base thickness in mm
STACK_LIP  = 1.2;   // lip radial width, measured in from the outer face
STACK_H    = 2;     // height the lip stands proud of the rim
STACK_FIT  = 0.2;   // clearance so a lip seats in the rabbet above it

// ===== DERIVED VALUES =====
RAB_IN  = STACK_LIP + STACK_FIT; // rabbet radial depth, in from outer face
RAB_H   = STACK_H + STACK_FIT;   // rabbet depth, milled into the floor

// ================================================================
// MODULE: bin base - hollow shell (solid floor, open top) + top lip
// ================================================================
module bin_base() {
    union() {
        // Body shell
        difference() {
            translate([0, 0, BIN_H / 2])
                cube([BIN_W, BIN_L, BIN_H], center = true);
            translate([0, 0, FLOOR + (BIN_H - FLOOR + 2) / 2])
                cube([BIN_W - 2 * WALL, BIN_L - 2 * WALL, BIN_H - FLOOR + 2],
                     center = true);
        }

        // Top stacking lip: a raised ring flush with the outer wall,
        // standing STACK_H proud of the rim. It overlaps the rim by
        // 1 mm so the union is solid, and stays entirely on the rim
        // (STACK_LIP < WALL), so nothing overhangs.
        translate([0, 0, BIN_H - 1 + (STACK_H + 1) / 2])
            difference() {
                cube([BIN_W, BIN_L, STACK_H + 1], center = true);
                cube([BIN_W - 2 * STACK_LIP, BIN_L - 2 * STACK_LIP,
                      STACK_H + 3], center = true);
            }
    }
}

// ================================================================
// MODULE: stacking bin - base minus a bottom rabbet so the lip of
// the bin below seats here. The rabbet is milled entirely within the
// floor (asserts keep RAB_H < FLOOR and RAB_IN < WALL), so the
// wall-to-floor joint is never cut and the bin stays one solid.
// ================================================================
module stacking_bin() {
    difference() {
        bin_base();
        // Rabbet ring around the bottom, over the same radial band the
        // lip occupies. Overshoots the outer faces and the bed for a
        // clean boolean; the cut inside the bin is RAB_IN deep, RAB_H
        // tall.
        translate([0, 0, (RAB_H - 1) / 2])
            difference() {
                cube([BIN_W + 2, BIN_L + 2, RAB_H + 1], center = true);
                cube([BIN_W - 2 * RAB_IN, BIN_L - 2 * RAB_IN, RAB_H + 3],
                     center = true);
            }
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(BIN_W > 2 * WALL && BIN_L > 2 * WALL,
       "Bin too small for the wall thickness (W/L must exceed 2*WALL).");
assert(BIN_H > FLOOR + STACK_H, "BIN_H must exceed FLOOR + STACK_H.");
assert(STACK_LIP > 0 && STACK_H > 0 && STACK_FIT >= 0,
       "STACK_LIP and STACK_H must be > 0; STACK_FIT >= 0.");
assert(RAB_H < FLOOR,
       "Rabbet must stay inside the floor: raise FLOOR or lower STACK_H.");
assert(RAB_IN < WALL,
       "Rabbet deeper than the wall: reduce STACK_LIP or raise WALL so the wall foot survives.");

echo(str("Bin: ", BIN_W, " x ", BIN_L, " x ", BIN_H, " mm outer; wall ",
          WALL, ", floor ", FLOOR));
echo(str("Stacking: flush lip ", STACK_LIP, " mm wide x ", STACK_H,
          " mm tall on the rim; bottom rabbet ", RAB_IN, " x ", RAB_H,
          " mm (fit ", STACK_FIT, " mm); floor bridge over rabbet ",
          FLOOR - RAB_H, " mm"));

// ================================================================
// RENDER
// ================================================================
stacking_bin();