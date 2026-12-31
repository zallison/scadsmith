// ================================================================
// SIMPLE TUMBLER / CUP - straight-walled drinking cup, optional handle
// Single piece, print-friendly. OpenSCAD: Z is up. Units: mm.
//
// PRINTING
//   Prints as modelled: flat bottom on the bed, open top up; the body needs
//   no supports. The optional handle is a vertical loop on the side; its
//   underside and the roof over the handle hole overhang past 45 degrees -
//   add a little support under the loop, or keep HANDLE_R modest and accept
//   minor sag. A brim helps if the cup is tall.
// ================================================================

// ===== USER SETTINGS (edit these) =====
CUP_R    = 40;    // outer radius in mm
CUP_H    = 90;    // cup height in mm
WALL     = 2;     // wall thickness in mm
FLOOR    = 2;     // solid base thickness in mm

// ===== HANDLE (optional) =====
HANDLE       = true;  // add a side handle
HANDLE_R     = 18;    // handle loop radius in mm
HANDLE_TUBE  = 5;     // handle tube (rod) radius in mm

// ===== DERIVED VALUES =====
// Keep the handle loop within the cup's height
HANDLE_Z0 = CUP_H / 2;  // handle centred on the cup's mid-height

// ================================================================
// MODULE: cup body - hollow cylinder, solid floor, open top
// ================================================================
module cup_body() {
    difference() {
        cylinder(r = CUP_R, h = CUP_H, $fn = 128);
        translate([0, 0, FLOOR])
            cylinder(r = CUP_R - WALL, h = CUP_H - FLOOR + 2, $fn = 128);
    }
}

// ================================================================
// MODULE: handle - a vertical semicircular loop on the +X side,
// swept from spheres so it stays watertight and blends into the wall.
// ================================================================
module handle() {
    N = 28;  // segments along the loop
    for (i = [0 : N - 1]) {
        a0 = -90 + 180 * i / N;
        a1 = -90 + 180 * (i + 1) / N;
        hull() {
            translate([CUP_R + HANDLE_R * cos(a0), 0,
                       HANDLE_Z0 + HANDLE_R * sin(a0)])
                sphere(r = HANDLE_TUBE, $fn = 24);
            translate([CUP_R + HANDLE_R * cos(a1), 0,
                       HANDLE_Z0 + HANDLE_R * sin(a1)])
                sphere(r = HANDLE_TUBE, $fn = 24);
        }
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(CUP_R > WALL, "CUP_R must be greater than WALL.");
assert(CUP_H > FLOOR, "CUP_H must be greater than FLOOR.");
assert(!HANDLE || (HANDLE_R + HANDLE_TUBE < CUP_H / 2),
       "Handle loop too tall for the cup; reduce HANDLE_R or raise CUP_H.");
assert(!HANDLE || (HANDLE_R + HANDLE_TUBE < CUP_R),
       "Handle loop radius large relative to cup; reduce HANDLE_R.");

echo(str("Cup: r ", CUP_R, ", height ", CUP_H, " mm; wall ", WALL,
         ", floor ", FLOOR));
if (HANDLE)
    echo(str("Handle: loop r ", HANDLE_R, ", tube r ", HANDLE_TUBE,
             " mm on the +X side"));

// ================================================================
// RENDER
// ================================================================
union() {
    cup_body();
    if (HANDLE)
        handle();
}