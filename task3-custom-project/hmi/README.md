# Task 3 - HMI of the claw machine

The final claw machine is played from the touch screen of the cell (Weintek
MT8072iP). This page is only about the **CLAW screen**: what every button does,
how it talks to the robot program, the macros and the music. How we connected
the HMI to the controller, the network and the first problems are in the
[general HMI README](../../hmi/README.md).

My classmate Gonzalo did most of the screen in EasyBuilder Pro and I worked on
the robot side. We tested it together.

## The screens

**CLAW screen (window 11):**

<p align="center">
  <img src="../../media/hmi-claw-screen.png" width="620"><br>
  <sub>Final CLAW screen in EasyBuilder Pro (<code>HMI_EPSON_v4</code>, Dec 22). The red text is the address of each object, it is not shown on the real HMI.</sub>
</p>

**Main page (window 10).** The purple **CLAW** button opens the screen above,
and `<< MAIN` goes back:

<p align="center">
  <img src="../../media/hmi-main-screen-final.png" width="520"><br>
  <sub>Final main page (Dec 22)</sub>
</p>

Careful: TASK 1 and TASK 2 are still on the main page, but with the final
program `main1` and `main2` are PLAY and DROP, so START there doesn't run the
old tasks any more.

To play: **LOGIN** > check READY and AUTO > **CLAW** > **MACHINE ON** > **PLAY**.
The rules of the game step by step are in the
[Task 3 README](../README.md#how-to-play-final-version-hmi).

## Files

| Folder | What is inside |
|---|---|
| [`Final_HMI/`](Final_HMI/) | **Final robot program** (`1.prg`, v1.31) and its three point files |
| [`macros/`](macros/) | EasyBuilder macros of the buttons |
| [`music/`](music/) | Script that plays the music on the notebook |

### The RC+ project (`Final_HMI`)

The final RC+ files are in [`Final_HMI/`](Final_HMI/), copied from the
notebook we use in the lab:

| File | What it is |
|---|---|
| [`1.prg`](Final_HMI/1.prg) | The whole program, final version (Dec 21-22, claw machine v1.31). Task 1, Task 2 and the I/O test are inside too |
| [`Task3.pts`](Final_HMI/Task3.pts) | Points of the claw machine (P20-P22, taught on Dec 21) |
| [`Points.pts`](Final_HMI/Points.pts) | Points of Task 2. It also has P20-P22 at the end, we saved them there by mistake on Dec 21 and Task 2 doesn't use them |
| [`Task1.pts`](Final_HMI/Task1.pts) | Points of Task 1 of Dec 12, from before the tray was rotated (Dec 14) |

To open it: make a new RC+ project, copy the four files into its folder, add
them in **Project > Edit** and do a **Rebuild**. The claw machine and Task 2 set
Tool 1 by code, but the old Task 1 uses the tool and the locals stored in the
controller.

## How it works

The idea was to play the claw machine from the touch screen, like a real one.
It took us the whole day of Dec 21, because the way we planned it on Dec 13
did not work on our controller.

### What works: every button starts its own short program (v1.24+)

Since START is the only thing the controller always accepts, each button of
the CLAW screen starts a different `mainN`. The state of the game (in game or
not, where the claw is, the time, the level, the score) is kept in
`Global Preserve` variables, so it survives from one program to the next.

| HMI button | What the HMI sends | Robot program | What it does |
|---|---|---|---|
| MACHINE ON | START 3 | `main3` | Goes home over the prize hole, score = 0 |
| PLAY | START 1 (macro `StartPlay`) | `main1` | Goes to the front-left corner and sweeps **left / right** until STOP |
| STOP ←→ | macro `StopSweepX` | STOP, then `main4` | Stops the claw and starts the **front / back** sweep at that X |
| STOP ↑↓ | macro `StopSweepY` | STOP | Stops the claw (the time freezes) |
| DROP | START 2 | `main2` | Reads where the claw stopped (`HereCab`), goes down, grabs, carries the prize to the hole, WIN / MISS |
| END | START 0 | `main` | Goes up, goes home, "Machine OFF" |
| RESET SCORE | START 5 | `main5` | GAMES and WINS = 0 |
| EASY / HARD | START 6 | `main6` | Changes the level (only between games) |
| DEMO | START 7 | `main7` | The robot plays one game alone (the score doesn't change) |

Task 1, Task 2 and the I/O test are still in the project, but as normal
functions (`Task1Main`, `Task2Main`, `IOTestMain`), so they can't be started
from the HMI any more. The game with the I/O box buttons is `ClawBoxGame`.

### What the robot sends to the HMI

`MEMIO_WORD` (the robot writes them, the HMI only reads):

| Word | Meaning |
|---|---|
| 2 | games played |
| 3 | prizes won |
| 4 | state for the message on the screen: 0 Press PLAY, 1 playing, 2 box game, 3 claw going down, 4 WIN, 5 MISS, 6 Machine OFF |
| 5 | time left [s] |
| 6 | phase of the sweep: 1 left/right, 2 front/back, 0 none (used by the STOP macros) |
| 7 | level: 0 EASY, 1 HARD (MODE lamp) |

### Rules of the game

- **EASY:** slower sweep, 30 s. **HARD:** faster sweep, 20 s. (`SweepS` 110 /
  180 with `SpeedPct` 50, about 55 / 90 mm/s.)
- The time counts down on the screen during the sweeps (the sweeps go in
  small CP steps, `HmiSweepStep` = 32 mm, and the time is checked at every step). If
  it reaches 0, the claw goes down where it is (`ClawTimeUp`).
- WIN / MISS is decided by the IR sensor of the prize exit (input 18), see the
  [Task 3 README](../README.md#win--miss-with-the-infrared-sensor-v131).

### Buttons and macros

Every button is a **Set Bit** (Local HMI `LB-10` ... `LB-17`, momentary) with
a macro that sends START with the right number. The macros are in
[`macros/`](macros/):

| Button | Bit | Macro |
|---|---|---|
| PLAY | LB-10 | `StartPlay` (START 1, and adds 1 to LW 202 for the music) |
| STOP ←→ | LB-11 | `StopSweepX` |
| EASY / HARD | LB-12 | copy of `StartClaw` with task 6 |
| STOP ↑↓ | LB-13 | `StopSweepY` |
| DEMO | LB-14 | copy of `StartClaw` with task 7 |
| DROP | LB-15 | `StartDrop` (task 2) |
| END | LB-16 | `StartEnd` (task 0) |
| RESET SCORE | LB-17 | copy of `StartClaw` with task 5 |

MACHINE ON uses `StartClaw` (task 3). All the "start" macros are the same
macro ([`StartClaw.txt`](macros/StartClaw.txt)), only `task = N` changes: it
sends START only if the robot is ready and not running (with the shifted
addresses explained in the
[general HMI README](../../hmi/README.md#the-lamps-showed-the-wrong-state-driver-shifted-by-one)). The message ("Stop the claw!", "YOU WIN!", ...) is a
Word Lamp on `MEMIO_WORD 4`, and GAMES / WINS / TIME are Numeric displays on
words 2, 3 and 5.

### What didn't work (and why)

1. **Memory bits (v1.22, Dec 13).** The plan was that the HMI turns on memory
   bits (`MEMIO_BIT`) and the robot program reads them. With the same
   PowerShell script of the [general HMI README](../../hmi/README.md#4-problems-we-found-and-how-we-solved-them) we found that our RC180 (RC+ 5.4.7) answers
   OK to `$SetMemIO`, `$SetMemIOByte`, `$SetMemIOWord` and `$SetVariable`,
   **but nothing changes** (reading them back gives 0). Reading memory
   (`$GetMemIOWord`) works fine.
2. **Outputs (v1.23).** `$SetIO` does work (`$SetIO,8,1` turned the vacuum
   on), so we tried to use free outputs as buttons. But **while a program is
   running**, the controller answers `!SetIO,20` (not ready) to any write. It
   only accepts START / STOP / PAUSE / CONTINUE / RESET. That's why MACHINE ON
   and STOP worked and the arrows didn't. (For this test we had set the Remote
   Control outputs 2-7 to Not used; we put them back afterwards.)

### More problems we had on Dec 21

- **Nothing happened when pressing MACHINE ON** (READY and AUTO on, RUNNING
  never on). `$GetStatus` gave `0100010001`: the 6th flag (EStop) was 1. The
  controller accepted the START (`#Start,0`) but couldn't move. It was solved
  with a **Reset** (`$Reset`, or RESET on the HMI). Our HMI has no E-STOP lamp,
  and because of the shifted driver the ERROR lamp doesn't show it. To see it
  on the screen, a Bit Lamp on `STATUS_SAFEGUARD` would show the real EStop.
- **The HMI froze after the first STOP ←→** (it happened after changing the
  level). The first `StopSweepX` had a loop that asked the robot "are you
  ready?" before sending START. Sometimes the question never got an answer,
  the macro never ended, and because the HMI runs **one macro at a time**,
  all the other buttons were blocked behind it. Only reconnecting RC+ (which
  cuts the HMI session) unfroze it. The new macro has no loop: STOP, wait
  0.7 s, START 4. We also changed the two Data Transfers from 0.5 s to 1 s so
  the HMI talks less to the robot.

## Music on the notebook

A real claw machine has music, so we added it on the notebook (the HMI and the
robot have no speakers we could use). The script
[`music/claw_music.ps1`](music/claw_music.ps1) reads the state of the game
from the HMI and plays the sounds.

How it is connected:
1. The HMI is also a **MODBUS server** (System Parameters > Device > New
   Server > MODBUS Server, Ethernet, **port 8000**, station 1).
2. Two **Data Transfer (Global)** objects copy, every 1 s, `MEMIO_WORD 4`
   (state) to `LW 200` and `MEMIO_WORD 7` (level) to `LW 201`.
3. The `StartPlay` macro adds 1 to `LW 202` every time it starts a game, so
   the music starts right when PLAY is pressed (the claw takes a few seconds
   to reach the corner).
4. The script reads LW 200-202 with Modbus TCP every 0.3 s.

| Situation | Sound |
|---|---|
| PLAY | `music_easy.mp3` or `music_hard.mp3` (loop) - the only way to start the music |
| WIN / MISS of a game started with PLAY | the music stops, `win.mp3` or `lose.mp3` once |
| DEMO, MACHINE ON, EASY/HARD | nothing |
| After win / lose | nothing until the next PLAY |
| END / MACHINE ON | stop the music |

To run it: put `claw_music.ps1`, [`Start_Music.bat`](music/Start_Music.bat)
and the 4 mp3 files (not in the repo) in the same folder, connect the notebook
to the robot network and double-click `Start_Music.bat`. It has to say
"Connected to the HMI 192.168.50.10:8000". The window has to stay open while
we play. `claw_music.ps1 -TestSound` only tests the sound, without the HMI.

## Known issue

- If the level is changed and PLAY is pressed in less than 1 s, the old music
  can play (the level reaches the notebook every 1 s).
