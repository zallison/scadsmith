// =============================================================================
//  placements.scad — shared placement helpers for repeating elements
//
//  Import with `use <../lib/placements.scad>` — modules only, no variables,
//  no top-level state. Geometry comes from children(), so callers keep full
//  control of size, orientation and count; this file only places.
// =============================================================================

// Place `children()` n times around the Z axis.
// Element i lands at angle (phase + i * 360/n) degrees, radius r, height z:
//   rotate([0, 0, phase + i * 360/n]) translate([r, 0, z]) children()
// phase shifts the whole ring; use 90 to index the first element from +Y.
module ring(n, r = 0, z = 0, phase = 0) {
    for (i = [0 : n - 1])
        rotate([0, 0, phase + i * 360 / n])
            translate([r, 0, z])
                children();
}

// Place `children()` n times along X at `pitch`.
// centered = false: first element at x = 0, rest at x = i * pitch.
// centered = true:  spread around the origin, x = (i - (n-1)/2) * pitch.
module row(n, pitch, centered = false) {
    for (i = [0 : n - 1])
        translate([centered ? (i - (n - 1) / 2) * pitch : i * pitch, 0, 0])
            children();
}