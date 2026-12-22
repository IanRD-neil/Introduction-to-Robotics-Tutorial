# Task 3 - Robot Claw Machine

**Final version (v1.31, Dec 21-22, 2026).** The claw machine is played from the
**HMI touch screen**, like a real arcade machine: MACHINE ON, PLAY, two STOP
buttons, DROP, EASY / HARD level with a countdown, DEMO mode, score, and music
on the notebook. The claw grabs our printed prize capsules with the vacuum and
drops them in the prize hole. An **infrared sensor (E18-D80NK) in front
of the prize tray, on input 18,** sees the capsule coming out and decides **WIN
or MISS**.

## Video

<p align="center">
  <a href="https://youtu.be/DMJR1f3G8ls"><img src="https://i.ytimg.com/vi/DMJR1f3G8ls/maxresdefault.jpg" width="560" alt="Video of the claw machine on YouTube"></a><br>
  <sub>Final presentation of Task 3 (8 min, on the YouTube channel of the course). Click the picture to <a href="https://youtu.be/DMJR1f3G8ls">watch the video</a>.</sub>
</p>

We show the HMI and explain how the game works, and then our classmates play it.

## How it got here

| Date | What changed |
|---|---|
| Dec 5 | First finished version (v1.21): played with the buttons of the I/O box, fully automatic. The vacuum pressure switch decided WIN / MISS |
| Dec 13 | The cabinet was moved a little, so we taught RefA (P20) and RefB (P21) again. The program didn't need any change, it calculates everything from the marks |
| Dec 21 | Game on the HMI, music, new points (the cabinet was moved again), and the **infrared sensor** instead of the pressure switch for WIN / MISS |

**The HMI has its own page: [`hmi/`](hmi/README.md)** (screens, buttons, macros,
music, and why every button starts a small program).

<p align="center">
  <img src="../media/hmi-claw-screen.png" width="560"><br>
  <sub>The CLAW screen of the HMI (final version)</sub>
</p>

<table align="center">
  <tr>
    <td align="center"><img src="../media/task3-cabinet-front.jpg" width="300"></td>
    <td align="center"><img src="../media/task3-cabinet-top.jpg" width="300"></td>
  </tr>
  <tr>
    <td align="center"><sub>The printed cabinet on the table</sub></td>
    <td align="center"><sub>Top view: play floor, the two "+" marks and the prize hole</sub></td>
  </tr>
</table>

Files:
- **Final version (v1.31, HMI + IR sensor):**
  [`hmi/Final_HMI/1.prg`](hmi/Final_HMI/1.prg) with the points
  [`Task3.pts`](hmi/Final_HMI/Task3.pts) (Dec 21).
- [`hmi/`](hmi/README.md): **HMI of the game**: screens, buttons, macros and music.
- [`Main.prg`](Main.prg) (v1.21, the game with the I/O box buttons). It has two programs:
  - `main`: the game.
  - `main1`: I/O test, prints every input that changes (we used it to find
    which input each button is connected to).
