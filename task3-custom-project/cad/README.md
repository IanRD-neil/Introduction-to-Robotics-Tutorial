# Task 3 - CAD of the claw machine

All the printed parts of the claw machine: the cabinet, the play floor and the
prize capsules. We modelled them in Python with **CadQuery**, so the model is
code and we could change the measurements fast every time something didn't
fit on the real table. The files here are the last version (**v4.3**).

<table align="center">
  <tr>
    <td align="center"><img src="cabinet_v4.3_preview.png" width="420"></td>
    <td align="center"><img src="capsule_preview.png" width="260"></td>
  </tr>
  <tr>
    <td align="center"><sub>Cabinet v4.3 with the play floor (yellow) and some capsules</sub></td>
    <td align="center"><sub>Capsule: cup and lid (the lid is printed upside down)</sub></td>
  </tr>
</table>

GitHub can show the STL files in 3D, just click on them in the [`stl`](stl/) folder.

## Files

| File | Qty to print | What it is |
|---|---|---|
| [`stl/01_cabinet_body_v4.3.stl`](stl/01_cabinet_body_v4.3.stl) | 1 | Cabinet (one piece, 244.5 x 277.9 x 117.4 mm, about 357 cm3). Shaft, ramp, exit and PRIZE tray are part of it |
| [`stl/02_play_floor.stl`](stl/02_play_floor.stl) | 1 | Play floor (195.3 mm square). Sits on a step inside the cabinet. Has the prize hole, the L guard (25 mm high) and the two "+" marks for teaching |
| [`stl/03_capsule_cup.stl`](stl/03_capsule_cup.stl) | 12 | Capsule body, 32 mm diameter, open side up |
| [`stl/04_capsule_lid.stl`](stl/04_capsule_lid.stl) | 12 | Capsule lid with 6 small ribs (press fit). **Print it with the top face on the bed**, that face is the one the vacuum nozzle grabs, so it has to be flat and smooth |
| [`stl/04b_capsule_lid_LOOSER.stl`](stl/04b_capsule_lid_LOOSER.stl) / [`04c_..._TIGHTER`](stl/04c_capsule_lid_TIGHTER.stl) | spare | Same lid with smaller (0.20 mm) / bigger (0.50 mm) ribs, only if the normal one is too tight or too loose |

The [`step`](step/) folder has the same parts in STEP format (to open them in
SolidWorks or any other CAD).

Source code:
- [`claw_v4_3.py`](claw_v4_3.py): cabinet and play floor (v4.3).
- [`claw_parts.py`](claw_parts.py): capsule cup and lid. This file also has the
  parts of our first idea (open arena, separate chute and a restock rack); we
  didn't print those in the end, the cabinet replaced them.

To make the STL / STEP files again:

```
pip install cadquery
python claw_v4_3.py out            # all the parts into the folder "out"
python claw_v4_3.py out --body-only
```

## Printing

- FDM printer of the lab (bed 340 x 320 mm, the TA prints the files). The
  cabinet fits in one piece.
- Everything prints **without supports**: the plinth has a 45° chamfer, the
  ramp is 40° and the exit opening has round corners.
- First print 1 cup + 1 lid to try the press fit, then the rest.
- Capsule: 32 x 20 mm in total (cup 17.6 + lid 2.4). The program uses
  `PrizeAbove = 14` because the points are taught on a 6 mm token
  (20 - 6 = 14).

## Main measurements (the robot program depends on them)

| What | Value |
|---|---|
| Cabinet inside / wall | 196 mm square / 2 mm |
| Height of the play floor | 100 mm (top of the floor 102.4 mm) |
| Teaching marks "+" | (-82, -82) and (+82, +82) mm from the centre |
| Prize hole (shaft) | x 43 to 98, y -98 to -40 mm, ramp 40° to the front |
| Exit opening | from z = 3 to 48 mm, PRIZE tray 55 mm deep |
| Mounting ears | 4 ears for M6 bolts, 218.46 mm between holes (11 holes of the table) |

If any of these changes, the marks and the hole move and the points have to be
taught again (see the Task 3 [README](../README.md#cabinet-coordinate-system-our-own-local)).

## Versions

- **v1 - v3 (Nov):** first an open arena + separate chute, then a closed box
  with the shaft and the ramp inside, so the prize comes out at the front like
  a real arcade machine. Max height 16 cm.
- **v4 (Nov 27):** arcade look (round corners, plinth, frames, "ROBOT CLAW"
  sign, PRIZE tray). We printed it, but the ears didn't match the table: we
  had them at 225 mm (we thought the table holes were every 25 mm) and only
  one bolt went in. We measured the table with a steel ruler: the holes are
  every **19.9 mm**, not 25.
- **v4.1:** ears at 11 table holes (218.9 mm). Also removed a small bump that
  the front-right ear left inside the PRIZE tray.
- **v4.2:** sign centred on the front, front-right corner round all the way
  down, PRIZE tray without gaps, and the fix I made in SolidWorks (cut 2 mm)
  for a bump on the floor of the exit that could stop the capsules.
- **v4.3 (Dec 1):** with v4.2 the 4 bolts went in but very tight. New
  measurement 19.86 mm, so now 218.46 mm between holes, and the holes are
  short slots pointing to the centre of the box (1.2 mm of play each way), so
  any pitch from about 19.7 to 20.0 mm fits and the box still can't turn.
  The inside is the same as v4, so the taught points don't change.
