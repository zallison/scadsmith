// ============================================================
// RIPPLE - stacked halo discs for the LED Lamp Kit 001 puck.
//
// The base hides the puck: cavity opens downward, puck snaps
// in from below behind the lip. Light rises through a D40
// channel in the base and continues up a matching D40 shaft
// cut through every disc, so each 16 mm gap between the
// spiral-drifting discs gets direct light and glows as its own
// halo. Discs stay opaque; alignment is three pins each
// (slip fit), stacked by gravity - no fasteners, no supports.
//
// Parts: part = "base" | "disc0".."disc4" | "all"
// Filament: base opaque (black), discs opaque or translucent.
// ============================================================

include <led001_params.scad>

// --- Base ---
base_d = 100;
base_h = 26;

// --- Discs ---
disc_count = 5;
disc_d0    = 132;    // bottom disc diameter
disc_step  = -10;    // taper per disc
disc_t     = 8;      // disc thickness
gap        = 16;     // halo slot between discs
drift      = 4;      // spiral drift per disc (mm)
drift_step = 30;     // drift rotation per disc (deg)

// --- Alignment pins ---
pin_r      = 32;               // pin circle radius
pin_d      = 8;
pin_h      = gap + 6;          // spans the gap + 6 mm engagement
hole_d     = pin_d + 0.2;      // slip fit
hole_depth = 6;
pin_angles = [90, 210, 330];

// --- Light shaft ---
SHAFT_D = 40;    // base channel + through-disc column (pins clear at r32)

// Spiral centre offset of disc i
function disc_offset(i) = drift * [cos(i * drift_step), sin(i * drift_step)];
// Offset delta between disc i-1 and disc i (holes compensate for it)
function delta(i) = i == 0 ? [0, 0] : disc_offset(i) - disc_offset(i - 1);

// Z of disc i bottom face
function disc_z(i) = base_h + (i + 1) * gap + i * disc_t;

module pin_pattern() {
    for (a = pin_angles)
        translate([pin_r * cos(a), pin_r * sin(a), 0])
            cylinder(d = pin_d, h = pin_h);
}

module hole_pattern() {
    for (a = pin_angles)
        translate([pin_r * cos(a), pin_r * sin(a), -0.01])
            cylinder(d = hole_d, h = hole_depth + 0.01);
}

// --- Base: puck cavity opens downward (z=0 = desk side) ---
module base() {
    difference() {
        union() {
            cylinder(d = base_d, h = base_h);
            translate([0, 0, base_h]) pin_pattern();  // pins for disc 0
        }
        puck_cavity();
        // light channel: puck top face -> through base top
        translate([0, 0, lip_h + puck_h]) cylinder(d = SHAFT_D, h = base_h);
    }
}

// --- Disc i ---
module disc(i) {
    d = disc_d0 + i * disc_step;
    delta_i = delta(i);
    o = disc_offset(i);
    difference() {
        union() {
            cylinder(d = d, h = disc_t);
            if (i < disc_count - 1)
                translate([0, 0, disc_t]) pin_pattern();  // pins on top
        }
        // bottom holes, shifted to meet the pins below
        translate([-delta_i[0], -delta_i[1], 0]) hole_pattern();
        // central light shaft, offset in the disc frame so the stacked
        // discs line up into one straight column with the base channel
        translate([-o[0], -o[1], -1])
            cylinder(d = SHAFT_D, h = disc_t + 2);
    }
}

// --- Assembly (preview) ---
module assembly() {
    base();
    for (i = [0 : disc_count - 1]) {
        o = disc_offset(i);
        translate([o[0], o[1], disc_z(i)]) disc(i);
    }
}

// --- Export selection ---
part = "all";
show_ghost = false;
cutaway = false;   // preview: slice away y>0 to inspect the pocket

if (part == "base")       base();
else if (part == "all") {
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
} else if (part == "disc0") disc(0);
else if (part == "disc1") disc(1);
else if (part == "disc2") disc(2);
else if (part == "disc3") disc(3);
else if (part == "disc4") disc(4);