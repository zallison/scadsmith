// =============================================================================
//  lego_brick.scad — parametric LEGO-compatible brick (a.k.a. "stub" brick)
//
//  Units: mm.  Z = 0 is the bottom face; the brick grows in +Z.
//
//  A single stud-pitched brick.  Its footprint is chosen in whole studs
//  ("stubs") and its height in whole bricks: 0 = a flat plate (3.2 mm),
//  1 = one standard brick (9.6 mm), 2 = two bricks (19.2 mm), and so on.
//  One stud sits on every cell of an 8.0 mm pitch grid, and the underside
//  carries a matching recess on every stud, so any two of these bricks couple
//  together the way real LEGO does: the studs of the lower brick slide into the
//  recesses of the brick placed on top.
//
//  FOOTPRINT SHAPE  ("rect" | "poly" | "circle")
//    "rect"  the usual rectangular stud grid.
//    "poly"  a regular polygon (poly_sides-gon) centred on the brick, oriented
//            point-along-the-long-axis and sized to fit inside the stud
//            footprint.  Only the studs whose whole circle (plus edge_gap) lies
//            inside the polygon are kept; the rest — and their underside
//            recesses — are dropped, so stacking still couples.  Because a
//            regular polygon can't stretch, on a rectangular footprint it is
//            bounded by the shorter side (the long axis can have empty ends).
//    "circle"  a circle centred on the brick, radius = half the shorter side, so
//              it fits inside the stud footprint.  The same edge-aware stud
//              filter applies: a stud is kept iff its whole circle lies edge_gap
//              inside the circle; the rest and their recesses are dropped.
//
//  TOP FACE  ("off" | "out" | "in")
//    stud_top takes the same three options as the side faces:
//      "off"  a flat top — no studs, no sockets
//      "out"  one stud standing up per kept cell (the default, standard LEGO)
//      "in"   one recessed socket cut into the top face per kept cell
//    The top sockets use the underside-recess diameter and depth, so on a body
//    shorter than twice the recess depth they break through into the recesses
//    (through-holes); the render echoes a note when that happens.
//
//  OPTIONAL SIDE FEATURES  (per face: "off" | "out" | "in")
//    stud_front / stud_back / stud_left / stud_right each take one of:
//      "off"  nothing on that face
//      "out"  a row of horizontal studs protruding from the face (one per kept
//             stud cell), for sideways attachment
//      "in"   a row of recessed sockets cut into the face, to receive studs
//    Side-stud diameter defaults to the LEGO stud dia but is clamped to the
//    body height so it always fits within the face — on a flat plate (3.2 mm) a
//    full 4.8 mm stud would hang past the top and bottom, so it auto-shrinks
//    to 3.2 mm.  Set side_stud_dia to override (it will then overhang).
//    Side features apply to the rectangular footprint only; on shape="poly" or
//    "circle" they are ignored (no axis-aligned face for a row to sit on).
//
//  PRINTING
//    - Print as modelled, bottom face on the bed (Z = 0).  No supports.
//    - The underside recesses and any "in" sockets are open pockets; their
//      ceilings are short bridges (~5 mm), which print cleanly.  Keep the
//      first layer well squashed so stud/recess registration is crisp.
//    - Brim advised for tall/thin bricks.  White or natural PLA looks most
//      LEGO-like.
//
//  TUNING
//    - `fit` is the per-side clearance.  If bricks bind, increase it
//      (0.15–0.25); if loose, decrease it (0.05).
//    - Printer fit data point: on the tested printer, an X-Y contour
//      compensation of +0.2 mm and an X-Y hole compensation of -0.1 mm
//      (slicer precision settings, e.g. Bambu Studio) gave a good fit with
//      real LEGO.  Printer-specific — re-measure on your own printer.
//    - `edge_gap` is the minimum clearance between a kept stud's surface and
//      the polygon/circle edge; raise it to pull studs further from the rim.
//    - `stud_h` / `stud_dia` / `pitch` follow the LEGO standard; change them
//      only if you are matching a non-LEGO system.
//
//  VERIFICATION
//    openscad -o brick.stl lego_brick.scad
//    openscad -D 'shape="poly"' -D 'poly_sides=6' -o brick_hex.stl lego_brick.scad
//    openscad -D 'shape="circle"' -D 'studs_w=4' -o brick_circle.stl lego_brick.scad
//    openscad -D 'height=0' -D 'stud_front="in"' -D 'stud_back="out"' \
//             -o brick_plate_sides.stl lego_brick.scad
// =============================================================================

// ------------------------------ user parameters ------------------------------

/* [Brick size in stubs] */
// Width across the studs (X axis), in whole studs
studs_w = 2;              // [1:1:16]
// Length along the studs (Y axis), in whole studs
studs_l = 4;              // [1:1:16]

