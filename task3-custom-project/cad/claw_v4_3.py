"""
Robot Claw Machine v4.3 - arcade-cabinet look (same as v4) with the mounting
ears fixed for the real lab table.

v4.3 (1 dec 2026): with v4.2 (218.9 mm between holes) the 4 bolts go in, but
tight. New ruler photos: pitch 19.86 mm in X, and the grid is square (same in
Y), so 19.9 was a bit too big. Changes, ONLY in the 4 ears:
  - TABLE_PITCH 19.9 -> 19.86: holes 218.46 mm apart (each ear 0.22 mm closer
    to the box in X and in Y).
  - the holes are short slots pointing at the box centre (radial): still 7 mm
    wide (the bolt sits the same sideways), but 1.2 mm of play each way along
    the diagonal (7 x 9.4 mm, counterbore 11.5 x 13.9 mm). Any pitch between
    ~19.70 and ~20.0 mm fits, including the old 19.9. Radial slots keep the box
    centred: it can't slide or turn, it only absorbs the pitch error.
Box, play floor, shaft, exit and all inside dimensions are the same as v4.2,
so the taught points don't change.

v4.1 (27 nov 2026): the lab table holes are NOT on a 25 mm grid. Measured on
photos with a steel ruler: pitch ~19.9 mm (square grid, same in X and Y).
The ears were 225 mm apart (9 x 25) = 11.3 table steps, so only one bolt could
go in. Now they are 11 table steps apart (11 x 19.9 = 218.9 mm), so the ears
moved 3.05 mm closer to the box on each axis. The box itself, the play floor
and all the inside dimensions are the same as v4 (taught points don't change).
Ear hole (7 mm) and counterbore are unchanged.
Also: the ear/bridge on the front-right corner no longer leaves a small bump
inside the PRIZE tray.

v4.2 (27 nov 2026): "ROBOT CLAW" sign centred on the front face (x = 0, z ~82,
halfway between the top of the exit opening and the top rim). The front-right
corner is now rounded all the way down: the square prize-shaft wall no longer
sticks out of it (it used to leave a sharp strip and a step at the play floor).
Also includes Cinthia's SolidWorks fix (Cortar-Extruir1, 2 mm): the tip of the
front-right ear bridge left a 2 mm bump on the floor of the exit opening; the
exit opening is now cut again after the ears, so the floor is flat (z = 3).

v4 look:
  - bigger rounded corners, soft top rim, base plinth with 45 deg chamfer
  - raised frame mouldings on the sides and back, framed sign on the front
    with "ROBOT CLAW" and two stars
  - rounded exit opening, platform with rounded corners and "PRIZE" label
  - round ears with counterbores and gussets
  - play floor: rounded guard corner, soft edges
Everything still prints without supports.
"""
import math
import cadquery as cq
from claw_parts import make_cup, make_lid

# ---- lab table ----
TABLE_PITCH = 19.86            # measured hole pitch of the lab table [mm] (v4.2: 19.9)
EAR_STEPS = 11                 # ears are 11 table steps apart (X and Y)

# ---- same working dimensions as v3/v4 (the robot program depends on them) ----
W = 200.0
T = 2.0
IN = W / 2 - T                 # 98
FLOOR_Z = 100.0
PF_T = 2.4
RIM_H = 15.0
H = FLOOR_Z + PF_T + RIM_H     # 117.4
LEDGE = 3.0
SX0, SX1 = IN - 55.0, IN       # shaft inner x
SY0, SY1 = -IN, -40.0          # shaft inner y
SW = 2.0
EXIT_Z0 = 3.0
RAMP_TOP = EXIT_Z0 + (SY1 - SY0) * math.tan(math.radians(40.0))
EXIT_H = 48.0
PL_D = 55.0
PL_WALL_H = 18.0
PL_X0, PL_X1 = SX0 - SW - T, W / 2
EAR_C = EAR_STEPS * TABLE_PITCH / 2   # 109.23 -> 218.46 mm between holes
EAR_HOLE = 7.0
EAR_SLOT = 1.2                 # v4.3: radial play of the hole, each way [mm]
EAR_T = 5.0

# ---- look ----
R_OUT = 14.0                   # outer vertical corner radius
R_IN = R_OUT - T
PLINTH_H = 10.0
PLINTH_OUT = 3.0               # how much the plinth sticks out
MOULD_W, MOULD_P = 2.2, 1.0    # frame moulding width / how much it sticks out
EAR_R = 13.0
CB_D, CB_DEPTH = 11.5, 3.0     # counterbore for M6 socket head
SIGN_CX = 0.0                  # sign centre on the front face (v4: -38)
SIGN_CZ = (EXIT_H + H) / 2 - 0.7   # ~82, halfway between exit top and rim (v4: 72)


