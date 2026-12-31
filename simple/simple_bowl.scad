// ================================================================
// SIMPLE ROUND BOWL - flat bottom, open top, print-friendly
// A shallow-to-deep bowl (no lid). Single piece, no supports.
// OpenSCAD: Z is up, X/Y are horizontal. Units: mm.
//
// PRINTING
//   Prints as modelled: flat bottom on the bed, open side up.
//   With a shallow taper (wider at the top) the walls slope outward
//   only slightly, so no supports are needed. A brim helps if tall.
// ================================================================

// ===== USER SETTINGS (edit these) =====
BOWL_TOP_R = 45;   // radius at the top rim in mm
BOWL_H     = 45;   // bowl height in mm
WALL       = 2;    // wall thickness in mm
FLOOR      = 2;    // solid base thickness in mm
TAPER      = 12;   // how much narrower the bottom is than the top (mm); 0 = straight wall

// ===== DERIVED VALUES =====
BOWL_BOT_R = BOWL_TOP_R - TAPER;

// ================================================================
// MODULE: bowl body - tapered hollow shell, solid floor, open top
// ================================================================
module bowl_body() {
    difference() {
        cylinder(r1 = BOWL_BOT_R, r2 = BOWL_TOP_R, h = BOWL_H, $fn = 128);

        // Hollow interior, starting above the floor, open through the top.
        // Radii follow the outer taper so the wall stays ~WALL thick.
        translate([0, 0, FLOOR])
            cylinder(r1 = max(BOWL_BOT_R - WALL, 0.5),
                     r2 = BOWL_TOP_R - WALL,
                     h = BOWL_H - FLOOR + 2, $fn = 128);
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(BOWL_BOT_R > WALL,
       "Bottom radius too small (reduce TAPER or increase BOWL_TOP_R).");
assert(BOWL_H > FLOOR, "BOWL_H must be greater than FLOOR.");
assert(TAPER >= 0, "TAPER must be >= 0.");

echo(str("Bowl: top r ", BOWL_TOP_R, ", bottom r ", BOWL_BOT_R, ", height ",
         BOWL_H, " mm; wall ", WALL, ", floor ", FLOOR));

// ================================================================
// RENDER
// ================================================================
bowl_body();