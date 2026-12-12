// =============================================================================
//  ceiling_vent.scad — parametric ceiling vent COVER PLATE, split into
//  independently-settable slots (each left / right / down / closed)
//
//  Units: mm.  Z = 0 is the room-side face; the plate grows in +Z toward the
//  ceiling.  No flange, no plenum box, no duct collar — just the cover:
//  perimeter frame + slot dividers + a seat rib, with louver blades snapping
//  into bearings in the front/back walls and blank panels dropping onto the
//  seat rib for closed slots.
//
//  PARTS
//    cover_plate   frame + dividers + seat rib + bearings   (prints face-down)
//    blades        n_parts x blades_per_slot louvers        (print flat)
//    panels        optional blank panels for closed slots   (engravable)
//
//  ASSEMBLY
//    1. Drop each blade into its slot: axle stubs pass down the keyhole slots
//       in the front/back walls and snap into the round bearing pockets.
//    2. Set each blade angle with a coin in the stub slots; detent dimples
//       click at 0 / +-deflect / 90 degrees (tune `retention`, `detents`).
//    3. Closed slots: `closed_style = "panel"` closes the slot with a blank
//       panel (engrave it with `blank_style`); `panel_fused = true` (default)
//       prints it integrally with the plate — no drop-in, no gaps. false drops
//       a separate panel onto the seat rib. `closed_style = "blade"` keeps the
//       horizontal interlocking louvers.
//    4. Mount flush: the plate drops into a cutout of (BW + cutout_clear) x
//       (BD + cutout_clear) mm; edges sit flush with the ceiling surface.
//       The mounting brim (brim_w, room-side face) lies on the ceiling
//       around the cutout; screw it down with screws through the brim
//       holes (screw_d, countersunk when screw_csk). brim_w = 0 removes it.
//
//  DIRECTIONS (per part, left/right as seen looking up at the face)
//    "down"   blades vertical   -> open, airflow straight down
//    "left"   blades at -deflect_angle
//    "right"  blades at +deflect_angle
//    "closed" panel (default) or horizontal interlocking blades
//
//  BLANK PANELS (closed slots)
//    blank_style = "plain" | "text" | "pattern"
//    ("diag" | "grid" | "dots" | "slats"), mirrored so text reads from below
//    panel_fused = true (default): panels print integrally with the plate —
//    one piece, no drop-in gap. false: separate drop-in panels.
//
//  VERIFICATION
//    openscad -o vent.stl ceiling_vent.scad
//    openscad -D 'n_parts=4' -D 'directions=["left","closed","closed","right"]' \
//             -o vent_4part.stl ceiling_vent.scad
// =============================================================================

$fa = 4;
$fs = 0.4;

// ------------------------------ user parameters ------------------------------
/* [Vent size] */
// preset: "custom" | "12x4" | "14x4" | "16x4" | "20x4" | "24x4" | "12x12" | "18x18" | "24x24"
preset      = "14x4";
face_w      = 355.6;   // used when preset = "custom" (14 in)
face_d      = 101.6;   // used when preset = "custom" (4 in)

/* [Slots] */
n_parts     = 3;       // number of slots along the long axis (1..12)
// per-slot directions: "down", "left", "right", "closed"
// shorter arrays fill remaining slots with "down"; longer arrays assert.
directions  = ["left", "down", "right"];
custom_angles = [];    // optional explicit blade angles, deg (same rules)

/* [Blades] */
blades_per_slot = 3;   // louvers per slot (2..6)
blade_t   = 1.6;       // louver thickness
blade_c   = 0;         // louver chord; 0 = auto (fills slot pitch minus seam)
deflect_angle = 60;    // deg, for "left"/"right"
retention = 0.3;       // keyhole snap interference per side (0 = free fit)
pivot_clr = 0.3;       // bearing pocket clearance on stub diameter
detents   = true;      // dimple detents on stubs + bump in bearing pockets

