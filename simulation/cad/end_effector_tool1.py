import math, cadquery as cq
# Vacuum end effector of Robot 2 (Epson C3), built from EOAT_Faceplate-Mount and
# EOAT_Solenoid-Mount drawings + photos. Origin = J6 flange center, +Z = toward the tip.
tx, ty, L = -0.762, -2.677, 74.499       # Tool 1 tip
T, GAP = 6.0, 24.0                       # plate thickness, gap between plates (from photos)
zF0, zF1 = 0.0, T                        # faceplate
zS0, zS1 = T + GAP, T + GAP + T          # solenoid plate (30..36)

def tri_plate(z0, t):
    s, c = 80.0, 18.0                    # side 80, corners cut C18
    R = s / math.sqrt(3)                 # centroid -> vertex
    V = [(R*math.cos(math.radians(a)), R*math.sin(math.radians(a))) for a in (90, 210, 330)]
    pts = []
    for i in range(3):
        p, a, b = V[i], V[i-1], V[(i+1) % 3]
        da = (a[0]-p[0], a[1]-p[1]); db = (b[0]-p[0], b[1]-p[1])
        pts.append((p[0]+da[0]*c/s, p[1]+da[1]*c/s)); pts.append((p[0]+db[0]*c/s, p[1]+db[1]*c/s))
    # order around the hexagon
    pts.sort(key=lambda q: math.atan2(q[1], q[0]))
    return cq.Workplane("XY").workplane(offset=z0).polyline(pts).close().extrude(t)

def polar(r, angs): return [(r*math.cos(math.radians(a)), r*math.sin(math.radians(a))) for a in angs]
RV = 23.1                                 # threaded rods, towards the 3 corners
rods_xy = polar(RV, (90, 210, 330))

# Faceplate: Ø12 x 2.5 pilot into the flange, 4 x Ø4.5 cbore Ø10 on Ø31.5, Ø5 pin, 3 x M5
face = tri_plate(zF0, T)
face = face.translate((0, 0, 0.5))   # no pilot boss, 0.5 mm gap to the flange
face = face.cut(cq.Workplane("XY").workplane(offset=-3).pushPoints(polar(15.75, (45, 135, 225, 315))).circle(2.25).extrude(12))
face = face.cut(cq.Workplane("XY").workplane(offset=T-3).pushPoints(polar(15.75, (45, 135, 225, 315))).circle(5).extrude(4))
face = face.cut(cq.Workplane("XY").workplane(offset=-3).pushPoints(polar(15.75, (270,))).circle(2.5).extrude(12))
face = face.cut(cq.Workplane("XY").workplane(offset=-1).pushPoints(rods_xy).circle(2.5).extrude(10))

# Solenoid mount: 3 x Ø6.5 cbore Ø10 at the corners, Ø11 center hole + 4.5 slot
sol = tri_plate(zS0, T)
sol = sol.cut(cq.Workplane("XY").workplane(offset=zS0-1).pushPoints(rods_xy).circle(3.25).extrude(10))
sol = sol.cut(cq.Workplane("XY").workplane(offset=zS1-3).pushPoints(rods_xy).circle(5).extrude(4))
sol = sol.cut(cq.Workplane("XY").workplane(offset=zS0-1).circle(5.5).extrude(10))
sol = sol.cut(cq.Workplane("XY").workplane(offset=zS0-1).center(-6, 0).rect(12, 4.5).extrude(10))

# M5 rods + nuts between the plates
rods = cq.Workplane("XY").workplane(offset=zF1).pushPoints(rods_xy).circle(2.5).extrude(zS1 - zF1)
nuts = (cq.Workplane("XY").workplane(offset=zF1).pushPoints(rods_xy).polygon(6, 9.2).extrude(4)
        .union(cq.Workplane("XY").workplane(offset=zS0-4).pushPoints(rods_xy).polygon(6, 9.2).extrude(4)))

# Nozzle (spring loaded), on the TCP axis
n = cq.Workplane("XY").center(tx, ty)
nut = n.workplane(offset=zS0-6).polygon(6, 15).extrude(6)                    # lock nut on top of the plate
stem = n.workplane(offset=zS0-12).circle(4).extrude(12 + T)                  # threaded stem through the plate
spring = n.workplane(offset=zS1).circle(4.5).extrude(16.4)                   # spring section, z 36..52.4
body = n.workplane(offset=zS1+16.4).polygon(6, 11.5).extrude(15.9)           # hex body, z 52.4..68.3
cup = (cq.Workplane("XY").workplane(offset=zS1+32.3).center(tx, ty).circle(3.5)
       .workplane(offset=L-(zS1+32.3)).circle(5.5).loft())                   # suction cup, ends at L
elbow = (cq.Workplane("YZ").workplane(offset=tx).center(ty, zS1+21).circle(3.2).extrude(18)
         .union(cq.Workplane("XY").workplane(offset=zS1+10).center(tx+15, ty).circle(3.2).extrude(14)))
screw = cq.Workplane("YZ").workplane(offset=tx+18).center(ty, zS1+21).circle(2.5).extrude(8)

ee = face.union(sol).union(rods).union(nuts).union(nut).union(stem).union(spring).union(body).union(cup).union(elbow).union(screw)
cq.exporters.export(ee, "end_effector_tool1.step"); cq.exporters.export(ee, "end_effector_tool1.wrl", exportType="VRML")
bb = ee.val().BoundingBox(); print("bbox", round(bb.xmin,1), round(bb.xmax,1), round(bb.ymin,1), round(bb.ymax,1), round(bb.zmin,2), round(bb.zmax,3))
