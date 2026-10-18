// Preview of the holder on the Silvia Pro X model, with the cup and
// dimension lines.
// view = "front", "side", "top", "iso", "section", "print", "lock", or "anim"
include <silvia_cup_holder.scad>
include <silvia_pro_x.scad>
show_holder = false;
show_silvia = false;
view = "iso";
// Animation time, 0 to 1 (view = "anim"). It follows $t, so View > Animate drives it.
anim_t = $t;
// Show the machine model
show_machine = true;

lw = 0.8;     // dimension line width
ts = 6;       // text size

// The machine model. Its grid sits at Z = 0 and its spouts are
// spout_height above the grid (the grid setting: 80, 90, or 100).
tray_z = -sx_tray_face;                // bottom of the drip tray

module cup() {
    translate([0, group_y, platform_z]) {
        color([0.6, 0.85, 1, 0.45]) difference() {
            cylinder(d1 = cup_base_d, d2 = cup_base_d + 4, h = cup_height);
            translate([0, 0, 4]) cylinder(d1 = cup_base_d - 5, d2 = cup_base_d - 1, h = cup_height);
        }
        // spout lip on the rim
        color([0.6, 0.85, 1, 0.45]) rotate([0, 0, handle_angle + 90])
            translate([cup_base_d / 2, 0, cup_height - 6]) rotate([0, 0, 45]) cube([7, 7, 6], center = false);
        // wood handle
        color([0.55, 0.36, 0.2]) rotate([0, 0, handle_angle - 90])
            translate([cup_base_d / 2, -6, cup_height * 0.3]) cube([55, 12, 16]);
        // espresso
        color([0.3, 0.17, 0.08, 0.85]) translate([0, 0, 4]) cylinder(d = cup_base_d - 6, h = 25);
    }
}

// ---------- dimension lines ----------
// In the XZ plane at depth y (seen from the front).
module dim_xz(a, b, y, label, tside = 1) {
    d = b - a; L = norm(d); ang = atan2(d[1], d[0]);
    translate([a[0], y, a[1]]) rotate([0, -ang, 0]) {
        translate([0, -lw / 2, -lw / 2]) cube([L, lw, lw]);
        for (e = [0, L]) translate([e - lw / 2, -lw / 2, -3]) cube([lw, lw, 6]);
        translate([L / 2, 0, tside > 0 ? 2 : -ts - 2])
            rotate([90, 0, 0]) linear_extrude(1)
                text(label, size = ts, halign = "center", font = "Liberation Sans:style=Bold");
    }
}

// In the YZ plane at x (seen from the right side).
module dim_yz(a, b, x, label, tside = 1) {
    d = b - a; L = norm(d); ang = atan2(d[1], d[0]);
    translate([x, a[0], a[1]]) rotate([0, 0, 90]) rotate([0, -ang, 0]) {
        translate([0, -lw / 2, -lw / 2]) cube([L, lw, lw]);
        for (e = [0, L]) translate([e - lw / 2, -lw / 2, -3]) cube([lw, lw, 6]);
        translate([L / 2, 0, tside > 0 ? 2 : -ts - 2])
            rotate([90, 0, 180]) linear_extrude(1) mirror([1, 0, 0])
                text(label, size = ts, halign = "center", font = "Liberation Sans:style=Bold");
    }
}

// In the XY plane at height z (seen from the top).
module dim_xy(a, b, z, label, tside = 1) {
    d = b - a; L = norm(d); ang = atan2(d[1], d[0]);
    translate([a[0], a[1], z]) rotate([0, 0, ang]) {
        translate([0, -lw / 2, 0]) cube([L, lw, lw]);
        for (e = [0, L]) translate([e - lw / 2, -3, 0]) cube([lw, 6, lw]);
        translate([L / 2, tside > 0 ? 2 : -ts - 2, 0])
            linear_extrude(1)
                text(label, size = ts, halign = "center", font = "Liberation Sans:style=Bold");
    }
}

function f(v) = str(round(v * 10) / 10);
rim = platform_z + cup_height;

function ease(x) = let(c = max(0, min(1, x))) c * c * (3 - 2 * c);