/* [Blank panels] */
// how closed slots close: "panel" (solid blank panel) | "blade" (interlocking louvers)
closed_style = "panel";
// "fused": closed panels print INTEGRALLY with the plate (no drop-in gap,
//          one printed piece). "drop": separate panel dropped on the seat rib.
panel_fused = true;
// "plain" | "text" | "pattern"
blank_style = "text";
blank_text  = "AIR";          // used when blank_texts is empty or too short
blank_texts = [];             // optional per-part array, e.g. ["INTAKE","AIR","EXHAUST"]
blank_font  = "Lato:style=Bold";
blank_size  = 0;              // 0 = auto-fit to the panel
blank_pattern = "diag";       // "diag" | "grid" | "dots" | "slats"
pat_pitch = 5;        // pattern line/dot spacing
pat_w     = 1.2;      // engraved line width (or dot diameter)
engrave_depth = 0.5;  // engraving depth into the panel face
panel_t   = 2.0;      // blank panel thickness
seat_lip  = 2;        // width of the seat rib under each panel
seat_z    = 1.5;      // seat rib height above the face plane

/* [Plate] */
wall        = 2.4;    // frame wall thickness
divider_t   = 2.0;    // divider wall thickness
cover_h     = 0;      // plate depth; 0 = auto (houses the blade swing)

/* [Mounting brim] */
brim_w    = 10;       // brim width beyond the plate edge (0 = no brim)
brim_t    = 2.0;      // brim thickness, on the room-side face (Z 0..brim_t)
screw_d   = 3.4;      // screw shank clearance hole (M3.5 / #8 self-tapping)
screw_csk = true;     // countersink on the room-side face (screw heads flush)
// add extra holes along the long edges once the span exceeds this; 0 = corners only
screw_max_spacing = 250;

/* [Output] */
// "assembly" | "print_plate"
view = "assembly";
engrave_ids = true;   // engrave part numbers on blades
cutout_clear = 1;     // total clearance, plate-in-cutout fit

// ------------------------------ presets ------------------------------
function preset_dims(p) =
      p == "12x4"  ? [304.8, 101.6]
    : p == "14x4"  ? [355.6, 101.6]
    : p == "16x4"  ? [406.4, 101.6]
    : p == "20x4"  ? [508.0, 101.6]
    : p == "24x4"  ? [609.6, 101.6]
    : p == "12x12" ? [304.8, 304.8]
    : p == "18x18" ? [457.2, 457.2]
    : p == "24x24" ? [609.6, 609.6]
    : [face_w, face_d];   // "custom"

BW = preset_dims(preset)[0];   // plate outer width  (X, long axis)
BD = preset_dims(preset)[1];   // plate outer depth  (Y)

// ------------------------------ derived ------------------------------
fit = 0.2;                       // general print clearance

inner_w = BW - 2*wall;           // interior opening
inner_d = BD - 2*wall;
pitch   = inner_w / n_parts;     // slot pitch incl. one divider
slot_w  = pitch - divider_t;     // clear width between dividers

// slots that actually get blades (closed slots use panels instead)
blade_slot_n = len([for (i = [0 : n_parts - 1]) if (!is_panel(i)) i]);
has_blades = blade_slot_n > 0;

// chord: auto = pitch/blade count minus a small seam gap (closed blades sit
// edge-to-edge); a user blade_c > 0 is capped so blades never hit dividers.
// With no blades at all, a minimal dummy chord keeps the housing tiny.
blade_c_eff = !has_blades ? blade_t
    : blade_c > 0 ? min(blade_c, slot_w/blades_per_slot - 0.4)
    : slot_w/blades_per_slot - 0.4;
blade_z = blade_c_eff/2 + 4;     // pivot height above face plane
blade_L = inner_d - 2*fit;       // louver plate length (Y)
stub_d  = 3;                     // axle stub diameter
// Stub tip sits 0.2 mm INSIDE the wall outer face so the plate stays a clean
// BW x BD rectangle that drops flush into the cutout (a proud tip would bind).
// The coin slot in the stub end is still reachable with the plate out.
stub_ext = wall - 0.2;           // stub reach past the wall inner face
stub_len = stub_ext + fit;       // total stub length from plate end

// plate depth: auto = houses the vertical blade swing + 2 mm; with no blades,
// a shallow 12 mm frame is enough (override with cover_h > 0)
cover_h_eff = cover_h > 0 ? cover_h
    : max(has_blades ? blade_z + blade_c_eff/2 + 2 : 0, 12);

panel_w = slot_w - 2*fit;                // blank panel X span
panel_d = inner_d - 2*fit;               // blank panel Y span

