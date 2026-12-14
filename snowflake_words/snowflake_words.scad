// =====================================================================
// snowflake_words.scad — spell winter words with procedural snowflakes
// =====================================================================
//
//  Every ON pixel of an embedded 5x7 bitmap font becomes one snowflake,
//  grown from a per-position seed with a seeded dendritic generator
//  adapted from snowflakes/seeded_snowflake.scad (duplicated here, not
//  included — this repo keeps each project self-contained). Every flake
//  is a different design: seeded arm count, side-branch count, angles,
//  lengths, probabilistic sub-branches and a whole-flake spin, all drawn
//  from one fixed-size rands() stream per flake. The same word + seed
//  always reproduces the identical arrangement.
//
//  Legibility: each flake is radially clamped to a bounding radius of
//  cell * flake_fill / 2, so no matter how wild a flake grows, letters
//  stay inside their cells and read cleanly.
//
//  Connectivity: flake arms are seeded random spokes, so two neighbouring
//  flakes are never guaranteed to touch on their own. Every ON pixel is
//  therefore joined to each of its ON 8-neighbours by a straight link bar
//  (hull of two circles) running centre-to-centre through the flake hubs.
//  Bars meeting at a shared pixel merge, so every 8-connected glyph prints
//  as exactly one solid piece - no gaps, for any seed.
//
//  Randomness is pure OpenSCAD: fixed-size rands() vectors indexed
//  deterministically (OpenSCAD 2021.01+; random() does not exist here).
//  KNOWN QUIRK GUARDED HERE: a range [a:b] with b < a is NOT empty in
//  OpenSCAD — it counts down. The branch count is max(1, ...) and is
//  iterated [0 : nb-1], so no reversed range can ever appear.
//
//  Printing
//    - Prints flat on the bed as extruded relief: Z up, no supports,
//      no bridging. One linear_extrude over the whole 2D word.
//    - Every bar is a hull of two circles clamped to min_width, so
//      nothing prints thinner than min_width (~2 perimeters at 0.7 mm).
//    - Use a brim or raft: many small flakes with thin arms.
//
//  Tuning
//    - arms: 6 = classic symmetry; "random" draws 4..12 per flake from
//      its own seed (more variety, less uniform).
//    - branch_min / branch_max: seeded side-branch count per arm.
//    - sub_prob / max_depth: how bushy the flakes get. Lower them if
//      letters turn muddy; max_depth = 0 keeps single-level branches.
//    - flake_fill: flake diameter / letter-cell size. < 1 gives airy,
//      separated flakes; > 1 makes flakes touch so letters read as
//      continuous strokes.
//    - link_width: diameter of the connection bars between neighbouring
//      flakes (0 = min_width). The bars guarantee each letter is one
//      connected piece; thicker bars make the joins sturdier.
//    - char_gap widens letter spacing when neighbours overlap too much.
//    - seed changes the whole flake arrangement.
//
//  Verify
//    openscad -o word.stl snowflake_words.scad
//    Connectivity: the exported STL must have exactly one shell per letter
//    (e.g. word="XMAS" -> 4 shells; X alone would split without bars).
//    openscad -D 'word="HI"' -D 'cell=10' -o hi.stl snowflake_words.scad
//    openscad -D 'arms="random"' -D 'seed=7' -o random_arms.stl snowflake_words.scad
//    PNG (full CGAL render, top view):
//    openscad --render --projection=o --camera=0,0,0,0,0,0,340 \
//             --imgsize=1600,260 -o word.png snowflake_words.scad
// =====================================================================

$fa = 4;
$fs = 0.4;

/* [Word] */
word = "Holidays";      // any mix of A-Z, 0-9 and spaces
seed = 42;              // change for a different flake arrangement

/* [Flakes] */
arms       = 6;         // symmetry per flake: fixed count (>= 3) or "random"
branch_min = 2;         // fewest side branches per arm (seeded pick)
branch_max = 4;         // most side branches per arm
branch_angle = 90;      // max branch angle from the spine, deg (seeded draw)
branch_len   = 0.42;    // base branch length as a fraction of the flake radius
length_taper = 0.55;    // sub-branch length factor of its parent
sub_prob   = 0.4;       // chance each branch grows a sub-branch
max_depth  = 1;         // recursion cap: 0 = none, 1 = one sub-level
flake_fill = 1.10;      // flake diameter / cell size
min_width  = 0.7;       // narrowest printed feature, mm
link_width = 0;         // link-bar diameter between pixels; 0 = min_width

