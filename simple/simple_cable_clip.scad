// ================================================================
// SIMPLE CABLE CLIP - open C-clip that snaps over a cable
// Single piece, prints flat on the bed, no supports.
// OpenSCAD: Z is up. Units: mm.
//
// PRINTING
//   Prints as modelled: the C-profile is extruded in Z, flat on the bed.
//   No supports. Print in a tough filament (PETG/TPU) so the clip flexes;
//   PLA can snap. Tune CLIP_GAP so the cable is held snugly.
// ================================================================

// ===== USER SETTINGS (edit these) =====
CABLE_D   = 8;     // cable diameter the clip grips in mm
CLIP_W    = 10;    // clip width along the cable (extrusion depth, Z) in mm
CLIP_T    = 3;     // clip wall thickness in mm
CLIP_GAP  = 1;     // opening gap at the mouth in mm (smaller = tighter grip)

// ===== DERIVED VALUES =====
INNER_R  = CABLE_D / 2;          // radius of the cable seat
OUTER_R  = INNER_R + CLIP_T;     // outer radius of the C
// The mouth opening: a slot of width CLIP_GAP cut through the +X side.

// ================================================================
// MODULE: cable clip - a C-ring with a mouth slot, extruded in Z
// ================================================================
module cable_clip() {
    // Sits on the bed: extrusion runs from z=0 up to CLIP_W
    linear_extrude(height = CLIP_W)
        difference() {
            circle(r = OUTER_R, $fn = 96);
            circle(r = INNER_R, $fn = 96);
            // Mouth: a rectangular slot on the +X side, wide enough to
            // snap over. It runs from the centre outward (not from the
            // inner circle's edge), so its edges never touch the inner
            // circle tangentially - a tangent edge is a degenerate
            // boolean that leaves non-manifold edges in the STL.
            translate([0, -CLIP_GAP / 2])
                square([OUTER_R + 1, CLIP_GAP]);
        }
}

// ================================================================
// Sanity checks + render echo
// ================================================================
assert(CABLE_D > 0, "CABLE_D must be > 0.");
assert(CLIP_T > 0 && CLIP_W > 0, "CLIP_T and CLIP_W must be > 0.");
assert(CLIP_GAP > 0 && CLIP_GAP < CABLE_D,
       "CLIP_GAP must be between 0 and the cable diameter.");

echo(str("Cable clip: grips ", CABLE_D, " mm cable; wall ", CLIP_T,
         " mm, width ", CLIP_W, " mm, mouth gap ", CLIP_GAP, " mm"));

// ================================================================
// RENDER
// ================================================================
cable_clip();