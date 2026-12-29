// ================================================================
// SIMPLE RECTANGULAR BOX WITH LID – print-friendly
// Set PRINT_PART to "body", "lid", or "both"
// OpenSCAD: Z is up, X/Y are horizontal
//
// PRINTING
//   Body: prints upright as modelled, no supports.
//   Lid:  prints as modelled (plate on the bed, skirt standing up),
//         no supports.
// ASSEMBLY
//   Flip the lid so the skirt drops over the body's outside; the plate
//   caps the top.  Tune LID_FIT if the lid is tight (lower it) or loose
//   (raise it).
// ================================================================

// ===== USER SETTINGS (edit these) =====
BOX_W    = 60;    // outer width  (X) in mm
BOX_L    = 60;    // outer length (Y) in mm
HEIGHT   = 40;    // body height in mm
WALL     = 2;     // wall thickness in mm
FLOOR    = 2;     // solid base thickness (mm)

// ===== LID =====
LID_H     = 3;    // lid plate thickness in mm
LID_RIM   = 2;    // lid overhang beyond the body per side (mm)
LID_FIT   = 0.2;  // per-side clearance between lid skirt and body (mm)
LID_SKIRT = 6;    // how far the lid skirt overlaps the body sides (mm)

// ===== PRINT CONTROL =====
PRINT_PART = "both";  // "body", "lid", or "both"

{
// ===== DERIVED VALUES =====
LID_W        = BOX_W + 2 * LID_RIM;          // lid plate outer width
LID_L        = BOX_L + 2 * LID_RIM;          // lid plate outer length
SKIRT_IW     = BOX_W + 2 * LID_FIT;          // skirt opening: slides over the body
SKIRT_IL     = BOX_L + 2 * LID_FIT;
LID_OFFSET_X = (BOX_W + LID_W) / 2 + 10;     // preview gap between body and lid
}

// ================================================================
// MODULE: Body — hollow rectangular shell, solid floor, open top
// Prints flat on the build plate, no overhangs
// ================================================================
module body_part() {
    difference() {
        translate([0, 0, HEIGHT / 2])
            cube([BOX_W, BOX_L, HEIGHT], center = true);

        // Hollow interior — starts above the floor, open through the top
        translate([0, 0, FLOOR + (HEIGHT - FLOOR + 2) / 2])
            cube([BOX_W - 2 * WALL, BOX_L - 2 * WALL, HEIGHT - FLOOR + 2],
                 center = true);
    }
}

// ================================================================
// MODULE: Lid — solid plate + skirt ring
// Modelled in print orientation: plate on the bed, skirt standing up.
// ================================================================
module lid_part() {
    translate([LID_OFFSET_X, 0, 0])
    union() {
        // Plate — flat on the bed when printing
        translate([0, 0, LID_H / 2])
            cube([LID_W, LID_L, LID_H], center = true);

        // Skirt ring — stands on the plate here; flip the lid over to
        // drop it around the body's outside.  It overlaps the plate by
        // 1 mm so the union stays watertight.
        difference() {
            translate([0, 0, LID_H - 1 + (LID_SKIRT + 1) / 2])
                cube([LID_W, LID_L, LID_SKIRT + 1], center = true);
            translate([0, 0, LID_H - 1 + (LID_SKIRT + 1) / 2])
                cube([SKIRT_IW, SKIRT_IL, LID_SKIRT + 3], center = true);
        }
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(BOX_W > 2 * WALL && BOX_L > 2 * WALL,
       "Box is too thin for the wall thickness (BOX_W/L must exceed 2*WALL).");
assert(HEIGHT > FLOOR, "HEIGHT must be greater than FLOOR.");
assert(LID_RIM > LID_FIT,
       "LID_RIM must be greater than LID_FIT (the skirt needs wall).");
assert(LID_H > 0 && LID_SKIRT > 0, "LID_H and LID_SKIRT must be > 0.");

echo(str("Box: ", BOX_W, " x ", BOX_L, " x ", HEIGHT, " mm outer; wall ",
         WALL, ", floor ", FLOOR));
echo(str("Lid: plate ", LID_W, " x ", LID_L, " x ", LID_H, " mm; skirt ",
         LID_SKIRT, " mm deep, opening ", SKIRT_IW, " x ", SKIRT_IL,
         " mm (", LID_FIT, " mm fit per side)"));

// ================================================================
// ASSEMBLE based on PRINT_PART
// ================================================================
if (PRINT_PART == "body" || PRINT_PART == "both")
    body_part();

if (PRINT_PART == "lid" || PRINT_PART == "both")
    lid_part();