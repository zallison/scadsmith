// =====================================================================
//  SCI-FI XBOX SERIES X CONTROLLER STAND  —  "Reactor Dock"
//
//  * ONE manifold solid — exports a single watertight STL, prints as one
//    piece, no assembly, no supports (every overhang <= 45 degrees).
//  * Up to 4 colors: the model is built from four painted zones (see
//    col_hull / col_steel / col_cyan / col_amber below). The zones are
//    only a guide — paint them in your slicer (or as AMS/paint regions)
//    however you like; the geometry itself is one solid.
//
//  How it holds the controller securely:
//    - the two grip tips drop into rounded notches in the grip towers
//      (prevents sliding / tipping fore-aft and side-to-side),
//    - small front stop-ridges on each tower block the grips from
//      creeping forward,
//    - the controller body leans back against the raked back wall,
//      so gravity keeps it seated (lift straight up to remove).
//
//  Render STL  : openscad -o out/stand.stl sci_fi_xbox_stand.scad
//  Preview PNG : openscad -o out/stand_preview.png --imgsize=1600,1200 \
//                  --viewall --autocenter --colorscheme=Tomorrow \
//                  sci_fi_xbox_stand.scad
//
//  Fit tuning (controllers vary a little between batches):
//    grip_span : distance between grip centres in the notches (112)
//    grip_r    : radius under the grips (17)
//    wall_y0   : back-wall position; smaller = wall closer to the grips
//                (controller leans back more), larger = further away.
//    tilt      : back-wall rake angle.
//  The translucent controller in preview is a rough fit proxy (%), it
//  is never exported to STL.
// =====================================================================

$fn = 48;

// ---- paint zones (colors are preview/paint guides only) ----
col_hull  = "#23272e"; // A: armor hull  — base slab, back wall, gussets, wings
col_steel = "#4a525e"; // B: grip towers — cradle posts + stop ridges
col_cyan  = "#39d0d8"; // C: glow trim   — wall top strip + reactor core badge
col_amber = "#e8b13c"; // D: tail fins   — the two raked fins on the wall top

// ---- controller fit (Xbox Series X) ----
ctrl_w    = 155;  // overall controller width (reference only)
grip_span = 112;  // distance between the two grip tips
grip_r    = 17;   // radius under the grips
fit       = 1.5;  // notch clearance around the grips

// ---- base slab ----
base_w   = 210;
base_d   = 140;
base_h   = 10;
base_cut = 30;    // octagon corner chamfer
bevel_h  = 2;     // chamfered top edge height

// ---- grip towers ----
post_w       = 52;  // X size at the bottom
post_d       = 46;  // Y size at the bottom
post_h       = 26;  // height above the base top
post_y       = -10; // front-back position of the notches
notch_depth  = 10;  // how deep the grip sits

// ---- back wall ----
tilt        = 15;   // rake from vertical, degrees
wall_w      = 172;
wall_back_y = 62;   // vertical back face
wall_h      = 92;   // height above the base top
wall_y0     = 24;   // front face y at the base top (fit tuning knob)

// ---- wall diamond lattice (engraved grooves on the raked face) ----
d_half   = 16;   // half-diagonal of a diamond (mm)
d_pitch  = 20;   // horizontal centre spacing
d_row    = 17;   // vertical row spacing (rows offset => overlapping)
d_line   = 2.0;  // groove width
d_depth  = 1.0;  // engrave depth into the face
d_margin = 10;   // keep-out from the face edges

// =====================================================================

module rounded_rect(w, d, r) {
    hull() for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (w/2 - r), sy * (d/2 - r)]) circle(r = r);
}

// Extrude a 2D profile given in (y, z) coordinates along +X.
module extrude_x(points, x0, x1) {
    translate([x0, 0, 0]) rotate([90, 0, 90])
        linear_extrude(height = x1 - x0) polygon(points);
}

module octagon2d(w, d, cut) {
    polygon([
        [-w/2 + cut, -d/2], [ w/2 - cut, -d/2],
        [ w/2, -d/2 + cut], [ w/2,  d/2 - cut],
        [ w/2 - cut,  d/2], [-w/2 + cut,  d/2],
        [-w/2,  d/2 - cut], [-w/2, -d/2 + cut]
    ]);
}

// rounded-end engraving slot from (x1,y1) to (x2,y2)
module conduit_slot(x1, y1, x2, y2) {
    hull() {
        translate([x1, y1, 0]) cylinder(r = 1.6, h = 3);
        translate([x2, y2, 0]) cylinder(r = 1.6, h = 3);
    }
}

// ---------------- zone A: armor hull (base, wall, gussets, wings) ----
module hull_body() {
    union() {
        // main slab with chamfered top edge
        linear_extrude(height = base_h - bevel_h) octagon2d(base_w, base_d, base_cut);
        translate([0, 0, base_h - bevel_h])
            linear_extrude(height = bevel_h, scale = 0.965)
                octagon2d(base_w, base_d, base_cut);

        // swept side pads (front corners)
        for (sx = [-1, 1]) translate([0, 0, base_h])
            linear_extrude(height = 8, scale = 0.55)
                translate([sx * 93, -24])
                    polygon([[sx * -7, -18], [sx * 7, -2], [sx * 7, 14], [sx * -7, 20]]);

