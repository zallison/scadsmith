// ================================================================
// SIMPLE PLANTER POT - tapered pot with drainage, optional saucer
// Single file, two printable pieces selected by PRINT_PART.
// OpenSCAD: Z is up, X/Y are horizontal. Units: mm.
//
// PRINTING
//   Pot:  prints upright (bottom on the bed). The taper widens toward
//         the top, a shallow outward slope, so no supports are needed.
//         The drainage hole is a through-hole in the floor - no support.
//   Saucer: prints as modelled (flat dish), no supports.
//   Tune DRAIN_R for your pot; a brim on the pot helps if tall.
// ================================================================

// ===== USER SETTINGS (edit these) =====
POT_TOP_R    = 40;   // radius at the top rim in mm
POT_BOT_R    = 30;   // radius at the bottom in mm
POT_H        = 70;   // pot height in mm
WALL         = 2;    // wall thickness in mm
FLOOR        = 3;    // pot floor thickness in mm
DRAIN_R      = 4;    // drainage hole radius in mm (0 = no hole)

// ===== SAUCER =====
SAUCER_ON    = true;  // also render/echo a matching saucer
SAUCER_H     = 12;    // saucer wall/rim height in mm
SAUCER_FIT   = 0.4;   // clearance so the pot foot sits in the saucer

// ===== PRINT CONTROL =====
PRINT_PART = "both";  // "pot", "saucer", or "both"

// ===== DERIVED VALUES =====
SAUCER_R    = POT_BOT_R + 6;          // saucer outer radius
SAUCER_RECESS_R = POT_BOT_R + SAUCER_FIT;  // recess that the pot foot sits in
SAUCER_FLOOR   = 2;                    // saucer floor thickness
PREVIEW_GAP = 2 * POT_TOP_R + 10;      // preview offset between pieces

// ================================================================
// MODULE: pot - tapered hollow shell, floor, drainage hole
// ================================================================
module pot() {
    difference() {
        cylinder(r1 = POT_BOT_R, r2 = POT_TOP_R, h = POT_H, $fn = 128);

        // Hollow interior, starting above the floor, open through the top
        translate([0, 0, FLOOR])
            cylinder(r1 = max(POT_BOT_R - WALL, 0.5),
                     r2 = POT_TOP_R - WALL,
                     h = POT_H - FLOOR + 2, $fn = 128);

        // Drainage hole through the floor
        if (DRAIN_R > 0)
            translate([0, 0, -1])
                cylinder(r = DRAIN_R, h = FLOOR + 2, $fn = 64);
    }
}

// ================================================================
// MODULE: saucer - shallow dish with a recess for the pot foot
// ================================================================
module saucer() {
    translate([PREVIEW_GAP, 0, 0])
    difference() {
        cylinder(r = SAUCER_R, h = SAUCER_H, $fn = 128);
        // Recess: the pot foot sits here, SAUCER_FIT clearance per side
        translate([0, 0, SAUCER_FLOOR])
            cylinder(r = SAUCER_RECESS_R, h = SAUCER_H - SAUCER_FLOOR + 1,
                     $fn = 128);
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(POT_BOT_R > WALL && POT_TOP_R > POT_BOT_R,
       "Pot needs POT_TOP_R > POT_BOT_R > WALL (upward taper).");
assert(POT_H > FLOOR, "POT_H must be greater than FLOOR.");
assert(DRAIN_R == 0 || DRAIN_R < POT_BOT_R - WALL,
       "DRAIN_R too large for the pot floor.");
assert(SAUCER_RECESS_R < SAUCER_R,
       "Saucer recess must be smaller than the saucer outer radius.");

echo(str("Pot: top r ", POT_TOP_R, ", bottom r ", POT_BOT_R, ", height ",
         POT_H, " mm; wall ", WALL, ", floor ", FLOOR,
         ", drain r ", DRAIN_R));
if (SAUCER_ON)
    echo(str("Saucer: r ", SAUCER_R, ", height ", SAUCER_H,
             " mm, recess r ", SAUCER_RECESS_R, " mm"));

// ================================================================
// ASSEMBLE based on PRINT_PART
// ================================================================
if (PRINT_PART == "pot" || PRINT_PART == "both")
    pot();

if ((PRINT_PART == "saucer" || PRINT_PART == "both") && SAUCER_ON)
    saucer();