def rrect(w, h, r, z0, z1, cx=0.0, cy=0.0):
    return (cq.Workplane("XY").workplane(offset=z0).center(cx, cy).rect(w, h)
            .extrude(z1 - z0).edges("|Z").fillet(r))


def frame_on_face(face, cx, cz, fw, fh, r=6.0):
    """Raised rectangular frame moulding on a vertical outer face."""
    d = MOULD_P + 0.4
    cfg = {"front": ("XZ", (0, -W / 2 + 0.4, 0), d, "|Y"),
           "back": ("XZ", (0, W / 2 - 0.4, 0), -d, "|Y"),
           "left": ("YZ", (-W / 2 + 0.4, 0, 0), -d, "|X"),
           "right": ("YZ", (W / 2 - 0.4, 0, 0), d, "|X")}
    pl, org, dd, sel = cfg[face]
    outer = cq.Workplane(pl, origin=org).center(cx, cz).rect(fw, fh).extrude(dd).edges(sel).fillet(r)
    inner = (cq.Workplane(pl, origin=org).center(cx, cz).rect(fw - 2 * MOULD_W, fh - 2 * MOULD_W)
             .extrude(dd * 1.5).edges(sel).fillet(max(r - MOULD_W, 0.5)))
    if dd > 0:
        inner = inner.translate({"XZ": (0, 0.3, 0), "YZ": (-0.3, 0, 0)}[pl])
    else:
        inner = inner.translate({"XZ": (0, -0.3, 0), "YZ": (0.3, 0, 0)}[pl])
    return outer.cut(inner)


def star(cx, cz, r_out, r_in, depth, y_face):
    pts = []
    for i in range(10):
        a = math.radians(90 + 36 * i)
        r = r_out if i % 2 == 0 else r_in
        pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    return (cq.Workplane("XZ", origin=(0, y_face, 0)).polyline(pts).close().extrude(depth))


