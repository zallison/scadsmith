// =============================================================================
//  led001_base.scad — reusable puck cup for the Bambu Lab LED Lamp Kit 001
//
//  Any lamp built around the ~60 mm LED 001 puck repeats this base: the
//  pocket opens UPWARD, so the puck drops straight in — no bridging, no
//  supports. Origin: cup bottom center, z = 0 on the bed; the cup grows +Z.
//  Optional cable pass-through notch in the back wall (-Y), from the pocket
//  floor up (cable_w = 0 disables it).
//
//  Print upright as modeled, no supports; white / natural PLA looks best.
// =============================================================================

// Pocket diameter for a puck of `puck_d` with radial `fit_clearance`.
// Projects use this for their own asserts/echoes instead of re-deriving it.
function led001_pocket_d(puck_d = 60, fit_clearance = 0.4) =
    puck_d + 2 * fit_clearance;

// Puck cup: pocket opens upward at z = base_h; optional cable notch at -Y.
module led001_base(puck_d = 60, fit_clearance = 0.4,
                   base_h = 20, pocket_depth = 16, cup_od = 68,
                   cable_w = 0, cable_h = 0) {
    pocket_d  = led001_pocket_d(puck_d, fit_clearance);
    base_wall = (cup_od - pocket_d) / 2;
    eps = 0.01;

    assert(pocket_d > puck_d, "led001_base: pocket must be wider than the puck");
    assert(cup_od > pocket_d, "led001_base: cup must be wider than its pocket");

    difference() {
        cylinder(d = cup_od, h = base_h);
        // pocket (opens upward at z = base_h)
        translate([0, 0, base_h - pocket_depth])
            cylinder(d = pocket_d, h = pocket_depth + eps);
        // cable notch: from the pocket floor up, through the back wall (-Y)
        if (cable_w > 0)
            translate([-cable_w / 2, -cup_od / 2 - 1, base_h - pocket_depth])
                cube([cable_w, base_wall + 4, cable_h]);
    }
}