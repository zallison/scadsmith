// ============================================================================
//  Snowman lamp for the Bambu Lab LED Lamp Kit 001 puck
// ============================================================================
//  Three printed parts:
//    part = "print" -> the body and the base, seperated ready to print.
//    part = "body"  -> the snowman (3 shelled spheres, open bottom chamber,
//                      decorations, fused knit beanie hat). Prints upright,
//                      flat cut rim on the bed. A BRIM is recommended
//                      (narrow annular foot). The hat needs no supports.
//    part = "base"  -> the puck cup: pocket opens UPWARD, so the puck drops
//                      straight in, no bridging, no supports.
//
//  Assembly:
//    1. Print both parts (white / natural PLA glows best; lower `wall` or
//       `glow_wall` toward 1.2 for more light transmission).
//    2. Drop the LED 001 puck (lens up) into the base cup pocket.
//    3. Run the USB cable out through the rectangular notch in the cup wall.
//    4. Set the snowman body on the cup: its flat rim rests on the cup rim,
//       the open chamber sits directly over the puck, light fills the body.
//       Gravity + rim-on-rim contact holds it; a dot of glue makes it
//       permanent.
//
//  Print notes:
//    - 0.4 mm nozzle, >= 2 perimeters on the chamber wall, no supports.
//    - Body foot is a narrow ring; use a brim.
//    - Arms (toggle below) are horizontal sticks: enable `arms` and use
//      supports if you want them.
//
//  Coordinate system: +Y is the front (nose/scarf tail side), the cable
//  notch is at the back (-Y).
// ============================================================================

/* [Part selection] */
// Which part to render/export
part = "print"; // [assembly, body, base, window, preview_with_puck, section]

/* [Puck fit - measure your LED 001 and adjust] */
puck_d = 60;          // puck diameter (LED Lamp Kit 001 ~60 mm)
puck_h = 12;          // puck height (ESTIMATE from listings - measure yours!)
fit_clearance = 0.4;  // radial clearance between puck and pocket wall

/* [Shell] */
wall = 2.0;           // shell thickness of the bottom sphere / chamber
glow_wall = 1.2;      // thinner shell for middle + head spheres (more glow)
base_h = 20;          // height of the base cup
pocket_depth = 16;    // puck pocket depth in the cup (puck_h + slack)

/* [Cable] */
cable_slot_w = 8;     // USB cable pass-through notch width
cable_slot_h = 8;     // notch height, measured from the pocket floor

/* [Window (optional)] */
window_d = 0;         // >0 cuts a diffuser window in the belly (front, +Y)

/* [Decoration] */
decoration = true;    // nose, eyes, buttons, scarf
arms = true;         // twig arms (horizontal - use supports if enabled)
hat = true;           // knit beanie fused to the head (prints without supports)
hat_t = 1.6;          // beanie fabric thickness over the head sphere
hat_phi = 50;         // cuff latitude: polar angle from head top, in degrees
hat_cuff_t = 2.6;     // cuff bead tube radius
pom_d = 14;           // pompom diameter
pom_lift = 3;         // pompom centre height above the head top

/* [Hidden] */
$fa = 3;
$fs = 0.5;
eps = 0.01;

// ---------------------------------------------------------------------------
// Derived geometry
// ---------------------------------------------------------------------------
pocket_d  = puck_d + 2 * fit_clearance;   // 60.8 with defaults
cup_od    = 68;                            // base cup outer diameter
base_wall = (cup_od - pocket_d) / 2;      // ~3.6 mm cup wall

// Snowman spheres: bottom truncated flat at z=0 (the chamber opening).
r1 = 48;  z1 = 34;                        // bottom sphere, cut at z=0
r2 = 34;  z2 = z1 + r1 + r2 - 0.35 * r2; // middle sphere center
r3 = 24;  z3 = z2 + r2 + r3 - 0.35 * r3; // head center

// Opening / chamber checks
open_r = sqrt((r1 - wall) * (r1 - wall) - z1 * z1); // inner radius at z=0
open_d = 2 * open_r;                                // ~62 mm chamber opening

assert(pocket_d > puck_d, "pocket must be wider than the puck");
assert(open_d > pocket_d, "body chamber opening must pass the pocket diameter");
assert(z1 > wall, "bottom sphere must be truncated above the shell floor");

echo(str("chamber opening diameter: ", open_d, " mm (puck ", puck_d, " mm)"));
echo(str("puck pocket: ", pocket_d, " x ", pocket_depth, " mm deep"));
echo(str("total height ~ ",
         z3 + r3 + (hat ? pom_lift + pom_d / 2 : 0), " mm"));

// Outer radius of the middle sphere at height z (for decoration placement).
function mid_r(z) = sqrt(max(0, r2 * r2 - (z - z2) * (z - z2)));

// ---------------------------------------------------------------------------
// Modules
// ---------------------------------------------------------------------------

