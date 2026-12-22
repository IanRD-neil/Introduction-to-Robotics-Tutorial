# Task 1 - Pick and place

> **Version of 14/12 (for the exam):** the tray was put in a new position and
> rotated, so we set Local 2 and Local 3 again, taught all the points again and
> adjusted the moves of the course program on the real robot (picking,
> alignment and placing). The pockets of the tray now go along the **X** axis
> of Local 3. See [Update 14/12](#update-1412-rotated-tray). We also ran this
> version in the RC+ simulator ([`simulation/`](../simulation/README.md)).

## Goal

Move **3 tokens** and **3 blocks** from the stacks in the infeed to their own
pockets in the tray. Every part goes through the alignment station first, so it
is centered on the nozzle before it is placed.

The base program was given by the course. We imported it into Epson RC+ and
adapted it to our own cell, mainly by teaching the 7 points on our fixtures
(after doing the setup in [`docs/workcell-setup.md`](../docs/workcell-setup.md)).

Files:
- [`Main.prg`](Main.prg): the SPEL+ program we run on the robot (version of 14/12).
- [`Points.pts`](Points.pts): RC+ point file of the first points (17/11). We
  don't have the point file of 14/12, so the current points are in the
  [table below](#taught-points) (copied from Robot Manager). Like in Task 3, we
  keep the original file because `.pts` files have a checksum and can't be
  edited by hand.

## Result on the real robot

<table align="center">
  <tr>
    <td align="center"><img src="../media/task1-pick-and-place-run.gif" width="240"><br><sub>Full run (GIF sped up 4x)</sub></td>
    <td align="center"><img src="../media/task1-before.jpg" width="240"><br><sub>Before: parts in the infeed (left), alignment station (right), empty tray (front)</sub></td>
    <td align="center"><img src="../media/task1-after.jpg" width="240"><br><sub>After: parts placed in the tray</sub></td>
  </tr>
</table>

<sub>These are from the first version (17/11), with the tray in the old position.</sub>

Version of 14/12 in the RC+ simulator (same program and points, about 36.8 s,
on the real robot it takes about 35 s):

<img src="../media/task1-pick-and-place-simulation.gif" width="480">

Full video: [`media/task1-pick-and-place-simulation.mp4`](../media/task1-pick-and-place-simulation.mp4).

## Taught points

All the points were taught with **Tool 1** (the vacuum nozzle). Coordinates are
in mm and each point is stored in the local of its fixture. V = W = 0 in all of
them.

**Points of 14/12 (current, tray rotated, from Robot Manager):**

| # | Point | Local | X | Y | Z | U | What it is |
|---|---|---|---|---|---|---|---|
| 1 | `Infeed_Token` | 1 (infeed) | 24.765 | 12.083 | -0.036 | 0 | Center of the **bottom** token of the infeed stack |
| 2 | `Infeed_Block` | 1 (infeed) | 27.937 | 39.532 | 0.264 | 0 | Center of the **bottom** block of the infeed stack |
| 3 | `Align_Token` | 2 (alignment) | 20.564 | 14.560 | 1.574 | 0 | Token position on the alignment station |
| 4 | `Align_Block` | 2 (alignment) | 23.004 | 40.686 | 1.884 | 0 | Block position on the alignment station |
| 5 | `Tray_Token` | 3 (tray) | 81.771 | 43.628 | 11.914 | -90 | First round pocket of the tray |
| 6 | `Tray_Block` | 3 (tray) | 84.979 | 11.551 | 10.802 | 0 | First rectangular pocket of the tray |
| 7 | `Retract_Safe` | 1 | -58.590 | -32.654 | -102.245 | 0 | Safe position above the cell (start and end) |

Locals for these points (Robot Manager, 14/12):

| Local | X | Y | Z | U | V | W |
|---|---|---|---|---|---|---|
| 1 (infeed) | 336.263 | -34.605 | 16.586 | 0 | 0 | 180 |
| 2 (alignment) | 341.187 | 86.970 | 20.107 | 0 | 0 | 180 |
| 3 (tray, rotated) | 544.298 | 145.154 | 29.520 | -126.027 | 0 | 180 |

`Tray_Token` has U = -90, but the token is round, so the rotation of the nozzle
doesn't change anything there.

<details>
<summary>First points (17/11, tray in the old position, the ones in <code>Points.pts</code>)</summary>

| # | Point | Local | X | Y | Z | U |
|---|---|---|---|---|---|---|
| 1 | `Infeed_Token` | 1 | 25.414 | 10.233 | -0.789 | 0 |
| 2 | `Infeed_Block` | 1 | 30.108 | 34.233 | -0.789 | 0 |
| 3 | `Align_Token` | 2 | 24.836 | 9.062 | -3.764 | 0 |
| 4 | `Align_Block` | 2 | 30.563 | 32.307 | -3.264 | 0 |
| 5 | `Tray_Token` | 3 | 19.381 | 78.513 | -0.5 | 0 |
| 6 | `Tray_Block` | 3 | 50.381 | 79.013 | -0.5 | 0 |
| 7 | `Retract_Safe` | 1 | -58.59 | -32.654 | -102.245 | -90 |

</details>

Remember that in our locals **-Z is up** (see the setup doc), so for example
`Retract_Safe` is about 100 mm above the infeed.

## How the program works

```mermaid
flowchart TD
    A[Start: Motor On, Power High, speeds, Tool 1] --> B[Go Retract_Safe]
    B --> C{Tokens left?}
    C -- yes --> D[Pick_Infeed_Token] --> E[Alignment_Token] --> F[Place_Tray_Token<br>Tokens = Tokens - 1]
    F --> C
    C -- no --> G{Blocks left?}
    G -- yes --> H[Pick_Infeed_Block] --> I[Alignment_Block] --> J[Place_Tray_Block<br>Blocks = Blocks - 1]
    J --> G
    G -- no --> K[Go Retract_Safe, end]
```

### Main settings

```
Speed 30          ' PTP speed, % of max
Accel 30, 30
SpeedS 500        ' linear speed (Move) in mm/s
AccelS 5000
Tool 1            ' vacuum nozzle
Tokens = 2        ' index of the top token (2, 1, 0 -> 3 tokens)
Blocks = 2
TokenHeight = 6.0 ' part thickness in mm
```

`Tokens` and `Blocks` are not "how many parts", they are the **index of the part
on top of the stack**, starting from 0 at the bottom. With 3 parts the top one
is index 2. The `For ... Step -1` loops run 3 times (2, 1, 0).

### Picking from the infeed (`Pick_Infeed_Token`, `Pick_Infeed_Block`)

The point `Infeed_Token` is the bottom token. The part on top of the stack is
`Tokens * TokenHeight` higher, so (code of the course):

```
Go   Infeed_Token -Z(50 + (Tokens * TokenHeight)) CP   ' 50 mm above the top part
Move Infeed_Token -Z(Tokens * TokenHeight)             ' straight down onto it
On 8                                                   ' vacuum on
Wait .5                                                ' give the vacuum time to grip
Move Infeed_Token +X(-1) -Z(50 + (Tokens * TokenHeight)) CP   ' back up
```

In the version of 14/12 the token is picked 5 mm lower (`-Z(-5 + ...)`, the
nozzle has a spring, so it just presses on the token) and both parts go up with
`+X(-4)` instead of `+X(-1)` (see [Update 14/12](#update-1412-rotated-tray)).

| Token index | Height of the pick (above `Infeed_Token`) |
|---|---|
| 2 (top) | 12 mm |
| 1 | 6 mm |
| 0 (bottom) | 0 mm |

`Go` is used for the big moves (point to point, faster) and `Move` for the last
part (straight line), so the nozzle goes straight down into the stack and does
not hit the guide pins. The small `+X(-1)` (and `+Y(1)` for the block) on the
way up was already in the code. As I understand it, it helps the part come out
of the guide pins without rubbing against them.

### Alignment (`Alignment_Token`, `Alignment_Block`)

The vacuum doesn't always pick the part exactly in the center, so this step
fixes the position before going to the tray:

1. Put the part down on the alignment station and turn the vacuum **off**.
2. With the nozzle still at part height, move 5 mm in +X (the block also moves
   in +Y). The way I understand it, this pushes the part against the pins of the
   station, so it ends up in a known position.
3. Go up 5 mm, come back over the point and go down again.
4. Vacuum **on** and pick the part again. Now it is centered on the nozzle.

### Placing in the tray (`Place_Tray_Token`, `Place_Tray_Block`)

Every part goes to a different pocket. In the course code the pockets are 30 mm
apart along the Y axis of the tray local (since 14/12 it's the X axis, see the
update below), so the position depends on the index:

```
Go   Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens) -Z(20) CP   ' 20 mm above the pocket
Move Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens)             ' down into the pocket
Off 8                                                            ' release
Wait .5
Move Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens) -Z(50) CP   ' up
Tokens = Tokens - 1                                              ' next part
```

| Token index | Pocket position (relative to `Tray_Token`) |
|---|---|
| 2 | Y - 60 mm |
| 1 | Y - 30 mm |
| 0 | `Tray_Token` itself |

The `+X(-.05 * Tokens)` is a very small correction (0.05 mm per pocket). It
probably compensates a tiny angle between the row of pockets and the Y axis of
the tray local.

## What I learned / notes

- The `CP` parameter (continuous path) lets the next motion start before the
  current one finishes. The robot moves smoother and faster, but it "cuts the
  corner". It's fine when going up or traveling, but for the last mm down into
  a pocket a normal `Move` without `CP` is safer.
- The `For` loop variable (`TokenID`, `BlockID`) is not really used inside the
  functions. The functions read the global counters `Tokens` / `Blocks`, and
  `Place_...` decreases them. It works, but it's easy to make a mistake. In
  Task 2 we changed this and passed the index as a function parameter.
- `Wait .5` after `On 8` / `Off 8` is important, because the vacuum needs time
  to build up or release. Without it the part can stay on the nozzle or fall.

## Update 14/12: rotated tray

For the exam the tray can be in another place and rotated, so on 14/12 we put it
in a new position (rotated about -126 deg in the robot base frame) and:

1. Defined **Local 3** again on the rotated tray (values above). It still has
   V = 0 and W = 180, so -Z is still up.
2. **Local 2** (alignment) also has new values, and all the 7 points were
   taught again with Tool 1 (tables above).
3. Adjusted the moves of the program on the real robot (table below).

Because of the way the new Local 3 was taught, the row of pockets is now along
the **X** axis of the local (before it was Y). That's why in the place
functions `+Y(-30. * Tokens)` became `+X(-30. * Tokens)`.

What we changed in [`Main.prg`](Main.prg) compared to the course code:

| Function | Course code | Version 14/12 |
|---|---|---|
| `Pick_Infeed_Token` | goes down to the token (`-Z(Tokens * TokenHeight)`) | goes 5 mm lower (`-Z(-5 + Tokens * TokenHeight)`), the spring of the nozzle takes it |
| `Pick_Infeed_Token`, `Pick_Infeed_Block` | goes up with `+X(-1)` | goes up with `+X(-4)` |
| `Alignment_Token` | approaches straight from above, goes up 5 mm after the push | approaches from `-X(1.5)`, goes up 6.5 mm (more than the 6 mm part) before coming back |
| `Alignment_Block` | approach `+Y(0.85)`, push `+Y(5)` and `+X(5) +Y(6)`, up 5 mm | approach `+Y(0.65)`, push `+Y(5)`, then `+X(8) +Y(6)` while going up 5.9 mm (with `Wait .2` between moves), and picks again 1 mm to `+X` |
| `Place_Tray_Token` | pockets along Y | pockets along X; comes from 1 mm in +X and then goes straight down |
| `Place_Tray_Block` | pockets along Y | pockets along X; goes into the pocket with an offset of `+X(1.5) +Y(-0.9)` |

Notes about the new code:
- In `Alignment_Block` the two `Move Align_Block +X(8) +Y(6) -Z(5.9)` lines
  (the second one has X and Y in the other order) go to the same point, so the
  second one doesn't move the robot. It's left over from trying values.
- In `Place_Tray_Block` the part is released at the offset position, but the
  move up goes to the pocket without the offset, so the nozzle goes up a little
  bit diagonally (about 1.7 mm sideways in 50 mm).
- **Local 2 is shared with Task 2.** Task 2 sets its own Local 2 by code
  (337.263, 82.653, 17.086). If Task 2 runs before Task 1, the alignment points
  of Task 1 end up about 4 mm off and 3 mm lower. Before running Task 1 we check
  Local 2 in Robot Manager, or type in the Command Window:

  ```
  Local 2, XY(341.187, 86.970, 20.107, 0, 0, 180)
  ```
