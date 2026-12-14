// =====================================================================
//  seeded_snowflake.scad — unique, seeded, flat snowflake ornaments
// =====================================================================
//
//  Grows one dendritic snowflake per seed: a hex hub, `n_arms` tapered
//  spines, and seeded side branches with probabilistic sub-branches
//  (capped recursion). Every bar is the hull of two circles, clamped to
//  `min_width`, so nothing prints thinner than ~3 perimeters. The whole
//  2D profile goes through ONE linear_extrude — the flake is flat by
//  construction and prints on the bed with no supports and no bridging.
//
//  Randomness is pure OpenSCAD: one fixed-size vector from
//  rands(0, 1, RN, seed), indexed deterministically, so the same seed
//  always reproduces the identical flake. No libraries, no time.
//
//  SEED
//    seed is a fixed number (>= 1) or the word "random". With "random" each
//    render draws ONE fresh integer seed, 1..10000, from an unseeded rands()
//    call — non-deterministic per render, by design. The drawn seed is echoed
//    loudly (single mode: the number; plate mode: the base seed and the
//    per-flake seed list) so it can be pinned later: geometry depends only on
//    the numeric seed, so re-rendering with -D seed=<echoed value> reproduces
//    the identical flake / STL bytes.
//
//  ARM COUNT
//    n_arms is either a fixed number (>= 3; default 6) or the word "random".
//    With "random" every flake draws its arm count uniformly from 4..12
//    (inclusive) out of its own seeded rands() stream, so the same seed
//    always picks the same count and reproduces the identical flake.
//    Plate mode gives each flake its own seed, so counts may differ per
//    flake (by design). The chosen count is echoed at render.
//
//  HANGING
//    "loop"  a small ring loop fused to the topmost arm (prints flat;
//            the ring hole is vertical, so no bridging)
//    "hole"  a centre hole for a ribbon or hook (clamped so the hub
//            keeps at least ~1.2 * min_width of material around it)
//
//  PRINTING
//    - Orientation: flat on the bed, Z = thickness. No supports.
//    - thickness 2 mm is a good ornament default; 1.6 mm saves filament.
//    - min_width ~1.2 mm suits a 0.4 mm nozzle (3 perimeters). Raise it
//      for 0.6 mm nozzles or weaker material; lower toward 1.0 only with
//      a well-tuned extrusion width.
//    - White / natural / "frosty" PLA reads best on a lit tree; a bit of
//      glue-sheath white or silk PLA adds sparkle.
//    - Brim or raft advised for large diameters: the arms are thin at the
//      tips even when clamped.
//    - plate mode lays plate_count flakes with seeds seed, seed+1, ...
//      spaced by bounding-box pitch, so a set of unique ornaments prints
//      in one go without overlap.
//
//  KNOWN QUIRK GUARDED HERE
//    In OpenSCAD a range [a:b] with b < a is NOT empty — it counts down.
//    The branch count is computed as an integer (max(1, ...)) and iterated
//    [0 : nb-1], so no reversed range can ever appear.
//
//  VERIFICATION
//    openscad -o flake.stl seeded_snowflake.scad
//    openscad -D 'seed=7' -o flake7.stl seeded_snowflake.scad
//    openscad -D 'n_arms=8' -D 'mirror_sides=false' -o alt.stl seeded_snowflake.scad
//    openscad -D 'n_arms="random"' -D 'seed=7' -o flake7_random.stl seeded_snowflake.scad
//    openscad -D 'seed="random"' -o random.stl seeded_snowflake.scad
//      (echoes the drawn seed; pin it with -D seed=<N> to reproduce)
//    openscad -D 'hang_style="hole"' -o hole.stl seeded_snowflake.scad
//    openscad -D 'part="plate"' -D 'plate_count=4' -o plate.stl seeded_snowflake.scad
//    PNG (full CGAL render, top view):
//    openscad -o flake.png --render --projection=o --camera=0,0,0,0,0,0,200 \
//             --imgsize=900,900 seeded_snowflake.scad
// =====================================================================

$fa = 4;
$fs = 0.4;

// ------------------------------ user parameters ------------------------------
/* [Snowflake] */
seed      = 42;                // fixed number (>= 1), or "random" for a
                               // fresh 1..10000 seed each render, echoed
                               // for pinning (see SEED above)
n_arms    = 6;                 // fixed count (>= 3), or the word "random"
                               // for a seeded 4..12 draw (see ARM COUNT)
diameter  = 80;         // flake tip-to-tip diameter, mm

/* [Branches] */
branch_min       = 3;   // fewest side branches per arm (seeded pick)
branch_max       = 5;   // most side branches per arm
branch_angle_min = -90;  // branch angle from the spine, deg
branch_angle_max = 90;
branch_len       = 0.42; // base branch length as a fraction of the radius
length_taper     = 0.55; // sub-branch length factor of its parent
sub_prob         = 0.5;  // chance each branch grows a sub-branch
max_depth        = 2;    // recursion cap: 0 = none, 1 = one sub-level

