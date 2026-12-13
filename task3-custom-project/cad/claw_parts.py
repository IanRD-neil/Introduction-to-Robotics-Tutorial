"""
Robot Claw Machine - 3D printed parts (CadQuery)
Units: mm. Z up. Every part is modeled in its print orientation.

Parts
  1. arena         prize area with low walls and 2 slotted mounting tabs
  2. capsule_cup   prize capsule body (candy goes inside)
  3. capsule_lid   lid with a FLAT top for the vacuum nozzle (print top face down)
  4. chute         catch box + 30 deg ramp + exit cup (prize comes out to the player)
  5. rack          restock rack, 2 x 3 pockets for capsules
"""
import math
import cadquery as cq

# ---------------- shared parameters ----------------
CAP_D = 32.0          # capsule outer diameter
CAP_H = 20.0          # capsule total height (cup + lid) -> teach ClawA on a capsule top
LID_T = 2.4           # lid disc thickness
CUP_H = CAP_H - LID_T # 17.6
WALL = 1.6            # capsule wall
FLOOR = 1.2           # capsule floor
CUP_ID = CAP_D - 2 * WALL          # 28.8
PLUG_OD = CUP_ID - 0.4             # 28.4 (0.2 mm radial clearance)
PLUG_H = 3.5
PLUG_WALL = 1.2
RIB_N, RIB_W, RIB_PROTRUDE = 6, 0.8, 0.35   # crush ribs -> light press fit

SLOT_W = 6.6          # M6 clearance
SLOT_L = 32.0         # adjustment range (covers any table grid up to 32 mm pitch)
TAB_T = 6.0


def slotted_tab(length_axis="X"):
    """Mounting tab (rounded rectangle) with a long M6 slot, centred at origin, bottom at z=0."""
    tw, tl = 20.0, SLOT_L + SLOT_W + 10.0
    if length_axis == "X":
        tab = cq.Workplane("XY").rect(tl, tw).extrude(TAB_T).edges("|Z").fillet(4)
        slot = cq.Workplane("XY").slot2D(SLOT_L + SLOT_W, SLOT_W, angle=0).extrude(TAB_T)
    else:
        tab = cq.Workplane("XY").rect(tw, tl).extrude(TAB_T).edges("|Z").fillet(4)
        slot = cq.Workplane("XY").slot2D(SLOT_L + SLOT_W, SLOT_W, angle=90).extrude(TAB_T)
    return tab.cut(slot)


# ---------------- 1. arena ----------------
AR_IN = 150.0         # inner size (square)
AR_WALL = 3.0
AR_FLOOR = 2.5
AR_WALL_H = 14.0      # above the floor; lower than the capsule (20) so the nozzle never hits it


def make_arena():
    out = AR_IN + 2 * AR_WALL
    body = (cq.Workplane("XY").rect(out, out).extrude(AR_FLOOR + AR_WALL_H)
            .edges("|Z").fillet(6))
    pocket = (cq.Workplane("XY").workplane(offset=AR_FLOOR)
              .rect(AR_IN, AR_IN).extrude(AR_WALL_H + 1).edges("|Z").fillet(3))
    body = body.cut(pocket)
    # small fillet where the floor meets the walls (stronger, capsules don't get stuck)
    try:
        body = body.faces(">Z[1]").edges().fillet(1.5)
    except Exception:
        pass
    # two slotted tabs on diagonal corners: one slot along X, one along Y
    off = out / 2 + 10.0 - 2.0
    tab_x = slotted_tab("X").translate((-out / 2 + 25, off + 2, 0))     # back-left, slot along X
    tab_y = slotted_tab("Y").translate((off + 2, -out / 2 + 25, 0))     # front-right, slot along Y
    body = body.union(tab_x).union(tab_y)
    # corner marks on the floor (2 mm deep grooves) to help teaching ClawA / ClawB
    m = 0.6
    for sx, sy in [(-1, -1), (1, 1)]:
        cx, cy = sx * (AR_IN / 2 - 16), sy * (AR_IN / 2 - 16)
        cross = (cq.Workplane("XY").workplane(offset=AR_FLOOR - m)
                 .center(cx, cy).rect(10, 1.2).extrude(m)
                 .union(cq.Workplane("XY").workplane(offset=AR_FLOOR - m)
                        .center(cx, cy).rect(1.2, 10).extrude(m)))
        body = body.cut(cross)
    return body