// mounting brim (room-side face): a ring around the plate the screws pass
// through into the ceiling; the plate still drops into the same cutout.
brim_on = brim_w > 0;
brim_ow = BW + 2*brim_w;                 // brim outer size
brim_od = BD + 2*brim_w;
screw_margin = (screw_csk ? screw_d : screw_d/2) + 1.5;  // hole/csk inset from brim outer edge
screw_csk_d = screw_d * 2;               // 90-degree countersink
screw_x = BW/2 + brim_w - screw_margin;  // hole centre, long-axis edge inset
screw_y = BD/2 + brim_w - screw_margin;
// print-plate row clearance: keep parts clear of the brim footprint
y_clear = BD/2 + (brim_on ? brim_w : 0);

// hole centres along one axis: corners, plus middles when the span is long
function screw_positions(half, maxs) =
    maxs <= 0 || 2*half <= maxs
      ? [-half, half]
      : let (n = ceil(2*half/maxs))
        [for (i = [0 : n]) -half + i * (2*half/n)];

// direction -> blade angle (deg about Y; 0 = vertical/open, 90 = horizontal)
function dir_angle(d) =
      d == "down"   ? 0
    : d == "left"   ? -deflect_angle
    : d == "right"  ?  deflect_angle
    : d == "closed" ? 90
    : assert(false, str("unknown direction: ", d)) 0;

function part_dir(i) =
      i < len(directions) ? directions[i] : "down";
function part_angle(i) =
      i < len(custom_angles) ? custom_angles[i] : dir_angle(part_dir(i));

function is_panel(i) = part_dir(i) == "closed" && closed_style == "panel";

// ------------------------------ asserts ------------------------------
assert(n_parts >= 1 && n_parts <= 12 && n_parts == floor(n_parts),
       "n_parts must be an integer 1..12");
assert(len(directions) <= n_parts,
       str("directions has ", len(directions), " entries but n_parts = ", n_parts));
assert(len(custom_angles) == 0 || len(custom_angles) <= n_parts,
       "custom_angles must be empty or at most n_parts long");
assert(blades_per_slot >= 2 && blades_per_slot <= 6,
       "blades_per_slot must be 2..6");
assert(deflect_angle >= 45 && deflect_angle <= 75, "deflect_angle must be 45..75 deg");
assert(closed_style == "panel" || closed_style == "blade",
       "closed_style must be panel | blade");
assert(engrave_depth > 0 && engrave_depth <= panel_t - 1,
       "engrave_depth must leave at least 1 mm of panel");
assert(seat_lip > fit + 0.5 && seat_z > 0 && seat_z < blade_z,
       "seat_lip/seat_z out of range");
assert(blank_style == "plain" || blank_style == "text" || blank_style == "pattern",
       "blank_style must be plain | text | pattern");
assert(!panel_fused || closed_style == "panel",
       "panel_fused only applies to closed_style = panel");
assert(blank_pattern == "diag" || blank_pattern == "grid" ||
       blank_pattern == "dots" || blank_pattern == "slats",
       "blank_pattern must be diag | grid | dots | slats");
assert(view == "assembly" || view == "print_plate",
       "view must be assembly | print_plate");
assert(pitch/blades_per_slot > blade_t + 1.5,
       "slot too narrow for blades_per_slot louvers");
assert(cover_h_eff >= blade_z + blade_c_eff/2 + 1,
       "cover_h too shallow — the vertical blades would stick out");
// panel top must stay below the bottom of a vertical (0 deg) blade
assert(seat_z + panel_t < blade_z - blade_c_eff/2,
       "blank panel would hit the vertical blades — reduce panel_t/seat_z or cover_h");
assert(brim_w >= 0 && brim_w == floor(brim_w), "brim_w must be an integer mm >= 0");
assert(brim_t >= 1 && brim_t <= 5, "brim_t must be 1..5 mm");
assert(screw_d >= 2 && screw_d <= 6, "screw_d must be 2..6 mm");
assert(screw_max_spacing >= 0, "screw_max_spacing must be >= 0");
assert(!brim_on || brim_w >= (screw_csk ? screw_csk_d : screw_d) + 2,
       "brim too narrow for the screw holes — raise brim_w or lower screw_d");

// ------------------------------ blank panels ------------------------------
// Panel local frame: X 0..panel_w, Y 0..panel_d, Z 0..panel_t.
// Engraving is cut into the room-side face (local Z = 0).

function panel_text(i) =
      len(blank_texts) > 0 && i < len(blank_texts) && blank_texts[i] != ""
        ? blank_texts[i]
        : blank_text;

