// Exports the meshes for the figures in the parameter guide, in assembled
// position. docs/guide/make_guide.mjs runs it once for each value of obj.
include <../../silvia_cup_holder.scad>
include <../../silvia_pro_x.scad>
show_holder = false;
show_silvia = false;
obj = "legs";
// Coarser curves than the print files, so the export is fast. The figures are small.
$fa = 3;
$fs = 0.8;

module glass() {
    difference() {
        cylinder(d1 = cup_base_d, d2 = cup_base_d + 4, h = cup_height);
        translate([0, 0, 4]) cylinder(d1 = cup_base_d - 5, d2 = cup_base_d - 1, h = cup_height);
    }
    rotate([0, 0, handle_angle - 90]) translate([cup_base_d / 2 - 1, -6, cup_height * 0.3]) cube([55, 12, 16]);
}

tray_top = sx_spout_z - spout_height;
// The half of the parts on the -X side of the plane through the hub center.
module half() { translate([-200, -50, -50]) cube([200, 400, 200]); }
// The hub and the pedestal only, as in the fit-test parts.
module hub_zone() { translate([0, group_y, -1]) cylinder(r = hub_d / 2 + 2, h = bar_h + 2); }

if (obj == "legs") legs_piece();
else if (obj == "cup") cup_piece();
else if (obj == "glass") translate([0, group_y, platform_z]) glass();
else if (obj == "machine") translate([0, 0, -tray_top]) { sx_body(); sx_lower(); sx_group(); }
else if (obj == "tray") translate([0, 0, -tray_top]) sx_tray(tray_top);
else if (obj == "legs_cut") intersection() { legs_piece(); half(); }
else if (obj == "cup_cut") intersection() { cup_piece(); half(); }
else if (obj == "fit_legs") intersection() { legs_piece(); hub_zone(); }
else if (obj == "fit_cup") intersection() { cup_piece(); translate([0, group_y, 0]) cylinder(r = r_lug + 1, h = collar_top + 2); }