def make_body():
    # main shell with soft top edge
    body = rrect(W, W, R_OUT, 0, H)
    body = body.faces(">Z").edges().fillet(1.2)
    body = body.cut(rrect(2 * IN, 2 * IN, R_IN, -1, H + 1))

    # plinth: band around the bottom, 45 deg chamfer on top (prints without support)
    pl = rrect(W + 2 * PLINTH_OUT, W + 2 * PLINTH_OUT, R_OUT + PLINTH_OUT, 0, PLINTH_H)
    pl = pl.faces(">Z").edges().chamfer(PLINTH_OUT - 0.01)
    pl = pl.cut(rrect(W - 2, W - 2, R_IN, -1, PLINTH_H + 1))
    body = body.union(pl)

    # support ledge for the play floor (stepped)
    def ring(width, z0, z1):
        return rrect(2 * IN, 2 * IN, R_IN, z0, z1).cut(
            rrect(2 * (IN - width), 2 * (IN - width), max(R_IN - width, 0.5), z0 - 1, z1 + 1))
    body = body.union(ring(LEDGE / 2, FLOOR_Z - 4.5, FLOOR_Z - 3)).union(ring(LEDGE, FLOOR_Z - 3, FLOOR_Z))

    # prize shaft walls
    shaft = (cq.Workplane("XY").center((SX0 + SX1) / 2, (SY0 + SY1 + SW) / 2)
             .rect(SX1 - SX0 + 2 * SW, SY1 - SY0 + SW).extrude(FLOOR_Z))
    shaft = shaft.cut(cq.Workplane("XY").center((SX0 + SX1) / 2, (SY0 + SY1) / 2 - 1)
                      .rect(SX1 - SX0, SY1 - SY0 + 2).extrude(FLOOR_Z + 1))
    # inner corner of the shaft gets filled where the body corner is rounded
    ramp = (cq.Workplane("YZ").polyline([(SY0 - 1, 0), (SY1, 0), (SY1, RAMP_TOP), (SY0 - 1, EXIT_Z0)])
            .close().extrude(SX1 - SX0).translate((SX0, 0, 0)))
    # v4.2: the square shaft corner used to stick out of the rounded front-right
    # corner (a sharp strip up to the play floor). Clip it to the rounded outline
    # so that corner is curved like the other three.
    outline = rrect(W, W, R_OUT, -1, H + 1)
    body = body.union(shaft.intersect(outline)).union(ramp.intersect(outline))

    # exit opening with rounded top corners
    ex_w, ex_h = SX1 - SX0 - 2 * R_IN * 0 - 2, EXIT_H - EXIT_Z0
    ex_cx = (SX0 + SX1) / 2 - 3
    exit_cut = (cq.Workplane("XZ", origin=(0, -W / 2 + 6, 0)).center(ex_cx, EXIT_Z0 + ex_h / 2)
                .rect(ex_w - 6, ex_h).extrude(12).edges("|Y").fillet(9))
    exit_cut = exit_cut.union(cq.Workplane("XZ", origin=(0, -W / 2 + 6, 0)).center(ex_cx, EXIT_Z0 + 5)
                              .rect(ex_w - 6, 10).extrude(12))      # keep the bottom square
    body = body.cut(exit_cut)

    # exit platform: rounded, low walls, chamfered top edge
    px, pw = (PL_X0 + PL_X1) / 2, PL_X1 - PL_X0
    pc_y = -W / 2 - PL_D / 2 + 1
    plat_top = EXIT_Z0 + PL_WALL_H
    # v4.2: only the FRONT corners are rounded; the back corners are square so the
    # tray side walls meet the cabinet without a notch
    plat = (cq.Workplane("XY").center(px, pc_y).rect(pw, PL_D + 2).extrude(plat_top)
            .edges("|Z and <Y").fillet(7))
    # v4.2: fill the gap between the tray's right wall and the rounded front-right
    # corner of the cabinet: the right wall now runs flat until it meets the
    # cabinet's right side (only outside the cabinet interior, so the prize
    # shaft and ramp stay free)
    gap_fill = (cq.Workplane("XY").box(W / 2 - (W / 2 - R_OUT / 2), R_OUT + 2, plat_top, centered=False)
                .translate((W / 2 - R_OUT / 2, -W / 2 - 1, 0)))
    gap_fill = gap_fill.cut(rrect(2 * IN, 2 * IN, R_IN, -1, H + 1))
    plat = plat.union(gap_fill)
    plat = plat.faces(">Z").edges().fillet(0.8)
    tray_cavity = rrect(pw - 2 * T, PL_D - T + 2 + 6, 5, EXIT_Z0, EXIT_Z0 + PL_WALL_H + 1, px, pc_y + 3 + T / 2)
    plat = plat.cut(tray_cavity)
    body = body.union(plat)
    body = body.cut(cq.Workplane("XZ", origin=(0, -W / 2 + 6, 0)).center(ex_cx, EXIT_Z0 + 5)
                    .rect(ex_w - 6, 10).extrude(12))
    # "PRIZE" on the platform front
    body = body.union(cq.Workplane("XZ", origin=(0, -W / 2 - PL_D + 0.2, 0)).center(px, EXIT_Z0 + PL_WALL_H / 2 - 0.5)
                      .text("PRIZE", 8, 0.8, kind="bold", halign="center", valign="center"))

    # round mounting ears with gussets and counterbores
    for sx in (-1, 1):
        for sy in (-1, 1):
            ex, ey = sx * EAR_C, sy * EAR_C
            ear = cq.Workplane("XY").center(ex, ey).circle(EAR_R).extrude(EAR_T)
            # bridge from the ear to the plinth corner
            cxn, cyn = sx * (W / 2 - 4), sy * (W / 2 - 4)
            ear = ear.union(cq.Workplane("XY").polyline([(ex, ey), (cxn + sx * 0, cyn - sy * 22), (cxn - sx * 22, cyn)])
                            .close().offset2D(EAR_R * 0.55).extrude(EAR_T))
            body = body.union(ear)
            # v4.3: radial slot (points at the box centre), 7 mm wide
            ang = math.degrees(math.atan2(sy, sx))
            body = body.cut(cq.Workplane("XY").center(ex, ey)
                            .slot2D(EAR_HOLE + 2 * EAR_SLOT, EAR_HOLE, ang).extrude(EAR_T + 1))
            body = body.cut(cq.Workplane("XY").workplane(offset=EAR_T - CB_DEPTH).center(ex, ey)
                            .slot2D(CB_D + 2 * EAR_SLOT, CB_D, ang).extrude(CB_DEPTH + 1))
    # keep the PRIZE tray clean: remove the bit of ear/bridge that pokes into it
    # (only the part outside the cabinet wall, only up to the ear height)
    tray_clean = tray_cavity.intersect(
        cq.Workplane("XY").box(W, PL_D + 20, EAR_T - EXIT_Z0 + 0.01, centered=(True, False, False))
        .translate((0, -W / 2 - PL_D - 20 - PLINTH_OUT, EXIT_Z0)))
    body = body.cut(tray_clean)
    # v4.2 (Cinthia's fix in SolidWorks, "Cortar-Extruir1" 2 mm): the tip of the
    # front-right ear bridge (r 7.2 around x 74, y -96) left a 2 mm bump on the
    # floor of the exit opening (x 67-91, z 3-5) that could stop the capsules.
    # Cut the exit opening again after the ears so nothing pokes into it.
    body = body.cut(exit_cut)

    # frame mouldings on the sides and the back
    mz = PLINTH_H + 6 + (H - PLINTH_H - 12) / 2
    mh = H - PLINTH_H - 20
    for face in ("left", "right", "back"):
        body = body.union(frame_on_face(face, 0, mz, W - 2 * R_OUT - 14, mh))
    # framed sign on the front - v4.2: centred on the front face (x = 0) and
    # placed halfway between the top of the exit opening and the top rim
    sign_w, sign_h = 112.0, 44.0
    sign_cx = SIGN_CX
    sign_cz = SIGN_CZ
    body = body.union(frame_on_face("front", sign_cx, sign_cz, sign_w, sign_h, r=7))
    body = body.union(cq.Workplane("XZ", origin=(0, -W / 2, 0)).center(sign_cx, sign_cz + 4)
                      .text("ROBOT CLAW", 14, 1.2, kind="bold", halign="center", valign="center"))
    for sx_ in (-1, 1):
        body = body.union(star(sign_cx + sx_ * 30, sign_cz - 10, 5.5, 2.3, 1.4, -W / 2 + 0.2))
    body = body.union(star(sign_cx, sign_cz - 10, 4.0, 1.7, 1.4, -W / 2 + 0.2))
    return body


