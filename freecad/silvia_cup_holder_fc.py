"""Parametric FreeCAD model of the Silvia cup holder (the same design as
silvia_cup_holder.scad).

The document has a spreadsheet "Params" and three parametric objects:
  Legs  the legs piece (bar, hub, twist lock, spring arms)
  Cup   the cup piece (cradle, pedestal, lugs, push fin)
  Core  the inside of the cup piece that prints as open infill
Change a value in "Params" and recompute (Ctrl+R). Each object reads the
spreadsheet and makes its shape again.

Each object has the property "PrintOrientation". Set it to true to put the
piece in its print orientation (the legs piece upside down, the cup piece
on the bed). Then export it (File > Export).

Axes: X = across the machine, Y = depth (+Y goes into the machine), Z = up.
Z = 0 is the top of the cup tray. Y = 0 is the front edge of the cup tray.
All dimensions are in mm, all angles in degrees.
"""
import math

import FreeCAD as App
import Part
from FreeCAD import Vector as V

# (group, name, value, description). The names are the spreadsheet aliases.
PARAMS = [
    ("Machine", "grate_width", 260, "Width of the cup tray, side to side"),
    ("Machine", "grate_t", 1.5, "Thickness of the cup tray top sheet"),
    ("Machine", "group_y", 97, "Front edge of the cup tray to the group center"),
    ("Machine", "panel_dist", 48, "Group center to the lower front panel"),
    ("Machine", "spout_height", 100, "Height of the spout tips above the cup tray"),
    ("Cup", "cup_base_d", 60.25, "Outside diameter of the cup body at the base"),
    ("Cup", "cup_height", 53, "Cup height from base to rim"),
    ("Fit", "spout_gap", 8, "Gap between the cup rim and the spout tips"),
    ("Fit", "cup_clearance", 0.8, "Radial clearance between the cup and the cradle wall"),
    ("Fit", "grip_interference", 0.8, "Squeeze on each side of the cup tray"),
    ("Fit", "snap", 0.8, "Height of the grip bump inside each leg"),
    ("Fit", "fit", 0.25, "Twist lock clearance in the hub (radial and vertical)"),
    ("Fit", "base_shrink", 0.3, "The pedestal bottom and the lug tips are smaller by this value"),
    ("Fit", "lug_trim", 1.5, "Degrees off each side of each lug"),
    ("Fit", "base_lift", 0.4, "The pedestal bottom stays this far above the cup tray"),
    ("Fit", "click_depth", 0.5, "Depth of the click groove in the pedestal"),
    ("Fit", "preload", 0.2, "Bend of the spring arms in the groove when locked"),
    ("Fit", "pad_gap", 0, "Gap between the push pad and the front panel"),
    ("Holder", "wall", 2, "Thickness of the cradle wall"),
    ("Holder", "cradle_wall_h", 6, "Height of the ridge around the cup"),
    ("Holder", "floor_t", 3, "Sets the height where the flare meets the cradle wall"),
    ("Holder", "bar_w", 26, "Y size of the bar at the hub"),
    ("Holder", "end_w", 50, "Y size of the bar at the legs"),
    ("Holder", "bar_h", 5, "Z size of the bar"),
    ("Holder", "edge_c", 1, "Chamfer on the top edges of the bar"),
    ("Holder", "leg_t", 4, "Leg thickness"),
    ("Holder", "leg_drop", 8, "How far the legs go down the sides of the cup tray"),
    ("Holder", "corner_r", 3, "Outside corner radius of the legs piece outline"),
    ("Holder", "fillet_r", 10, "Fillet radius between the bar and the hub"),
    ("Holder", "pedestal_d", 40, "Pedestal diameter"),
    ("Holder", "flare_r", 20, "Radius of the curved flare under the cradle"),
    ("Holder", "flare_round", 3, "Radius where the flare meets the cradle wall"),
    ("Holder", "core_wall", 0.5, "The core stops this far inside the outside surface"),
    ("Holder", "rim_chamfer", 1.2, "Lead-in chamfer on the inside top edge of the cradle"),
    ("Holder", "rim_round", 0.8, "Radius on the outside top edge of the cradle"),
    ("Holder", "fin_w", 5, "X size of the push fin at the cup"),
    ("Holder", "fin_tip_w", 3, "X size of the push fin at the pad"),
    ("Holder", "pad_w", 14, "X size of the push pad"),
    ("Holder", "pad_t", 3, "Y size of the push pad"),
    ("Holder", "pad_h", 16, "Height of the push pad above the cup tray"),
    ("Twist lock", "lug_count", 2, "Keep 2: the lock is then the same at each end of the bar"),
    ("Twist lock", "lug_angle", 36, "Angular width of each lug"),
    ("Twist lock", "key_angle", 42, "Angular width of each keyway in the hub lip"),
    ("Twist lock", "twist", 40, "Turn from the keyways to the locked position"),
    ("Twist lock", "lip_t", 2.5, "Thickness of the hub lip above the lugs"),
    ("Twist lock", "lug_depth", 2.4, "How far each lug sticks out from the pedestal"),
    ("Twist lock", "hub_d", 58, "Outside diameter of the hub"),
    ("Twist lock", "seat", 1.5, "Depth of the cone seat in the hub top"),
    ("Twist lock", "arm_t", 1.6, "Thickness of each spring arm"),
    ("Twist lock", "arm_slot", 1.2, "Width of the slot behind each spring arm"),
    ("Twist lock", "arm_angle", 42, "Angular length of each spring arm"),
    ("Twist lock", "lug_gap", 0.5, "Gap above and outside each lug, under the hub lip"),
    ("Twist lock", "arm_gap", 0.4, "Gap between each spring arm and the pedestal"),
    ("Printing", "overhang", 35, "Steepest overhang, in degrees from vertical"),
]