# ---------------- 2/3. capsule ----------------
def make_cup():
    cup = cq.Workplane("XY").circle(CAP_D / 2).extrude(CUP_H)
    cup = cup.cut(cq.Workplane("XY").workplane(offset=FLOOR).circle(CUP_ID / 2).extrude(CUP_H))
    cup = cup.faces("<Z").edges().chamfer(0.5)            # no elephant foot
    # fingernail notch on the rim to open the lid
    notch = (cq.Workplane("XY").workplane(offset=CUP_H - 1.6)
             .center(CAP_D / 2 - WALL / 2, 0).rect(WALL + 2, 6).extrude(2))
    return cup.cut(notch)


def make_lid(rib_protrude=RIB_PROTRUDE):
    # printed TOP FACE DOWN: z=0 is the outside (vacuum) face -> smooth bed surface
    disc = cq.Workplane("XY").circle(CAP_D / 2).extrude(LID_T)
    disc = disc.faces("<Z").edges().chamfer(0.4)
    plug = (cq.Workplane("XY").workplane(offset=LID_T)
            .circle(PLUG_OD / 2).circle(PLUG_OD / 2 - PLUG_WALL).extrude(PLUG_H))
    plug = plug.faces(">Z").edges().chamfer(0.4)          # lead-in on the plug tip
    lid = disc.union(plug)
    # crush ribs on the plug (stop 1 mm below the tip so the plug starts easily)
    for i in range(RIB_N):
        a = 360.0 / RIB_N * i
        rib = (cq.Workplane("XY").workplane(offset=LID_T + 0.4)
               .center(PLUG_OD / 2 + rib_protrude / 2 - 0.2, 0)
               .rect(rib_protrude + 0.4, RIB_W).extrude(PLUG_H - 1.4)
               .rotate((0, 0, 0), (0, 0, 1), a))
        lid = lid.union(rib)
    return lid


# ---------------- 4. chute ----------------
CH_ANG = 30.0
CH_W = 40.0           # channel inner width (capsule is 32)
CH_SIDE = 3.0
CH_SIDE_H = 16.0      # side wall height above the ramp
CATCH_L, CATCH_W, CATCH_WALL_H = 60.0, 72.0, 30.0
FUNNEL_L = 25.0
CHAN_L = 65.0
EXIT_L = 45.0
EXIT_Z = 5.0          # exit floor height
EXIT_LIP = 22.0       # front lip height above the exit floor


def make_chute():
    run = CATCH_L + FUNNEL_L + CHAN_L           # sloped length (horizontal)
    drop = run * math.tan(math.radians(CH_ANG))
    z0 = EXIT_Z + drop                          # ramp height at x=0
    L = run + EXIT_L
    W_out = CATCH_W + 2 * CH_SIDE
    w_ch = CH_W + 2 * CH_SIDE

    # outline (top view) of the whole part: wide catch box, funnel, channel, exit cup
    outline = [(0, -W_out / 2), (CATCH_L, -W_out / 2), (CATCH_L + FUNNEL_L, -w_ch / 2),
               (L, -w_ch / 2), (L, w_ch / 2), (CATCH_L + FUNNEL_L, w_ch / 2),
               (CATCH_L, W_out / 2), (0, W_out / 2)]
    inner = [(CH_SIDE, -CATCH_W / 2), (CATCH_L, -CATCH_W / 2), (CATCH_L + FUNNEL_L, -CH_W / 2),
             (L - CH_SIDE, -CH_W / 2), (L - CH_SIDE, CH_W / 2), (CATCH_L + FUNNEL_L, CH_W / 2),
             (CATCH_L, CATCH_W / 2), (CH_SIDE, CATCH_W / 2)]

    top = z0 + CATCH_WALL_H + 5
    shell = cq.Workplane("XY").polyline(outline).close().extrude(top)

    # cut away everything above the walls: walls are tall at the catch box, lower along the ramp
    side_prof = [(-1, z0 + CATCH_WALL_H), (CATCH_L, z0 - CATCH_L * math.tan(math.radians(CH_ANG)) + CATCH_WALL_H),
                 (CATCH_L + FUNNEL_L, EXIT_Z + CHAN_L * math.tan(math.radians(CH_ANG)) + CH_SIDE_H + 8),
                 (run, EXIT_Z + CH_SIDE_H + 4), (L + 1, EXIT_Z + EXIT_LIP),
                 (L + 1, top + 1), (-1, top + 1)]
    cutter = (cq.Workplane("XZ").polyline(side_prof).close()
              .extrude(W_out, both=True))
    shell = shell.cut(cutter)

    # hollow the channel: inner outline extruded from the ramp surface up
    inner_solid = cq.Workplane("XY").polyline(inner).close().extrude(top + 2)
    # ramp surface profile (side view): solid below it stays
    ramp_prof = [(-2, z0 + 2 * math.tan(math.radians(CH_ANG))), (run, EXIT_Z), (L + 2, EXIT_Z),
                 (L + 2, top + 3), (-2, top + 3)]
    above_ramp = cq.Workplane("XZ").polyline(ramp_prof).close().extrude(W_out, both=True)
    shell = shell.cut(inner_solid.intersect(above_ramp))

    # mounting tabs at the low end, both sides
    tab1 = slotted_tab("X").translate((L - 30, w_ch / 2 + 10 - 1, 0))
    tab2 = slotted_tab("Y").translate((L - 30, -(w_ch / 2 + 10 - 1) - 12, 0))
    shell = shell.union(tab1).union(tab2)
    return shell, dict(run=run, drop=drop, z0=z0, L=L, top_catch=z0 + CATCH_WALL_H)


