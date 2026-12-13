// Sci-fi Xbox Series X controller stand (FDM, 4-color multi-part)
// Parts: base (dark armor), cradle (mid), accent (cyan glow), fin (amber)
// Render: openscad -D 'part="base"' -o out/base.stl xbox_stand.scad
//         openscad -o out/preview.png --imgsize=1200,900 xbox_stand.scad

part = "all";          // all | base | cradle | accent | fin
$fn = 64;

// ---- Controller fit (Series X) ----
ctrl_w = 158;          // controller width
ctrl_h = 102;          // controller height
clearance = 4;         // fit clearance

// ---- Stand geometry ----
base_w = 200;
base_d = 128;
base_h = 12;
base_bevel = 10;
cradle_angle = 20;     // degrees from vertical
cradle_w = ctrl_w + clearance + 10;   // 172
back_w = 150;          // backrest width (narrower than rails)
cradle_h = ctrl_h + 30;
cradle_t = 6;
cradle_back_h = 84;

module rounded_box(w, d, h, r) {
    hull() {
        translate([-w/2+r, -d/2+r, 0]) cylinder(h=h, r=r);
        translate([ w/2-r, -d/2+r, 0]) cylinder(h=h, r=r);
        translate([-w/2+r,  d/2-r, 0]) cylinder(h=h, r=r);
        translate([ w/2-r,  d/2-r, 0]) cylinder(h=h, r=r);
    }
}

// angular armor slab: octagonal footprint
module armor_slab(w, d, h, cut) {
    linear_extrude(height=h)
        polygon([
            [-w/2+cut, -d/2], [ w/2-cut, -d/2],
            [ w/2, -d/2+cut], [ w/2,  d/2-cut],
            [ w/2-cut,  d/2], [-w/2+cut,  d/2],
            [-w/2,  d/2-cut], [-w/2, -d/2+cut]
        ]);
}

module base() {
    union() {
        // main armor slab
        armor_slab(base_w, base_d, base_h, base_bevel);
        // raised cradle mount
        translate([0, -20, base_h])
            armor_slab(cradle_w + 22, 52, 10, 8);
        // front lip
        translate([0, base_d/2 - 16, base_h])
            armor_slab(cradle_w + 22, 14, 9, 5);
        // side wings (sci-fi swept fins on base)
        for (sx = [-1, 1]) {
            translate([sx*(base_w/2 - 14), 6, base_h])
                scale([sx, 1, 1])
                    linear_extrude(height=7)
                        polygon([[0,-26],[14,-26],[14,18],[0,30]]);
        }
    }
}

module cradle() {
    union() {
        // backrest, angled
        translate([0, -20, base_h + 10])
            rotate([-cradle_angle, 0, 0])
                translate([0, -cradle_t/2, 0])
                    rounded_box(back_w, cradle_t, cradle_back_h, 6);
        // side rails (cradle the controller grips)
        for (sx = [-1, 1]) {
            translate([sx*(ctrl_w/2 + 6), -20, base_h + 10])
                rotate([-cradle_angle, 0, 0])
                    translate([0, -cradle_t/2, 0])
                        rounded_box(10, cradle_t + 8, cradle_back_h * 0.74, 4);
        }
        // front lip (holds controller bottom)
        translate([0, 36, base_h + 10])
            rotate([-cradle_angle, 0, 0])
                rounded_box(cradle_w, 9, 16, 4);
        // top visor ridge
        translate([0, -20, base_h + 10])
            rotate([-cradle_angle, 0, 0])
                translate([0, -cradle_t/2 - 1, cradle_back_h - 6])
                    rounded_box(back_w - 20, cradle_t + 4, 8, 3);
    }
}

module accent() {
    union() {
        // glowing strip on base front
        translate([0, base_d/2 - 5, base_h - 3])
            rounded_box(cradle_w + 6, 4, 5, 2);
        // glowing strip along cradle top edge
        translate([0, -20, base_h + 10])
            rotate([-cradle_angle, 0, 0])
                translate([0, -cradle_t/2 - 3, cradle_back_h - 2])
                    rounded_box(back_w - 30, 3, 4, 2);
        // glowing side strips on base wings
        for (sx = [-1, 1]) {
            translate([sx*(base_w/2 - 7), 6, base_h + 7])
                rounded_box(12, 40, 2, 1);
        }
    }
}

module fin() {
    union() {
        // sci-fi antenna fin on back-left of base (thin in X, tall in Z, slanted top)
        translate([-base_w/2 + 24, -base_d/2 + 20, base_h])
            rotate([0, 90, 0])
                linear_extrude(height=6)
                    polygon([[0,0],[20,0],[20,26],[0,36]]);
        // beacon on top of fin
        translate([-base_w/2 + 24 + 3, -base_d/2 + 20 - 2, base_h + 34])
            cylinder(h=7, r=3.5);
        // small rear-right fin
        translate([base_w/2 - 36, -base_d/2 + 20, base_h])
            rotate([0, 90, 0])
                linear_extrude(height=5)
                    polygon([[0,0],[16,0],[16,16],[0,22]]);
    }
}

module part_all() {
    color("#2b2f36") base();
    color("#3a4048") cradle();
    color("#39d0d8") accent();
    color("#e8b13c") fin();
}

if (part == "all") {
    part_all();
} else if (part == "base") {
    base();
} else if (part == "cradle") {
    cradle();
} else if (part == "accent") {
    accent();
} else if (part == "fin") {
    fin();
}
