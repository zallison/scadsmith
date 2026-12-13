// ================================================================
// CIRCULAR CONTAINER WITH LID – Print-friendly
// Set PRINT_PART to "body", "lid", or "both"
// OpenSCAD: Z is up, X/Y are horizontal
// ================================================================

// SETTINGGS
// ===== USER SETTINGS (edit these) =====
RADIUS       = 35;    // container radius in mm
HEIGHT       = 100;   // body height in mm
WALL         = 2;     // wall thickness in mm
FLOOR        = 2;     // solid base thickness (mm)
LID_H        = 3;     // lid total height in mm
RIM          = 0;     // lid rim overlap beyond body in mm

// ===== LID HOLE =====
LID_HOLE_R   = 0;     // radius of the lid hole (mm)
LID_HOLE_X   = 0;     // X offset from lid center (mm)
LID_HOLE_Y   = 0;   // Y offset from lid center (mm)

// ===== SIDE HOLE =====
SIDE_HOLE_R    = 0;   // radius of the side hole (mm)
SIDE_HOLE_Z    = 0;  // height on body, mm from bottom
SIDE_HOLE_ANGLE= 0; // angle around Z: 0=+X, 90=+Y, 180=-X, 270=-Y

// ===== PATTERN =====
ROWS           = 10;   // number of rows of diamonds
COLS_PER_ROW   = 80;   // diamonds per row (around circumference)
ELEMENT_SIZE   = 10;   // edge length of each diamond (mm)
ELEMENT_DEPTH = .5;    // how far the pattern protrudes outward (mm)

// ===== DECORATIVE BANDS =====
BAND_H        = 2;    // height of top/bottom bands (mm)
BAND_DEPTH  = 1.5;    // how far bands protrude beyond body radius (mm)
PATTERN_Z0     = 12;  // margin from bottom before pattern starts

// ===== PRINT CONTROL =====
PRINT_PART    = "both";  // "body", "lid", or "both"

{
// ===== DERIVED VALUES =====
ROW_SPACING    = (HEIGHT - 2 * PATTERN_Z0) / ROWS;
SEG            = 360.0 / COLS_PER_ROW; // angular step per element
LID_OFFSET_X   = 2*RADIUS + BAND_DEPTH + RIM + 10;  // preview gap between body and lid
LID_FLOOR      = 2; // solid lid bottom thickness (mm)
}
// ================================================================
// MODULE: Body (hollow cylinder + solid floor + side hole + bands)
// Prints flat on build plate – no overhangs
// ================================================================
module body_part() {
    difference() {
        // Outer shell
        cylinder(r=RADIUS, h=HEIGHT, $fn=128);

        union() {
            // Hollow interior – starts above the floor so the base is solid
            translate([0, 0, FLOOR])
            cylinder(r=RADIUS - WALL, h=HEIGHT - FLOOR + 2, $fn=128);

            // Side hole cutout (radial)
            rotate([0, 0, SIDE_HOLE_ANGLE])
            translate([RADIUS + SIDE_HOLE_R, 0, SIDE_HOLE_Z])
            rotate([0, 90, 0])
            cylinder(r=SIDE_HOLE_R, h=WALL + 2*SIDE_HOLE_R, center=true);
        }
    }

    // Decorative bands (raised rings on outer surface)
    union() {
        difference() {
            cylinder(r=RADIUS + BAND_DEPTH, h=BAND_H, $fn=128);
            cylinder(r=RADIUS - WALL, h=BAND_H + 1);
        }
        translate([0, 0, HEIGHT - BAND_H])
        difference() {
            cylinder(r=RADIUS + BAND_DEPTH, h=BAND_H, $fn=128);
            cylinder(r=RADIUS - WALL, h=BAND_H + 1);
        }
    }

    // Diamond pattern on outer surface
    diamond_pattern();
}

// ================================================================
// MODULE: Lid (ring wall + solid top plate + solid bottom + button)
// Sits at z=0, offset in X for preview
// ================================================================
module lid_part() {
    translate([LID_OFFSET_X, 0, 0])

    difference() {
        union() {
            // Main ring wall (overlaps the body when assembled)
            cylinder(r=RADIUS + RIM, h=LID_H, $fn=128);

            // Flat top plate
            translate([0, 0, LID_H - 3])
            cylinder(r=RADIUS + RIM, h=3, $fn=48);

            // Cylindrical button (self-supporting, no overhangs)
            translate([0, 0, LID_H])
            cylinder(r=RADIUS-2.5, h=2, $fn=48);
        }

        union() {
            // Hollow interior – starts above the floor so the lid has a solid bottom
            //translate([0, 0, LID_FLOOR])
            //cylinder(r=RADIUS - WALL + 1, h=LID_H - LID_FLOOR + 2, $fn=128);

            // Shallow recessed dish on top (simple step)
            //translate([0, 0, LID_H - 3])
            //  cylinder(r=RADIUS + RIM - 8, h=4, $fn=128);

            // Lid hole
            //translate([LID_HOLE_X, LID_HOLE_Y, 0])
            //cylinder(r=LID_HOLE_R, h=LID_H + 6, center=true);
        }
    }
}

// ================================================================
// MODULE: Geometric pattern – staggered raised diamonds
// Upright cubes rotated 45° on the outer surface (no tilt needed)
// ================================================================
module diamond_pattern() {
    for (row = [0 : ROWS - 1]) {
        pos_z = (PATTERN_Z0 / 2) + 2.5 + 1 * (row + .5) * (ROW_SPACING );
        offset = (row % 2 == 1) ? SEG / 2.0 : 0;

        for (col = [0 : COLS_PER_ROW - 1]) {
            angle = col * SEG + offset;
            rotate([0, 0, angle])
            translate([RADIUS, 0, pos_z])
            rotate([45, 0, 0])
            cube([ELEMENT_DEPTH, ELEMENT_SIZE, ELEMENT_SIZE], center=true);
        }
    }
}

// ================================================================
// ASSEMBLE based on PRINT_PART
// ================================================================
if (PRINT_PART == "body" || PRINT_PART == "both")
    body_part();

if (PRINT_PART == "lid" || PRINT_PART == "both")
    lid_part();