/* [Height] */
// Height in whole bricks: 0 = flat plate (3.2 mm), 1 = one brick (9.6 mm),
// 2 = two bricks (19.2 mm), ...
height = 1;               // [0:1:30]

/* [Footprint shape] */
// "rect" = rectangular stud grid; "poly" = regular polygon; "circle" = circle
shape = "rect";           // ["rect", "poly", "circle"]
// Number of sides for the polygon footprint (used when shape = "poly")
poly_sides = 6;           // [3:1:12]
// Minimum clearance between a kept stud's surface and the polygon/circle edge
edge_gap = 0.5;           // [0:0.1:3]

/* [Optional side features] */
// Per face: "off" | "out" (protruding studs) | "in" (recessed sockets)
stud_front = "off";       // ["off", "out", "in"]   +Y face
stud_back  = "off";       // ["off", "out", "in"]   -Y face
stud_left  = "off";       // ["off", "out", "in"]   -X face
stud_right = "off";       // ["off", "out", "in"]   +X face
// Side-feature diameter; 0 = auto (LEGO stud dia, clamped to the face height)
side_stud_dia = 0;        // [0:0.2:8]

/* [Top face] */
// Top face: "off" = flat, "out" = studs standing up (default), "in" = recessed
// sockets cut into the top face — same options as the side faces
stud_top = "out";         // ["off", "out", "in"]

/* [LEGO standard dimensions (mm)] */
pitch     = 8.0;          // stud-to-stud spacing
stud_dia  = 4.8;          // stud diameter
stud_h    = 1.7;          // stud height above the surface
plate_h   = 3.2;          // one plate layer (the body at height = 0)
brick_h   = 9.6;          // one brick (= 3 plates); the body per unit of height
fit       = 0.1;          // per-side clearance for a snug fit

/* [Resolution] */
$fa = 4;
$fs = 0.4;

// ------------------------------ derived values ------------------------------

// Body height: a flat plate at height 0, else whole bricks stacked.
body_h = (height == 0) ? plate_h : height * brick_h;

body_w = studs_w * pitch - 2 * fit;   // footprint, slightly undersize to fit
body_l = studs_l * pitch - 2 * fit;

// Underside recess that receives the stud of the brick below.
recess_dia   = stud_dia + 2 * fit;
recess_depth = stud_h + 0.2;          // a touch deeper than the stud so it
                                      // never bottoms out; contact is on faces

// Side-feature diameter: requested, or the LEGO stud dia when 0; clamped to the
// body height so an "out" stud / "in" socket always fits within the face.
side_dia_req = (side_stud_dia > 0) ? side_stud_dia : stud_dia;
side_dia     = min(side_dia_req, body_h);

// Depth of an "in" socket: a touch deeper than the stud it receives, so a
// matching "out" stud from a neighbour brick seats without bottoming out.
side_socket_depth = stud_h + 0.2;

// Side features attach to the rectangular footprint's axis-aligned faces.  A
// polygon or circle footprint is inset from the stud bounding box and its edges
// are not axis-aligned, so a bounding-box side row would float in space; side
// features are therefore only meaningful for shape = "rect" and are ignored on
// a poly or circle.
side_features_ok = (shape == "rect");

// ------------------------------ polygon footprint ------------------------------
// A regular N-gon centred on the origin, one vertex pointing +Y (point-along-
// the-long-axis), circumradius poly_R sized to fit inside body_w x body_l.
// A point-up N-gon has a flat edge facing +/-X, so its X half-extent is the
// apothem a = poly_R*cos(180/N) and its Y half-extent is poly_R.  Fitting inside
// the footprint gives poly_R = min(body_w / (2a_unit), body_l / 2); the X bound
// is never tighter, so poly_R = body_l / 2 whenever the polygon is Y-limited.
// Studs are kept only where their whole circle lies >= edge_gap inside the
// polygon: with edge normals n_k at 90 + (2k+1)*180/N, that is dot(P, n_k) <=
// r' for every k (i.e. the max dot <= r'), where r' = apothem - (stud_dia/2 +
// edge_gap).

poly_a_unit = cos(180 / poly_sides);          // unit-polygon apothem (X half-extent)
poly_R      = min(body_w / (2 * poly_a_unit), body_l / 2);
poly_apo    = poly_R * poly_a_unit;           // apothem of the sized polygon
poly_r_keep = poly_apo - (stud_dia / 2 + edge_gap);  // stud-centre keep radius

