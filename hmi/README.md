# HMI: running the three tasks from a touch screen

For the final exam the professor wants us to control the robot from an HMI, not
from the PC. So we made one touch screen where you choose the task (1, 2 or 3)
and start, pause, continue or stop it, with lamps that show the state of the
robot. My classmate Gonzalo did most of the screen in EasyBuilder, and I worked
on the robot side (the RC+ project with the three tasks and the controller
settings). We tested it together.

**Status (Dec 13, 2026):** working. From the HMI we can log in, select Task 1, 2
or 3 and start them, and PAUSE / CONTINUE / STOP / RESET all work. We still have
to check the precision of each task when it runs from the HMI.

## Video: Task 2 started from the HMI (13/12)

<table>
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
| HMI | 192.168.50.2 |
| RC180 controller | 192.168.50.3 |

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

The driver of the HMI starts a program by its number: START = N runs the
function `mainN`. Because of that we joined the three tasks in one project:

| Function | What it does | Point file it loads |
|---|---|---|
| `main` | Only prints a help message | - |
| `main1` | Task 1, pick and place (course code) + the way back from the tray to the infeed | `Task1.pts` |
| `main2` | Task 2, stacking (v5.2, same as [`task2-stacking`](../task2-stacking/)) | `Points.pts` |
| `main3` | Task 3, claw machine (same game as [`task3-custom-project`](../task3-custom-project/), plus the HMI mode below) | `Task3.pts` |
| `main4` | Task 3 I/O test (does not move the robot, useful to test START/STOP from the HMI) | - |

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

| Object | Type | What it does |
|---|---|---|
| LOGIN | Set Bit | Logs in to the controller (needed after every restart of the controller) |
| TASK 1 / TASK 2 / TASK 3 | Set Word | Selects the task number (the selected one lights up) |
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

## 5. Task 3 from the HMI (claw machine with arrows) - in progress

We want to play the claw machine also from the touch screen, like a real one
with a joystick. The robot code for this is already in `main3`; the screen
(window 11 "CLAW") is still being made and **it is not tested yet**.

The HMI writes memory bits of the robot and the robot answers in memory words:

| HMI > robot (`MEMIO_BIT`, Set ON) | Robot > HMI (`MEMIO_WORD`, read only) |
|---|---|
| 0 PLAY | 2 games played |
| 1 left | 3 prizes won |
| 2 right | 4 state (0-6, shown with a Word Lamp) |
| 3 front | 5 seconds left |
| 4 back | |
| 5 DROP | |
| 6 END | |
| 7 RESET SCORE | |

- Each touch of an arrow moves the claw **10 mm** (not continuous), because
  the network has about 0.1-0.3 s of delay and a continuous move would stop
  too late.
- Each game has a **20 s** limit; after that the claw goes down by itself.
- The robot turns off each bit after using it.
- The same safety limits of the game are used (it never hits the guard and
  never goes down over the prize hole), and the vacuum switch still decides
  WIN or MISS.
- The game with the buttons of the I/O box still works the same, and the red
  button still stops it.

## 6. Checklist before using the HMI

1. Air of the lab open (for the vacuum).
2. RC+ closed, controller on, **LOGIN** on the HMI.
3. READY and AUTO on, ERROR off.
4. Before the first run of the day check the Tool and locals of our group
   (other groups use the same controller).
5. First run at low power, with a hand on the emergency stop.
6. When we leave the lab, Control Device goes back to **PC**.

## Next

- Check the precision of the three tasks running from the HMI.
- Finish and test the CLAW window of Task 3.
- Upload the RC+ project `Final_HMI` and the EasyBuilder project.
