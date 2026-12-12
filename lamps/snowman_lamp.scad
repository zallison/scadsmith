// ============================================================================
//  Snowman lamp for the Bambu Lab LED Lamp Kit 001 puck
// ============================================================================
//  Two printed parts:
//    part = "body"  -> the snowman (3 shelled spheres, open bottom chamber,
//                      decorations, fused knit beanie hat, pin-hole ring that
//                      casts a dappled light pattern on the table, plus
//                      recessed snowflake glow spots that brighten when the
//                      lamp is on). Prints upright, flat cut rim on the bed.
//                      A BRIM is recommended (narrow annular foot). The hat,
//                      pin holes and flake recesses need no supports.
//    part = "base"  -> the puck cup: pocket opens UPWARD, so the puck drops
//                      straight in, no bridging, no supports.
//    part = "print" -> both parts side by side on one bed, each at z=0
//                      (body's flat rim and the cup floor on the bed).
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
part = "assembly"; // [assembly, body, base, print, preview_with_puck, section]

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
cable_slot_w = 6;     // USB cable pass-through notch width
cable_slot_h = 6;     // notch height, measured from the pocket floor

/* [Pin holes (light pattern)] */
pin_holes = true;     // ring of pin holes in the lower bottom sphere
pin_d = 2.5;          // hole diameter
pin_count = 24;       // holes around the circumference
pin_z = 7;            // hole centre height above the foot (z=0)
pin_tilt = 25;        // downward tilt of the holes from horizontal (deg)

/* [Snowflake glow spots] */
flakes = true;          // recessed flakes: faint unlit, brighter when lit
flake_s = 7;            // flake radius (mm)
flake_depth_low = 0.6;  // recess depth on the bottom sphere (wall 2.0)
flake_depth_glow = 0.45; // recess depth on middle + head (wall 1.2)

/* [Decoration] */
decoration = true;    // nose, eyes, buttons, scarf
arms = false;         // twig arms (horizontal - use supports if enabled)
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
assert(pin_z > pin_d && pin_z < z1,
       "pin-hole ring must sit on the lower bottom sphere, clear of the foot");
assert(flake_depth_low < wall - 0.5,
       "flake recess must leave a printable wall on the bottom sphere");
assert(flake_depth_glow < glow_wall - 0.5,
       "flake recess must leave a printable wall on middle/head");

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
        // pin-hole ring: light escapes tilted downward and lands on the
        // table around the lamp, casting a dappled pattern. Each cutter is
        // aimed through the outer surface point at pin_z so the bore always
        // pierces the wall cleanly.
        if (pin_holes)
            for (i = [0 : pin_count - 1])
                rotate([0, 0, i * 360 / pin_count])
                    translate([0,
                               sqrt(r1 * r1 - (z1 - pin_z) * (z1 - pin_z)),
                               pin_z])
                        rotate([-(90 + pin_tilt), 0, 0])
                            cylinder(d = pin_d, h = 40, center = true);
        // recessed snowflake glow spots (faint unlit, brighter when lit)
        if (flakes) snowflake_spots();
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

// One 6-fold snowflake as a 2D profile: hub, six spokes, side twigs.
module snowflake_2d(s) {
    circle(r = s * 0.20, $fn = 24);
    for (i = [0:5]) rotate([0, 0, i * 60]) {
        translate([0, s * 0.50]) square([s * 0.12, s * 0.80], center = true);
        for (t = [0.62, 0.85]) for (m = [-1, 1])
            translate([0, s * t]) rotate([0, 0, m * 45])
                square([s * 0.10, s * 0.34], center = true);
    }
}

// Recessed snowflake at (az, el) on the sphere centred at zc with radius R.
// The recess floor follows the sphere at R - depth, so the wall is uniformly
// thinner under the flake: barely visible unlit, visibly brighter when the
// lamp is on. The prism is aimed along the sphere normal, so the flake lies
// flat on the curved surface without clipping at its edges.
module flake_spot(zc, R, az, el, depth) {
    translate([0, 0, zc]) rotate([0, 0, az]) rotate([0, 90 - el, 0])
        difference() {
            translate([0, 0, R - depth - 5])
                linear_extrude(height = depth + 10)
                    snowflake_2d(flake_s);
            sphere(r = R - depth);
        }
}

// A few flakes per sphere level, clear of face, scarf, buttons and pin holes.
module snowflake_spots() {
    // bottom sphere: above the pin-hole ring (which sits at el ~ -34 deg)
    flake_spot(z1, r1,  20, 15, flake_depth_low);
    flake_spot(z1, r1, 140,  5, flake_depth_low);
    flake_spot(z1, r1, 260, 20, flake_depth_low);
    // middle sphere: sides and back, clear of buttons (+Y) and scarf tail
    flake_spot(z2, r2, 120, 35, flake_depth_glow);
    flake_spot(z2, r2, 220, 30, flake_depth_glow);
    flake_spot(z2, r2, 300, 25, flake_depth_glow);
    // head: back and sides, clear of the face (+Y) and hat cuff (el 40)
    flake_spot(z3, r3, 160, 30, flake_depth_glow);
    flake_spot(z3, r3, 260, 20, flake_depth_glow);
    flake_spot(z3, r3,  20, 25, flake_depth_glow);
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
} else if (part == "body") {
    snowman_body();
} else if (part == "base") {
    base_cup();
} else if (part == "print") {
    // one print job: both parts flat on the bed at z=0, side by side
    translate([1.5 * cup_od, 0, 0]) base_cup();
    snowman_body();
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