# ---------------- play floor (unchanged) ----------------
PF_CLR = 0.35
GUARD_T = 2.4
GUARD_H = 25.0
MARK = IN - 16.0


def make_play_floor():
    s = 2 * (IN - PF_CLR)
    pf = rrect(s, s, R_IN - PF_CLR, 0, PF_T)
    # prize hole (corner notch) with a rounded inner corner
    hole = (cq.Workplane("XY").center((SX0 + SX1) / 2 + 5, (SY0 + SY1) / 2 - 5)
            .rect(SX1 - SX0 + 10, SY1 - SY0 + 10).extrude(PF_T + 1).edges("|Z").fillet(10))
    pf = pf.cut(hole)
    # guard: L with a rounded corner, soft top
    gx, gy = SX0 - SW / 2, SY1 + SW / 2
    r = 10.0
    path = (cq.Workplane("XY").moveTo(gx, -IN + PF_CLR).lineTo(gx, gy - r)
            .radiusArc((gx + r, gy), -r).lineTo(IN - PF_CLR, gy))
    guard = path.offset2D(GUARD_T / 2).extrude(PF_T + GUARD_H)
    guard = guard.faces(">Z").edges().fillet(1.0)
    pf = pf.union(guard)
    # trim anything outside the plate outline
    pf = pf.intersect(rrect(s, s, R_IN - PF_CLR, -1, PF_T + GUARD_H + 1))
    # teaching marks
    for cx, cy in [(-MARK, -MARK), (MARK, MARK)]:
        for w, h in [(12, 1.2), (1.2, 12)]:
            pf = pf.cut(cq.Workplane("XY").workplane(offset=PF_T - 0.6).center(cx, cy).rect(w, h).extrude(1))
        pf = pf.cut(cq.Workplane("XY").workplane(offset=PF_T - 0.6).center(cx, cy).circle(16.5).circle(15.5).extrude(1))
    for cx in (-60.0, 60.0):
        pf = pf.cut(cq.Workplane("XY").center(cx, IN).rect(20, 8).extrude(PF_T + 1).edges("|Z").fillet(2))
    return pf.translate((0, 0, FLOOR_Z))


if __name__ == "__main__":
    import os, sys, json
    # usage: python claw_v4_3.py [output_folder] [--body-only]
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    out = args[0] if args else "out"
    os.makedirs(out, exist_ok=True)
    body = make_body()
    prints = {"01_cabinet_body_v4.3": body}
    if "--body-only" not in sys.argv:
        prints.update({
            "02_play_floor": make_play_floor().translate((0, 0, -FLOOR_Z)),
            "03_capsule_cup": make_cup(),
            "04_capsule_lid": make_lid(),
            "04b_capsule_lid_LOOSER": make_lid(0.20),
            "04c_capsule_lid_TIGHTER": make_lid(0.50),
        })
    info = {"ear_hole_spacing_mm": round(2 * EAR_C, 2)}
    for name, wp in prints.items():
        shp = wp.val()
        assert shp.isValid(), name
        cq.exporters.export(wp, f"{out}/{name}.stl", tolerance=0.02, angularTolerance=0.1)
        cq.exporters.export(wp, f"{out}/{name}.step")
        bb = shp.BoundingBox()
        info[name] = [round(bb.xlen, 1), round(bb.ylen, 1), round(bb.zlen, 1), round(shp.Volume() / 1000, 1)]
    print(json.dumps(info))