Z = V(0, 0, 1)
O = V(0, 0, 0)


class Dims:
    """The parameters and the values that come from them."""

    def __init__(self, p):
        self.__dict__.update(p)
        d = self
        d.lug_count = int(round(d.lug_count))
        d.kk = math.tan(math.radians(d.overhang))
        d.platform_z = d.spout_height - d.spout_gap - d.cup_height
        d.cradle_id = d.cup_base_d + 2 * d.cup_clearance
        d.cradle_od = d.cradle_id + 2 * d.wall
        d.r_out = d.cradle_od / 2
        d.cradle_top = d.platform_z + d.cradle_wall_h
        d.cradle_z0 = d.platform_z - d.floor_t
        d.half_in = d.grate_width / 2 - d.grip_interference
        d.overall_w = 2 * (d.half_in + d.leg_t)
        d.r_ped = d.pedestal_d / 2
        d.r_neck = d.r_ped - d.base_shrink
        d.r_hole = d.r_ped + d.fit
        d.r_lug = d.r_ped + d.lug_depth
        d.r_under = d.r_lug + d.lug_gap
        d.lip_z0 = d.bar_h - d.lip_t
        d.lug_top = d.lip_z0 - d.lug_gap
        d.cs_z0 = d.bar_h - d.seat
        d.cone_z0 = d.cs_z0 - (d.r_hole - d.r_neck) / d.kk
        d.collar_z0 = d.bar_h + 0.5
        d.r_collar = d.r_neck + d.kk * (d.collar_z0 - d.cone_z0)
        d.collar_top = d.collar_z0 + 1
        d.r_groove = d.r_neck - d.click_depth
        d.r_tip = d.r_groove - d.preload
        d.r_rel = d.r_tip - 0.15
        d.arm_r0 = d.r_neck + d.arm_gap
        d.click_a = d.twist + d.key_angle / 2 + 6
        ov = math.radians(d.overhang)
        d.flare_zc = d.cradle_z0 + 1
        d.flare_z0 = (d.flare_zc - d.flare_round * math.sin(ov) - d.flare_r * math.sin(ov)
                      - ((d.r_out - d.flare_round + d.flare_round * math.cos(ov))
                         - (d.r_ped + d.flare_r * (1 - math.cos(ov)))) / d.kk)
        d.step = 360 / d.lug_count
        d.check()

    def check(self):
        d = self
        tests = [
            (d.flare_z0 >= d.collar_top + (d.r_collar - d.r_ped) + 2,
             "Spout is too low for this cup: platform_z = %g" % d.platform_z),
            (d.hub_d / 2 >= d.arm_in(d.bar_h) + d.arm_t + d.arm_slot + 3,
             "The hub is too small for the twist lock"),
            (d.arm_r0 < d.r_lug - d.base_shrink - 0.2, "The lugs can drop past the spring arms"),
            (d.panel_dist - d.pad_t > d.hub_d / 2 + 1, "The push pad must be outside the hub"),
        ]
        for ok, msg in tests:
            if not ok:
                App.Console.PrintWarning("Cup holder: %s\n" % msg)

    def arm_in(self, z):
        """Radius of the spring arm inside face at height z."""
        return self.arm_r0 + self.kk * max(0.0, z - self.cone_z0)

    def key_a(self, k):
        return 90 + self.twist + k * self.step

    def lock_a(self, k):
        return 90 + k * self.step