// Keep a grid point P iff it is at least (stud_dia/2 + edge_gap) inside every
// edge of the polygon.  A regular polygon is the intersection of half-planes at
// distance apothem along each edge normal, so containment with clearance is
// dot(P, n_k) <= poly_r_keep for EVERY k — i.e. the max dot <= poly_r_keep.
// Edge normals sit between consecutive vertices: 90 + (2k+1)*180/N.
function poly_keep(px, py) =
    max([for (k = [0 : poly_sides - 1])
            px * cos(90 + (2 * k + 1) * 180 / poly_sides)
          + py * sin(90 + (2 * k + 1) * 180 / poly_sides)])
    <= poly_r_keep;

// The polygon outline as a 2D point list (vertex 0 at +Y, clockwise).
function poly_pts() =
    [for (k = [0 : poly_sides - 1])
        [poly_R * cos(90 + k * 360 / poly_sides),
         poly_R * sin(90 + k * 360 / poly_sides)]];

// ------------------------------ circle footprint ------------------------------
// A circle centred on the origin, radius sized to fit inside body_w x body_l
// (bounded by the shorter side, like the polygon).  A stud is kept iff its whole
// circle lies edge_gap inside the circle: |P| <= circle_r_keep.
circle_R      = min(body_w, body_l) / 2;
circle_r_keep = circle_R - (stud_dia / 2 + edge_gap);  // stud-centre keep radius

function circle_keep(px, py) =
    sqrt(px * px + py * py) <= circle_r_keep;

// Whether a stud at grid point (px, py) is kept: every cell for rect; for poly
// or circle, only cells whose whole stud lies (stud_dia/2 + edge_gap) inside
// the footprint.  (stud_x/stud_y are defined below; OpenSCAD hoists defs.)
function keep_stud(px, py) =
    shape == "rect" ? true
    : shape == "poly" ? poly_keep(px, py)
    : circle_keep(px, py);

// How many studs are actually placed: keep_stud() over every grid cell.
kept_studs = len([for (i = [0 : studs_w - 1])
                    for (j = [0 : studs_l - 1])
                      if (keep_stud(stud_x(i), stud_y(j))) 1]);

// ------------------------------ sanity checks ------------------------------

assert(studs_w >= 1 && studs_l >= 1, "studs_w and studs_l must be >= 1.");
assert(height >= 0, "height must be >= 0 (0 = flat plate).");
assert(recess_depth < body_h,
       str("Body is too thin for the underside recesses; raise height ",
           "(0 = plate is already the minimum)."));
assert(shape == "rect" || shape == "poly" || shape == "circle",
       "shape must be rect, poly, or circle.");
assert(poly_sides >= 3, "poly_sides must be >= 3.");
assert(stud_front == "off" || stud_front == "out" || stud_front == "in",
       "stud_front must be one of: off, out, in.");
assert(stud_back == "off" || stud_back == "out" || stud_back == "in",
       "stud_back must be one of: off, out, in.");
assert(stud_left == "off" || stud_left == "out" || stud_left == "in",
       "stud_left must be one of: off, out, in.");
assert(stud_right == "off" || stud_right == "out" || stud_right == "in",
       "stud_right must be one of: off, out, in.");
assert(stud_top == "off" || stud_top == "out" || stud_top == "in",
       "stud_top must be one of: off, out, in.");
if ((stud_front != "off" || stud_back != "off" || stud_left != "off" ||
     stud_right != "off") && !side_features_ok)
    echo(str("NOTE: side features ignored for shape=", shape, " (the footprint ",
             "is inset from the stud bounding box and has no axis-aligned face); ",
             "use shape=\"rect\"."));
if (side_features_ok &&
    (stud_front != "off" || stud_back != "off" || stud_left != "off" ||
     stud_right != "off") && side_dia < side_dia_req)
    echo(str("NOTE: side-feature diameter clamped to the face height (",
             side_dia, " mm) so it fits within the face."));
if (stud_top == "in" && 2 * recess_depth > body_h)
    echo(str("NOTE: top sockets are deeper than half the body height, so they ",
             "break through into the underside recesses (through-holes); raise ",
             "height for blind sockets."));

echo(str("Brick: ", studs_w, " x ", studs_l, " studs, height ", height,
         ", shape ", shape, " -> body ", body_w, " x ", body_l, " x ", body_h,
         " mm"));
if (shape == "poly")
    echo(str("Polygon: ", poly_sides, " sides, circumradius ", poly_R,
             " mm, apothem ", poly_apo, " mm"));
if (shape == "circle")
    echo(str("Circle: radius ", circle_R, " mm"));
echo(str("Kept studs: ", kept_studs, " of ", studs_w * studs_l));
if (shape != "rect" && kept_studs == 0)
    echo(str("NOTE: no grid cells fit inside this ", shape, " footprint (every ",
             "cell lies within edge_gap of an edge); lower edge_gap or use a ",
             "larger brick."));