/* [Layout] */
cell      = 6;          // mm per font pixel
char_gap  = 1;          // gap between letters, in cells
thickness = 2;          // relief height (mm)
centered  = true;       // centre the word on the origin

/* [Hidden] */
RN = 512;               // fixed random-vector size (never indexed OOB)
ARM_DRAW_IDX = 11;      // stream slot reserved for the "random" arm draw
SPIN_IDX = 77;          // stream slot for the whole-flake spin
GLYPH_W = 5;
GLYPH_H = 7;
LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

// 5x7 font, rows top to bottom, "1" = snowflake, "0" = empty.
GLYPHS = [
    ["01110","10001","10001","11111","10001","10001","10001"], // A
    ["11110","10001","10001","11110","10001","10001","11110"], // B
    ["01110","10001","10000","10000","10000","10001","01110"], // C
    ["11110","10001","10001","10001","10001","10001","11110"], // D
    ["11111","10000","10000","11110","10000","10000","11111"], // E
    ["11111","10000","10000","11110","10000","10000","10000"], // F
    ["01110","10001","10000","10111","10001","10001","01110"], // G
    ["10001","10001","10001","11111","10001","10001","10001"], // H
    ["11111","00100","00100","00100","00100","00100","11111"], // I
    ["00111","00010","00010","00010","00010","10010","01100"], // J
    ["10001","10010","10100","11000","10100","10010","10001"], // K
    ["10000","10000","10000","10000","10000","10000","11111"], // L
    ["10001","11011","10101","10101","10001","10001","10001"], // M
    ["10001","11001","10101","10011","10001","10001","10001"], // N
    ["01110","10001","10001","10001","10001","10001","01110"], // O
    ["11110","10001","10001","11110","10000","10000","10000"], // P
    ["01110","10001","10001","10001","10101","10010","01101"], // Q
    ["11110","10001","10001","11110","10100","10010","10001"], // R
    ["01111","10000","10000","01110","00001","00001","11110"], // S
    ["11111","00100","00100","00100","00100","00100","00100"], // T
    ["10001","10001","10001","10001","10001","10001","01110"], // U
    ["10001","10001","10001","10001","10001","01010","00100"], // V
    ["10001","10001","01010","00100","01010","10001","10001"], // W
    ["10001","10001","01010","00100","00100","00100","00100"], // X
    ["10001","10001","01010","00100","00100","00100","00100"], // Y
    ["11111","00001","00010","00100","01000","10000","11111"], // Z
    ["01110","10001","10011","10101","11001","10001","01110"], // 0
    ["00100","01100","00100","00100","00100","00100","11111"], // 1
    ["01110","10001","00001","00010","00100","01000","11111"], // 2
    ["01110","10001","00001","00110","00001","10001","01110"], // 3
    ["00010","00110","01010","10010","11111","00010","00010"], // 4
    ["11111","10000","11110","00001","00001","10001","01110"], // 5
    ["01110","10001","10000","11110","10001","10001","01110"], // 6
    ["11111","00001","00010","00100","01000","01000","01000"], // 7
    ["01110","10001","10001","01110","10001","10001","01110"], // 8
    ["01110","10001","10001","01111","00001","10001","01110"]  // 9
];
BLANK = ["00000","00000","00000","00000","00000","00000","00000"];

function upper_ch(ch) =
    let (o = ord(ch)) (o >= 97 && o <= 122) ? chr(o - 32) : ch;

function glyph_of(ch) =
    let (u = upper_ch(ch))
    u == " " ? BLANK
             : let (i = search(u, LETTERS)) len(i) > 0 ? GLYPHS[i[0]] : undef;

// World-space centre of glyph pixel (ci, ry, cx); ry counts down from top.
function cell_xy(ci, ry, cx) =
    [ci * (GLYPH_W + char_gap) * cell + cx * cell,
     (GLYPH_H - 1 - ry) * cell];

// Is a glyph pixel ON? Bounds-checked.
function on_at(g, ry, cx) =
    ry >= 0 && ry < GLYPH_H && cx >= 0 && cx < GLYPH_W && g[ry][cx] == "1";