module panel_marks_2d(i, w, d) {
    // Text reads correctly when viewed from below (mirrored in X).
    if (blank_style == "text") {
        txt = panel_text(i);
        if (txt != "" && !is_undef(txt)) {
            size = blank_size > 0 ? blank_size
                 : min((w - 6) / (0.62 * len(txt)), (d - 6) * 0.55, 16);
            translate([w/2, d/2])
                mirror([1, 0, 0])
                    text(txt, size = max(size, 3), font = blank_font,
                         halign = "center", valign = "center");
        }
    } else if (blank_style == "pattern") {
        intersection() {
            translate([2.5, 2.5]) square([w - 5, d - 5]);
            if (blank_pattern == "diag") {
                n = ceil((w + d) / pat_pitch);
                for (k = [-n : n])
                    translate([w/2, d/2]) rotate(45)
                        translate([k*pat_pitch - pat_w/2, -(w + d)])
                            square([pat_w, 2*(w + d)]);
            } else if (blank_pattern == "grid") {
                for (x = [pat_pitch : pat_pitch : w - pat_pitch])
                    translate([x - pat_w/2, 0]) square([pat_w, d]);
                for (y = [pat_pitch : pat_pitch : d - pat_pitch])
                    translate([0, y - pat_w/2]) square([w, pat_w]);
            } else if (blank_pattern == "dots") {
                for (x = [pat_pitch/2 : pat_pitch : w])
                    for (y = [pat_pitch/2 : pat_pitch : d])
                        translate([x, y]) circle(d = pat_w * 1.6, $fn = 16);
            } else if (blank_pattern == "slats") {
                for (y = [pat_pitch : pat_pitch : d - pat_pitch])
                    translate([0, y - pat_w/2]) square([w, pat_w]);
            }
        }
    }
}

module blank_panel(i) {
    difference() {
        cube([panel_w, panel_d, panel_t]);
        // engraving on the room-side face
        translate([0, 0, -0.01])
            linear_extrude(engrave_depth + 0.01)
                panel_marks_2d(i, panel_w, panel_d);
    }
}

// Panel placement: slot i, seated on the rib at seat_z.
module panel_placed(i) {
    cx = -inner_w/2 + (i + 0.5) * pitch;
    translate([cx - panel_w/2, -panel_d/2, seat_z])
        blank_panel(i);
}

// Fused panel (panel_fused = true): prints INTEGRALLY with the cover plate —
// it overlaps into the bounding dividers and end walls so the union is a
// single solid piece with no drop-in gap. Sits on the bed (Z 0..panel_t),
// engraving on the room-side (bed) face, so no supports.
fuse_ov = 1.0;   // overlap into dividers/walls for a solid union
module fused_panel(i) {
    cx = -inner_w/2 + (i + 0.5) * pitch;
    fw = slot_w + 2*fuse_ov;        // overlaps both bounding dividers
    fd = inner_d + 2*fuse_ov;       // overlaps both end walls
    translate([cx - fw/2, -fd/2, 0])
        difference() {
            cube([fw, fd, panel_t]);
            translate([0, 0, -0.01])
                linear_extrude(engrave_depth + 0.01)
                    panel_marks_2d(i, fw, fd);
        }
}

// ------------------------------ blades ------------------------------
// Blade local frame: pivot at origin, vane vertical (angle 0), vane spans
// Y = +-blade_L/2.  Stubs along Y at both ends.

module blade_solid() {
    // vane plate
    cube([blade_t, blade_L, blade_c_eff], center = true);
    // axle stubs (embedded 0.5 into the plate ends)
    for (s = [-1, 1]) {
        translate([0, s*(blade_L/2 - 0.5), 0])
            rotate([-90*s, 0, 0])
                cylinder(d = stub_d, h = stub_len + 0.5);
        // coin slot in the stub end
        translate([0, s*(blade_L/2 + stub_len - 1.0), 0])
            cube([1.4, 2.0, stub_d + 2], center = true);
    }
}

