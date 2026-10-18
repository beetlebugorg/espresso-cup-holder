// Rancilio Silvia Pro X, reference model for fit checks.
//
// The dimensions come from the official front photo (manual 2024-03, page 10)
// and a side photo (Sweet Maria's). The front photo is scaled from the 250 mm
// body width. A camera model corrects the
// perspective: a pinhole camera 1772 mm in front of the head and 408 mm
// above the floor, solved from the drip tray edges. The side photo gives the
// depths (420 mm head front to back). Expect about +/- 3 mm on the main features.
//
// Coordinates match silvia_cup_holder.scad:
//   X = across (0 = group center), Y = depth (0 = front edge of the drip tray,
//   +Y goes into the machine), Z = up (0 = top of the cup tray grid).
// Call silvia_pro_x(grid_gap) where grid_gap is the grid setting:
// 80, 90, or 100 mm from the spouts to the grid.

$fn = 64;

// ---------- measured values (mm, floor = 0) ----------
sx_body_w = 250;     // body width
sx_top = 369;        // top of the machine
sx_cap_z0 = 245;     // bottom of the head (upper front cap)
sx_cap_y0 = 29;      // front face of the head
sx_panel_y = 145;    // lower front panel (behind the group)
sx_column_y1 = 187;  // back of the black side frame
sx_back_y = 449;     // back of the machine
sx_plinth_z = 30;    // top of the black plinth
sx_feet_h = 8;
sx_tray_w = 260;     // drip tray width
sx_tray_d = 140;     // drip tray depth (front to the lower panel)
sx_tray_face = 37;   // height of the tray front face
sx_spout_z = 151;    // bottom of the portafilter spouts
sx_group_y = 97;     // group center
sx_group_z0 = 203;   // bottom of the black group cover

steel = [0.80, 0.81, 0.83];
steel_dk = [0.62, 0.63, 0.66];
black = [0.10, 0.10, 0.11];
rubber = [0.16, 0.16, 0.17];
chrome = [0.90, 0.91, 0.93];

module rbox(size, r) {
    // box with rounded vertical edges
    hull() for (x = [r, size[0] - r], y = [r, size[1] - r])
        translate([x, y, 0]) cylinder(r = r, h = size[2]);
}

// ---------- body ----------
module sx_body() {
    w = sx_body_w;
    // feet
    color(black) for (x = [-w / 2 + 25, w / 2 - 25], y = [sx_panel_y + 25, sx_back_y - 25])
        translate([x, y, 0]) cylinder(d = 24, h = sx_feet_h);
    // black plinth under the body
    color(black) translate([-w / 2, sx_panel_y - 4, sx_feet_h])
        cube([w, sx_back_y - sx_panel_y + 4, sx_plinth_z - sx_feet_h]);
    // black side frame (the dark band between the head and the rear body)
    color(black) translate([-w / 2, sx_panel_y, sx_plinth_z])
        cube([w, sx_column_y1 - sx_panel_y, sx_top - sx_plinth_z]);
    // stainless rear body (water tank housing)
    color(steel) translate([-w / 2, sx_column_y1, sx_plinth_z])
        cube([w, sx_back_y - sx_column_y1, sx_top - sx_plinth_z]);
    // lower front panel
    color(steel) translate([-w / 2 + 1, sx_panel_y - 1, sx_plinth_z])
        cube([w - 2, 1.5, sx_cap_z0 - sx_plinth_z]);
    // head (upper front cap), rolled front corners
    color(steel) translate([-w / 2, sx_cap_y0, sx_cap_z0])
        rbox([w, sx_panel_y - sx_cap_y0 + 1, sx_top - sx_cap_z0], 8);
    // top: cup plate and water tank lid (right rear)
    color(steel_dk) translate([-w / 2 + 8, sx_column_y1 + 8, sx_top - 0.5]) cube([w - 90, sx_back_y - sx_column_y1 - 16, 1]);
    color(black) translate([w / 2 - 78, sx_column_y1 + 12, sx_top - 0.5]) {
        rbox([70, sx_back_y - sx_column_y1 - 24, 1], 5);
        translate([35, (sx_back_y - sx_column_y1 - 24) / 2, 0]) cylinder(d = 34, h = 1.5);
    }
}

