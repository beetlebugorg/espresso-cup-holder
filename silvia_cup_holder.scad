// Cup holder for the Rancilio Silvia Pro / Pro X.
// The holder keeps a 60.25 mm glass cup centered under the spouts.
//
// The holder has two pieces. Each piece prints with no supports.
//   1. Legs: a solid bar across the cup tray, with a round hub at the
//      center. The bar is wider at the ends. A long leg at each end goes down
//      over the side of the cup tray and grips it. Print it upside down
//      (the top face of the bar on the bed).
//   2. Cup: the cup cradle on a pedestal with a curved flare. A low ridge
//      goes all the way around the cup base, under the handle. The inside
//      prints as open infill (the "core" mesh), so drips go down through it.
//      Slice silvia_cup_holder_cup.3mf (make it with make_3mf.py).
//      Put the pedestal down into the hub. A cone on the pedestal sits in a
//      cone seat in the hub, so the cup piece stops at the correct height.
//      Turn it 40 degrees clockwise (seen from above) until it clicks.
//      Two lugs on the pedestal go under a lip in the hub. Two spring arms
//      in the hub push a rib into a groove in the pedestal. The lock is the
//      same when you turn the legs piece end for end, so the fin always
//      locks at 90 degrees to the bar. A stop face ends the turn. A fin at the back has a pad on its end. Push the holder
//      back until the pad touches the lower front panel of the machine.
//      Print it upright (as it sits on the machine).
//
// Axes: X = across the machine, Y = depth (+Y goes into the machine), Z = up.
// Z = 0 is the top of the cup tray. Y = 0 is the front edge of the cup tray.
// X = 0 is the group center (and the cup tray center).
// All dimensions are in mm. Measure your machine and set the values below.

/* [Output] */
// "assembly" shows the pieces in place. "legs" and "cup" give one piece
// in its print orientation. "core" gives the infill mesh for the inside of
// the cup piece, at the same position as "cup". "unlocked" shows the cup piece
// before the turn. "fit_legs" and "fit_cup" give only the twist lock parts of
// each piece, for a short test print of the click.
part = "assembly"; // [assembly, unlocked, legs, cup, core, fit_legs, fit_cup]
// Lift the cup piece this much above the legs piece (exploded view)
explode = 0; // [0:1:100]

/* [Machine] */
// Width of the cup tray (the grid lid on the drip tray), side to side
grate_width = 260;
// Thickness of the cup tray top sheet
grate_t = 1.5;
// Distance from the front edge of the cup tray back to the group center
// (used only to place the holder in the previews)
group_y = 97;
// Distance from the group center back to the lower front panel
panel_dist = 48;
// Height of the spout tips above the grid. The grid has three settings:
// 80, 90, or 100 mm from the portafilter.
spout_height = 100;

/* [Cup] */
// Outside diameter of the cup body at the base
cup_base_d = 60.25;
// Cup height from base to rim
cup_height = 53;
// Handle direction in degrees, for the previews only
// (0 = handle points to the front, toward you)
handle_angle = 0;

/* [Fit] */
// Gap between the cup rim and the spout tips. This gap lets the portafilter
// drop and turn out of the group.
spout_gap = 8;
// Radial clearance between the cup and the cradle wall
cup_clearance = 0.8;
// Squeeze on each side of the cup tray
grip_interference = 0.8;
// Height of the grip bump inside each leg
snap = 0.8;
// Twist lock clearance in the hub of the legs piece (radial and vertical)
fit = 0.25;
// The pedestal bottom and the lug tips are made smaller by this value
base_shrink = 0.3;
lug_trim = 1.5;      // degrees off each side of each lug
// The pedestal bottom stays this far above the cup tray. The cone seat
// in the hub carries the cup piece.
base_lift = 0.4;
// Depth of the click groove in the pedestal
click_depth = 0.5;
// The spring arms push on the groove with this much bend when locked.
// This removes rattle.
preload = 0.2;
// Gap between the push pad and the front panel
pad_gap = 0;

