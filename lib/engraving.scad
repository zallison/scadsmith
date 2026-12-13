// =============================================================================
//  engraving.scad — shared 2D engraving helpers: auto-fitted text + patterns
//
//  Import with `use <../lib/engraving.scad>` — functions/modules only, no
//  variables, no top-level state. Everything is parameterised: callers pass
//  their own fonts, sizes, pitches.
// =============================================================================

// Auto-fit text size inside avail_w x avail_h with the shared
// width-per-char heuristic: min(cap, avail_h * 0.55, avail_w/(factor*len)).
// Result is floored at `min_size` so tiny panels never get unreadable text.
function fit_text_size(txt, avail_w, avail_h, cap = 16, min_size = 0, factor = 0.62) =
    max(min(cap, avail_h * 0.55, avail_w / (factor * len(txt))), min_size);

// 2D text centered at the origin, auto-sized to fit avail_w x avail_h.
// size > 0 overrides the auto-fit (still floored at `min_size`).
module fitted_text(txt, avail_w, avail_h, font,
                   size = 0, cap = 16, min_size = 0, factor = 0.62) {
    text(txt,
         size = size > 0 ? max(size, min_size)
                         : fit_text_size(txt, avail_w, avail_h, cap, min_size, factor),
         font = font, halign = "center", valign = "center");
}

// Engraving patterns as 2D shapes, clipped to the square inset by `margin`
// on all sides. style: "diag" | "grid" | "dots" | "slats".
module pattern_marks_2d(style, w, d, pitch, line_w, margin = 2.5) {
    intersection() {
        translate([margin, margin]) square([w - 2 * margin, d - 2 * margin]);
        if (style == "diag") {
            n = ceil((w + d) / pitch);
            for (k = [-n : n])
                translate([w / 2, d / 2]) rotate(45)
                    translate([k * pitch - line_w / 2, -(w + d)])
                        square([line_w, 2 * (w + d)]);
        } else if (style == "grid") {
            for (x = [pitch : pitch : w - pitch])
                translate([x - line_w / 2, 0]) square([line_w, d]);
            for (y = [pitch : pitch : d - pitch])
                translate([0, y - line_w / 2]) square([w, line_w]);
        } else if (style == "dots") {
            for (x = [pitch / 2 : pitch : w])
                for (y = [pitch / 2 : pitch : d])
                    translate([x, y]) circle(d = line_w * 1.6, $fn = 16);
        } else if (style == "slats") {
            for (y = [pitch : pitch : d - pitch])
                translate([0, y - line_w / 2]) square([w, line_w]);
        }
    }
}