// ---------------------------------------------------------------------
// Seeded dendritic snowflake generator (adapted from
// snowflakes/seeded_snowflake.scad; duplicated per repo rules)
// ---------------------------------------------------------------------

// rv = rands(0, 1, RN, s) is a pure function of s: identical every run.
function ri(rv, i) = rv[i % RN];

// Arm count for a flake with seeded vector rv: the fixed count, or (when
// arms is the word "random") an inclusive 4..12 draw from the same
// seeded stream at slot ARM_DRAW_IDX. rands() values lie in [0, 1), so
// floor(u * 9) is 0..8.
function arms_of(rv) =
    arms == "random" ? 4 + min(8, floor(ri(rv, ARM_DRAW_IDX) * 9)) : arms;

// Clamp a branch length so its tip stays inside radius 0.99 * FR
// (radial clamp: endpoint distance <= |root| + blen).
function fit_len(root, blen) = min(blen, max(0, 0.99 * FR - norm(root)));

// One side branch (plus its seeded sub-branches), rooted at 2D point `root`.
// `bl` is a clamped copy of `blen`; the parameter is never reassigned.
module branch(rv, root, blen, bang, depth, idx) {
    w0 = max(min_width, spine_w * pow(0.65, depth));
    w1 = max(min_width, w0 * 0.6);
    bl = fit_len(root, blen);
    hull() {
        translate(root) circle(d = w0);
        translate([root[0] + bl * cos(bang), root[1] + bl * sin(bang)])
            circle(d = w1);
    }
    if (depth < max_depth && ri(rv, idx) < sub_prob) {
        f = 0.45 + 0.30 * ri(rv, idx + 1);
        cx = root[0] + bl * f * cos(bang);
        cy = root[1] + bl * f * sin(bang);
        cbang = bang + (ri(rv, idx + 2) < 0.5 ? -1 : 1) * (15 + 25 * ri(rv, idx + 3));
        clen = bl * length_taper * (0.75 + 0.40 * ri(rv, idx + 4));
        if (clen >= min_width)
            branch(rv, [cx, cy], clen, cbang, depth + 1, idx + 17);
    }
}

// One arm along +X: tapered spine + independently seeded branches on both
// sides of the spine (organic look; no mirrored halves).
module arm(rv) {
    hull() {
        circle(d = spine_w);
        translate([FR - spine_w * 0.35, 0])
            circle(d = max(min_width, spine_w * 0.55));
    }
    nb = max(1, bmin + floor(ri(rv, 0) * (bmax - bmin + 1)));
    for (k = [0 : nb - 1]) {
        f    = 0.16 + 0.64 * ri(rv, 1 + 2 * k);
        d    = FR * f;
        bang = branch_angle * (2 * ri(rv, 2 + 2 * k) - 1);
        idx  = 100 + 13 * k;
        blen = FR * branch_len * (1.2 - 0.6 * f) * (0.8 + 0.4 * ri(rv, idx + 1));
        branch(rv, [d, 0], blen, bang, 0, idx);
        i2    = idx + 311;
        bang2 = -branch_angle * (2 * ri(rv, i2) - 1);
        blen2 = blen * (0.7 + 0.6 * ri(rv, i2 + 1));
        branch(rv, [d, 0], blen2, bang2, 0, i2);
    }
}

// One flake in 2D: hex hub, na arms, whole-flake spin.
module flake_2d(s) {
    rv = rands(0, 1, RN, s);
    na = arms_of(rv);
    rotate(360 * ri(rv, SPIN_IDX)) {
        circle(r = hub_r, $fn = 6);
        for (i = [0 : na - 1])
            rotate(i * 360 / na) arm(rv);
    }
}

// ---------------------------------------------------------------------
// Word layout
// ---------------------------------------------------------------------

FR = cell * flake_fill / 2;          // flake bounding radius
hub_r = max(2 * min_width, FR * 0.14);
spine_w = max(min_width, FR * 0.08);
bmin = min(branch_min, branch_max);  // guard: user may swap the two
bmax = max(branch_min, branch_max);

assert(arms == "random" || (is_num(arms) && arms >= 3),
       "arms must be a number >= 3, or the word \"random\"");
assert(thickness > 0, "thickness must be > 0");
assert(min_width > 0, "min_width must be > 0");