# ---------- shape helpers ----------
def xz(r, z):
    """A point of a profile (radius, Z) in the XZ plane."""
    return V(r, 0, z)


def poly_face(pts):
    return Part.Face(Part.makePolygon(list(pts) + [pts[0]]))


def fuse_all(shapes):
    out = shapes[0]
    if len(shapes) > 1:
        out = out.fuse(shapes[1:])
    return out.removeSplitter()


def one_face(shape):
    """The single face of a planar shape (after a 2D boolean or offset)."""
    faces = shape.Faces
    if len(faces) != 1:
        raise RuntimeError("Expected one face, got %d" % len(faces))
    return faces[0]


def sector(r0, r1, a0, a1, z0, h):
    """A ring sector from angle a0 to a1, from z0 up, of height h."""
    s = Part.makeCylinder(r1, h, V(0, 0, z0), Z, a1 - a0)
    if r0 > 0:
        s = s.cut(Part.makeCylinder(r0, h + 2, V(0, 0, z0 - 1), Z))
    s.rotate(O, Z, a0)
    return s


def revolve(face, angle=360, start=0):
    s = face.revolve(O, Z, angle)
    if start:
        s.rotate(O, Z, start)
    return s


def at_group(shape, d):
    shape.translate(V(0, d.group_y, 0))
    return shape


# ---------- cup piece ----------
def body_face(d, z_bottom=None, full=False):
    """The outside profile (radius, Z) of the cup piece, as a face in the XZ plane.
    z_bottom moves the bottom edge down. full=True gives both sides of the axis."""
    ov = math.radians(d.overhang)
    fr, rr = d.flare_r, d.flare_round
    zb = d.base_lift if z_bottom is None else z_bottom
    p = [xz(0, zb), xz(d.r_collar, zb), xz(d.r_collar, d.collar_top),
         xz(d.r_ped, d.collar_top + d.r_collar - d.r_ped), xz(d.r_ped, d.flare_z0)]
    # concave arc of the flare
    c1 = lambda t: xz(d.r_ped + fr * (1 - math.cos(t)), d.flare_z0 + fr * math.sin(t))
    # convex arc where the flare meets the cradle wall
    c2 = lambda t: xz(d.r_out - rr + rr * math.cos(t), d.flare_zc + rr * math.sin(t))
    edges = [Part.LineSegment(a, b).toShape() for a, b in zip(p, p[1:])]
    edges.append(Part.Arc(c1(0), c1(ov / 2), c1(ov)).toShape())
    edges.append(Part.LineSegment(c1(ov), c2(-ov)).toShape())
    edges.append(Part.Arc(c2(-ov), c2(-ov / 2), c2(0)).toShape())
    q = [c2(0), xz(d.r_out, d.cradle_top), xz(0, d.cradle_top)]
    edges += [Part.LineSegment(a, b).toShape() for a, b in zip(q, q[1:])]
    edges = edges[1:]                                   # all edges but the bottom edge from the axis
    if full:
        edges += [e.mirror(O, V(1, 0, 0)) for e in edges]
        edges.append(Part.LineSegment(xz(-d.r_collar, zb), xz(d.r_collar, zb)).toShape())
    else:
        edges += [Part.LineSegment(xz(0, d.cradle_top), p[0]).toShape(),
                  Part.LineSegment(p[0], p[1]).toShape()]
    return Part.Face(Part.Wire(Part.__sortEdges__(edges)))


