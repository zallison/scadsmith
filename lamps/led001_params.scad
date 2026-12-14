// ============================================================
// Shared parameters & modules - lamps for the Bambu Lab
// LED Lamp Kit 001 (MH001) puck light.
//
// Puck: D59 x 8 mm, 5 V / 3 W warm white, 1.5 m USB cable
// with inline switch. Mount style: press-fit pocket + snap lip.
// ============================================================

// --- Hardware ---
puck_d       = 59;
puck_h       = 8;

// --- Pocket / snap lip ---
fit          = 0.4;                 // diametral print clearance
pocket_d     = puck_d + fit;        // 59.4
pocket_depth = puck_h + 0.6;        // 8.6  (axial room behind lip)
lip_h        = 1.2;                 // throat height
lip_overhang = 0.9;                 // radial snap interference
throat_d     = puck_d - 2*lip_overhang;  // 57.2
mouth_ch     = 1.0;                 // lead-in chamfer height

// --- Cable & vents (radial slots through the pocket wall) ---
cable_w      = 7;
cable_h      = 4;
cable_z      = 1.0;                 // notch start above mouth face
vent_w       = 12;
vent_h       = 3;
slot_len     = 70;                  // slot length from pocket axis
// Decorative vent ring: slots every vent_every deg around the pocket,
// cable sector skipped. vent_every = 0 keeps a single vent at vent_angle.
vent_every     = 45;                // degrees between ring slots
vent_round     = true;              // stadium (pill) slot ends
vent_skip_cable = 20;               // keep clear of the cable notch (+X)
vent_angle     = 180;               // single-vent position (vent_every = 0)

// Cavity runs lip_h + pocket_depth from the mouth face
cavity_depth = lip_h + pocket_depth; // 9.8

// Vent ring slot angles: every vent_every deg, skipping the cable sector
// near +X (0 deg). vent_every = 0 -> legacy single vent at vent_angle.
vent_angles = vent_every > 0
    ? [for (i = [0 : max(0, ceil(360 / vent_every) - 1)])
         let (a = i * vent_every)
         if (min(a, 360 - a) >= vent_skip_cable) a]
    : [vent_angle];

echo(str("vent slots: ", len(vent_angles),
         vent_every > 0 ? str(" @ ", vent_every, " deg")
                        : str(" (single @ ", vent_angle, " deg)")));

$fn = 96;

// ------------------------------------------------------------
// puck_cavity(): void for the puck.
// Origin = mouth (insertion) face, cavity extends in +Z.
// Cable notch exits toward +X; vents form a ring every vent_every
// deg with the cable sector skipped (single vent at vent_angle
// when vent_every = 0).
//
//   difference() { host_body(); puck_cavity(); }
//
// Seated puck occupies z = lip_h .. lip_h + puck_h.
// ------------------------------------------------------------
module puck_cavity() {
    union() {
        // lead-in chamfer at the mouth
        cylinder(d1 = pocket_d + 2, d2 = throat_d, h = mouth_ch);
        // snap throat
        translate([0, 0, mouth_ch])
            cylinder(d = throat_d, h = lip_h - mouth_ch + 0.01);
        // pocket
        translate([0, 0, lip_h])
            cylinder(d = pocket_d, h = pocket_depth);
        // cable notch (radial, +X)
        translate([0, -cable_w/2, lip_h + cable_z])
            cube([slot_len, cable_w, cable_h]);
        // vent ring (radial slots, cable sector skipped)
        vent_ring();
    }
}

// ------------------------------------------------------------
// vent_slot(): one radial vent slot along +X, centred in the
// pocket depth. vent_round = true -> stadium (pill) cross-section;
// false -> square window (legacy shape).
// ------------------------------------------------------------
module vent_slot() {
    translate([0, 0, lip_h + pocket_depth / 2]) {
        if (vent_round)
            hull() {
                for (s = [-1, 1])
                    translate([0, s * (vent_w - vent_h) / 2, 0])
                        rotate([0, 90, 0]) cylinder(d = vent_h, h = slot_len);
            }
        else
            translate([0, -vent_w / 2, -vent_h / 2])
                cube([slot_len, vent_w, vent_h]);
    }
}

module vent_ring() {
    for (a = vent_angles)
        rotate([0, 0, a]) vent_slot();
}

// Ghost puck - preview aid only. STL exports never set
// show_ghost, so this is never part of an exported part.
module ghost_puck() {
    color("limegreen", 0.6)
        translate([0, 0, lip_h]) cylinder(d = puck_d, h = puck_h);
}

module ghost_cable() {
    color("gray", 0.6)
        translate([puck_d/2 - 3, 0, lip_h + cable_z + cable_h/2])
            rotate([0, 90, 0]) cylinder(d = 3.5, h = slot_len);
}