// Assembly animation at time t (0 to 1):
// 1. drop the cup piece into the hub, 2. turn it to lock,
// 3. push the holder back to the panel, 4. put in the glass
module anim_scene(t) {
    p1 = ease(t / 0.3);
    p2 = ease((t - 0.35) / 0.2);
    p3 = ease((t - 0.6) / 0.2);
    p4 = ease((t - 0.85) / 0.12);
    translate([0, -70 * (1 - p3), 0]) {
        assembly(1 - p2, 70 * (1 - p1));
        if (p4 > 0) translate([0, 0, 50 * (1 - p4)]) cup();
    }
    if (show_machine) silvia_pro_x(spout_height);
}

if (view == "anim") {
    anim_scene(anim_t);
} else if (view == "section") {
    // cutaway through the cup center, seen from the right side
    difference() {
        union() { assembly(); cup(); }
        translate([0, -200, -50]) cube([400, 400, 300]);
    }
    color("Black") {
        dim_yz([group_y - 40, 0], [group_y - 40, platform_z], -1, str("floor ", f(platform_z)), 1);
    }
} else if (view == "print") {
    // both pieces in print orientation, side by side
    color("DarkOrange") translate([0, 0, bar_h]) rotate([180, 0, 0]) translate([0, -group_y, 0]) legs_piece();
    color("Orange") translate([0, 75, -base_lift]) translate([0, -group_y, 0]) cup_piece();
    color("Black") {
        dim_xy([-overall_w / 2, -hub_d / 2 - 12], [overall_w / 2, -hub_d / 2 - 12], 0,
               str("legs ", f(overall_w), " x ", f(hub_d), " x ", f(bar_h + leg_drop), " high"), -1);
        dim_xy([-cradle_od / 2, 75 + panel_dist + 8], [cradle_od / 2, 75 + panel_dist + 8], 0,
               str("cup OD ", f(cradle_od), ", height ", f(cradle_top)), 1);
    }
} else if (view == "lock") {
    // the twist lock: legs piece, and the cup piece raised and turned to the keyways
    color("DarkOrange") legs_piece();
    color("Orange") translate([0, group_y, 45]) rotate([0, 0, twist]) translate([0, -group_y, 0]) cup_piece();
} else {
    assembly(explode > 0 ? 1 : 0, explode);
    translate([0, 0, 2 * explode]) cup();
    if (show_machine) silvia_pro_x(spout_height);

    color("Black") {
        if (view == "front" || view == "iso") {
            yd = -40;
            dim_xz([-overall_w / 2, tray_z - 12], [overall_w / 2, tray_z - 12], yd,
                   str("legs width ", f(overall_w)), -1);
            dim_xz([-grate_width / 2, spout_height + 90], [grate_width / 2, spout_height + 90], yd,
                   str("grate width ", f(grate_width)), 1);
            dim_xz([55, 0], [55, platform_z], yd, str("floor ", f(platform_z)), 1);
            dim_xz([-55, 0], [-55, rim], yd, str("rim ", f(rim)), 1);
            dim_xz([-115, 0], [-115, spout_height], yd, str("spout ", f(spout_height)), 1);
            dim_xz([cradle_od / 2 + 5, rim], [cradle_od / 2 + 5, spout_height], yd,
                   str("gap ", f(spout_gap)), -1);
        }
        if (view == "side") {
            xd = grate_width / 2 + 30;
            dim_yz([0, -leg_drop - 10], [group_y, -leg_drop - 10], xd,
                   str("grate edge to group ", f(group_y)), -1);
            dim_yz([group_y + 45, 0], [group_y + 45, platform_z], xd, str("floor ", f(platform_z)), 1);
            dim_yz([group_y - 45, 0], [group_y - 45, rim], xd, str("rim ", f(rim)), 1);
            dim_yz([group_y - 95, 0], [group_y - 95, spout_height], xd,
                   str("spout ", f(spout_height)), 1);
        }
        if (view == "top") {
            zt = spout_height + 150;
            dim_xy([-overall_w / 2, -25], [overall_w / 2, -25], zt, str("legs width ", f(overall_w)), -1);
            dim_xy([-cradle_od / 2, group_y + 50], [cradle_od / 2, group_y + 50], zt,
                   str("cradle OD ", f(cradle_od), " / ID ", f(cradle_id)), 1);
            dim_xy([75, 0], [75, group_y], zt, str("group ", f(group_y)), 1);
        }
    }
}
