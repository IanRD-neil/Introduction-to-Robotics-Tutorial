# Task 3 - Robot Claw Machine

**Status (Dec 5, 2026): working on the real robot, fully automatic with the I/O box.**
The claw grabs the tokens with the vacuum, takes them to the prize hole and they
come out at the front of the cabinet. The game is played only with the buttons
of the I/O box, without touching the PC.

<table>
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
- [`Main.prg`](Main.prg) (v1.13). It has two programs:
  - `main`: the game.
  - `main1`: I/O test, prints every input that changes (we used it to find
    which input each button is connected to).
- [`Points.pts`](Points.pts): the points of the project (P20, P21 and P22 are
  the Task 3 ones, the others are from Task 1/2).

For the integration task we turned the robot cell into an arcade **claw
machine**. The robot is the claw and the vacuum nozzle grabs the prize. For now
the prizes are the course tokens and blocks (our printed capsules have a rough
top from the FDM printer and the vacuum doesn't seal on them yet).

## How to play

| Button | Type | What it does |
|---|---|---|
| Blue | push button | Turns the machine on (Remote Start). During the game: stops the **left/right** sweep |
| Green | latching | Starts a game |
| White | push button | Stops the **front/back** sweep |
| Orange | latching | Clears the score |
| Red | latching | Ends the program (the claw goes up and back home first) |

1. Press **blue** once: the robot goes straight up and waits above the prize hole.
2. Press **green**: 2 beeps, the claw goes to the front-left corner and starts
   moving left and right. Press **blue** to stop it.
3. Now it moves front and back. Press **white** to stop it over the prize.
4. It goes down with the vacuum on, picks the prize, goes back to the hole and
   releases it. The prize falls down the shaft, slides on the ramp inside the
   cabinet and comes out at the PRIZE tray. 3 beeps = win, 1 long beep = miss.
5. The claw keeps sweeping until you press the button (there is no time limit).

For the latching buttons the program doesn't look at "on" or "off", it looks
for a **change**, so it doesn't matter in which position they were left.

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

### Points (Tool 1, Local 0, nozzle pointing down: V = 0, W = 180)

| Point | Name in the code | Where |
|---|---|---|
| P20 | `RefA` | Front-left "+" mark, nozzle touching the top of a token |
| P21 | `RefB` | Back-right "+" mark, nozzle touching the top of a token |
| P22 | `HoleDrop` | Above the centre of the prize hole (only X and Y are used) |

The labels are empty in the point file, the names come from `#define` in the
program. Only 3 points to teach, everything else is calculated.

### Sweeps

At first we used `Move ... Till Sw(n) = On` and read the position with `P*`,
but `P*` gave error 4066. Now the claw moves in small steps (4 mm) with `CP`
and the program checks the button between steps, so it stops where you press
and we already know the position (no need to read it back).

### Safety

- **Safe start:** the first move is always straight up, then over to the hole
  at 100 mm above the prizes. (In an early test the first move was a `Go`
  straight to the hole and the claw hit the cabinet, that's why.)
- All the moves inside the cabinet are straight lines (`Move`), and all the
  up/down moves are slow (60 mm/s at 100 %), so there is time to press the
  emergency stop.
- `SpeedPct = 50`: speed factor of the whole program. It works like the Speed
  Factor of the Run Window, but also in Auto / Remote mode.
- **No-grab zones:** over the prize hole the claw doesn't go down. Next to the
  green guard of the hole it only goes down half way, because the elbow of the
  vacuum tube sticks out about 36 mm to the side and would hit the guard (the
  guard is 19 mm higher than a token).
- The red button also works during the sweeps.

## I/O

| Signal | I/O | Board pin |
|---|---|---|
| Red / orange / green / blue / white buttons | Input 0 / 1 / 2 / 3 / 4 | (already wired) |
| Vacuum | Output 8 | |
| Buzzer (yellow cable) | Output 12 | pin 44 |
| I/O box power: brown (+24 V), black (0 V) | free +V and -V terminals of the 24 V supply | |

Careful: the numbers printed on the green terminal board are the **pins of the
50-pin connector**, not the I/O numbers. We first put the buzzer on pin 7 and
it beeped all the time, because pin 7 is Input 5. Output 12 is pin 44.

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
- **v1.12:** no-grab / half-way zone next to the guard of the prize hole.
- **v1.13:** `SpeedPct` speed factor (50 %).

## Plan

- [x] Find the inputs/outputs of the I/O box buttons and buzzer
- [x] First version of the program and the cabinet version
- [x] Design the cabinet and the prize capsules (CAD) and print them
- [x] Teach the points and test with vacuum on the real robot
- [x] Play with the I/O box only (Remote I/O + Auto)
- [ ] Vacuum pressure switch input, so the program really knows if it caught
      the prize (now it always says "YOU WIN")
- [ ] Make the vacuum work on the printed capsules (smoother top)
- [ ] Automatic refill from the infeed + prize counter
- [ ] HMI screen (if the HMI works)
- [ ] Wiring diagram (PDF), video + final documentation