/* [Style] */
mirror_sides = false;     // true: mirrored halves (classic paper look);
                         // false: independently seeded, organic arms

/* [Print] */
thickness = 2;           // extrusion height, mm (Z)
min_width = 1.2;         // narrowest printed feature, mm

/* [Hanging] */
hang_style = "loop";     // "loop" | "hole"
loop_od    = 10;         // loop outer diameter, mm
loop_id    = 5;          // loop hole diameter, mm
loop_stem  = 2;          // stem length between arm tip and loop, mm
hole_d     = 5;          // centre-hole diameter for hang_style="hole"

/* [Plate] */
part        = "plate";  // "single" | "plate"
plate_count = 9;         // flakes on the bed (seeds seed .. seed+count-1)
plate_gap   = 6;         // clear space between flake bounding boxes, mm


// ------------------------------ derived ------------------------------
RN = 512;                       // fixed random-vector size (never indexed OOB)
ARM_DRAW_IDX = 11;              // stream slot reserved for the "random" arm draw
SEED_LO = 1;                    // "random" seed draw range, inclusive
SEED_HI = 10000;
// seed = "random": one fresh integer per render, from an UNSEEDED rands()
// call (non-deterministic by design). Evaluated exactly once per render and
// echoed, so the draw can be pinned later with -D seed=<N>. rands(0, 1)
// values lie in [0, 1); min() is belt-and-braces against an inclusive bound.
seed_eff = seed == "random"
           ? SEED_LO + min(SEED_HI - SEED_LO,
                           floor(rands(0, 1, 1)[0] * (SEED_HI - SEED_LO + 1)))
           : seed;
r  = diameter / 2;
hub_r = max(2 * min_width, diameter * 0.07);
spine_w = max(min_width, diameter * 0.04);
bmin = min(branch_min, branch_max);   // guard: user may swap the two
bmax = max(branch_min, branch_max);
loop_id_eff = min(loop_id, loop_od - 2 * min_width); // keep ring wall printable
hole_d_eff  = max(min_width, min(hole_d, 2 * (hub_r - 1.2 * min_width)));

assert(seed == "random" || (is_num(seed) && seed >= 1 && seed == floor(seed)),
       "seed must be a number >= 1, or the word \"random\"");
assert(n_arms == "random" || (is_num(n_arms) && n_arms >= 3),
       "n_arms must be a number >= 3, or the word \"random\"");
assert(thickness > 0, "thickness must be > 0");
assert(min_width > 0, "min_width must be > 0");
assert(loop_od > 2 * min_width, "loop_od must exceed 2 * min_width");
assert(part == "single" || part == "plate", "part must be \"single\" or \"plate\"");
assert(hang_style == "loop" || hang_style == "hole",
       "hang_style must be \"loop\" or \"hole\"");

// ------------------------------ seeded randomness ------------------------------
// rv = rands(0, 1, RN, s) is a pure function of s: identical every run.
function ri(rv, i) = rv[i % RN];

// Arm count for a flake with seeded vector rv: the fixed count, or (when
// n_arms is the word "random") an inclusive 4..12 draw from the same
// seeded stream at slot ARM_DRAW_IDX. Deterministic per seed; rands()
// values lie in [0, 1), so floor(u * 9) is 0..8; min() is belt-and-braces.
function arms_of(rv) =
    n_arms == "random" ? 4 + min(8, floor(ri(rv, ARM_DRAW_IDX) * 9)) : n_arms;

function arms_for_seed(s) = arms_of(rands(0, 1, RN, s));

// Clamp a branch length so its tip stays inside radius 0.99 * r
// (radial clamp: endpoint distance <= |root| + blen).
function fit_len(root, blen) = min(blen, max(0, 0.99 * r - norm(root)));

// One side branch (plus its seeded sub-branches), rooted at 2D point `root`.
module branch(rv, root, blen, bang, depth, idx) {
    w0 = max(min_width, spine_w * pow(0.65, depth));
    w1 = max(min_width, w0 * 0.6);
    blen = fit_len(root, blen);
    hull() {
        translate(root) circle(d = w0);
        translate([root[0] + blen * cos(bang), root[1] + blen * sin(bang)])
            circle(d = w1);
    }
    if (depth < max_depth && ri(rv, idx) < sub_prob) {
        f = 0.45 + 0.30 * ri(rv, idx + 1);
        cx = root[0] + blen * f * cos(bang);
        cy = root[1] + blen * f * sin(bang);
        cbang = bang + (ri(rv, idx + 2) < 0.5 ? -1 : 1) * (15 + 25 * ri(rv, idx + 3));
        clen = blen * length_taper * (0.75 + 0.40 * ri(rv, idx + 4));
        if (clen >= min_width)
            branch(rv, [cx, cy], clen, cbang, depth + 1, idx + 17);
    }
}

