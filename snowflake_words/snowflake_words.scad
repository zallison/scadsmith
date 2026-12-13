// =====================================================================
// snowflake_words.scad — spell winter words with procedural snowflakes
// =====================================================================
// Every ON pixel of an embedded 5x7 bitmap font becomes one six-armed
// snowflake, grown from a per-position seed, so the same word always
// produces the same arrangement of flakes. A-Z, 0-9 and spaces are
// supported; the word is case-insensitive. Unknown characters are
// skipped with an echo warning.
//
// Printing
//   - Prints flat on the bed as extruded relief: Z up, no supports.
//   - Use a brim or raft: many small flakes with thin arms.
//   - thickness is the relief height; 2-4 mm suits wall art or a
//     desk piece. White/natural PLA glows best if you back-light it.
//
// Tuning
//   - flake_fill: flake diameter / letter-cell size. < 1 gives airy,
//     separated flakes; > 1 makes flakes touch so letters read as
//     continuous strokes.
//   - jitter: false = classic identical flakes; true = seeded organic
//     variation (reproducible for a given seed).
//   - char_gap widens letter spacing when neighbours overlap too much.
//   - seed changes the whole flake arrangement.
// =====================================================================

/* [Word] */
word = "Holidays";      // any mix of A-Z, 0-9 and spaces
seed = 42;              // change for a different flake arrangement

/* [Flakes] */
arms       = 6;         // symmetry of each flake (6 = classic)
branches   = 3;         // branch pairs per arm
flake_fill = 1.10;      // flake diameter / cell size
jitter     = true;      // seeded organic variation

/* [Layout] */
cell      = 6;          // mm per font pixel
char_gap  = 1;          // gap between letters, in cells
thickness = 2;          // relief height (mm)
centered  = true;       // centre the word on the origin

/* [Hidden] */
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
    ["10001","10001","10001","10101","10101","11011","01010"], // W
    ["10001","10001","01010","00100","01010","10001","10001"], // X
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

// ---------------------------------------------------------------------
// Snowflake generation
// ---------------------------------------------------------------------

// Deterministic pseudo-random in [0, 1) from a numeric seed.
function prand(s) = rands(0, 1, 1, s)[0];

// Branch position along the spoke: fraction of r, seeded, capped at 0.9 r.
function branch_pos(r, k, s) =
    min(r * (0.34 + 0.22 * k)
        * (jitter ? 1 + (prand(s + 13 * k) * 2 - 1) * 0.12 : 1),
        r * 0.9);

// Branch length: seeded, and always kept inside radius r.
function branch_len(r, d, k, s) =
    min(r * (0.42 - 0.09 * k)
        * (jitter ? 1 + (prand(s + 29 * k) * 2 - 1) * 0.15 : 1),
        2 * (r - d) * 0.95);

// One arm of a flake, pointing along +X, bounded by radius r.
module arm(r, t, s) {
    // tapered spoke from hub to tip
    hull() {
        circle(d = t);
        translate([r - t * 0.4, 0]) circle(d = t * 0.55);
    }
    // branch pairs at seeded positions and lengths
    for (k = [0 : branches - 1]) {
        d  = branch_pos(r, k, s);
        bl = branch_len(r, d, k, s);
        for (sgn = [-1, 1])
            hull() {
                translate([d, 0]) circle(d = t * 0.8);
                translate([d + bl * cos(60), sgn * bl * sin(60)])
                    circle(d = t * 0.5);
            }
    }
    // hexagonal tip plate
    translate([r - t * 0.9, 0]) circle(d = t * 1.8, $fn = 6);
}

// One flake: hub + `arms` identical arms, seeded overall rotation.
module snowflake(r, s) {
    t = r * 0.18;
    rotate(360 / arms * prand(s)) {
        circle(r = r * 0.24, $fn = 6);      // hub
        for (i = [0 : arms - 1])
            rotate(i * 360 / arms) arm(r, t, s + 101 * i + 7);
    }
}

// ---------------------------------------------------------------------
// Word layout
// ---------------------------------------------------------------------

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
                    translate([ci * (GLYPH_W + char_gap) * cell + cx * cell,
                               (GLYPH_H - 1 - ry) * cell])
                        snowflake(cell * flake_fill / 2, seed + k * 9973);
                }
        }
    }
}

FLAKE_R = cell * flake_fill / 2;
W_CELLS = (max(len(word) - 1, 0)) * (GLYPH_W + char_gap) + GLYPH_W;
FLAKE_N = len([for (ci = CHARS, ry = [0 : GLYPH_H - 1], cx = [0 : GLYPH_W - 1])
                 let (g = glyph_of(word[ci]))
                 if (!is_undef(g) && g[ry][cx] == "1") 1]);

echo(str("snowflake_words: word=\"", word, "\"  flakes=", FLAKE_N,
         "  size=", W_CELLS * cell, " x ", GLYPH_H * cell, " mm"));

translate(centered ? [-W_CELLS * cell / 2, -GLYPH_H * cell / 2] : [0, 0])
    linear_extrude(height = thickness) word_2d();