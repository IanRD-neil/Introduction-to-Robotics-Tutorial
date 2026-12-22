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
got there (it was not easy) is in [`task3-custom-project/hmi/`](../task3-custom-project/hmi/README.md).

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
the functions changed for the claw machine, see the
[HMI of Task 3](../task3-custom-project/hmi/README.md).)

The driver of the HMI starts a program by its number: START = N runs the
function `mainN`. Because of that we joined the three tasks in one project:

| Function | What it does | Point file it loads |
|---|---|---|
| `main` | Only prints a help message | - |
| `main1` | Task 1, pick and place (course code) + the way back from the tray to the infeed | `Task1.pts` |
| `main2` | Task 2, stacking (v5.2, same as [`task2-stacking`](../task2-stacking/)) | `Points.pts` |
| `main3` | Task 3, claw machine (same game as [`task3-custom-project`](../task3-custom-project/), plus a first HMI mode) | `Task3.pts` |
| `main4` | Task 3 I/O test (does not move the robot, useful to test START/STOP from the HMI) | - |

The final files of the project are with the claw machine, in
[`task3-custom-project/hmi/Final_HMI/`](../task3-custom-project/hmi/Final_HMI/).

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
| TASK 1 / TASK 2 / TASK 3 | Set Word | Selects the task number (the selected one lights up). Later TASK 3 was replaced by the CLAW button, see [section 5](#5-the-claw-machine-screen-task-3) |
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

## 5. The claw machine screen (Task 3)

The game of Task 3 has its own screen, macros, music and program. All of that
is in its own folder:
[`task3-custom-project/hmi/`](../task3-custom-project/hmi/README.md).

<p align="center">
  <a href="../task3-custom-project/hmi/README.md"><img src="../media/hmi-claw-screen.png" width="480"></a>
</p>

## 6. Checklist before using the HMI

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
