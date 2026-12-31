// ================================================================
// SIMPLE WALL HOOK - mounting plate + upward-angled hook
// Single piece, prints back-plate-down with no supports.
// OpenSCAD: Z is up. Units: mm.
//
// PRINTING / USE
//   Prints as modelled: the flat back plate lies on the bed and the hook
//   rises from it. The plate, screw holes and hook base are support-free,
//   but the crook's underside (the inner side of the curve, from mid-curve
//   to the tip) overhangs past 45 degrees - print with a little support
//   under the hook; a few small blocks are enough.
//   In use, stand the plate upright against the wall: the hook then points
//   out and its tip curves up to catch coats/keys. Screw holes go through
//   the plate into the wall. A brim is not usually needed; the plate's
//   footprint is stable.
// ================================================================

// ===== USER SETTINGS (edit these) =====
PLATE_W   = 40;    // plate width  (X) in mm
PLATE_H   = 60;    // plate height (Y, becomes vertical in use) in mm
PLATE_T   = 5;     // plate thickness in mm
HOOK_R    = 20;    // hook curve radius in mm
HOOK_TUBE = 4;     // hook rod (tube) radius in mm
SCREW_R   = 2.2;   // screw-hole radius in mm (0 = no holes); ~M4 clearance

// ===== DERIVED VALUES =====
// Hook rises from the plate's top face and curves toward +Y (the plate's
// "up" edge once it is stood against the wall).
HOOK_BASE_Y = PLATE_H / 2 - HOOK_R - HOOK_TUBE;  // keep the hook on the plate

// ================================================================
// MODULE: back plate - flat slab on the bed, optional screw holes
// ================================================================
module back_plate() {
    difference() {
        translate([0, 0, PLATE_T / 2])
            cube([PLATE_W, PLATE_H, PLATE_T], center = true);
        if (SCREW_R > 0) {
            // Two holes near the top and bottom edges, through the thickness
            for (s = [-1, 1])
                translate([0, s * (PLATE_H / 2 - 8), -1])
                    cylinder(r = SCREW_R, h = PLATE_T + 2, $fn = 32);
        }
    }
}

// ================================================================
// MODULE: hook - a quarter-arc rod rising from the plate and curving
// toward +Y, swept from spheres so it stays watertight.
// ================================================================
module hook() {
    N = 24;  // segments along the arc
    // Arc centre sits at (0, HOOK_BASE_Y + HOOK_R, PLATE_T): the rod starts
    // on the plate going +Z and bends over toward +Y.
    for (i = [0 : N - 1]) {
        t0 = 90 * i / N;          // 0..90 degrees
        t1 = 90 * (i + 1) / N;
        hull() {
            arc_point(t0);
            arc_point(t1);
        }
    }
}

// Point on the hook arc at angle t (degrees), measured from the plate.
module arc_point(t) {
    // Start on the plate top (z=PLATE_T) heading +Z, curving toward +Y.
    translate([0,
               HOOK_BASE_Y + HOOK_R * (1 - cos(t)),
               PLATE_T + HOOK_R * sin(t)])
        sphere(r = HOOK_TUBE, $fn = 24);
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(PLATE_W > 0 && PLATE_H > 0 && PLATE_T > 0,
       "Plate dimensions must be > 0.");
assert(HOOK_R > 0 && HOOK_TUBE > 0, "HOOK_R and HOOK_TUBE must be > 0.");
assert(PLATE_T >= HOOK_TUBE,
       "PLATE_T must be >= HOOK_TUBE so the hook base stays on the bed.");
assert(HOOK_BASE_Y > -PLATE_H / 2 + HOOK_TUBE,
       "Hook does not fit on the plate; reduce HOOK_R or raise PLATE_H.");
assert(SCREW_R == 0 || SCREW_R < PLATE_W / 2 - 2,
       "SCREW_R too large for the plate width.");

echo(str("Hook plate: ", PLATE_W, " x ", PLATE_H, " x ", PLATE_T,
         " mm; screw r ", SCREW_R));
echo(str("Hook: curve r ", HOOK_R, ", rod r ", HOOK_TUBE,
         " mm, rising from the plate and curving toward +Y"));

// ================================================================
// RENDER
// ================================================================
union() {
    back_plate();
    hook();
}