def neck_solid(d):
    """The pedestal bottom: straight up to cone_z0, then it grows with the cone."""
    z2 = d.collar_top + 3

    def wire(off, z):
        return Part.Wire(Part.__sortEdges__(neck_edges(d, off, z)))

    w0 = wire(0, d.base_lift - 1)
    w1 = wire(0, d.cone_z0)
    w2 = wire(d.kk * (z2 - d.cone_z0), z2)
    low = Part.Face(w0).extrude(V(0, 0, d.cone_z0 - (d.base_lift - 1)))
    high = Part.makeLoft([w1, w2], True, True)
    return low.fuse(high).removeSplitter(), z2


def neck_edges(d, off, z):
    """The edges of the plan shape of the pedestal bottom at height z, with the
    radius made larger by off. Each spring arm bump moves in a relief, then up
    a ramp, then drops into a V groove at the lock angle."""
    deg = math.pi / 180
    g = (d.r_neck - d.r_groove) / (deg * d.r_neck)       # half width of the V groove
    n_ramp, n_v = 12, 4

    def pt(a, r):
        return V((r + off) * math.cos(a * deg), (r + off) * math.sin(a * deg), z)

    def lines(ps):
        return [Part.LineSegment(a, b).toShape() for a, b in zip(ps, ps[1:])]

    def arc(a0, a1, r):
        return Part.Arc(pt(a0, r), pt((a0 + a1) / 2, r), pt(a1, r)).toShape()

    edges = []
    for k in range(d.lug_count):
        c = 90 + d.click_a + k * d.step                  # the groove angle
        a_rel = -d.twist - 6
        edges.append(arc(c - d.step / 2, c + a_rel, d.r_neck))
        edges += lines([pt(c + a_rel, d.r_neck), pt(c + a_rel, d.r_rel)])
        edges.append(arc(c + a_rel, c - 9, d.r_rel))
        edges += lines([pt(c - 9 + 6 * i / n_ramp, d.r_rel + (d.r_neck - d.r_rel) * i / n_ramp)
                        for i in range(n_ramp + 1)])
        edges.append(arc(c - 3, c - g, d.r_neck))
        edges += lines([pt(c + t, d.r_groove + abs(t) * deg * d.r_neck)
                        for t in [-g + g * i / n_v for i in range(2 * n_v + 1)]])
        edges.append(arc(c + g, c + d.step / 2, d.r_neck))
    return edges


def push_fin(d):
    """Push fin at the back (+Y): a curved buttress from the cradle rim down to
    the pad. It is thinner at the pad than at the cup."""
    y0 = d.r_ped - 1
    y2 = d.panel_dist - d.pad_gap
    y1 = d.hub_d / 2 + 1                              # inside end of the foot
    z1 = d.bar_h + 1.5                                # bottom edge above the hub
    ys = d.r_out - 1                                  # start of the curve, at the rim
    top = d.cradle_top - 1
    yz = lambda y, zz: V(0, y, zz)
    p = [yz(y0, top), yz(y0, z1 + (y1 - y0) / d.kk), yz(y1, z1), yz(y1, d.base_lift),
         yz(y2, d.base_lift), yz(y2, d.pad_h)]
    edges = [Part.LineSegment(a, b).toShape() for a, b in zip(p, p[1:])]
    # the top edge: a parabola from the pad up to the rim (a quadratic Bezier)
    bz = Part.BezierCurve()
    bz.setPoles([yz(y2, d.pad_h), yz(y2 - (y2 - ys) / 2, d.pad_h), yz(ys, top)])
    edges.append(bz.toShape())
    edges.append(Part.LineSegment(yz(ys, top), yz(y0, top)).toShape())
    side = Part.Face(Part.Wire(Part.__sortEdges__(edges)))
    side.translate(V(-d.fin_w / 2 - 1, 0, 0))
    fin = side.extrude(V(d.fin_w + 2, 0, 0))
    plan = poly_face([V(-d.fin_w / 2, y0, -1), V(d.fin_w / 2, y0, -1),
                      V(d.fin_tip_w / 2, y2, -1), V(-d.fin_tip_w / 2, y2, -1)])
    fin = fin.common(plan.extrude(V(0, 0, d.cradle_top + 2)))
    # pad, with rounded vertical edges and a rounded top
    r = d.pad_t / 2
    a = d.pad_w / 2 - r
    yc = y2 - r
    h = d.pad_h - d.base_lift - r
    zt = d.base_lift + h
    parts = [Part.makeBox(2 * a, d.pad_t, h, V(-a, yc - r, d.base_lift)),
             Part.makeCylinder(r, 2 * a, V(-a, yc, zt), V(1, 0, 0))]
    for s in (-1, 1):
        parts.append(Part.makeCylinder(r, h, V(s * a, yc, d.base_lift), Z))
        parts.append(Part.makeSphere(r, V(s * a, yc, zt)))
    return fuse_all([fin] + parts)