// ------------------------------ modules ------------------------------

// Stud-grid centre coordinates (cell centres, symmetric about the origin).
function stud_x(i) = (i - (studs_w - 1) / 2) * pitch;
function stud_y(j) = (j - (studs_l - 1) / 2) * pitch;

// One top stud centred at (x, y), standing on the top face.
module top_stud(x, y) {
    translate([x, y, body_h])
        cylinder(h = stud_h, d = stud_dia);
}

// The footprint solid: rectangle, regular polygon, or circle extruded to body_h.
module footprint() {
    if (shape == "rect")
        translate([0, 0, body_h / 2])
            cube([body_w, body_l, body_h], center = true);
    else if (shape == "circle")
        linear_extrude(height = body_h)
            circle(r = circle_R);
    else
        linear_extrude(height = body_h)
            polygon(poly_pts());
}

// A row of side-feature cylinders on one vertical face.
//   axis = "x": the face spans X (front/back); features spread along X and run
//               along +/-Y.   axis = "y": the face spans Y (left/right); they
//               spread along Y and run along +/-X.
//   dir  = +1 along the positive axis, -1 along the negative axis.
//   mode = "out" protrudes stud_h outward from the face;
//          "in"  cuts side_socket_depth inward, starting a hair beyond the face
//          so the socket opens cleanly.
// Only used for shape = "rect": the row sits on the footprint's axis-aligned
// bounding-box face.  A polygon or circle has no such face, so side features are
// skipped for shape = "poly"/"circle" (see side_features_ok).
module side_row(axis, dir, mode) {
    n     = (axis == "x") ? studs_w : studs_l;
    half  = (axis == "x") ? body_l / 2 : body_w / 2;
    eps   = 0.5;   // push "in" cutters slightly past the face for a clean opening
    for (i = [0 : n - 1]) {
        p = (i - (n - 1) / 2) * pitch;
        if (mode == "out") {
            if (axis == "x")
                translate([p, dir * half, body_h / 2])
                    rotate([dir > 0 ? -90 : 90, 0, 0])
                        cylinder(h = stud_h, d = side_dia);
            else
                translate([dir * half, p, body_h / 2])
                    rotate([0, dir > 0 ? 90 : -90, 0])
                        cylinder(h = stud_h, d = side_dia);
        } else {
            if (axis == "x")
                translate([p, dir * (half + eps), body_h / 2])
                    rotate([dir > 0 ? 90 : -90, 0, 0])
                        cylinder(h = side_socket_depth + eps, d = side_dia);
            else
                translate([dir * (half + eps), p, body_h / 2])
                    rotate([0, dir > 0 ? -90 : 90, 0])
                        cylinder(h = side_socket_depth + eps, d = side_dia);
        }
    }
}

// Brick body: footprint minus underside recesses minus any "in" side sockets.
module body() {
    difference() {
        footprint();
        // Underside recesses, only under kept studs.
        for (i = [0 : studs_w - 1])
            for (j = [0 : studs_l - 1])
                if (keep_stud(stud_x(i), stud_y(j)))
                    translate([stud_x(i), stud_y(j), -0.5])
                        cylinder(h = recess_depth + 0.5, d = recess_dia);
        // "in" side sockets (rectangular footprint only).
        if (side_features_ok && stud_front == "in") side_row("x", +1, "in");
        if (side_features_ok && stud_back  == "in") side_row("x", -1, "in");
        if (side_features_ok && stud_left  == "in") side_row("y", -1, "in");
        if (side_features_ok && stud_right == "in") side_row("y", +1, "in");
        // "in" top sockets, recessed into the top face under kept cells.
        if (stud_top == "in")
            for (i = [0 : studs_w - 1])
                for (j = [0 : studs_l - 1])
                    if (keep_stud(stud_x(i), stud_y(j)))
                        translate([stud_x(i), stud_y(j), body_h - recess_depth])
                            cylinder(h = recess_depth + 0.5, d = recess_dia);
    }
}

// ------------------------------ assembly ------------------------------

union() {
    body();

    // Top studs ("out"), one per kept cell.
    if (stud_top == "out")
        for (i = [0 : studs_w - 1])
            for (j = [0 : studs_l - 1])
                if (keep_stud(stud_x(i), stud_y(j)))
                    top_stud(stud_x(i), stud_y(j));

    // "out" side studs (rectangular footprint only).
    if (side_features_ok && stud_front == "out") side_row("x", +1, "out");
    if (side_features_ok && stud_back  == "out") side_row("x", -1, "out");
    if (side_features_ok && stud_left  == "out") side_row("y", -1, "out");
    if (side_features_ok && stud_right == "out") side_row("y", +1, "out");
}