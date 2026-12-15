# Simulation of Task 1 and Task 2 (EPSON RC+ 5.4.7 Simulator)

We also had to run Task 1 and Task 2 in the simulator of EPSON RC+. We did it in a
**virtual controller**, so nothing on the real controller (shared with other groups)
was changed.

| Task | Simulation | Simulated time | Real robot |
|---|---|---|---|
| Task 1 - pick and place (3 + 3) | ![task1 sim](../media/task1-pick-and-place-simulation.gif) | **~36.8 s** | ~35 s |
| Task 2 - stacking (20 parts) | ![task2 sim](../media/task2-stacking-simulation.gif) | **48.2 s** | ~45.5 s |

Full videos (real speed): [`task1-pick-and-place-simulation.mp4`](../media/task1-pick-and-place-simulation.mp4), [`task2-stacking-simulation.mp4`](../media/task2-stacking-simulation.mp4)

## 1. Virtual controller

- Setup -> PC to Controller Communications -> Add -> Virtual, named `C3_SIM`.
- Robot model **C3-A600S** (same as our Robot 2), placed at (0, 0, 0).
- Tool and locals typed in the Command Window, with the values that the real
  controller had on 14/12 (photos of Robot Manager, see
  [workcell setup](../docs/workcell-setup.md#update-1412-rotated-tray-for-task-1)):

```
TLSet 1, XY(-0.762, -2.677, 74.499, 0, 0, 0)
Local 1, XY(336.263, -34.605, 16.586, 0, 0, 180)
Local 2, XY(341.187, 86.970, 20.107, 0, 0, 180)
Local 3, XY(544.298, 145.154, 29.520, -126.027, 0, 180)
```

Local 3 is the tray in its current position (14/12), rotated -126 deg. In the
virtual controller the tool and the locals are not saved to disk, so we type them
again every time RC+ is restarted.

Note: Task 2 sets Tool 1, Local 1 and Local 2 by code (Local 1 = 336.263,
-34.705, 16.586 and Local 2 = 337.263, 82.653, 17.086). So after simulating
Task 2 we typed Local 1 and Local 2 back before simulating Task 1. The same
happens on the real robot: the Task 1 points of the alignment are taught in the
Local 2 above, so after running Task 2 we have to set Local 2 back before Task 1.

## 2. Programs and points

One project per task, with exactly the same program and points as the real robot:

- Task 1: the version of 14/12, with the tray in the new position (rotated).
  Program in [`task1-pick-and-place`](../task1-pick-and-place/), points in the
  [table of its README](../task1-pick-and-place/README.md#taught-points).
- Task 2: the final version v5.2. Program and points in
  [`task2-stacking`](../task2-stacking/).

The `.pts` files were copied byte by byte (they have a checksum, so they can't be
edited as text).

No changes in the code were needed: Task 2 doesn't wait for the pressure switch when
picking (`VacIn = -1`), and the wait in `ReleaseOnTower` ends by itself because in the
virtual controller `Sw(16)` is always 0. Because of this, each release on the tower is
a bit shorter than on the real robot.

## 3. Workcell (layout objects)

All the objects were placed with the numbers of our locals and points (robot
coordinates, mm). The table top is at Z = 7: we got it from `Stack_Base`, which was
taught touching a block lying on the table.

| Object | Type | Position (X, Y, Z) | Size |
|---|---|---|---|
| Table | Plane | Z = 7 | 1200 x 1200 |
| Infeed | Box | 362.6, -60.4, 12 | half 24, 31, 5 (collision off) |
| Alignment | Box | 365.2, 56.0, 11.5 | half 24, 31, 4.5 |
| Tray | Box | 490.6, 118.2, 12, rotation Z -126 | half 55, 30, 5 |
| Tokens (Task 1, 3 parts) | Cylinder Ø20 | 361.0, -46.7, 19.6 | height 18 |
| Blocks (Task 1, 3 parts) | Box | 364.2, -74.1, 19.3 | half 10, 12, 9 |
| Tokens (Task 2, 10 parts) | Cylinder Ø20 | 361.0, -43.8, 43.65 | height 66.5 |
| Blocks (Task 2, 10 parts) | Box | 365.6, -68.9, 43.2 | half 10, 12, 33 |

Notes:
- For cylinders the simulator uses the center as Position (the manual says the bottom).
- The lowest part of each stack and the part in the alignment station sit a bit lower
  than the top of the plates (between the guide pins). With full solid boxes the nozzle
  "entered" the box by 1-2 mm and gave false collisions, so the infeed has collision
  off and the alignment box is modeled 4 mm lower.
- The parts have collision off, because the nozzle touches them on purpose.

## 4. End effector

We modeled our vacuum end effector as a **Hand** (STEP file in [`cad/`](cad/)):

- Faceplate and solenoid mount: from the drawings `EOAT_Faceplate-Mount` and
  `EOAT_Solenoid-Mount` (80 mm triangle with C18 corners, 6 mm thick).
- Gap between plates, spring nozzle, suction cup and air fitting: approximated from
  photos.
- The tip of the suction cup is exactly at Tool 1 (74.499 mm from the flange), so the
  model touches the parts where the program does. We checked it with `Print Here`.
- In the simulator the Hand needs Rotation X = 90, Y = 180.

## 5. Limitations

- **The parts don't move.** RC+ 5.4 can't attach objects to the tool, so the stacks
  stay full during the whole run and the robot moves "through" them. The path and the
  timing are the real ones.
- The simulated time is an estimate. The manual says the error is within about 10 %
  (servo delay, Fine settings and wait times are not exact). Our Task 2 gave 48.2 s
  in the simulator and about 45.5 s on the real robot.