def cup_piece(d):
    body = revolve(body_face(d))
    neck, z2 = neck_solid(d)
    cutter = Part.makeCylinder(d.r_collar + 2, z2 - d.base_lift + 0.99, V(0, 0, d.base_lift - 1), Z).cut(neck)
    body = body.cut(cutter)
    adds = [sector(d.r_ped - 1, d.r_lug - d.base_shrink,
                   d.lock_a(k) - d.lug_angle / 2 + d.lug_trim, d.lock_a(k) + d.lug_angle / 2 - d.lug_trim,
                   d.base_lift, d.lug_top - d.base_lift) for k in range(d.lug_count)]
    body = fuse_all([body] + adds + [push_fin(d)])
    # cup pocket, lead-in chamfer, rounded outside top edge
    cuts = [Part.makeCylinder(d.cradle_id / 2, d.cradle_wall_h + 1, V(0, 0, d.platform_z), Z),
            Part.makeCone(d.cradle_id / 2, d.cradle_id / 2 + d.rim_chamfer + 0.01, d.rim_chamfer + 0.01,
                          V(0, 0, d.cradle_top - d.rim_chamfer), Z)]
    zr = d.cradle_top - d.rim_round
    ring = Part.makeCylinder(d.cradle_od / 2 + 0.5, d.rim_round + 1, V(0, 0, zr), Z).cut(
        Part.makeCylinder(d.r_out - d.rim_round, d.rim_round + 1, V(0, 0, zr), Z))
    ring = ring.cut(Part.makeTorus(d.r_out - d.rim_round, d.rim_round, V(0, 0, zr), Z))
    cuts.append(ring)
    return at_group(body.cut(cuts).removeSplitter(), d)


def core_face(d):
    """The core profile (radius, Z): the part of the cup piece that prints as
    open infill. In the neck (the lugs and the click groove) it stays inside
    ri, so the neck prints solid."""
    ri = d.r_rel - 1.8
    z_neck = d.collar_top + d.r_collar - d.r_ped
    # the body goes down past the bed here, so the core starts on the bed
    whole = body_face(d, d.base_lift - 1, full=True)
    inner = whole.makeOffset2D(-d.core_wall, 2)          # join 2: sharp corners
    keep = one_face(poly_face([xz(0, d.base_lift - 1), xz(ri, d.base_lift - 1), xz(ri, z_neck),
                               xz(d.cradle_id / 2, z_neck), xz(d.cradle_id / 2, d.platform_z),
                               xz(0, d.platform_z)]))
    return one_face(inner.common(keep).removeSplitter())


def cup_core(d):
    core = revolve(core_face(d))
    core = core.common(Part.makeCylinder(d.r_out, d.platform_z, V(0, 0, d.base_lift), Z))
    return at_group(core, d)


# ---------- legs piece ----------
def legs_outline(d):
    """The plan outline of the legs piece, as a face at Z = 0."""
    h0, h1, w2 = d.bar_w / 2, d.end_w / 2, d.overall_w / 2
    bar = poly_face([V(-w2, -h1, 0), V(0, -h0, 0), V(w2, -h1, 0), V(w2, h1, 0), V(0, h0, 0), V(-w2, h1, 0)])
    hub = Part.Face(Part.Wire(Part.makeCircle(d.hub_d / 2)))
    f = one_face(bar.fuse(hub).removeSplitter())
    # round the outside corners, then fillet the inside corners
    f = one_face(f.makeOffset2D(-d.corner_r, 0))
    f = one_face(f.makeOffset2D(d.corner_r, 0))
    f = one_face(f.makeOffset2D(d.fillet_r, 0))
    f = one_face(f.makeOffset2D(-d.fillet_r, 0))
    return f


