# HMI: running the three tasks from a touch screen

For the final exam the professor wants us to control the robot from an HMI, not
from the PC. So we made one touch screen where you choose the task (1, 2 or 3)
and start, pause, continue or stop it, with lamps that show the state of the
robot. My classmate Gonzalo did most of the screen in EasyBuilder, and I worked
on the robot side (the RC+ project with the three tasks and the controller
settings). We tested it together.

**Status (Dec 13, 2026):** working. From the HMI we can log in, select Task 1, 2
or 3 and start them, and PAUSE / CONTINUE / STOP / RESET all work.

**Status (Dec 21, 2026):** Task 1 and Task 2 were already evaluated, so the
HMI project is now mostly the **claw machine of Task 3**: a "CLAW" screen with
MACHINE ON, PLAY, STOP, DROP, EASY / HARD, DEMO, RESET SCORE, a countdown and
the score, plus music on the notebook. Tested on the robot and working. How we
got there (it was not easy) is in [section 5](#5-task-3-from-the-hmi-the-claw-machine-screen).

## Video: Task 2 started from the HMI (13/12)

<table align="center">
  <tr>
    <td align="center"><img src="../media/hmi-main-screen.jpg" width="260"></td>
    <td align="center"><img src="../media/hmi-task2-run.gif" width="300"></td>
  </tr>
  <tr>
    <td align="center"><sub>Main page of the HMI (Robot 2)</sub></td>
    <td align="center"><sub>Task 2 running from the HMI (GIF sped up 4x)</sub></td>
  </tr>
</table>

Full video (1 min, normal speed): [`media/hmi-task2-run.mp4`](../media/hmi-task2-run.mp4).
This was one of the first tests after the HMI worked, so it's not the final
run. In the video we select the task and press START on the touch screen, and
the robot builds the tower without using RC+ at all.

## Hardware and software

| Item | What we used |
|---|---|
| HMI | Weintek MT8072iP (7", 800 x 480), 1 Ethernet port |
| HMI software | EasyBuilder Pro V6.10 |
| Robot controller | Epson RC180 (Robot 2 of the lab) |
| Robot software | Epson RC+ 5.4.7 |
| Communication | Ethernet, Weintek built-in driver **"Epson Robot Controller"** (it uses the Remote Ethernet commands of the controller, port 5000, CRLF terminator) |

Lab network (all on the same router):

| Device | IP |
|---|---|
| Router | 192.168.50.1 |
| HMI | 192.168.50.2 (on Dec 21 we found it at **192.168.50.10**, another group changed it) |
| RC180 controller | 192.168.50.3 |

If the download from EasyBuilder doesn't find the HMI, use **Download > HMI
Name > Search**: it finds it by name (ours is `HMI-4f25`) even if the IP
changed.

## 1. Controller settings (RC+ > Setup > Controller)

- **Configuration > Control Device = Remote Ethernet.** With this, the
  controller takes the start/stop commands from the network, not from RC+.
  You can't run programs from RC+ like this, so to teach points or test code
  we switch it back to **PC**.
- **Remote Control > Ethernet:** port 5000, terminator CRLF, "Use only for
  monitoring" unchecked. It has a login password (we don't write it here).
- **TCP/IP > Port 201:** it was on 5000 and crashed with Remote Ethernet, so we
  moved it to **2001**.

The controller only accepts **one Remote Ethernet connection at a time**. If a
connection stays open (for example a test from the PC), the HMI can't connect
until the controller is restarted.

## 2. One RC+ project with the three tasks (`Final_HMI`)

(This is the Dec 13 version, the one we used for Task 1 and Task 2. On Dec 21
the functions changed for the claw machine, see section 5.)

The driver of the HMI starts a program by its number: START = N runs the
function `mainN`. Because of that we joined the three tasks in one project:

| Function | What it does | Point file it loads |
|---|---|---|
| `main` | Only prints a help message | - |
| `main1` | Task 1, pick and place (course code) + the way back from the tray to the infeed | `Task1.pts` |
| `main2` | Task 2, stacking (v5.2, same as [`task2-stacking`](../task2-stacking/)) | `Points.pts` |
| `main3` | Task 3, claw machine (same game as [`task3-custom-project`](../task3-custom-project/), plus the HMI mode below) | `Task3.pts` |
| `main4` | Task 3 I/O test (does not move the robot, useful to test START/STOP from the HMI) | - |

### Files of the project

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

What we had to change to put them together:
- Each `mainN` starts with `LoadPoints` of its own point file, so the points
  of one task never mix with the others (Task 1 and Task 2 have points with
  the same name but different values).
- The vacuum functions of Task 3 were renamed (`ClawVacOn` / `ClawVacOff`)
  because Task 2 already had functions with that name, and the shared
  variables are declared only once.
- In **Project > Edit** the three point files have to be added to the project,
  and then **Project > Rebuild**.

## 3. The screen

Main page:

<p align="center">
  <img src="../media/hmi-main-screen-final.png" width="560"><br>
  <sub>Final main page in EasyBuilder Pro (<code>HMI_EPSON_v4</code>, Dec 22). The red text is the address of each object, it is not shown on the real HMI.</sub>
</p>

| Object | Type | What it does |
|---|---|---|
| LOGIN | Set Bit | Logs in to the controller (needed after every restart of the controller) |
| TASK 1 / TASK 2 / TASK 3 | Set Word | Selects the task number (the selected one lights up). Later TASK 3 was replaced by the CLAW button, see [section 5](#the-screen-window-11-claw) |
| CLEAR | Set Word | Clears the selection (0) |
| START | Button + macro | Sends the selected number to START, only if the robot is ready and not running |
| STOP / PAUSE / CONTINUE / RESET | Set Bit | Same as the buttons of the RC+ Run Window |
| READY / RUNNING / ERROR / AUTO | Bit Lamp | State of the controller |

Normal use: **LOGIN** > check READY and AUTO > **TASK n** > **START**.

## 4. Problems we found (and how we solved them)

### "Device No Response" at the beginning

The first time, the HMI only showed "Device No Response". To find out if the
problem was the network or the robot, I connected the notebook to the lab
network and sent the Remote Ethernet commands by hand with a small PowerShell
script (TCP client to 192.168.50.3:5000):

```powershell
$c = New-Object System.Net.Sockets.TcpClient
$c.Connect("192.168.50.3",5000)
$s = $c.GetStream(); $s.ReadTimeout = 3000
$w = New-Object System.IO.StreamWriter($s); $r = New-Object System.IO.StreamReader($s)
try {
  $w.Write("`$Login,PASSWORD`r`n"); $w.Flush(); "Login -> " + $r.ReadLine()
  $w.Write("`$GetStatus`r`n"); $w.Flush(); "GetStatus -> " + $r.ReadLine()
} catch { "No answer (timeout)" } finally { $c.Close() }
```

The controller answered `!Login,13`, which in the RC+ 5 manual means wrong
login password. So the network was fine and the only problem was the password
of Remote Ethernet. With the right password it answers `#Login,0`, and then we
put the same password in EasyBuilder (device settings > Remote Password
Setting).

### The lamps showed the wrong state (driver shifted by one)

After the login worked, the lamps didn't make sense: READY was off with the
robot ready, and START was refused. With the same script I read the status:

```
$GetStatus  ->  #GetStatus,0100000001,0000   (robot waiting)
$GetStatus  ->  #GetStatus,0100000010,0000   (program running)
$GetStatus  ->  #GetStatus,0100001001,1502   (with an error)
```

RC+ 5 sends **10 flags**: Teach, Auto, Warning, SError, Safeguard, EStop,
Error, Paused, Running, Ready (and then the error code). But the Weintek driver
expects **11 flags** (RC+ 7 has an extra "Test" flag at the beginning), so it
reads every flag one place shifted. The fix was to point each lamp to the
"wrong" address:

| What we want to see | Address we had to use in EasyBuilder |
|---|---|
| Ready | `STATUS_RUNNING` |
| Running | `STATUS_PAUSE` |
| Error | `STATUS_ESTOP` |
| Auto | `STATUS_TEACH` |
| (Paused, if needed) | `STATUS_ERROR` |
| (EStop, if needed) | `STATUS_SAFEGUARD` |

The START macro uses the same shifted addresses to check that the robot is
ready and not running. After this change, the lamps and START worked.

### Error 1502 (START does nothing)

Error 1502 is "Communication disconnection between RC+ and Controller". It
happens if RC+ was connected (even only to watch) and loses the connection.
While the error is active the robot refuses START, and RESET from the HMI does
not clear it. What works:

1. Close RC+.
2. Turn the controller off and on again.
3. Press LOGIN on the HMI.

So our rule is: **while we use the HMI, RC+ stays closed.** If we need RC+,
we do Connection > Offline first and then close it.

## 5. Task 3 from the HMI: the claw machine screen

The idea was to play the claw machine from the touch screen, like a real one.
It took us the whole day of Dec 21, because the way we planned it on Dec 13
did not work on our controller.

### What didn't work (and why)

1. **Memory bits (v1.22, Dec 13).** The plan was that the HMI turns on memory
   bits (`MEMIO_BIT`) and the robot program reads them. With the same
   PowerShell script of section 4 we found that our RC180 (RC+ 5.4.7) answers
   OK to `$SetMemIO`, `$SetMemIOByte`, `$SetMemIOWord` and `$SetVariable`,
   **but nothing changes** (reading them back gives 0). Reading memory
   (`$GetMemIOWord`) works fine.
2. **Outputs (v1.23).** `$SetIO` does work (`$SetIO,8,1` turned the vacuum
   on), so we tried to use free outputs as buttons. But **while a program is
   running**, the controller answers `!SetIO,20` (not ready) to any write. It
   only accepts START / STOP / PAUSE / CONTINUE / RESET. That's why MACHINE ON
   and STOP worked and the arrows didn't. (For this test we had set the Remote
   Control outputs 2-7 to Not used; we put them back afterwards.)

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

Robot to HMI (`MEMIO_WORD`, the robot writes them, the HMI only reads):

| Word | Meaning |
|---|---|
| 2 | games played |
| 3 | prizes won |
| 4 | state for the message on the screen: 0 Press PLAY, 1 playing, 2 box game, 3 claw going down, 4 WIN, 5 MISS, 6 Machine OFF |
| 5 | time left [s] |
| 6 | phase of the sweep: 1 left/right, 2 front/back, 0 none (used by the STOP macros) |
| 7 | level: 0 EASY, 1 HARD (MODE lamp) |

Game rules:
- **EASY:** slower sweep, 30 s. **HARD:** faster sweep, 20 s. (`SweepS` 110 /
  180 with `SpeedPct` 50, about 55 / 90 mm/s.)
- The time counts down on the screen during the sweeps (the sweeps go in
  small CP steps, `HmiSweepStep` = 32 mm, and the time is checked at every step). If
  it reaches 0, the claw goes down where it is (`ClawTimeUp`).
- WIN / MISS is decided by the IR sensor of the prize exit (input 18), see the
  [Task 3 README](../task3-custom-project/README.md#win--miss-with-the-infrared-sensor-v131).

### The screen (window 11 "CLAW")

<p align="center">
  <img src="../media/hmi-claw-screen.png" width="620"><br>
  <sub>Final CLAW screen in EasyBuilder Pro (<code>HMI_EPSON_v4</code>, Dec 22). The red text is the address of each object, it is not shown on the real HMI.</sub>
</p>

We open it from the main page with the purple **CLAW** button, which took the
place of TASK 3 (see the picture in [section 3](#3-the-screen)), and `<< MAIN`
goes back. Careful: TASK 1 and TASK 2 are still on the main page, but with the
final program `main1` and `main2` are PLAY and DROP, so START there doesn't run
the old tasks any more.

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
addresses of section 4). The message ("Stop the claw!", "YOU WIN!", ...) is a
Word Lamp on `MEMIO_WORD 4`, and GAMES / WINS / TIME are Numeric displays on
words 2, 3 and 5.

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

## 6. Music on the notebook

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

## 7. Checklist before using the HMI

1. Air of the lab open (for the vacuum).
2. RC+: **Rebuild**, Control Device = **Remote Ethernet**, then Connection >
   **Offline** and close RC+ (if RC+ stays connected we get error 1502).
3. Controller on, **LOGIN** on the HMI. READY and AUTO on, ERROR off. If
   nothing starts, **RESET** (it can be the EStop flag).
4. Before the first run of the day check the Tool and locals of our group
   (other groups use the same controller), and that the cabinet was not moved
   (MACHINE ON has to stop exactly over the prize hole; if not, teach P20-P22
   again **in `Task3.pts`**).
5. Notebook: double-click `Start_Music.bat`.
6. First game at low power, with a hand on the emergency stop.
7. When we leave the lab: Control Device back to **PC**, Remote Control
   outputs as they were, and tell the TA.

## Known issue

- If the level is changed and PLAY is pressed in less than 1 s, the old music
  can play (the level reaches the notebook every 1 s).