// ---------- head controls (all on the head front face, Y = sx_cap_y0) ----------
module sx_button(x0, x1, z0, z1, icon = "") {
    color(black) translate([x0, sx_cap_y0 - 3, z0]) cube([x1 - x0, 3.1, z1 - z0]);
    // rocker
    color([0.05, 0.05, 0.06]) translate([x0 + 2.5, sx_cap_y0 - 6, z0 + 6]) cube([x1 - x0 - 5, 3.1, z1 - z0 - 9]);
    if (icon != "")
        color("white") translate([(x0 + x1) / 2, sx_cap_y0 - 6.2, (z0 + z1) / 2 + 3]) rotate([90, 0, 0])
            linear_extrude(0.3) text(icon, size = 5, halign = "center", valign = "center");
}

module sx_controls() {
    // left column: main switch, steam, hot water
    sx_button(-105, -80, 325.7, 355.4, "I");
    sx_button(-105, -80, 291.2, 320.9, "~");
    sx_button(-105, -80, 256.7, 286.4, "o");
    // coffee button
    sx_button(-11.7, 13.2, 290.8, 320.9, "c");
    // display with - 93 +
    color(black) translate([-31.6, sx_cap_y0 - 2, 325.3]) cube([64.3, 2.1, 30.1]);
    color([0.18, 0.18, 0.2]) translate([-12, sx_cap_y0 - 2.4, 333]) cube([23, 0.5, 14]);
    color("white") translate([0, sx_cap_y0 - 2.6, 340]) rotate([90, 0, 0])
        linear_extrude(0.3) text("93", size = 8, halign = "center", valign = "center");
    color("white") for (p = [[-22, "-"], [23, "+"]]) translate([p[0], sx_cap_y0 - 2.6, 340]) rotate([90, 0, 0])
        linear_extrude(0.3) text(p[1], size = 7, halign = "center", valign = "center");
    // logo plate
    color(black) translate([40, sx_cap_y0 - 1.5, 336.6]) rbox_y([71, 1.6, 16.6], 2);
    color("white") translate([75.5, sx_cap_y0 - 1.7, 344.9]) rotate([90, 0, 0])
        linear_extrude(0.3) text("RANCILIO", size = 8.5, halign = "center", valign = "center",
                                 font = "Liberation Sans:style=Bold");
    // steam knob (chrome body, black dial) and LED
    translate([96.5, sx_cap_y0, 273.6]) rotate([90, 0, 0]) {
        color(chrome) cylinder(d1 = 52, d2 = 46, h = 14);
        color(black) translate([0, 0, 14]) cylinder(d1 = 38, d2 = 34, h = 8);
        color(chrome) translate([0, 0, 22]) cylinder(d = 26, h = 2);
        color(black) translate([0, 0, 24]) cylinder(d = 22, h = 0.5);
        // lever
        color(chrome) rotate([0, 0, 60]) translate([-4, 14, 0]) cube([8, 16, 12]);
    }
    color([0.3, 0.9, 0.3]) translate([93.2, sx_cap_y0 - 0.5, 304.4]) rotate([90, 0, 0]) cylinder(d = 3, h = 0.6);
}

// box with rounded edges, seen from the front (rounded in X-Z)
module rbox_y(size, r) {
    hull() for (x = [r, size[0] - r], z = [r, size[2] - r])
        translate([x, 0, z]) rotate([-90, 0, 0]) cylinder(r = r, h = size[1]);
}