module blade(i) {
    difference() {
        blade_solid();
        // flats on the stubs (local -X side) so blades print flat on the bed
        for (s = [-1, 1])
            translate([-(blade_t/2 + 1.01),
                       s*(blade_L/2 + (stub_len + 1)/2), 0])
                cube([2, stub_len + 1, stub_d + 2], center = true);
        // detent dimples on both stubs (local angles chosen so one dimple
        // meets the pocket bump at vane angles 0 / +-deflect / 90)
        if (detents)
            for (s = [-1, 1])
                for (o = [0, 30, 90, 150])
                    translate([
                        (stub_d/2)*sin(o),
                        s*(blade_L/2 + stub_len/2),
                        (stub_d/2)*cos(o)])
                        sphere(r = 0.6, $fn = 16);
        // part number engraved on the +X vane face
        if (engrave_ids) {
            id = str(i + 1);
            translate([blade_t/2 - 0.4, 0, 0])
                rotate([0, 90, 0]) rotate([0, 0, 90])
                    linear_extrude(0.5)
                        text(id, size = min(6, blade_c_eff*0.55,
                             (blade_L - 4)/(0.62*len(id))),
                             font = blank_font,
                             halign = "center", valign = "center");
        }
    }
}

// All blades, placed: slot i, blade k stacked along X, rotated to its angle.
module louver_stack() {
    for (i = [0 : n_parts - 1])
        if (!is_panel(i))
            for (k = [0 : blades_per_slot - 1]) {
                xo = (k - (blades_per_slot - 1)/2) * (slot_w / blades_per_slot);
                translate([
                    -inner_w/2 + (i + 0.5)*pitch + xo,
                    0,
                    blade_z])
                    rotate([0, part_angle(i), 0])
                        blade(i);
            }
}

// ------------------------------ mounting brim ------------------------------
// A ring on the room-side face (Z 0..brim_t) around the plate footprint.
// It lies on the ceiling surface around the cutout; screws pass through it
// into the ceiling. Prints as part of the first layers (plate is face-down).

module screw_cut(x, y) {
    translate([x, y, 0]) {
        translate([0, 0, brim_t/2])
            cylinder(d = screw_d, h = brim_t + 0.2, center = true);
        if (screw_csk)
            // 90-deg countersink opening on the room-side face (bed side)
            translate([0, 0, -0.01])
                cylinder(d1 = screw_csk_d, d2 = screw_d,
                         h = (screw_csk_d - screw_d)/2 + 0.01);
    }
}

module screw_cuts() {
    xs = screw_positions(screw_x, screw_max_spacing);
    ys = screw_positions(screw_y, screw_max_spacing);
    // long edges (y = +-screw_y): full x list, includes the 4 corners
    for (sx = xs) for (sy = [-1, 1]) screw_cut(sx, sy*screw_y);
    // short edges (x = +-screw_x): interior y only (corners already cut)
    if (len(ys) > 2)
        for (sx = [-1, 1]) for (k = [1 : len(ys) - 2]) screw_cut(sx*screw_x, ys[k]);
}

module mounting_brim() {
    difference() {
        translate([0, 0, brim_t/2])
            cube([brim_ow, brim_od, brim_t], center = true);
        // keep only the ring outside the plate footprint (interior stays open)
        translate([0, 0, brim_t/2])
            cube([BW, BD, brim_t + 1], center = true);
        screw_cuts();
    }
}

// ------------------------------ cover plate ------------------------------
// x position of blade k in slot i
function blade_x(i, k) =
    -inner_w/2 + (i + 0.5)*pitch + (k - (blades_per_slot - 1)/2) * (slot_w / blades_per_slot);

module keyhole_cuts() {
    for (i = [0 : n_parts - 1])
        if (!is_panel(i))
            for (k = [0 : blades_per_slot - 1]) {
                x_b = blade_x(i, k);
                for (s = [-1, 1]) {
                    y_w = s*(BD - wall)/2;
                    // wide entry slot: plate top down to just above the bearing
                    translate([x_b, y_w, (cover_h_eff + 0.5 + blade_z + 5)/2])
                        cube([stub_d + 0.6, wall + 2,
                              cover_h_eff + 0.5 - (blade_z + 5)], center = true);
                    // narrow retention band (stub snaps through)
                    translate([x_b, y_w, blade_z + 3.35])
                        cube([stub_d - 2*retention, wall + 2, 3.3], center = true);
                    // round bearing pocket
                    translate([x_b, y_w, blade_z])
                        rotate([90, 0, 0])
                            cylinder(d = stub_d + pivot_clr, h = wall + 2, center = true);
                }
            }
}

module bearing_bumps() {
    // detent bump on the +X side of each pocket wall; r=0.45 stands 0.3 mm
    // proud of the stub and seats in the r=0.6 stub dimple at each detent
    for (i = [0 : n_parts - 1])
        if (!is_panel(i))
            for (k = [0 : blades_per_slot - 1]) {
                x_b = blade_x(i, k);
                for (s = [-1, 1])
                    translate([x_b + (stub_d + pivot_clr)/2,
                               s*(BD - wall)/2, blade_z])
                        sphere(r = 0.45, $fn = 20);
            }
}

