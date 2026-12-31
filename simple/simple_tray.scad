// ================================================================
// SIMPLE SHALLOW TRAY - open, rounded-corner, print-friendly
// A flat-bottomed tray for small items (screws, keys, EDC bits).
// Single piece; no lid, no supports.
// OpenSCAD: Z is up, X/Y are horizontal. Units: mm.
//
// PRINTING
//   Prints as modelled: flat bottom on the bed, open side up.
//   No supports needed. A brim helps if the tray is tall/thin.
// ================================================================

// ===== USER SETTINGS (edit these) =====
TRAY_W   = 80;    // outer width  (X) in mm
TRAY_L   = 120;   // outer length (Y) in mm
TRAY_H   = 25;    // outer height (Z) in mm
WALL     = 2;     // wall thickness in mm
FLOOR    = 2;     // solid base thickness in mm
CORNER_R = 8;     // rounded-corner radius in mm (0 = square corners)

// ===== DERIVED VALUES =====
IR = max(CORNER_R - WALL, 0);   // inner corner radius

// ================================================================
// MODULE: rounded-rectangle prism, base at z=0, centred in X/Y
// ================================================================
module rounded_prism(w, l, h, r) {
    if (r > 0) {
        hull() {
            for (x = [-(w / 2 - r), w / 2 - r])
                for (y = [-(l / 2 - r), l / 2 - r])
                    translate([x, y, 0])
                        cylinder(r = r, h = h, $fn = 64);
        }
    } else {
        translate([-w / 2, -l / 2, 0]) cube([w, l, h]);
    }
}

// ================================================================
// MODULE: tray body - hollow shell, solid floor, open top
// ================================================================
module tray_body() {
    difference() {
        rounded_prism(TRAY_W, TRAY_L, TRAY_H, CORNER_R);
        translate([0, 0, FLOOR])
            rounded_prism(TRAY_W - 2 * WALL, TRAY_L - 2 * WALL,
                          TRAY_H - FLOOR + 2, IR);
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(TRAY_W > 2 * WALL && TRAY_L > 2 * WALL,
       "Tray too small for the wall thickness (W/L must exceed 2*WALL).");
assert(TRAY_H > FLOOR, "TRAY_H must be greater than FLOOR.");
assert(CORNER_R <= min(TRAY_W, TRAY_L) / 2,
       "CORNER_R too large for the tray footprint.");
assert(CORNER_R == 0 || CORNER_R > WALL,
       "CORNER_R must be 0 or greater than WALL.");

echo(str("Tray: ", TRAY_W, " x ", TRAY_L, " x ", TRAY_H, " mm outer; wall ",
         WALL, ", floor ", FLOOR, ", corner r ", CORNER_R));

// ================================================================
// RENDER
// ================================================================
tray_body();