// One arm along +X: tapered spine + seeded side branches.
module arm(rv) {
    hull() {
        circle(d = spine_w);
        translate([r - spine_w * 0.35, 0])
            circle(d = max(min_width, spine_w * 0.55));
    }
    nb = bmin + floor(ri(rv, 0) * (bmax - bmin + 1));
    for (k = [0 : nb - 1]) {
        f    = 0.16 + 0.64 * ri(rv, 1 + 2 * k);
        d    = r * f;
        bang = branch_angle_min
             + (branch_angle_max - branch_angle_min) * ri(rv, 2 + 2 * k);
        idx  = 100 + 13 * k;
        blen = r * branch_len * (1.2 - 0.6 * f) * (0.8 + 0.4 * ri(rv, idx + 1));
        if (mirror_sides) {
            branch(rv, [d, 0], blen, bang, 0, idx);
            mirror([0, 1, 0]) branch(rv, [d, 0], blen, bang, 0, idx);
        } else {
            branch(rv, [d, 0], blen, bang, 0, idx);
            i2  = idx + 311;
            bang2 = -(branch_angle_min
                      + (branch_angle_max - branch_angle_min) * ri(rv, i2));
            blen2 = blen * (0.7 + 0.6 * ri(rv, i2 + 1));
            branch(rv, [d, 0], blen2, bang2, 0, i2);
        }
    }
}

// One flake in 2D, arm 0 pointing up (+Y) so the loop attaches to the top.
module flake_2d(s) {
    rv = rands(0, 1, RN, s);
    na = arms_of(rv);                                  // fixed, or seeded 4..12
    difference() {
        union() {
            circle(r = hub_r, $fn = 6);                 // hub
            rotate(90) {                                // arm 0 up
                for (i = [0 : na - 1])
                    rotate(i * 360 / na) arm(rv);
            }
            if (hang_style == "loop") {
                // stem from the topmost arm tip into the ring's lower wall
                hull() {
                    translate([0, r - min_width]) circle(d = max(min_width, 2.4));
                    translate([0, r + loop_stem + 0.5]) circle(d = max(min_width, 2.4));
               }
                translate([0, r + loop_stem + loop_od / 2]) circle(d = loop_od);
            }
        }
        if (hang_style == "loop")
            translate([0, r + loop_stem + loop_od / 2]) circle(d = loop_id_eff);
        if (hang_style == "hole")
            circle(d = hole_d_eff);
    }
}

// ------------------------------ output ------------------------------
cols = ceil(sqrt(plate_count));
rows = ceil(plate_count / cols);
loop_ext = hang_style == "loop" ? loop_stem + loop_od : 0;
pitch = diameter + 2 * loop_ext + plate_gap;   // bounding-square pitch

module plate() {
    for (i = [0 : plate_count - 1]) {
        ci = i % cols;
        ri_ = floor(i / cols);
        translate([(ci - (cols - 1) / 2) * pitch,
                   (ri_ - (rows - 1) / 2) * pitch])
            flake_2d(seed_eff + i);
    }
}

// Loud seed report: geometry depends only on the numeric seed, so the
// echoed effective seed pins the render — re-run with -D seed=<N> for
// identical bytes. In "random" mode the echo is the only record of the draw.
if (seed == "random")
    echo(str("seeded_snowflake: RANDOM seed drawn this render = ", seed_eff,
             "   pin with: -D seed=", seed_eff));
echo(str("seeded_snowflake: seed=", seed_eff, " (setting: ", seed, ")",
         "  n_arms=",
         (part == "plate" ? n_arms : arms_for_seed(seed_eff)),
         "  mirror_sides=", mirror_sides, "  hang_style=", hang_style,
         "  min_width=", min_width, "  thickness=", thickness));
if (part == "plate")
    echo(str("seeded_snowflake: plate of ", plate_count,
             " flakes, base seed ", seed_eff,
             ", per-flake seeds ", [for (i = [0 : plate_count - 1]) seed_eff + i],
             ", arms per flake: ",
             [for (i = [0 : plate_count - 1]) arms_for_seed(seed_eff + i)],
             ", bed ", cols * pitch, " x ", rows * pitch, " mm"));
else
    echo(str("seeded_snowflake: flake ", diameter, " mm across x ",
             diameter + loop_ext, " mm tall, ", thickness, " mm thick"));

if (part == "plate")
    linear_extrude(height = thickness) plate();
else
    linear_extrude(height = thickness) flake_2d(seed_eff);