def bar_body(d, outline):
    """The bar, with a chamfer on its top edges at the overhang angle."""
    zc = d.bar_h - d.edge_c
    low = outline.extrude(V(0, 0, zc))
    w0 = outline.OuterWire.copy()
    w0.translate(V(0, 0, zc))
    top = one_face(outline.makeOffset2D(-d.edge_c * d.kk, 0))
    w1 = top.OuterWire.copy()
    w1.translate(V(0, 0, d.bar_h))
    try:
        cap = Part.makeLoft([w0, w1], True, True)
        if not cap.isValid() or cap.Volume <= 0:
            raise RuntimeError
    except Exception:
        cap = Part.Face(w0).extrude(V(0, 0, d.edge_c))
    return low.fuse(cap).removeSplitter()


def arm_cut(d, o0, o1, a0, a1):
    """Space between offsets o0 and o1 from the arm inside face (a ring part of
    cone shape), from angle a0 to a1, through the full height of the hub."""
    zt = d.bar_h + 1
    f = poly_face([xz(d.arm_r0 + o0, -1), xz(d.arm_r0 + o0, d.cone_z0), xz(d.arm_in(zt) + o0, zt),
                   xz(d.arm_in(zt) + o1, zt), xz(d.arm_r0 + o1, d.cone_z0), xz(d.arm_r0 + o1, -1)])
    return revolve(f, a1 - a0, a0)


def bump_wire(d, z, dx=0.0):
    """Click rib plan shape on the X axis: a V tip with 45 degree sides at r_tip."""
    bw, tip = 1.4, 0.2
    rt, rb = d.r_tip, d.arm_r0 + 0.4
    if rt + bw - tip < rb:
        pts = [(rb, -bw), (rt + bw - tip, -bw), (rt, -tip), (rt, tip), (rt + bw - tip, bw), (rb, bw)]
    else:
        pts = [(rb, -bw), (rt, -bw), (rt, bw), (rb, bw)]
    vs = [V(x + dx, y, z) for x, y in pts]
    return Part.makePolygon(vs + [vs[0]])


def grip_bump(d):
    """A bump inside the right leg, with faces on both sides at the overhang angle."""
    s = d.snap
    f = poly_face([V(-s, 0, 0), V(0, 0, -s / d.kk), V(0, 0, s / d.kk)])
    b = f.extrude(V(0, d.end_w - 2 * d.corner_r, 0))
    b.translate(V(d.half_in, d.group_y - d.end_w / 2 + d.corner_r, -d.grate_t - s / d.kk))
    return b


def legs_piece(d):
    outline = legs_outline(d)
    outline.translate(V(0, d.group_y, 0))
    parts = [bar_body(d, outline)]
    # legs: the ends of the bar go down the sides of the cup tray
    for x0 in (d.half_in, -d.half_in - d.leg_t - 1):
        strip = poly_face([V(x0, -500, 0), V(x0 + d.leg_t + 1, -500, 0),
                           V(x0 + d.leg_t + 1, 500, 0), V(x0, 500, 0)])
        leg = one_face(outline.common(strip))
        leg.translate(V(0, 0, -d.leg_drop))
        parts.append(leg.extrude(V(0, 0, d.leg_drop + 0.01)))
    bump = grip_bump(d)
    parts += [bump, bump.mirror(O, V(1, 0, 0))]
    legs = fuse_all(parts)

    cuts = [Part.makeCylinder(d.r_hole, d.bar_h + 2, V(0, 0, -1), Z),           # hole through the hub lip
            Part.makeCone(d.r_hole, d.r_hole + d.kk * (d.seat + 1), d.seat + 1, V(0, 0, d.cs_z0), Z)]
    for k in range(d.lug_count):
        a_free = d.key_a(k) + d.key_angle / 2             # free end of the spring arm
        a_root = a_free + d.arm_angle                     # fixed end of the spring arm
        # undercut under the lip, for the lugs. Its first edge is the stop face.
        cuts.append(sector(0, d.r_under, d.lock_a(k) - d.lug_angle / 2 + d.lug_trim - 0.5, a_free,
                           -1, d.lip_z0 + 1))
        # keyway through the lip
        cuts.append(sector(0, d.r_under, d.key_a(k) - d.key_angle / 2, a_free, -1, d.bar_h + 2))
        # spring arm: clear space inside it, a gap at its free end, a slot behind it
        cuts.append(arm_cut(d, -d.arm_r0, 0, a_free - 0.1, a_root))
        cuts.append(arm_cut(d, -d.arm_r0, d.arm_t + d.arm_slot, a_free - 0.1, a_free + 1.5))
        cuts.append(arm_cut(d, d.arm_t, d.arm_t + d.arm_slot, a_free, a_root))
    cuts = [at_group(c, d) for c in cuts]
    legs = legs.cut(cuts)

    # click rib on the free end of each spring arm, the full height of the hub.
    # Above cone_z0 it follows the cone, so it prints with no support.
    ribs = []
    for k in range(d.lug_count):
        low = Part.Face(bump_wire(d, 0)).extrude(V(0, 0, d.cone_z0))
        high = Part.makeLoft([bump_wire(d, d.cone_z0), bump_wire(d, d.bar_h, d.kk * (d.bar_h - d.cone_z0))],
                             True, True)
        rib = low.fuse(high)
        rib.rotate(O, Z, d.lock_a(k) + d.click_a)
        ribs.append(at_group(rib, d))
    return fuse_all([legs] + ribs)


