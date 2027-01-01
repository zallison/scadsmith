// ================================================================
// SIMPLE JAR - plain cylindrical jar with a slip-over lid
// No pattern, no holes: a smooth body and a plain lid that drops
// over the body's outside. Single file, two printable pieces.
// OpenSCAD: Z is up, X/Y are horizontal. Units: mm.
//
// PRINTING
//   Body: prints upright (bottom on the bed), smooth wall, no
//         supports; a brim helps if the jar is tall.
//   Lid:  prints plate-down with the skirt standing up, no
//         supports - then it flips over the body in use.
//   Tune LID_FIT if the lid is tight (lower it) or loose (raise it).
// ================================================================

// ===== USER SETTINGS (edit these) =====
RADIUS       = 40;   // body outer radius in mm
HEIGHT       = 60;   // body height in mm
WALL         = 2;    // body wall thickness in mm
FLOOR        = 2;    // body floor thickness in mm

// ===== LID =====
LID_T        = 3;    // lid plate thickness in mm
LID_SKIRT    = 8;    // skirt depth: how far it drops over the body in mm
LID_FIT      = 0.25; // per-side clearance between skirt and body in mm
LID_OVERHANG = 3;    // how far the lid plate reaches past the body radius in mm

// ===== PRINT CONTROL =====
PRINT_PART = "both";  // "body", "lid", or "both"

// ===== DERIVED VALUES =====
SKIRT_T    = WALL;                     // skirt wall thickness
SKIRT_IR   = RADIUS + LID_FIT;         // skirt inner radius (slides over body)
SKIRT_OR   = SKIRT_IR + SKIRT_T;       // skirt outer radius
LID_R      = RADIUS + LID_OVERHANG;    // lid plate radius
PREVIEW_GAP = 2 * LID_R + 10;          // "both": lid beside the body

// ================================================================
// MODULE: jar body - smooth hollow cylinder, solid floor, open top
// ================================================================
module jar_body() {
    difference() {
        cylinder(r = RADIUS, h = HEIGHT, $fn = 128);
        translate([0, 0, FLOOR])
            cylinder(r = RADIUS - WALL, h = HEIGHT - FLOOR + 2, $fn = 128);
    }
}

// ================================================================
// MODULE: lid - plate on the bed with the skirt ring standing up;
// flip it over the body in use.
// ================================================================
module jar_lid() {
    translate([PREVIEW_GAP, 0, 0])
    union() {
        cylinder(r = LID_R, h = LID_T, $fn = 128);
        translate([0, 0, LID_T])
            difference() {
                cylinder(r = SKIRT_OR, h = LID_SKIRT, $fn = 128);
                translate([0, 0, -1])
                    cylinder(r = SKIRT_IR, h = LID_SKIRT + 2, $fn = 128);
            }
    }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(RADIUS > WALL, "RADIUS must be greater than WALL.");
assert(HEIGHT > FLOOR, "HEIGHT must be greater than FLOOR.");
assert(LID_T > 0 && LID_SKIRT > 0, "LID_T and LID_SKIRT must be > 0.");
assert(LID_FIT > 0, "LID_FIT must be > 0 (per-side clearance).");
assert(LID_OVERHANG >= LID_FIT + SKIRT_T,
       "Lid plate too small for the skirt: raise LID_OVERHANG.");

echo(str("Jar: r ", RADIUS, ", height ", HEIGHT, " mm; wall ", WALL,
          ", floor ", FLOOR));
echo(str("Lid: plate r ", LID_R, " x ", LID_T, " mm thick; skirt ",
          LID_SKIRT, " mm deep, ", SKIRT_T, " mm wall (fit ", LID_FIT,
          " mm per side)"));

// ================================================================
// ASSEMBLE based on PRINT_PART
// ================================================================
if (PRINT_PART == "body" || PRINT_PART == "both")
    jar_body();

if (PRINT_PART == "lid" || PRINT_PART == "both")
    jar_lid();