/* [Holder] */
wall = 2;            // thickness of the cradle wall
cradle_wall_h = 6;   // height of the ridge around the cup; keep it under the handle
floor_t = 3;         // sets the height where the flare meets the cradle wall
bar_w = 26;          // Y size of the bar at the hub
end_w = 50;          // Y size of the bar at the legs (a long grip stops the bar from turning)
bar_h = 5;           // Z size of the bar (solid; it lies flat on the cup tray)
edge_c = 1;          // chamfer on the top edges of the bar
leg_t = 4;           // leg thickness
leg_drop = 8;        // how far the legs go down the sides of the cup tray
corner_r = 3;        // outside corner radius of the legs piece outline
fillet_r = 10;       // fillet radius between the bar and the hub
pedestal_d = 40;
flare_r = 20;        // radius of the curved flare under the cradle
flare_round = 3;     // radius where the flare meets the cradle wall
// The inside of the cup piece prints as open infill (see part = "core").
// Drips go down through the infill and out of the bottom to the cup tray.
core_wall = 0.5;     // the core stops this far inside the outside surface
rim_chamfer = 1.2;   // lead-in chamfer on the inside top edge of the cradle
rim_round = 0.8;     // radius on the outside top edge of the cradle
fin_w = 5;           // X size of the push fin at the cup
fin_tip_w = 3;       // X size of the push fin at the pad
pad_w = 14;          // X size of the push pad
pad_t = 3;           // Y size of the push pad
pad_h = 16;          // height of the push pad above the cup tray

/* [Twist lock] */
lug_count = 2;       // keep 2: the lock is then the same at each end of the bar
lug_angle = 36;      // angular width of each lug
key_angle = 42;      // angular width of each keyway in the hub lip
twist = 40;          // turn from the keyways to the locked position
lip_t = 2.5;         // thickness of the hub lip above the lugs
lug_depth = 2.4;     // how far each lug sticks out from the pedestal
hub_d = 58;          // outside diameter of the hub
seat = 1.5;          // depth of the cone seat in the hub top
arm_t = 1.6;         // thickness of each spring arm
arm_slot = 1.2;      // width of the slot behind each spring arm
arm_angle = 42;      // angular length of each spring arm
lug_gap = 0.5;       // gap above and outside each lug, under the hub lip
arm_gap = 0.4;       // gap between each spring arm and the pedestal

/* [Printing] */
// Steepest overhang, in degrees from vertical. Every face that hangs is at
// this angle or steeper, and every part starts on the bed or on a layer
// below it, so nothing needs supports. Cura adds supports above its
// Support Overhang Angle (40 degrees by default). Keep this value smaller.
overhang = 35;

// Curve resolution: small facets give a smooth inside wall
$fa = 1;
$fs = 0.25;