- [`Points.pts`](Points.pts): the points of v1.21, taught on Dec 13 (P20, P21
  and P22 are the Task 3 ones, the others are from Task 1/2). The cabinet was
  moved after that, so the points to use now are the Dec 21 ones, see
  [Cabinet coordinate system](#cabinet-coordinate-system-our-own-local).
- [`wiring/`](wiring/): **wiring diagram (PDF)**, pin table of the I/O board
  and photos of the panel.
- [`cad/`](cad/): **3D-printed parts** (cabinet, play floor, capsules) as STL
  and STEP, plus the CadQuery code we made them with.

For the integration task we turned the robot cell into an arcade **claw
machine**. The robot is the claw and the vacuum nozzle grabs the prize. The
prizes are 3D-printed capsules (32 mm diameter, 20 mm high) with a candy inside.

## How to play (final version, HMI)

1. **MACHINE ON:** the robot goes up and waits above the prize hole. The score
   goes back to 0.
2. **EASY/HARD** changes the level: EASY has a slower sweep and 30 s, HARD a
   faster one and 20 s.
3. **PLAY:** the claw goes to the front-left corner and starts moving left and
   right. The countdown and the music start.
4. **STOP ←→** stops it and the claw starts moving front and back. **STOP ↑↓**
   stops it over the prize.
5. **DROP:** it goes down with the vacuum on, lifts the capsule, takes it to the
   hole and releases it. If the time runs out before, it goes down where it is.
6. If the infrared sensor sees the capsule coming out, the screen shows the win
   message, WINS goes up by 1 and there are 3 short beeps. If not, it's a miss
   (1 long beep).
7. **END** turns the machine off. **DEMO** makes the robot play one game alone,
   and **RESET SCORE** clears the score.

## How to play with the I/O box (first version, v1.21)

This is the game of [`Main.prg`](Main.prg), without the HMI. Here the pressure
switch decides if you won.

| Button | Type | What it does |
|---|---|---|
| Blue | push button | Turns the machine on (Remote Start). During the game: stops the **left/right** sweep |
| Green | latching | Switch it ON to start a game |
| White | push button | Stops the **front/back** sweep |
| Orange | latching | Switch it ON to clear the score |
| Red | latching | Switch it ON to end the program (the claw goes up and back home first) |

1. Press **blue** once: the robot goes straight up and waits above the prize hole.
2. Switch **green** ON: 2 beeps, the claw goes slowly to the front-left corner
   and starts moving left and right. Press **blue** to stop it.
3. Now it moves front and back. Press **white** to stop it over the prize.
4. It goes down with the vacuum on, lifts the capsule, goes back to the hole
   (a bit higher) and releases it. The capsule falls down the shaft, slides on
   the ramp inside the cabinet and comes out at the PRIZE tray.
5. **YOU WIN** = 3 short beeps, **Missed** = 1 long beep.
6. For the next game switch green OFF (nothing happens) and ON again.

The claw keeps sweeping until you press the button (there is no time limit).
The latching buttons (green, orange, red) only do something when they are
switched **ON**. Switching them OFF does nothing, so they can't start a game
by accident.

## How it works

### Cabinet coordinate system (our own "local")

In class we made a local for each fixture with the Local Wizard (3 points). The
play floor only has two "+" marks, on a diagonal, so we did the same idea in
the code: from the two taught marks the program calculates

- the origin = middle point between the marks (centre of the play floor),
- the rotation of the cabinet on the table = angle of the line between the
  marks minus 45 degrees,
- the small height difference between the marks (the table is not perfectly
  flat, about 2 mm), so the claw goes down to the right height everywhere.

The marks are at (-82, -82) and (+82, +82) mm in the CAD model. With this, the
sweeps always follow the cabinet (left/right and front/back for the player),
even if the cabinet is turned on the table, and we don't use any local of the
controller (the controller is shared and other groups changed our locals
before, see [`docs/workcell-setup.md`](../docs/workcell-setup.md#6-our-tool-and-local-values-robot-2)).
Tool 1 is also set by code (`TLSet`).

Check with our points: the distance between the marks came out 228.1 mm (CAD:
231.9 mm) and the prize hole came out at X 70.5 / Y -67.8 mm in cabinet
coordinates (CAD: about 70.5 / -69), so the points are good.

After moving the cabinet (Dec 13) the program printed 229.2 mm between the
marks and the hole at X 72.3 / Y -68.0. HoleDrop (P22) was not taught again,
it is about 2 mm off the centre of the hole, but the hole is about 55 mm wide
so it still drops fine.

**Dec 21:** the capsule was falling outside the cabinet. The cabinet had been
moved about 34 mm, and the first time we taught the new points we saved them
in `Points.pts` instead of `Task3.pts` (the file that `main3` of the HMI
project loads). These are the values in the final
[`Task3.pts`](hmi/Final_HMI/Task3.pts) (X and Y are new, the heights are still
the ones of Dec 13, they only changed 0.1-0.3 mm in P20 and P21, and the Z of
P22 is not used):

| Point | X | Y | Z | U | V | W |
|---|---|---|---|---|---|---|
| P20 RefA | 561.727 | 53.581 | 117.871 | 29.429 | 0 | -180 |
| P21 RefB | 397.568 | -107.540 | 115.937 | 29.429 | 0 | 180 |
| P22 HoleDrop | 414.439 | 48.987 | 153.852 | 29.429 | 0 | -180 |

(Dec 13 values: P20 527.731 / 52.796 / 117.871, P21 364.901 / -108.520 /
115.937, P22 374.377 / 40.463 / 153.852. Dec 5 values: P20 525.604 / 52.718 /
117.979, P21 363.656 / -107.912 / 115.937.)

**If the cabinet is moved:** teach P20 and P21 again with Tool 1 and **Local
0**, with the nozzle just touching the top of a token (6 mm) on each "+" mark
(not the floor, or the claw goes 6 mm too low and pushes the capsules). Then
P22 above the centre of the hole. Check that the distance printed at the start
is still about 228-230 mm.

### Points (Tool 1, Local 0, nozzle pointing down: V = 0, W = 180)

| Point | Name in the code | Where |
|---|---|---|
| P20 | `RefA` | Front-left "+" mark, nozzle touching the top of a token |
| P21 | `RefB` | Back-right "+" mark, nozzle touching the top of a token |
| P22 | `HoleDrop` | Above the centre of the prize hole (only X and Y are used) |

The labels are empty in the point file, the names come from `#define` in the
program. Only 3 points to teach, everything else is calculated. The points were
taught on a token (6 mm), and `PrizeAbove = 14` adds the extra height of a
capsule (20 mm). For tokens or blocks, `PrizeAbove = 0`.

### Sweeps

At first we used `Move ... Till Sw(n) = On` and read the position with `P*`,
but `P*` gave error 4066. Now the claw moves in small steps (4 mm) with `CP`
and the program checks the button between steps, so it stops where you press
and we already know the position (no need to read it back).

### Did you really win? (vacuum pressure switch, until v1.30)

This is how it worked before the infrared sensor. The final version uses the
sensor, see [the next section](#win--miss-with-the-infrared-sensor-v131).

The cell has a Chelic **PSV-40-02** vacuum switch on the nozzle line. Its OUT1
(black cable) goes to **input 16**. We measured the vacuum with the display:

| Nozzle | Vacuum |
|---|---|
| Vacuum off | ~0 kPa |
| Vacuum on, nozzle free | ~ -44 kPa |
| Holding a token / block / capsule | ~ -51 to -54 kPa |

The difference is not big, so the automatic setting of the sensor didn't work
(it turned ON as soon as the vacuum was on). We set it by hand:

| Setting | Value |
|---|---|
| Unit | kPa |
| OUT1 | `1nO` (normally open) |
| OUT2 | `2nC` (not used by us) |
| Response time | 192 ms |
| Set mode | manual |
| P_1 / P_2 | **-50.0 / -47.0** |

Note: with P_1 = -47 and P_2 = -50 the sensor was in window mode and never
turned on. It seems to compare the values without the minus sign, so for
hysteresis mode P_1 has to be the stronger vacuum.

The program checks the sensor twice:
1. At the bottom, after going down (waits up to 2 s for the vacuum to build up).
2. Above the prize hole, just before releasing (up to 0.5 s). **This one
   decides**: if the prize fell on the way it's a miss, and if the vacuum was
   slow at the bottom but the claw is holding the prize at the top, it's a win.

Dec 13: in one game it said "Missed" but the claw had the prize. The margin
between -44 kPa (free) and -50 kPa (ON) is small, so the setting was very
sensitive.

**Dec 21: why we stopped using the pressure switch to decide.** With the
printed capsules the vacuum was much weaker than with the tokens (about
-37 kPa holding a capsule, against -51 to -54 with a token), probably because
the printed top doesn't seal well (air passes between the layers). And the
vacuum with the free nozzle changed a lot from one session to another (we saw
from -20 to -57 kPa). We tried several ideas in one day:

| Version | Idea | Result |
|---|---|---|
| v1.25 | Also use OUT2 (white wire, input 17) as a "weak grip" level | better, but still wrong sometimes |
| v1.29 | Relative check: count how many outputs are ON with the free nozzle just before going down, and win if more are ON above the hole | depended on the setting of that day |
| v1.30 | Win if the grip was seen at the bottom OR above the hole | the free vacuum still changed too much |
| v1.31 | **IR sensor at the prize exit** | the sensor sees the capsule coming out, no thresholds |

### WIN / MISS with the infrared sensor (v1.31)

We got an infrared proximity sensor **E18-D80NK** and put it in front of the
PRIZE tray, pointing at the exit where the capsules come out. It can't be fed
with 24 V like the rest of the cell (it's a 5 V sensor), so we had to add a
**HW-316 converter (24 V to 5 V)** only for it. Its NPN output goes to **input
18** (pin 37). Wiring:
[`docs/wiring/`](../docs/wiring/README.md#fig-3---ir-sensor-e18-d80nk-and-hw-316-converter).

<p align="center">
  <img src="../media/task3-ir-sensor.jpg" width="360"><br>
  <sub>The infrared sensor E18-D80NK in front of the PRIZE tray, pointing at the exit</sub>
</p>

How the program uses it (`PrizeDropped`, `PrizeIn = 18`, `PrizeWait = 3.0`):

1. The claw carries the prize over the hole, as before.
2. Just before releasing, it reads the sensor (its "rest" state).
3. It turns the vacuum off and waits up to 3 s for the sensor to **change**.
   Changed = the capsule came out = **YOU WIN**. No change in
   3 s = **Missed**.

Because it waits for a change, it works with a NO or an NC sensor. `Wait
Sw(18) = ...` checks the input all the time, so even the short pulse of a
falling capsule is seen. The pressure switch is still read, but now it only
prints a message in the Run Window. If the capsule takes more than 3 s to
reach the sensor, `PrizeWait` has to be bigger.

### Safety

- **Safe start:** the first move is always straight up, then over to the hole
  at 100 mm above the prizes. (In an early test the first move was a `Go`
  straight to the hole and the claw hit the cabinet, that's why.)
- All the moves inside the cabinet are straight lines (`Move`), and all the
  up/down moves are slow (60 mm/s at 100 %), so there is time to press the
  emergency stop. Going to the start corner and back to the hole are also
  slower (`CornerS`, `HoleS`).
- `SpeedPct = 50`: speed factor of the whole program. It works like the Speed
  Factor of the Run Window, but also in Auto / Remote mode.
- Carrying the prize: it lifts to 70 mm (`CarryH`), so the capsule passes well
  above the green guard of the hole.
- **Guard zone:** the elbow of the vacuum tube sticks out about 36 mm to the
  side of the nozzle. With tokens it would hit the green guard of the hole
  (19 mm higher than a token), so near the guard (45 mm) the claw only goes
  down half way. With capsules the elbow stays above the guard, so the zone is
  only 12 mm (where the suction cup itself would touch the guard). The program
  picks the zone from `PrizeAbove`.
- The red button also works during the sweeps.

## I/O

| Signal | I/O | Board pin |
|---|---|---|
| Red / orange / green / blue / white buttons | Input 0 / 1 / 2 / 3 / 4 | 2 / 3 / 4 / 5 / 6 (common on pin 1) |
| Vacuum switch OUT1 (prize held) | Input 16 | 35 |
| Vacuum switch OUT2 (weak grip, v1.25-v1.30) | Input 17 | 36 |
| IR sensor of the prize exit (WIN / MISS, v1.31) | Input 18 | 37 |
| Vacuum | Output 8 | 29 |
| Buzzer (yellow cable) | Output 12 | pin 44 |
| I/O box power: brown (+24 V), black (0 V) | free +V and -V terminals of the 24 V supply | |

Careful: the numbers printed on the green terminal board are the **pins of the
50-pin connector**, not the I/O numbers. We first put the buzzer on pin 7 and
it beeped all the time, because pin 7 is Input 5. Output 12 is pin 44.

Full pin table, wiring diagram and photos: [`wiring/`](wiring/README.md).

## Remote control (play without the PC)

As in the W6/W7 class:

1. **Project > Rebuild** (the controller runs the program stored in it).
2. **Setup > Controller > Remote Control > Inputs:** Start = **3**,
   SelProg1/2/4 = Not used, Stop = **Not used**. The default values don't
   work for us: Stop = 4 would be the white button and it would end the
   program in the middle of the game, and SelProg 1-3 are our orange, green
   and blue buttons.
3. **Setup > Controller > Configuration:** Control Device = **Remote I/O**.
4. **Setup > Preferences > Startup:** Start Mode = **Auto**.
5. Disconnect RC+ (Connection: Offline) or choose "Leave the controller in
   Auto mode, I just want to monitor operation".

To go back: connect, choose "Switch the controller to Program mode",
Control Device = PC, Start Mode = Program and Remote Control Inputs >
Defaults (the controller is shared with other groups).

Note: our Task 2 uses Stop = **0** (red button). Before playing Task 3, put
Stop back to **Not used**, so the red button ends the game in order (goes up
first) and doesn't cut the program.

## Changes

- **v1 - v1.2 (Nov):** first version with `Till` sweeps, then changed for the
  printed cabinet (always release over the hole) and Tool 1 set by code.
- **v1.3 - v1.4:** test points made from the Task 1/2 points to try the game
  before the cabinet was printed, and the sweeps changed to small steps (no
  `Till` / `P*`, error 4066).
- **v1.5 - v1.7 (Dec 5):** cabinet printed and screwed to the table. Cabinet
  coordinate system from the two marks, only 3 points, buzzer on output 12,
  height correction between the marks.
- **v1.8 - v1.11:** safe start (straight up first), higher home position,
  claw goes 1 mm lower to grab, medium sweep speed, slow up/down moves, no
  limit of sweeps, red button works during the sweeps, new input numbers.
- **v1.12 - v1.13:** safety zone next to the guard of the prize hole and
  `SpeedPct` speed factor (50 %).
- **v1.14 - v1.16:** slower move to the start corner and back to the hole,
  latching buttons only act when switched ON.
- **v1.17 - v1.21:** vacuum switch on input 16 (real win / miss), capsules as
  prizes (`PrizeAbove`), higher carry height, smaller guard zone and no hole
  zone with capsules, second sensor check above the hole.
- **v1.22 (Dec 13):** first HMI mode with arrows (memory bits). It didn't
  work: the controller answers OK but ignores the memory writes (see the HMI
  README).
- **v1.23 - v1.24 (Dec 21):** HMI buttons through outputs (also refused while a
  program runs), then **every HMI button starts its own short program**
  (`main1` ... `main7`), with the state of the game kept in `Global Preserve`
  variables.
- **v1.25:** OUT2 of the pressure switch (input 17) as a second level.
- **v1.26:** continuous sweeps like a real claw machine: PLAY sweeps
  left/right until STOP, then front/back until the second STOP. New buttons
  EASY/HARD (sweep speed), DEMO (the robot plays alone, the score doesn't
  change) and RESET SCORE. DROP reads where the claw stopped (`HereCab`).
- **v1.27 - v1.28:** countdown on the HMI during the sweeps (EASY 30 s, HARD
  20 s); when the time is up the claw goes down where it is. Sweeps in CP steps
  (`HmiSweepStep`), stronger grab (`GrabPress` 6).
- **v1.29 - v1.30:** relative vacuum check (see the table above).
- **v1.31:** WIN / MISS with the IR sensor on input 18.

## Plan

- [x] Find the inputs/outputs of the I/O box buttons and buzzer
- [x] First version of the program and the cabinet version
- [x] Design the cabinet and the prize capsules (CAD) and print them
- [x] Teach the points and test with vacuum on the real robot
- [x] Play with the I/O box only (Remote I/O + Auto)
- [x] Vacuum pressure switch to know if it caught the prize (replaced by the IR sensor on Dec 21)
- [x] Printed capsules as prizes
- [x] Wiring diagram (PDF) and CAD files in the repo (Dec 13)
- [x] HMI screen to play the claw machine (Dec 21)
- [x] Real WIN / MISS with an IR sensor at the prize exit (Dec 21)
- [x] Music on the notebook (EASY / HARD music, win and lose sounds)
