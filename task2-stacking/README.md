# Task 2 - Stacking

> **Final version (13/12, for the exam):** 10 blocks + 10 tokens, the tower is
> built on the table next to the alignment station (`Stack_Base`, Local 2),
> every trip is one smooth `Jump3` arch move, and a full tower takes
> **45.5 s**. It runs automatic with the I/O box (blue button = start, red =
> stop). See [Update 13/12](#update-1312-final-version-for-the-exam) at the
> end. The sections in between explain the first versions (Nov 21 and Dec 8).

<table align="center">
  <tr>
    <td align="center"><img src="../media/task2-stacking-final-run.gif" width="240"><br><sub>Final run, 20 parts in 45.5 s (GIF sped up 4x)</sub></td>
    <td align="center"><img src="../media/task2-final-tower.jpg" width="240"><br><sub>The finished tower: block / token alternating, 20 levels</sub></td>
  </tr>
</table>

## Goal

Take all the parts from the two stacks in the infeed (tokens and blocks) and
build **one single tower** in a round pocket of the tray, alternating:

```
level 9   block
level 8   token
  ...
level 1   block
level 0   token   <- inside the round pocket of the tray
```

With 5 tokens and 5 blocks the tower has 10 levels (60 mm high).
For the final exam we have to use **10 tokens and 10 blocks**, so now the tower
has 20 levels (120 mm high).

In this task the alignment station is **not used**, so the program only needs
2 locals: **Local 1 (infeed)** and **Local 3 (tray)**.

File: [`Main.prg`](Main.prg) (SPEL+, Epson RC+).

## Result on the real robot

<table align="center">
  <tr>
    <td align="center"><img src="../media/task2-stacking-run.gif" width="240"><br><sub>Full run with vacuum (GIF sped up 4x)</sub></td>
    <td align="center"><img src="../media/task2-before.jpg" width="240"><br><sub>Before: token and block stacks in the infeed, empty tray</sub></td>
    <td align="center"><img src="../media/task2-tower.jpg" width="240"><br><sub>After: the finished tower, token / block alternating</sub></td>
  </tr>
</table>

## What changed compared to Task 1

| | Task 1 - Pick and place | Task 2 - Stacking |
|---|---|---|
| Where the parts go | Each part in its own pocket (30 mm apart in Y) | All parts in the **same pocket**, one on top of the other |
| Order | First all tokens, then all blocks | Alternating: token, block, token, block... |
| Alignment station | Yes (Local 2) | No |
| Points | 7 points | Same 7 points, only `Infeed_Token`, `Infeed_Block`, `Tray_Token` and `Retract_Safe` are used. On 08/12 we re-taught the infeed and tray points, they are in [`Points.pts`](Points.pts) |
| Index of the part | Global counters changed inside the functions | Passed as a **parameter** to each function |
| Going down to place | `Move` after a `Go ... CP` | `Go` without `CP` + slow straight `Move` (`SpeedS SlowS`) so it doesn't hit the tower |
| Vacuum | `On 8` / `Off 8` directly | `VacOn()` / `VacOff()`, controlled by the `UseIO` switch |

The key change is in the place position. In Task 1 the robot moved **30 mm in
Y** for each new part. In Task 2 it stays in the same pocket and goes **6 mm
higher (in Z)** for each new level.

## How the program works

```mermaid
flowchart TD
    A[Start: settings, Motor On, Tool 1] --> B[VacOff, Go Retract_Safe]
    B --> C{Parts left in the infeed?}
    C -- yes --> D{Tokens left?}
    D -- yes --> E[Pick_Token top of stack] --> F[Place_Stack level]
    F --> G[level = level + 1]
    D -- no --> H
    G --> H{Blocks left?}
    H -- yes --> I[Pick_Block top of stack] --> J[Place_Stack level]
    J --> K[level = level + 1]
    K --> C
    H -- no --> C
    C -- no --> L[Go Retract_Safe, end]
```

### Settings (top of `main`)

| Variable | Value | Meaning |
|---|---|---|
| `NTokens`, `NBlocks` | 10, 10 (5, 5 before the exam setup) | How many parts are in each infeed stack |
| `PartH` | 6.0 mm | Thickness of one part |
| `PlaceGap` | 0.5 mm | The part is released 0.5 mm above the tower, so the nozzle never pushes down on it |
| `ApproachH` | 40 mm | Height above the tower before going down |
| `FastS` | 500 mm/s (we started with 100) | Normal linear speed |
| `SlowS` | 500 mm/s (we started with 30) | Linear speed for the last move down onto the tower |
| `UseIO` | True / False | Turns the vacuum (output 8) on or off for the whole program |

### Height calculation

Same as in Task 1, in our locals **-Z is up**.

- **Pick:** `Infeed_Token` is the bottom part of the stack, so the part with
  index `idx` is `idx * PartH` higher: `Infeed_Token -Z(idx * PartH)`.
- **Place:** `Tray_Token` is the position of the first token inside the pocket.
  Level `lvl` is `lvl * PartH` higher, plus the small gap:
  `Tray_Token -Z(lvl * PartH + PlaceGap)`.

The infeed goes **down** 6 mm each time (the stack gets smaller) and the tower
goes **up** 6 mm each time. This is the table for 5 + 5 (with 10 + 10 it's the
same idea, the first pick is `-Z(54)` and the last level is `-Z(114.5)`):

| # | Part | Index in the infeed | Pick offset | Tower level | Release offset |
|---|---|---|---|---|---|
| 1 | Token | 4 | `-Z(24)` | 0 | `-Z(0.5)` |
| 2 | Block | 4 | `-Z(24)` | 1 | `-Z(6.5)` |
| 3 | Token | 3 | `-Z(18)` | 2 | `-Z(12.5)` |
| 4 | Block | 3 | `-Z(18)` | 3 | `-Z(18.5)` |
| 5 | Token | 2 | `-Z(12)` | 4 | `-Z(24.5)` |
| 6 | Block | 2 | `-Z(12)` | 5 | `-Z(30.5)` |
| 7 | Token | 1 | `-Z(6)` | 6 | `-Z(36.5)` |
| 8 | Block | 1 | `-Z(6)` | 7 | `-Z(42.5)` |
| 9 | Token | 0 | `-Z(0)` | 8 | `-Z(48.5)` |
| 10 | Block | 0 | `-Z(0)` | 9 | `-Z(54.5)` |

### Functions

- **`Pick_Token(idx)` / `Pick_Block(idx)`**: go 50 mm above the top part, go
  straight down, vacuum on, go back up. The small offsets on the way up
  (`+X(-1)`, `+Y(1)`) are the same ones we used in Task 1.
- **`Place_Stack(lvl)`**:
  ```
  zUp = lvl * PartH + PlaceGap
  Go   Tray_Token -Z(zUp + ApproachH)   ' 40 mm above the tower
  SpeedS SlowS
  Move Tray_Token -Z(zUp)               ' straight down, slow
  VacOff()                              ' release
  SpeedS FastS
  Move Tray_Token -Z(zUp + ApproachH)   ' straight up
  ```
  I removed the `CP` before going down. With `CP` the robot starts going down
  before it finishes the move above the tower, so it would come in diagonally
  and could hit the tower.
- **`VacOn()` / `VacOff()`**: only switch output 8 when `UseIO = True`, and wait
  0.5 s in both cases.

### Tool and locals set by code

At the start of `main` the program writes Tool 1 and Local 1 with
`TLSet` and `Local` (Local 3 too until 08/12, see the update below). We added this after 24/11, when another group changed
them in the shared controller and our points stopped working. The values and
the full story are in [`docs/workcell-setup.md`](../docs/workcell-setup.md#6-our-tool-and-local-values-robot-2).

## Without I/O and with I/O

The program is tested in two steps, changing only one line:

1. **`UseIO = False`, without I/O (dry run).** The robot does all the
   movements but the vacuum never turns on. The infeed and the tray have to be
   **empty**. Because the robot doesn't really take the parts, the stack would
   still be there, and on the next pick the nozzle would go into it.
   We used this run to check that:
   - in the infeed every pick is 6 mm lower than the one before,
   - in the tray every release is 6 mm higher than the one before,
   - nothing hits the pins or the tray.
2. **`UseIO = True`, with I/O.** First we tested the vacuum alone in the
   Command Window (`On 8`, `Off 8`), then loaded the stacks in the infeed and
   ran the program at low speed, watching the first token go into the pocket.

## Testing checklist

- [x] Tool 1 and Locals 1 and 3 checked (`Go Tray_Token -Z(10)` and `Go Infeed_Token -Z(10)` in the Command Window, the nozzle should be centered)
- [x] Build without errors
- [x] Dry run with `UseIO = False`, cell empty, `Speed 10`
- [x] Vacuum works on output 8 (`On 8` / `Off 8`)
- [x] Full run with `UseIO = True`: the tower was built correctly
- [x] Video of the full run (see the result above)

## If something goes wrong

| Problem | What to change |
|---|---|
| The nozzle doesn't reach the top part in the infeed, or pushes into it | Measure the real thickness of the parts and update `PartH` |
| The nozzle pushes the tower when releasing | Increase `PlaceGap` (for example 1.0) |
| The tower is not straight / a part falls | Lower `SlowS` (for example 20). If it's always shifted to the same side, re-teach `Tray_Token` |
| The part stays stuck on the nozzle | Increase the `Wait` in `VacOff` (for example 0.8 s) |
| The part hits something on the way from the infeed to the tray | Increase `ApproachH` (for example 60) |

## Update 08/12: 10 + 10, block first and new points

For the final exam the stacking has to be done with 10 tokens and 10 blocks.
What we changed in [`Main.prg`](Main.prg):

- `NTokens` and `NBlocks` = 10 (the tower has 20 levels, ~120 mm).
- The tower now **starts with a block**: in the loop the block is picked first,
  then the token. It is still built in the same pocket (`Tray_Token`).
- Faster: `FastS` 500 and `SlowS` 500.
- **Local 3 is not set by code anymore.** In the exam the tray is changed and
  we have to use the Local 3 from the setup (Task 1), so the `Local 3` line is
  commented. Tool 1 and Local 1 are still set by code, because the infeed
  doesn't change. Before running the program, Local 3 has to be set (setup or
  Command Window).

That day the controller had a different Tool 1 and different locals again
(another group was using it), and the nozzle was not picking the parts
centered, so we taught the infeed and tray points again. At first the infeed
points were saved in Local 3 by mistake, then we moved them back to Local 1
(the infeed doesn't move when the tray changes). The new points are in
[`Points.pts`](Points.pts) in this folder (Task 1 still has the old ones):

| Point | Local | X | Y | Z |
|---|---|---|---|---|
| Infeed_Token | 1 | 18.577 | 12.415 | -0.965 |
| Infeed_Block | 1 | 23.221 | 37.02 | -0.777 |
| Tray_Token | 3 | 13.108 | 81.791 | -2.359 |
| Tray_Block | 3 | 43.659 | 81.931 | -2.442 |

## Update 13/12: final version for the exam

On 13/12 we spent the whole afternoon in the lab making Task 2 reliable and
fast, because in the exam the tower is timed. Our goal was less than 55 s for
the 20 parts, without the tower falling. We filmed every test with a phone and
looked at the videos frame by frame to see what went wrong. The program went
from v4 to v5.2 that day. The final program is [`Main.prg`](Main.prg) and the
points are in [`Points.pts`](Points.pts). (After that we only added a small
`main2` that calls `main`, so it can also be started as program 2.)

### Where the tower is now

The tower is not in the tray pocket anymore. It is built directly on the table,
next to the alignment station, on a new point **`Stack_Base` (P8, Local 2)**.
It is closer to the infeed, so every trip is shorter, and it doesn't depend on
the tray that is changed in the exam. The program sets Tool 1, Local 1 and
Local 2 by code at the start (Local 3 is not used anymore).

The tower starts with a block, then token, block, token... (20 levels).

### Problems we found and how we fixed them

| # | What we saw in the test | Cause | Fix |
|---|---|---|---|
| 1 | The nozzle pushed the stack in the infeed and sometimes knocked a part off | `PartH` was 6.0 mm, but the real parts are a bit thicker, so the error grew with every level | Measured the full stack with Jog (top part touching): token 6.646 mm, block 6.592 mm per level (`PartHTok`, `PartHBlk`) |
| 2 | One pick failed (the 2nd token was not picked) | The nozzle stopped 0.5 mm above the part | `PickGap = 0` (just touching) and wait 0.3 s on the part so the vacuum seals |
| 3 | A token stayed stuck on the nozzle after the release and flew off when the robot left | Vacuum takes time to go away after `Off 8`, and the robot went up 40 mm fast | New function `ReleaseOnTower`: vacuum off, wait (0.4 s tokens, 0.25 s blocks), wait until the vacuum switch (input 16) says there is no vacuum, then go up with a soft acceleration |
| 4 | The parts were released too high on the top levels (about 17 mm at level 19) | On the infeed pins one level is 6.6 mm, but in the free tower one level is only about 6.07 mm. The program was using the pin value | Separate height for the tower: `StackHTok = StackHBlk = 6.15` (a bit higher on purpose, so it never pushes the tower). The infeed keeps the pin values |
| 5 | The table shook and the blocks turned on the nozzle | Accelerations too high (Accel 50, AccelS 5000) and the robot stopped and started again about 6 times per part | Softer accelerations and the `Jump3` arch motion (next section) |
| 6 | Too slow (65 s) | Many stops, long waits, slow zones | See the speed changes below |

### Smooth motion with Jump3 (arch)

Before, every part had about 6 separate moves (`Go` above, `Move` down fast,
`Move` down slow, `Move` up slow, `Move` up, `Go` to the tower...). The robot
stopped at every corner and accelerated again, and that is what made the table
shake.

Now every trip is **one `Jump3` command**: it goes up, across and down in one
smooth curve. With the `Arch` table the corners are rounded only near the top,
so near the parts the nozzle still goes straight up and straight down (it
doesn't hit the pins or the tower):

```
Arch 1, 45, 20     ' infeed -> tower: up 45 mm before going across, last 20 mm straight down
Arch 2, 20, 45     ' tower -> infeed: up 20 mm before going across, last 45 mm straight down

Jump3 Infeed_Token +X(-1) -Z(gPickZ + DepTok), Stack_Base :U(PlaceU) -Z(zUp + ApproachH), Stack_Base :U(PlaceU) -Z(zUp) C1
```

The robot only stops where it really has to: on the part (pick) and on the
tower (release). Other details:

- The vacuum turns on **during** the trip back to the infeed, with parallel
  processing: `Jump3 ... C2 !D10; On 8!` (at 10% of the trip, when the nozzle
  is already away from the part that was just released).
- `AccelS` has separate values for going up (depart) and going down
  (approach). With a part on the nozzle we use soft values (start 1200, landing
  1500 mm/s²). On the way back the nozzle is empty, so there we can use 3000.
- `UseArch = False` goes back to the old step-by-step moves, in case `Jump3`
  gives problems.

### Speed changes and test results

We changed only a few things each time and tested on the robot:

| Version | Main change | Time for 20 parts |
|---|---|---|
| v4.8 | Release fix (problem 3), separate step-by-step moves | ~65 s |
| v5.0 | `Jump3` arch moves, no slow zones | 54.5 s |
| v5.1 | Shorter release for blocks, lower approach above the tower (40 -> 25 mm), `PtpSpeed` 80 | 50.7 s |
| v5.2 | Faster only on the way back with the empty nozzle, pick wait 0.25 s, `PtpSpeed` 90 | **45.5 s** |

Things we decided **not** to make faster, because they are what keeps it
reliable: the PTP accelerations (35/25, higher makes the table shake), the
release time of the tokens (they stick a bit), and the height the robot goes
up from the infeed (the guide pins are tall).

**Final test with v5.2: 10 runs in a row.** 8 runs built the full tower
(20/20). In one run the tower had 19/20 parts and in another one 17/20. The
time was 45.5 s (stopwatch). We still have to find out what happened in those
two runs before the exam.

### Final settings (v5.2)

| Variable | Value | Meaning |
|---|---|---|
| `NTokens`, `NBlocks` | 10, 10 | Parts in each infeed stack |
| `PartHTok`, `PartHBlk` | 6.646, 6.592 mm | One level on the infeed pins (measured) |
| `StackHTok`, `StackHBlk` | 6.15 mm | One level in the free tower |
| `PickGap`, `PlaceGap` | 0, 1.0 mm | Touch the part when picking, release 1 mm above the tower |
| `PickWait` | 0.25 s | Time on the part so the vacuum seals |
| `PlaceRelWait`, `BlkRelWait` | 0.4 s, 0.25 s | Wait after vacuum off on the tower (tokens, blocks) |
| `ApproachH`, `PickClear` | 25 mm, 50 mm | Straight part of the move above the tower / above the infeed |
| `DepTok`, `DepBlk` | 50 mm, 60 mm | How high it goes after a pick |
| `PtpSpeed`, `PtpAccel`, `PtpDecel` | 90, 35, 25 | PTP part of the trip |
| `UseArch` | True | `Jump3` arch moves (False = old moves) |
| `VacIn` | -1 | The pressure switch is not used to check the pick (it didn't always see the tokens) |
| `RelIn` | 16 | The pressure switch is only used to wait for the release |

### Running it with the I/O box (Remote I/O)

For the exam the program runs automatic, without the PC:

- **Setup > Controller > Configuration:** Control Device = **Remote I/O**.
- **Remote Control > Inputs:** Start = input 3 (**blue button**), Stop =
  input 0 (**red button**, it latches).
- **Setup > Preferences > Startup:** Start Mode = **Auto**.
- To edit and build, connect with USB in **Program mode**. To run: disconnect,
  release the red button and press the blue one.
- The red button stops everything at once. If the vacuum stays on, we turn it
  off with `Off 8` in the Command Window.
- When we leave the lab we set the Control Device back to **PC** (other groups
  use the robot).

### Points (13/12)

| # | Point | Local | X | Y | Z | U |
|---|---|---|---|---|---|---|
| 1 | Infeed_Token | 1 | 24.764 | 9.121 | -0.455 | 0 |
| 2 | Infeed_Block | 1 | 29.339 | 34.175 | -0.203 | 0 |
| 7 | Retract_Safe | 1 | -58.590 | -32.654 | -102.245 | -90 |
| 8 | Stack_Base | 2 | 28.973 | 68.467 | 3.761 | 0 |

`Infeed_Token` and `Infeed_Block` are taught with the nozzle touching the top
of the **bottom** part of the stack. `Stack_Base` is taught with the nozzle
touching the top of a block lying on the table. All points with Tool 1.

### Checklist before the exam run

- [ ] Lab air open (no air = no vacuum)
- [ ] Exactly 10 blocks and 10 tokens in the infeed (the program doesn't detect a missing part)
- [ ] Nothing on the table where the tower goes
- [ ] `1.obj` newer than `1.prg` (project built)
- [ ] Control Device = Remote I/O, red button released

## Simulation (14/12)

Final simulation of v5.2 in the simulator of Epson RC+ (virtual controller,
same program and points as the real robot): **48.2 s** for the 20 parts, on the
real robot it takes about 45.5 s.

<img src="../media/task2-stacking-simulation.gif" width="480">

<sub>GIF sped up 4x. Full video: [`media/task2-stacking-simulation.mp4`](../media/task2-stacking-simulation.mp4).
How we set up the virtual controller, the layout and the end effector:
[`simulation/README.md`](../simulation/README.md).</sub>

In the simulator the parts don't move (RC+ 5.4 can't attach objects to the
tool), so the stacks stay full and the robot goes "through" them, but the path
and the times are the real ones. Our first test of the simulation is still in
[`media/task2-simulation-test.mp4`](../media/task2-simulation-test.mp4).

## Notes

- Speed limits of the C3 (from the manipulator manual): `Speed` goes up to 100
  (it's a %), `SpeedS` up to 2000 mm/s, `AccelS` up to 25000 mm/s². We don't
  need to go near those values, and for stacking it's better to keep the last
  move down slow.
- The program works with a different number of tokens and blocks too (for
  example 5 and 4). The loop just continues with the parts that are left.
