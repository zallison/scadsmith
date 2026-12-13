// ============================================================
// HALO - glowing ring lamp for the LED Lamp Kit 001 puck.
//
// A D150 ring stands in a cradle on an opaque pedestal. The
// puck lives in the pedestal (cavity opens downward, snaps in
// from below, hidden) and fires upward through a D40 light
// channel into a notch at the ring's bottom. Light fills the
// chamber behind the ring's translucent front face, so the
// whole annulus glows and the hardware stays invisible.
// A snap-on back cover closes the chamber.
//
// Parts: part = "ring" | "pedestal" | "cover" | "all"
// Print: ring face-down (glowing face lands on the bed),
// pedestal flat, cover disc-down. No supports anywhere.
// Filament: ring translucent white, pedestal + cover opaque.
// ============================================================

include <led001_params.scad>

// --- Ring ---
ring_od     = 150;
ring_id     = 108;
ring_depth  = 28;
front_t     = 1.6;    // translucent front face
rim_t       = 1.6;    // outer rim wall
chamber_d   = ring_od - 2 * rim_t;   // 146.8
notch_w     = 60;     // bottom light-inlet width
notch_depth = 14.6;   // notch reach into ring depth (front half)

// --- Pedestal ---
ped_d    = 90;
ped_h    = 25;
insert   = 12;        // how deep the ring bottom nests
groove_d = ring_od + 0.4;   // cradle curvature (0.2 radial clearance)
ear_t    = 7.6;       // cradle ear thickness (Y)
ear_h    = 12;        // cradle ear height above pedestal top
channel_d = 40;       // light channel from puck to ring notch

// --- Back cover ---
cover_t   = 3;
plug_od   = chamber_d + 0.2;  // 0.1 radial interference -> friction fit
plug_id   = plug_od - 4;
plug_h    = 4;

// Ring centre axis height above desk (pedestal-local coords)
groove_axis_z = ped_h - insert + groove_d / 2;   // 25 - 12 + 75.2 = 88.2

// Groove cut: concave cradle matching the ring's bottom arc.
// h = width along the ring's depth axis.
module groove_cut(h) {
    translate([0, 0, groove_axis_z])
        rotate([90, 0, 0])
            cylinder(d = groove_d, h = h, center = true);
}

// --- Ring (modelled flat: front face on bed at z=0, open back at z=ring_depth;
//      lamp bottom = +Y side after standing rotation) ---
module ring() {
    difference() {
        cylinder(d = ring_od, h = ring_depth);
        // chamber behind the front face, open at the back
        translate([0, 0, front_t]) cylinder(d = chamber_d, h = ring_depth);
        // centre hole all the way through
        translate([0, 0, -0.1]) cylinder(d = ring_id, h = ring_depth + 0.2);
        // bottom light-inlet notch (lamp bottom): starts behind the
        // emitter face so the face stays one full glowing annulus;
        // light still enters from the cradle gap below the ring
        translate([-notch_w / 2, ring_id / 2 - 4, front_t])
            cube([notch_w, ring_od, notch_depth - front_t]);
    }
}

// --- Pedestal: puck cavity opens downward (z=0 = desk side) ---
module pedestal() {
    difference() {
        union() {
            cylinder(d = ped_d, h = ped_h);
            // cradle ears: keep the ring from tipping or sliding in Y
            translate([-38,  (ring_depth + 0.8) / 2, ped_h])
                cube([76, ear_t, ear_h]);
            translate([-38, -(ring_depth + 0.8) / 2 - ear_t, ped_h])
                cube([76, ear_t, ear_h]);
        }
        groove_cut(ring_depth + 0.8);   // cradle for the ring bottom
        puck_cavity();                  // puck snaps in from below
        // light channel: puck top face -> through cradle floor
        // (top stays below the cradle ears at z = ped_h)
        translate([0, 0, lip_h + puck_h]) cylinder(d = channel_d, h = 8);
    }
}

// --- Back cover: disc + friction plug into the rim bore ---
module cover() {
    union() {
        cylinder(d = ring_od, h = cover_t);
        translate([0, 0, -plug_h])
            difference() {
                cylinder(d = plug_od, h = plug_h);
                translate([0, 0, -0.1]) cylinder(d = plug_id, h = plug_h + 0.2);
            }
    }
}

// --- Assembly (preview) ---
module assembly() {
    pedestal();
    // ring stands: front face toward -Y, centred on the cradle
    translate([0, -ring_depth / 2, groove_axis_z])
        rotate([-90, 0, 0]) ring();
    // back cover on the ring's back face
    translate([0, ring_depth / 2, groove_axis_z])
        rotate([-90, 0, 0]) cover();
}

// --- Export selection ---
part = "all";
show_ghost = false;
cutaway = false;   // preview: slice away y>0 to inspect the pocket

if (part == "ring")          ring();
else if (part == "pedestal") pedestal();
else if (part == "cover")
    // flip for printing: disc on the bed, friction plug pointing up
    translate([0, 0, cover_t]) rotate([180, 0, 0]) cover();
else {
    if (cutaway)
        difference() {
            assembly();
            translate([-200, 0, -10]) cube([400, 200, 400]);
        }
    else assembly();
    if (show_ghost) {
        ghost_puck();
        ghost_cable();
    }
}