# ---------------- 5. restock rack ----------------
RK_COLS, RK_ROWS, RK_PITCH = 3, 2, 42.0
RK_POCKET_D = CAP_D + 1.0
RK_DEPTH = 8.0
RK_FLOOR = 2.0


def make_rack():
    lx = RK_COLS * RK_PITCH + 4
    ly = RK_ROWS * RK_PITCH + 4
    rack = cq.Workplane("XY").rect(lx, ly).extrude(RK_FLOOR + RK_DEPTH).edges("|Z").fillet(5)
    pts = [((c - (RK_COLS - 1) / 2) * RK_PITCH, (r - (RK_ROWS - 1) / 2) * RK_PITCH)
           for c in range(RK_COLS) for r in range(RK_ROWS)]
    pockets = (cq.Workplane("XY").workplane(offset=RK_FLOOR).pushPoints(pts)
               .circle(RK_POCKET_D / 2).extrude(RK_DEPTH + 1))
    rack = rack.cut(pockets)
    # lead-in chamfer on each pocket
    try:
        rack = rack.faces(">Z").edges("not %LINE").chamfer(1.0)
    except Exception:
        pass
    # finger holes to push a capsule out from below
    rack = rack.cut(cq.Workplane("XY").pushPoints(pts).circle(6).extrude(RK_FLOOR))
    tab_x = slotted_tab("X").translate((-lx / 2 + 25, ly / 2 + 10 - 2, 0))
    tab_y = slotted_tab("Y").translate((lx / 2 + 10 - 2, -ly / 2 + 25, 0))
    rack = rack.union(tab_x).union(tab_y)
    return rack, pts


if __name__ == "__main__":
    import os, json
    out = "out_parts"
    os.makedirs(out, exist_ok=True)
    chute, chute_info = make_chute()
    rack, rack_pts = make_rack()
    parts = {
        "01_arena": make_arena(),
        "02_capsule_cup": make_cup(),
        "03_capsule_lid": make_lid(),
        "03b_capsule_lid_LOOSER": make_lid(0.20),
        "03c_capsule_lid_TIGHTER": make_lid(0.50),
        "04_chute": chute,
        "05_restock_rack": rack,
    }
    info = {}
    for name, wp in parts.items():
        shape = wp.val()
        assert shape.isValid(), name
        cq.exporters.export(wp, f"{out}/{name}.stl", tolerance=0.02, angularTolerance=0.1)
        cq.exporters.export(wp, f"{out}/{name}.step")
        bb = shape.BoundingBox()
        info[name] = dict(size=[round(bb.xlen, 1), round(bb.ylen, 1), round(bb.zlen, 1)],
                          volume_cm3=round(shape.Volume() / 1000, 1))
    info["chute_geometry"] = {k: round(v, 1) for k, v in chute_info.items()}
    info["rack_pockets_xy"] = rack_pts
    print(json.dumps(info, indent=1))