// ---------- lower panel parts ----------
module sx_lower() {
    // pressure gauge
    translate([-58, sx_panel_y, 105.2]) rotate([90, 0, 0]) {
        color(chrome) cylinder(d = 43, h = 10);
        color("white") translate([0, 0, 10]) cylinder(d = 36, h = 0.5);
        color(black) translate([0, 0, 10.5]) rotate([0, 0, 40]) translate([-0.6, -2, 0]) cube([1.2, 16, 0.4]);
        color(chrome) translate([0, 0, 10]) difference() { cylinder(d = 41, h = 2); translate([0, 0, -1]) cylinder(d = 36, h = 4); }
    }
    // panel screws
    color(chrome) for (x = [-111.5, 113.4]) translate([x, sx_panel_y, 154.5]) rotate([90, 0, 0]) cylinder(d = 7, h = 1.5);
    // hot water wand (left)
    color(chrome) translate([-95, 126, 195.7]) cylinder(d = 8, h = sx_cap_z0 - 195.7);
    color(chrome) translate([-92.2, 126, 148.1]) cylinder(d = 21, h = 47.6);
    // steam wand (right), rubber grip and ball joint
    color(chrome) translate([94.6, 63, 59.6]) cylinder(d = 10, h = sx_cap_z0 - 59.6);
    color(chrome) translate([94.6, 63, 59.6]) cylinder(d1 = 6, d2 = 10, h = 4);
    color(rubber) for (z = [173 : 4 : 192]) translate([94.6, 63, z]) cylinder(d1 = 19, d2 = 14, h = 4);
    color(chrome) translate([94.6, 63, 234]) sphere(d = 16);
}

// ---------- group and portafilter ----------
module sx_group() {
    // black group cover
    color(black) translate([0, sx_group_y, sx_group_z0])
        cylinder(d1 = 100, d2 = 106, h = sx_cap_z0 - sx_group_z0 + 0.1);
    // portafilter: chrome basket holder with lugs
    color(chrome) translate([0, sx_group_y, 186.2]) {
        cylinder(d1 = 64, d2 = 72, h = sx_group_z0 - 186.2);
        for (a = [90, 270]) rotate([0, 0, a]) translate([30, -6, 10]) cube([7, 12, 7]);
    }
    // double spout
    color(chrome) translate([0, sx_group_y - 4, 0]) {
        translate([0, 0, 172]) cylinder(d = 20, h = 15);
        for (s = [-1, 1]) hull() {
            translate([0, 0, 172]) sphere(d = 8);
            translate([s * 20, 0, sx_spout_z + 4]) sphere(d = 7);
        }
        for (s = [-1, 1]) translate([s * 20, 0, sx_spout_z]) cylinder(d1 = 5, d2 = 7, h = 5);
    }
    // handle: black, angled down toward the front, with a flared end
    color(black) hull() {
        translate([0, sx_group_y - 34, 195]) rotate([90, 0, 0]) cylinder(d = 24, h = 2);
        translate([0, -45, 176]) sphere(d = 30);
    }
    color(black) hull() {
        translate([0, -45, 176]) sphere(d = 30);
        translate([0, -70, 162]) scale([1, 1, 1.2]) sphere(d = 32);
    }
}

// ---------- drip tray and cup tray grid ----------
module sx_tray(top_z) {
    w = sx_tray_w; d = sx_tray_d;
    // tray box (cup tray lid over the drip tray)
    color(steel) difference() {
        translate([-w / 2, 0, top_z - sx_tray_face]) rbox([w, d, sx_tray_face], 3);
        // slots in the center oval
        for (i = [0 : 8]) {
            yy = 33 + i * 10;
            hw = 62.4 * sqrt(max(0, 1 - pow((yy - 73) / 45, 2)));
            translate([3, yy, top_z - 2]) hull() for (s = [-1, 1]) translate([s * (hw - 3), 0, 0]) cylinder(d = 4, h = 3);
        }
        // hole clusters, in arcs around the oval
        for (s = [-1, 1], ring = [0 : 2], k = [0 : 3]) {
            a = -36 + k * 24;
            rx = 80 + ring * 13; ry = 32 + ring * 7;
            translate([3 + s * rx * cos(a), 73 + ry * sin(a), top_z - 2]) cylinder(d = 7, h = 3);
        }
    }
    // dark inside of the holes and slots
    color([0.08, 0.08, 0.09]) translate([-w / 2 + 2, 2, top_z - 4]) cube([w - 4, d - 4, 1]);
}

// ---------- full machine ----------
// grid_gap: distance from the spouts down to the grid (80, 90, or 100)
module silvia_pro_x(grid_gap = 100) {
    tray_top = sx_spout_z - grid_gap;
    translate([0, 0, -tray_top]) {
        sx_body();
        sx_controls();
        sx_lower();
        sx_group();
        sx_tray(tray_top);
    }
}

// Set to false when you include this file from another file.
show_silvia = true;
if (show_silvia) silvia_pro_x();