# ---------- print orientation ----------
def to_print(kind, shape, d):
    """The piece moved into its print orientation. The transform goes into the
    geometry, because FreeCAD replaces the placement of a shape with the
    placement of its object."""
    m = App.Matrix()
    m.move(V(0, -d.group_y, 0))
    if kind == "legs":
        # upside down: the top face of the bar on the bed
        m.rotateX(math.pi)
        m.move(V(0, 0, d.bar_h))
    else:
        m.move(V(0, 0, -d.base_lift))
    return shape.transformGeometry(m)


BUILDERS = {"legs": legs_piece, "cup": cup_piece, "core": cup_core}


def read_params(sheet):
    p = {}
    for _, name, value, _ in PARAMS:
        try:
            p[name] = float(sheet.get(name))
        except Exception:
            p[name] = float(value)
    return p


class CupHolderPart:
    """Proxy of a parametric piece. It reads the Params spreadsheet."""

    def __init__(self, obj, kind, sheet):
        obj.Proxy = self
        obj.addProperty("App::PropertyString", "Kind", "Cup holder", "legs, cup or core")
        obj.addProperty("App::PropertyLink", "Params", "Cup holder", "The parameter spreadsheet")
        obj.addProperty("App::PropertyBool", "PrintOrientation", "Cup holder",
                        "Put the piece in its print orientation")
        obj.Kind = kind
        obj.Params = sheet
        obj.setEditorMode("Kind", 1)

    def execute(self, obj):
        d = Dims(read_params(obj.Params))
        shape = BUILDERS[obj.Kind](d)
        if obj.PrintOrientation:
            shape = to_print(obj.Kind, shape, d)
        obj.Shape = shape

    def onChanged(self, obj, prop):
        if prop == "PrintOrientation" and "Kind" in obj.PropertiesList:
            obj.touch()

    def dumps(self):
        return None

    def loads(self, state):
        return None


def make_sheet(doc):
    sheet = doc.addObject("Spreadsheet::Sheet", "Params")
    sheet.set("A1", "Parameter")
    sheet.set("B1", "Value")
    sheet.set("C1", "Description")
    row, group = 2, None
    for g, name, value, desc in PARAMS:
        if g != group:
            group = g
            sheet.set("A%d" % row, "'[%s]" % g)
            row += 1
        sheet.set("A%d" % row, name)
        sheet.set("B%d" % row, str(value))
        sheet.setAlias("B%d" % row, name)
        sheet.set("C%d" % row, "'" + desc)
        row += 1
    sheet.setColumnWidth("A", 160)
    sheet.setColumnWidth("C", 420)
    return sheet


def make_document(path=None):
    """Make a new document with the spreadsheet and the three pieces."""
    doc = App.newDocument("SilviaCupHolder")
    sheet = make_sheet(doc)
    doc.recompute()
    colors = {"legs": (1.0, 0.55, 0.0), "cup": (1.0, 0.65, 0.0), "core": (0.6, 0.6, 0.6)}
    for kind, label in (("legs", "Legs"), ("cup", "Cup"), ("core", "Core")):
        obj = doc.addObject("Part::FeaturePython", label)
        CupHolderPart(obj, kind, sheet)
        if App.GuiUp:
            obj.ViewObject.Proxy = 0
            obj.ViewObject.ShapeColor = colors[kind]
            if kind == "core":
                obj.ViewObject.Visibility = False
    doc.recompute()
    if path:
        doc.saveAs(path)
    return doc