// ---------- derived values ----------
kk = tan(overhang);                                   // radial step per mm of height on a hanging face
platform_z = spout_height - spout_gap - cup_height;  // top of the cradle floor
cradle_id = cup_base_d + 2 * cup_clearance;
cradle_od = cradle_id + 2 * wall;
r_out = cradle_od / 2;
cradle_top = platform_z + cradle_wall_h;
cradle_z0 = platform_z - floor_t;                     // bottom of the cradle floor
half_in = grate_width / 2 - grip_interference;        // inner face of each leg
overall_w = 2 * (half_in + leg_t);
r_ped = pedestal_d / 2;                               // pedestal outside radius
r_neck = r_ped - base_shrink;                         // pedestal bottom radius
r_hole = r_ped + fit;                                 // hole in the hub lip
r_lug = r_ped + lug_depth;                            // lug outside radius
r_under = r_lug + lug_gap;                               // undercut under the hub lip
lip_z0 = bar_h - lip_t;                               // bottom of the hub lip
lug_top = lip_z0 - lug_gap;
// cone seat: the hub cone and the pedestal cone are the same surface,
// at the overhang angle
cs_z0 = bar_h - seat;                                 // bottom of the hub cone
cone_z0 = cs_z0 - (r_hole - r_neck) / kk;             // bottom of the pedestal cone
collar_z0 = bar_h + 0.5;
r_collar = r_neck + kk * (collar_z0 - cone_z0);       // collar above the hub top
collar_top = collar_z0 + 1;
// click: spring arm bump and pedestal groove
r_groove = r_neck - click_depth;                      // groove bottom
r_tip = r_groove - preload;                           // bump tip, arm at rest
r_rel = r_tip - 0.15;                                 // relief where the bump moves free
arm_r0 = r_neck + arm_gap;                            // inside face of each arm, at the bottom
// Above cone_z0, the pedestal, the groove, the arms and the bumps all follow
// the cone. Radius of the arm inside face at height z:
function arm_in(z) = arm_r0 + kk * max(0, z - cone_z0);
click_a = twist + key_angle / 2 + 6;                  // bump angle from the lock angle
// curved flare: concave arc (flare_r), a line at the overhang angle, convex arc (flare_round)
flare_zc = cradle_z0 + 1;                             // top of the convex arc
flare_z0 = flare_zc - flare_round * sin(overhang) - flare_r * sin(overhang)
           - ((r_out - flare_round + flare_round * cos(overhang))
              - (r_ped + flare_r * (1 - cos(overhang)))) / kk;   // bottom of the flare

assert(flare_z0 >= collar_top + (r_collar - r_ped) + 2,
       str("Spout is too low for this cup: platform_z = ", platform_z));
assert(hub_d / 2 >= arm_in(bar_h) + arm_t + arm_slot + 3, "The hub is too small for the twist lock");
assert(arm_r0 < r_lug - base_shrink - 0.2, "The lugs can drop past the spring arms");
assert(panel_dist - pad_t > hub_d / 2 + 1, "The push pad must be outside the hub");

echo(str("Cradle floor top above the cup tray: ", platform_z, " mm"));
echo(str("Cup rim height above the cup tray: ", platform_z + cup_height, " mm"));
echo(str("Legs piece: ", overall_w, " x ", hub_d, " x ", bar_h + leg_drop, " mm"));

// Angular sector of a ring (2D), from angle a0 to a1
module sector(r0, r1, a0, a1) {
    difference() {
        polygon(concat([[0, 0]], [for (a = [a0 : (a1 - a0) / 24 : a1]) r1 * [cos(a), sin(a)]]));
        circle(r = r0);
    }
}

// Lug and keyway angles. The keyways are at 90 + k * 180 + twist (the
// unlocked position). The lugs lock at 90 + k * 180 (one lug points back,
// under the push fin). The turn goes from the keyways to the locked angle.
function key_a(k) = 90 + twist + k * 360 / lug_count;
function lock_a(k) = 90 + k * 360 / lug_count;

// ---------- cup piece ----------
// Outside profile (radius, Z) of the cup piece, for rotate_extrude
function body_profile() = concat(
    [[0, base_lift], [r_collar, base_lift], [r_collar, collar_top],
     [r_ped, collar_top + r_collar - r_ped]],
    [for (t = [0 : overhang / 12 : overhang]) [r_ped + flare_r * (1 - cos(t)), flare_z0 + flare_r * sin(t)]],
    [for (t = [-overhang : overhang / 12 : 0]) [r_out - flare_round + flare_round * cos(t),
                              flare_zc + flare_round * sin(t)]],
    [[r_out, cradle_top], [0, cradle_top]]);

// Radius of the pedestal bottom at angle a. Each spring arm bump moves in
// a relief, then up a ramp, then drops into a V groove at the lock angle.
function wrap(d) = d - 360 / lug_count * floor((d + 180 / lug_count) / (360 / lug_count));
function neck_r(a) = let(
    d = wrap(a - 90 - click_a),
    base = (d >= -twist - 6 && d <= -9) ? r_rel
         : (d > -9 && d < -3) ? r_rel + (r_neck - r_rel) * (d + 9) / 6
         : r_neck)
    min(base, r_groove + abs(d) * PI / 180 * r_neck);