// Snowman body: union of three solid spheres, hollowed by three solid inner
// spheres (one continuous light chamber), truncated flat at z=0.
module snowman_body() {
    difference() {
        union() {
            translate([0, 0, z1]) sphere(r = r1);
            translate([0, 0, z2]) sphere(r = r2);
            translate([0, 0, z3]) sphere(r = r3);
            if (decoration) decorations();
            if (hat) hat();
        }
        // light chamber cavities (connected: they overlap each other)
        translate([0, 0, z1]) sphere(r = r1 - wall);
        translate([0, 0, z2]) sphere(r = r2 - glow_wall);
        translate([0, 0, z3]) sphere(r = r3 - glow_wall);
        // flat cut: everything below z=0 (chamber opening)
        translate([0, 0, -100]) cube([400, 400, 200], center = true);
        // optional belly window (front wall only)
        if (window_d > 0)
            translate([0, 0, 14]) rotate([-90, 0, 0])
                cylinder(d = window_d, h = 80);
    }
}

// Carrot nose, coal eyes, buttons, scarf. +Y is the front.
module decorations() {
    // carrot nose: cone pointing +Y out of the head
    translate([0, r3 * 0.55, z3 - 2]) rotate([-90, 0, 0])
        cylinder(h = 20, r1 = 3.6, r2 = 0.6);
    // eyes: small spheres embossed ~1 mm on the head front
    for (sx = [-1, 1])
        translate([sx * 5.5, 22.0, z3 + 5]) sphere(r = 2.0);
    // buttons down the belly, seated on the sphere surface
    for (dz = [-10, 0, 10])
        translate([0, sqrt(max(0, r2 * r2 - dz * dz)) - 0.5, z2 + dz])
            sphere(r = 2.6);
    // scarf: torus around the neck + tail draping down the chest
    translate([0, 0, z2 + r2 * 0.82]) {
        rotate_extrude($fn = 72)
            translate([r2 * 0.62, 0]) circle(r = 3.0, $fn = 24);
        // tail: straight segment hugging the chest curvature
        translate([2, 0, 0]) rotate([0, 0, 0])
            translate([0, 31.5, -21]) rotate([25.4, 0, 0])
                cube([7, 3, 21]);
    }
    if (arms) {
        for (sx = [-1, 1])
            translate([sx * r2 * 0.8, 0, z2 + 4]) rotate([0, sx * 62, 0]) {
                cylinder(h = 28, r = 1.8);
                translate([0, 0, 18]) rotate([0, 35, 0]) cylinder(h = 10, r = 1.2);
            }
    }
}

// Knit beanie fused to the head: dome cap shell + cuff bead + pompom.
// Printable upright with the body, no supports: the cap is a polar cap of a
// sphere concentric with the head (its radius shrinks going up, so the outer
// surface never overhangs), the cuff is a small bead like the scarf, and the
// pompom meets the dome above its own equator. The cuff bead also buries the
// cap's downward-facing rim, so no ledge is exposed.
module hat() {
    // dome cap: shell between head surface and fabric surface, cap only
    intersection() {
        difference() {
            translate([0, 0, z3]) sphere(r = r3 + hat_t);
            translate([0, 0, z3]) sphere(r = r3);
        }
        translate([0, 0, z3 + (r3 + hat_t) * cos(hat_phi)])
            cylinder(r = r3 + hat_t + 5, h = r3 + hat_t);
    }
    // cuff bead around the cap rim, seated on the head surface
    rotate_extrude($fn = 72)
        translate([r3 * sin(hat_phi), z3 + r3 * cos(hat_phi)])
            circle(r = hat_cuff_t, $fn = 24);
    // pompom
    translate([0, 0, z3 + r3 + pom_lift]) sphere(r = pom_d / 2);
}

// Base cup: puck pocket opens upward, cable notch through the back wall.
module base_cup() {
    difference() {
        cylinder(d = cup_od, h = base_h);
        // pocket (opens upward at z = base_h)
        translate([0, 0, base_h - pocket_depth])
            cylinder(d = pocket_d, h = pocket_depth + eps);
        // cable notch: from the pocket floor up, through the back wall (-Y)
        translate([-cable_slot_w / 2, -cup_od / 2 - 1, base_h - pocket_depth])
            cube([cable_slot_w, base_wall + 4, cable_slot_h]);
    }
}

// Translucent window insert (press-fit plug + flange), printed flange-down.
module window_insert() {
    plug_d = window_d + 0.3; // slight press fit
    cylinder(d = window_d + 6, h = 1.5);                    // flange
    translate([0, 0, 1.5]) cylinder(d = plug_d, h = wall + 1); // plug
}

// Puck placeholder for previews (never exported to STL).
module puck_preview() {
    %cylinder(d = puck_d, h = puck_h);
}

// ---------------------------------------------------------------------------
// Part selection
// ---------------------------------------------------------------------------
if (part == "assembly") {
    base_cup();
    translate([0, 0, base_h]) snowman_body();
} else if (part == "print") {
    translate([1.5 * puck_d,0,0]) base_cup();
    snowman_body();
    
} else if (part == "body") {
    snowman_body();
} else if (part == "base") {
    base_cup();
} else if (part == "window") {
    window_insert();
} else if (part == "preview_with_puck") {
    base_cup();
    translate([0, 0, base_h - pocket_depth]) puck_preview();
    translate([0, 0, base_h]) snowman_body();
} else if (part == "section") {
    // cutaway for checking the chamber / puck fit (front half removed)
    difference() {
        union() {
            base_cup();
            translate([0, 0, base_h]) snowman_body();
        }
        translate([-200, 0, -50]) cube([400, 200, 400]);
    }
    translate([0, 0, base_h - pocket_depth]) puck_preview();
} else {
    assert(false, str("unknown part: ", part));
}