CHARS = len(word) > 0 ? [0 : len(word) - 1] : [];

module word_2d() {
    for (ci = CHARS) {
        g = glyph_of(word[ci]);
        if (is_undef(g)) {
            echo(str("snowflake_words: no glyph for '", word[ci], "' - skipped"));
        } else {
            for (ry = [0 : GLYPH_H - 1], cx = [0 : GLYPH_W - 1])
                if (g[ry][cx] == "1") {
                    k = ci * 1000 + ry * GLYPH_W + cx;   // unique per cell
                    translate(cell_xy(ci, ry, cx))
                        flake_2d(seed + k * 9973);
                }
        }
    }
}

// ---------------------------------------------------------------------
// Link bars: every ON pixel is joined to each of its ON 8-neighbours by a
// hull of two circles, centre to centre, through the flake hubs. Only the
// four forward directions (E, S, SE, SW) are checked, so each adjacent
// pair gets exactly one bar. Bars meeting at a shared pixel merge, hence
// an 8-connected glyph prints as one solid piece for any seed.
// ---------------------------------------------------------------------

module connectors_2d() {
    lw = max(min_width, link_width);
    for (ci = CHARS) {
        g = glyph_of(word[ci]);
        if (!is_undef(g)) {
            for (ry = [0 : GLYPH_H - 1], cx = [0 : GLYPH_W - 1])
                if (g[ry][cx] == "1") {
                    p = cell_xy(ci, ry, cx);
                    for (d = [[1, 0], [0, 1], [1, 1], [-1, 1]]) {
                        nx = cx + d[0];
                        ny = ry + d[1];
                        if (nx >= 0 && nx < GLYPH_W && ny >= 0 && ny < GLYPH_H
                            && g[ny][nx] == "1")
                            hull() {
                                translate(p) circle(d = lw);
                                translate(p + [d[0] * cell, -d[1] * cell])
                                    circle(d = lw);
                            }
                    }
                }
        }
    }
}

// An ON pixel with no ON 8-neighbour can never be linked; count them so a
// hand-edited glyph cannot silently float a flake free.
ISOLATED = len([for (ci = CHARS, ry = [0 : GLYPH_H - 1], cx = [0 : GLYPH_W - 1])
    let (g = glyph_of(word[ci]))
    if (!is_undef(g) && g[ry][cx] == "1"
        && len([for (dr = [-1, 0, 1], dc = [-1, 0, 1])
                if ((dr != 0 || dc != 0) && on_at(g, ry + dr, cx + dc)) 1])
        == 0) 1]);

W_CELLS = (max(len(word) - 1, 0)) * (GLYPH_W + char_gap) + GLYPH_W;
FLAKE_N = len([for (ci = CHARS, ry = [0 : GLYPH_H - 1], cx = [0 : GLYPH_W - 1])
                 let (g = glyph_of(word[ci]))
                 if (!is_undef(g) && g[ry][cx] == "1") 1]);

// Worst-case printed envelope. Every pixel's geometry stays within
// ENV_SIDE of its cell centre: branch/sub-branch tips are clamped to
// 0.99 * FR and their tip circle adds max(min_width, 0.6*spine_w)/2
// (the spine tip and hub are smaller for sane settings). So the part
// never exceeds the grid of pixel centres plus 2 * ENV_SIDE.
ENV_SIDE = 0.99 * FR + max(min_width, 0.6 * spine_w) / 2;
ENV_W = max(W_CELLS - 1, 0) * cell + 2 * ENV_SIDE;
ENV_H = max(GLYPH_H - 1, 0) * cell + 2 * ENV_SIDE;

echo(str("snowflake_words: word=\"", word, "\"  seed=", seed,
         "  flakes=", FLAKE_N,
         "  isolated=", ISOLATED,
         "  arms=", (arms == "random" ? "random 4..12" : arms),
         "  size=", W_CELLS * cell, " x ", GLYPH_H * cell, " mm",
         "  bed envelope <= ", round(ENV_W * 10) / 10, " x ",
         round(ENV_H * 10) / 10, " mm"));

translate(centered ? [-W_CELLS * cell / 2, -GLYPH_H * cell / 2] : [0, 0])
    linear_extrude(height = thickness)
        union() {
            word_2d();
            connectors_2d();
        }