        // 45-degree buttress gussets under the wall sides
        for (s = [-1, 1])
            extrude_x([[18, base_h], [wall_back_y, base_h], [wall_back_y, base_h + 44]],
                      s * 85 - (s > 0 ? 0 : 8), s * 85 + (s > 0 ? 8 : 0));

        // raked back wall (front face cut by a tilted half-space)
        difference() {
            translate([-wall_w/2, wall_y0 - 6, base_h])
                cube([wall_w, wall_back_y - wall_y0 + 6, wall_h]);
            translate([0, wall_y0, base_h]) rotate([-tilt, 0, 0])
                translate([-300, -400, -300]) cube([600, 400, 600]);
        }
    }
}

// ---------------- zone B: grip towers ----------------
module grip_towers() {
    difference() {
        union() {
            for (sx = [-1, 1]) {
                translate([sx * grip_span/2, post_y, base_h - 0.5])
                    linear_extrude(height = post_h + 0.5, scale = 0.9)
                        rounded_rect(post_w, post_d, 8);
                // front stop ridge (45-degree underside, vertical front face)
                extrude_x([
                    [post_y - 20, 26], [post_y - 25, 31],
                    [post_y - 25, 36], [post_y - 20, 36]
                ], sx * grip_span/2 - 17, sx * grip_span/2 + 17);
            }
        }
        // grip notches: rounded valley across each tower top
        for (sx = [-1, 1])
            translate([sx * grip_span/2, post_y,
                       base_h + post_h - notch_depth + grip_r + fit])
                rotate([0, 90, 0])
                    cylinder(r = grip_r + fit, h = post_w + 10, center = true);
    }
}

// ---------------- zone C: glow trim ----------------
module glow_trim() {
    // strip along the wall top edge
    translate([-70, 51, base_h + wall_h - 0.5]) cube([140, 7.5, 3.5]);
    // reactor core badge in the recessed base circle
    translate([0, -50, base_h - 2.0]) cylinder(r = 8, h = 2.5, $fn = 6);
}

// ---------------- zone D: tail fins ----------------
module tail_fins() {
    for (s = [-1, 1])
        extrude_x([[52, base_h + wall_h - 1], [wall_back_y, base_h + wall_h - 1],
                   [wall_back_y, base_h + wall_h + 16], [57, base_h + wall_h + 6]],
                  s * 62 - 3, s * 62 + 3);
}

// one diamond groove outline (ring between two 45-degree squares)
module diamond_ring_2d() {
    s = d_half * sqrt(2);   // square side for the target half-diagonal
    difference() {
        rotate(45) square(s, center = true);
        rotate(45) square(s - 2 * d_line, center = true);
    }
}

// engraved crossed-diamond lattice on the raked wall front face
module wall_diamonds() {
    // clip bounds sit 0.3/0.4 off the lattice's 0.5 mm node grid: a clip
    // line running exactly through a node vertex degenerates the boolean
    v0 = 6.3;   // first row above the base
    v1 = 87.6;  // stop below the top trim
    translate([0, wall_y0, base_h]) rotate([-tilt, 0, 0])
        translate([0, d_depth, 0]) rotate([90, 0, 0])
            linear_extrude(height = d_depth + 0.5)
                intersection() {
                    union() for (j = [-1 : 6], i = [-5 : 5])
                        translate([i * d_pitch + (j % 2 ? d_pitch / 2 : 0), j * d_row])
                            diamond_ring_2d();
                    translate([0, (v0 + v1) / 2])
                        square([wall_w - 2 * d_margin + 0.6, v1 - v0], center = true);
                }
}

// ---------------- engravings & cuts (no color) ----------------
module engravings() {
    wall_diamonds();
    translate([0, 0, base_h - 1.5]) {
        // recessed reactor-core circle
        translate([0, -50, 0]) cylinder(r = 20.5, h = 3);
        translate([0, -50, 0]) {
            conduit_slot(0, -20, 0, 0);    // core -> front edge
            conduit_slot(-50, 20, 0, 0);   // core -> left tower
            conduit_slot( 50, 20, 0, 0);   // core -> right tower
        }
    }
    // lightening pocket in the wall back (keeps a >= 5.5 mm front shell)
    hull() for (sx = [-1, 1], z = [26, 78])
        translate([sx * 52, wall_back_y - 12, z]) rotate([-90, 0, 0])
            cylinder(r = 8, h = 20);
    // hex panel recesses on the pocket floor
    for (x = [-34, 0, 34])
        translate([x, wall_back_y - 13.5, 56]) rotate([-90, 0, 0])
            cylinder(r = 9, h = 3, $fn = 6);
}

// ---------------- the one manifold piece ----------------
module stand() {
    union() {
        color(col_hull)
            difference() {
                hull_body();
                engravings();
            }
        color(col_steel) grip_towers();
        color(col_cyan)  glow_trim();
        color(col_amber) tail_fins();
    }
}

// ---------------- rough controller fit proxy (preview only) ----------------
module controller_proxy() {
    // body
    translate([0, 2, 34]) rotate([-tilt, 0, 0])
        translate([0, -26, 0]) linear_extrude(height = 100) rounded_rect(148, 52, 14);
    // grips
    for (sx = [-1, 1])
        translate([sx * grip_span/2, post_y, 26 + grip_r])
            rotate([-tilt, sx * 12, 0])
                translate([0, 0, -31]) cylinder(r = grip_r, h = 62);
}

show_proxy = true;  // rough controller silhouette in preview (never exported)

stand();
if ($preview && show_proxy) controller_proxy();