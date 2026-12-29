// =============================================================================
//  cartoony_elephant.scad — a chubby cartoon elephant figurine
//
//  Units: mm.  Z is up; Z = 0 is the ground and the elephant stands on it.
//  The elephant faces +Y (its tail is at -Y).
//
//  A stylised, rounded elephant built entirely from spheres and capsule hulls,
//  so the whole figurine is one smooth, watertight solid: a big head, big flat
//  ears, a trunk that hangs down and curls forward (a quadratic Bezier chain
//  of hull'd spheres), stubby legs with flat soles and toe nails, plus
//  optional tusks and a tufted tail.
//
//  PRINTING
//    - Print as modelled, standing on its four flat feet (Z = 0).  The feet
//      are cut flat at Z = 0 so they sit flush on the bed; a brim helps grip.
//    - The belly hangs between the legs, so print with supports under the
//      body and between the legs.  The ear undersides and the trunk are short
//      overhangs that usually print acceptably at this scale; add supports if
//      your printer struggles with them.
//    - No assembly — it is one piece.  Scale it in your slicer for a different
//      size; every knob below is in mm.
//
//  TUNING
//    - `ear_flare` / `ear_tilt` swing and lean the ears.
//    - `trunk_curl` bends the trunk tip: 0 hangs it straight down, 1 curls it
//      forward and up.
//    - `with_tusks`, `with_toenails`, `with_tail` toggle the extras for a
//      cleaner silhouette.
//    - The render echoes the approximate overall size.
// =============================================================================

// ---- body, head and legs ----------------------------------------------------
body_r    = 24;    // body sphere radius (scaled into an ellipsoid below)
body_sx   = 1.00;  // body width scale
body_sy   = 1.15;  // body length scale (front-to-back)
body_sz   = 0.95;  // body height scale
head_r    = 17;    // head radius
leg_r     = 7;     // leg / foot radius (stubby)
leg_h     = 14;    // ground clearance under the body
leg_span  = 13;    // half-distance between the left/right legs (X)
leg_gauge = 15;    // half-distance between the front/back legs (Y)

// ---- ears -------------------------------------------------------------------
ear_r     = 16;    // ear sphere radius (scaled flat below)
ear_w     = 1.00;  // ear width scale
ear_t     = 0.26;  // ear thickness scale
ear_h     = 1.05;  // ear height scale
ear_flare = 18;    // degrees the ears swing out and back
ear_tilt  = 10;    // degrees the ear tops lean outward

// ---- trunk ------------------------------------------------------------------
trunk_base_r = 5.5; // trunk radius where it meets the head
trunk_tip_r  = 3.0; // trunk radius at the tip
trunk_curl   = 1.0; // 0 = hangs straight down, 1 = tip curls forward/up

// ---- extras -----------------------------------------------------------------
with_tusks    = true;
tusk_r        = 2.2;
with_toenails = true;
toenail_r     = 2.0;
with_tail     = true;

$fn = 48;

// ---- derived geometry -------------------------------------------------------
body_rx = body_r * body_sx;
body_ry = body_r * body_sy;
body_rz = body_r * body_sz;
body_z  = leg_h + body_rz;         // body centre height
head_y  = body_ry * 0.80;          // head sits forward, over the chest
head_z  = body_z + head_r * 0.47;  // head sits up, above the body

// ---- trunk curve (quadratic Bezier in the YZ plane) -------------------------
function trunk_pt(t) =
    let (
        p0 = [0, head_y + head_r * 0.70, head_z - head_r * 0.25],
        p1 = [0, head_y + head_r * 0.95, head_z - head_r * 1.45],
        p2 = [0, head_y + head_r * (1.05 + 0.55 * trunk_curl),
              head_z - head_r * (1.75 - 0.55 * trunk_curl)]
    )
    (1 - t) * (1 - t) * p0 + 2 * t * (1 - t) * p1 + t * t * p2;

function trunk_radius(t) = trunk_base_r + (trunk_tip_r - trunk_base_r) * t;

// ---- parts ------------------------------------------------------------------
module leg(lx, ly) {
    hull() {
        translate([lx, ly, leg_r]) sphere(r = leg_r);
        translate([lx, ly, body_z - leg_r * 0.8]) sphere(r = leg_r * 1.15);
    }
}

module ear(side) {
    translate([side * head_r * 0.85, head_y - head_r * 0.20, head_z + head_r * 0.05])
        rotate([0, side * ear_tilt, -side * ear_flare])
            scale([ear_w, ear_t, ear_h])
                sphere(r = ear_r);
}

module trunk() {
    steps = 12;
    for (i = [0 : steps - 1])
        hull() {
            translate(trunk_pt(i / steps)) sphere(r = trunk_radius(i / steps));
            translate(trunk_pt((i + 1) / steps)) sphere(r = trunk_radius((i + 1) / steps));
        }
}

module eyes() {
    for (side = [-1, 1])
        translate([side * head_r * 0.44, head_y + head_r * 0.78, head_z + head_r * 0.28])
            sphere(r = head_r * 0.18);
}

module tusks() {
    for (side = [-1, 1])
        hull() {
            translate([side * head_r * 0.38, head_y + head_r * 0.55, head_z - head_r * 0.55])
                sphere(r = tusk_r);
            translate([side * head_r * 0.45, head_y + head_r * 1.05, head_z - head_r * 0.62])
                sphere(r = tusk_r * 0.7);
        }
}

module toenails() {
    for (lx = [-leg_span, leg_span], ly = [-leg_gauge, leg_gauge])
        for (dx = [-leg_r * 0.5, 0, leg_r * 0.5])
            translate([lx + dx, ly + leg_r * 0.78, leg_r * 0.62])
                sphere(r = toenail_r);
}

module tail() {
    hull() {
        translate([0, -body_ry * 0.92, body_z - body_rz * 0.15]) sphere(r = 3.6);
        translate([0, -body_ry * 1.12, body_z - body_rz * 0.45]) sphere(r = 2.8);
    }
    hull() {
        translate([0, -body_ry * 1.12, body_z - body_rz * 0.45]) sphere(r = 2.8);
        translate([0, -body_ry * 1.22, body_z - body_rz * 0.78]) sphere(r = 3.4);
    }
}

module elephant() {
    translate([0, 0, body_z]) scale([body_sx, body_sy, body_sz]) sphere(r = body_r);
    translate([0, head_y, head_z]) sphere(r = head_r);
    for (lx = [-leg_span, leg_span], ly = [-leg_gauge, leg_gauge]) leg(lx, ly);
    ear(+1);
    ear(-1);
    trunk();
    eyes();
    if (with_tusks) tusks();
    if (with_toenails) toenails();
    if (with_tail) tail();
}

// Stand on Z = 0: cut everything below the ground flat (the feet get soles).
intersection() {
    elephant();
    translate([0, 0, 1000]) cube([4000, 4000, 2000], center = true);
}

// ---- render notes ------------------------------------------------------------
approx_w = 2 * max(body_rx, head_r * 0.85 + ear_r * ear_w);
approx_d = body_ry * 1.25 + head_y + head_r * (1.05 + 0.55 * trunk_curl) + trunk_tip_r;
approx_h = head_z + head_r;
echo(str("cartoony elephant ~ ", approx_w, " W x ", approx_d, " D x ", approx_h, " H mm"));
echo("standing pose: brim on the feet, supports under the belly (see header)");