// Removes the material outside the pedestal bottom shape. This makes the
// cone, the relief, and the groove. Above cone_z0 the shape grows with the
// cone, so the groove goes up the full height of the hub.
module neck_cutter() {
    n = 1440;
    z2 = collar_top + 3;                     // the shape is outside the body here
    rings = [[base_lift - 1, 0], [cone_z0, 0], [z2, kk * (z2 - cone_z0)]];
    pts = [for (rg = rings) for (i = [0 : n - 1]) let(a = i * 360 / n)
               concat((neck_r(a) + rg[1]) * [cos(a), sin(a)], [rg[0]])];
    difference() {
        translate([0, 0, base_lift - 1]) cylinder(r = r_collar + 2, h = z2 - base_lift + 0.99);
        polyhedron(pts, concat(
            [[for (i = [0 : n - 1]) i]],
            [[for (i = [n - 1 : -1 : 0]) 2 * n + i]],
            [for (j = [0 : 1]) for (i = [0 : n - 1])
                [(j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n, j * n + i]]));
    }
}

// Core of the cup piece (radius, Z): the part that prints as open infill.
// It goes from the bed up to the cradle floor. In the neck (the lugs and the
// click groove), it stays inside ri, so the neck prints solid.
module core_2d() {
    ri = r_rel - 1.8;                                    // inside radius of the neck
    z_neck = collar_top + r_collar - r_ped;              // top of the collar
    intersection() {
        // the body goes down past the bed here, so the core starts on the bed
        offset(delta = -core_wall) for (m = [0, 1]) mirror([m, 0]) {
            polygon(body_profile());
            translate([0, base_lift - 1]) square([r_collar, 1.01]);
        }
        union() {
            translate([0, base_lift - 1]) square([ri, platform_z - base_lift + 1]);
            translate([0, z_neck]) square([cradle_id / 2, platform_z - z_neck]);
        }
    }
}

module cup_piece() {
    translate([0, group_y, 0]) difference() {
        union() {
            difference() {
                rotate_extrude() polygon(body_profile());
                neck_cutter();
            }
            // twist lock lugs at the bottom of the pedestal
            for (k = [0 : lug_count - 1])
                translate([0, 0, base_lift]) linear_extrude(lug_top - base_lift)
                    sector(r_ped - 1, r_lug - base_shrink, lock_a(k) - lug_angle / 2 + lug_trim,
                           lock_a(k) + lug_angle / 2 - lug_trim);
            push_fin();
        }
        // cup pocket
        translate([0, 0, platform_z]) cylinder(d = cradle_id, h = cradle_wall_h + 1);
        // lead-in chamfer on the inside top edge
        translate([0, 0, cradle_top - rim_chamfer])
            cylinder(d1 = cradle_id, d2 = cradle_id + 2 * rim_chamfer + 0.02, h = rim_chamfer + 0.01);
        // rounded outside top edge
        translate([0, 0, cradle_top - rim_round]) difference() {
            cylinder(d = cradle_od + 1, h = rim_round + 1);
            cylinder(r = r_out - rim_round, h = rim_round + 1);
            rotate_extrude() translate([r_out - rim_round, 0]) circle(r = rim_round);
        }
    }
}

// The core as a solid, for the slicer (part = "core")
module cup_core() {
    translate([0, group_y, 0]) intersection() {
        rotate_extrude() core_2d();
        translate([0, 0, base_lift]) cylinder(r = r_out, h = platform_z);
    }
}

// Push fin at the back (+Y): a curved buttress from the cradle rim down to
// the pad. The top edge sweeps down to the pad. The bottom edge is on the bed
// from the hub edge to the pad, so the fin stands well while it prints. Above
// the hub, the bottom edge goes up to the pedestal at the overhang angle.
// The fin is thinner at the pad than at the cup.
module push_fin() {
    y0 = r_ped - 1;
    y2 = panel_dist - pad_gap;
    y1 = hub_d / 2 + 1;                               // inside end of the foot
    z1 = bar_h + 1.5;                                 // bottom edge above the hub
    ys = r_out - 1;                                   // start of the curve, at the rim
    top = cradle_top - 1;
    curve = [for (i = [0 : 24]) let(t = i / 24)
                [y2 - (y2 - ys) * t, pad_h + (top - pad_h) * t * t]];
    profile = concat([[y0, z1 + (y1 - y0) / kk], [y1, z1], [y1, base_lift], [y2, base_lift]],
                     curve, [[y0, top]]);
    intersection() {
        rotate([90, 0, 90]) translate([0, 0, -fin_w / 2 - 1])
            linear_extrude(fin_w + 2) polygon(profile);
        // taper in plan
        translate([0, 0, -1]) linear_extrude(cradle_top + 2)
            polygon([[-fin_w / 2, y0], [fin_w / 2, y0], [fin_tip_w / 2, y2], [-fin_tip_w / 2, y2]]);
    }
    // pad, with rounded vertical edges and a rounded top
    translate([0, y2 - pad_t / 2, base_lift])
        hull() for (s = [-1, 1]) translate([s * (pad_w / 2 - pad_t / 2), 0, 0]) {
            cylinder(d = pad_t, h = pad_h - base_lift - pad_t / 2, $fn = 24);
            translate([0, 0, pad_h - base_lift - pad_t / 2]) sphere(d = pad_t, $fn = 24);
        }
}

// ---------- legs piece ----------
module rounded(r_out_corner, r_fillet) {
    // round the outside corners, then fillet the inside corners
    offset(r = -r_fillet) offset(r = r_fillet)
        offset(r = r_out_corner) offset(r = -r_out_corner) children();
}

module legs_outline() {
    h0 = bar_w / 2;
    h1 = end_w / 2;
    w2 = overall_w / 2;
    rounded(corner_r, fillet_r) union() {
        translate([0, group_y]) polygon([[-w2, -h1], [0, -h0], [w2, -h1], [w2, h1], [0, h0], [-w2, h1]]);
        translate([0, group_y]) circle(d = hub_d);
    }
}

// The bar with a chamfer on its top edges
module bar_body() {
    linear_extrude(bar_h - edge_c) legs_outline();
    // The legs piece prints upside down, so this chamfer is at the overhang angle.
    translate([0, 0, bar_h - edge_c]) minkowski() {
        linear_extrude(0.01) offset(delta = -edge_c * kk) legs_outline();
        cylinder(r1 = edge_c * kk, r2 = 0, h = edge_c - 0.01, $fn = 24);
    }
}

module legs_piece() {
    difference() {
        union() {
            bar_body();
            // legs: the ends of the bar go down the sides of the cup tray
            translate([0, 0, -leg_drop]) linear_extrude(leg_drop + 0.01)
                intersection() {
                    legs_outline();
                    for (s = [-1, 1]) translate([s > 0 ? half_in : -half_in - leg_t - 1, -500])
                        square([leg_t + 1, 1000]);
                }
            grip_bumps();
        }
        translate([0, group_y, 0]) {
            // hole through the hub lip
            translate([0, 0, -1]) cylinder(r = r_hole, h = bar_h + 2);
            // cone seat in the hub top
            translate([0, 0, cs_z0]) cylinder(r1 = r_hole, r2 = r_hole + kk * (seat + 1), h = seat + 1);
            for (k = [0 : lug_count - 1]) {
                a_free = key_a(k) + key_angle / 2;            // free end of the spring arm
                a_root = a_free + arm_angle;                  // fixed end of the spring arm
                // undercut under the lip, for the lugs. Its first edge is the stop face.
                translate([0, 0, -1]) linear_extrude(lip_z0 + 1)
                    sector(0, r_under, lock_a(k) - lug_angle / 2 + lug_trim - 0.5, a_free);
                // keyway through the lip
                translate([0, 0, -1]) linear_extrude(bar_h + 2)
                    sector(0, r_under, key_a(k) - key_angle / 2, a_free);
                // spring arm: clear space inside it, a gap at its free end, a slot behind it
                arm_cut(-arm_r0, 0, a_free - 0.1, a_root);
                arm_cut(-arm_r0, arm_t + arm_slot, a_free - 0.1, a_free + 1.5);
                arm_cut(arm_t, arm_t + arm_slot, a_free, a_root);
            }
        }
    }
    // click rib on the free end of each spring arm, the full height of the hub.
    // Above cone_z0 it follows the cone, so it prints with no support.
    translate([0, group_y, 0]) for (k = [0 : lug_count - 1])
        rotate([0, 0, lock_a(k) + click_a]) {
            linear_extrude(cone_z0) bump_2d(r_tip);
            hull() {
                translate([0, 0, cone_z0]) linear_extrude(0.01) bump_2d(r_tip);
                translate([kk * (bar_h - cone_z0), 0, bar_h - 0.01]) linear_extrude(0.01) bump_2d(r_tip);
            }
        }
}

// Space between offsets o0 and o1 from the arm inside face (a ring part of
// cone shape), from angle a0 to a1, through the full height of the hub
module arm_cut(o0, o1, a0, a1) {
    zt = bar_h + 1;
    rotate([0, 0, a0]) rotate_extrude(angle = a1 - a0)
        polygon([[arm_r0 + o0, -1], [arm_r0 + o0, cone_z0], [arm_in(zt) + o0, zt],
                 [arm_in(zt) + o1, zt], [arm_r0 + o1, cone_z0], [arm_r0 + o1, -1]]);
}

// Bump plan shape, on the X axis: a V tip with 45 degree sides at radius rt
module bump_2d(rt) {
    bw = 1.4;
    tip = 0.2;
    rb = arm_r0 + 0.4;
    if (rt + bw - tip < rb)
        polygon([[rb, -bw], [rt + bw - tip, -bw], [rt, -tip], [rt, tip], [rt + bw - tip, bw], [rb, bw]]);
    else
        polygon([[rb, -bw], [rt, -bw], [rt, bw], [rb, bw]]);
}

module grip_bumps() {
    // a bump inside each leg, with faces on both sides at the overhang angle
    for (m = [0, 1]) mirror([m, 0, 0])
        translate([half_in, group_y - end_w / 2 + corner_r, -grate_t - snap / kk])
            hull() {
                translate([-snap, 0, 0]) cube([snap, end_w - 2 * corner_r, 0.01]);
                translate([0, 0, -snap / kk]) cube([0.01, end_w - 2 * corner_r, 2 * snap / kk]);
            }
}

// ---------- output ----------
// turn: 0 = locked, 1 = at the keyways. lift: height of the cup piece.
module assembly(turn = 0, lift = 0) {
    color("DarkOrange") legs_piece();
    color("Orange") translate([0, group_y, lift]) rotate([0, 0, turn * twist])
        translate([0, -group_y, 0]) cup_piece();
}

// Set to false when you include this file from another file.
show_holder = true;
if (show_holder) {
    if (part == "legs")
        // upside down: the top face of the bar is on the bed
        translate([0, 0, bar_h]) rotate([180, 0, 0]) translate([0, -group_y, 0]) legs_piece();
    else if (part == "cup")
        translate([0, -group_y, -base_lift]) cup_piece();
    else if (part == "fit_legs")
        translate([0, 0, bar_h]) rotate([180, 0, 0]) translate([0, -group_y, 0]) intersection() {
            legs_piece();
            translate([0, group_y, -1]) cylinder(r = hub_d / 2 + 2, h = bar_h + 2);
        }
    else if (part == "fit_cup")
        translate([0, -group_y, -base_lift]) intersection() {
            cup_piece();
            translate([0, group_y, 0]) cylinder(r = r_lug + 1, h = collar_top + 2);
        }
    else if (part == "core")
        translate([0, -group_y, -base_lift]) cup_core();
    else if (part == "unlocked")
        assembly(1, explode);
    else
        assembly(explode > 0 ? 1 : 0, explode);
}