module cover_plate() {
    union() {
        difference() {
            union() {
                // perimeter frame
                difference() {
                    translate([0, 0, cover_h_eff/2])
                        cube([BW, BD, cover_h_eff], center = true);
                    translate([0, 0, cover_h_eff/2])
                        cube([inner_w, inner_d, cover_h_eff + 1], center = true);
                }
                // dividers, full height
                if (n_parts > 1)
                    for (i = [1 : n_parts - 1])
                        translate([-inner_w/2 + i*pitch, 0, cover_h_eff/2])
                            cube([divider_t, inner_d, cover_h_eff], center = true);
                // seat rib (front/back, face end) — panels rest on it
                for (s = [-1, 1])
                    translate([0, s*(inner_d/2 - seat_lip/2), seat_z/2])
                        cube([inner_w, seat_lip, seat_z]);
            }
            keyhole_cuts();
        }
        if (detents) bearing_bumps();
        if (brim_on) mounting_brim();
        // fused closed panels: part of the plate, one printed piece
        if (panel_fused)
            for (i = [0 : n_parts - 1])
                if (is_panel(i)) fused_panel(i);
    }
}

// ------------------------------ views ------------------------------
module assembly() {
    color("lightgray")  cover_plate();
    color("steelblue")  louver_stack();
    if (!panel_fused)
        color("orange")
            for (i = [0 : n_parts - 1]) if (is_panel(i)) panel_placed(i);
}

module print_plate() {
    // cover plate (with brim): face-down, as modeled
    cover_plate();
    // blades: flat on the bed (chord along X, stub flats down),
    // parked clear of the brim footprint
    blade_ids = [for (i = [0 : n_parts - 1]) if (!is_panel(i))
                 for (k = [0 : blades_per_slot - 1]) i];
    nb = len(blade_ids);
    if (nb > 0)
        for (j = [0 : nb - 1])
            translate([(j - (nb - 1)/2) * (blade_c_eff + 10),
                       -y_clear - 15 - blade_L/2, blade_t/2 + 0.01])
                rotate([0, -90, 0]) blade(blade_ids[j]);
    // blank panels (drop-in only): engraving face down; corner-based
    // translate, parked below the blade row. Fused panels are part of
    // cover_plate() already.
    panel_ids = [for (i = [0 : n_parts - 1]) if (is_panel(i) && !panel_fused) i];
    np = len(panel_ids);
    if (np > 0)
        for (j = [0 : np - 1])
            translate([(j - (np - 1)/2) * (panel_w + 10) - panel_w/2,
                       -y_clear - 25 - blade_L - panel_d, 0])
                blank_panel(panel_ids[j]);
}

// ------------------------------ mounting guidance ------------------------------
echo(str("cutout for flush mount: ", BW + cutout_clear, " x ",
         BD + cutout_clear, " mm; plate edges sit flush"));
if (brim_on) {
    xs = screw_positions(screw_x, screw_max_spacing);
    ys = screw_positions(screw_y, screw_max_spacing);
    n_screws = 2*len(xs) + 2*max(len(ys) - 2, 0);
    echo(str("brim: ", brim_ow, " x ", brim_od, " mm overall footprint; ",
             n_screws, " screw holes d=", screw_d, " mm",
             screw_csk ? " (countersunk)" : "", " on the room side"));
}
n_fused = len([for (i=[0:n_parts-1]) if (is_panel(i) && panel_fused) i]);
n_drop  = len([for (i=[0:n_parts-1]) if (is_panel(i) && !panel_fused) i]);
echo(str("pieces: cover_plate x1",
         n_fused > 0 ? str(" (incl. ", n_fused, " fused panel",
                           n_fused > 1 ? "s" : "", ")") : "",
         ", blades x",
         len([for (i = [0:n_parts-1]) if (!is_panel(i)) for (k=[0:blades_per_slot-1]) i]),
         ", drop-in panels x", n_drop));
echo(str("plate depth ", cover_h_eff, " mm (",
         has_blades ? "houses the blade swing; raise blades_per_slot for a shallower plate"
                    : "no blades — shallow frame; set cover_h > 0 to override"));

// ------------------------------ render ------------------------------
if      (view == "assembly")   assembly();
else if (view == "print_plate") print_plate();