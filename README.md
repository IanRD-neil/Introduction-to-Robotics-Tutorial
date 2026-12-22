# Introduction to Robotics (Tutorial) - Epson Robot Lab

This repository is where I document the hands-on robot lab of the course
**Introduction to Robotics (Tutorial)**, fall semester 2026 (115-1).

I'm a 6th-semester Electromechanical Engineering student from Universidad
Politécnica Taiwán-Paraguay, doing my exchange year in Taiwan. The lab is done
in groups with an Epson 6-axis robot, and for the final exam we have to present
three tasks:

| Task | What the robot does | Status | Folder |
|---|---|---|---|
| 1 | **Pick and place**: moves tokens and blocks from the infeed to the tray, passing through an alignment station. The base code was given by the course. Version of 14/12 with the tray rotated. | Done | [`task1-pick-and-place`](task1-pick-and-place/) |
| 2 | **Stacking**: builds one tower of 20 parts (10 blocks + 10 tokens, alternating) on the table. Final version: 45.5 s, automatic with the I/O box. | Done | [`task2-stacking`](task2-stacking/) |
| 3 | **Integration project: Robot Claw Machine**. Our classmates play an arcade claw machine where the robot is the claw. Final version (v1.31): played from the HMI touch screen, with an IR sensor for WIN / MISS, music, and a 3D-printed cabinet and capsules. | Done | [`task3-custom-project`](task3-custom-project/) |

## Demos

<table align="center">
  <tr>
    <td align="center"><b>Task 1 - Pick and place</b></td>
    <td align="center"><b>Task 2 - Stacking</b></td>
  </tr>
  <tr>
    <td align="center"><img src="media/task1-pick-and-place-run.gif" width="240"></td>
    <td align="center"><img src="media/task2-stacking-final-run.gif" width="240"></td>
  </tr>
  <tr>
    <td align="center"><b>Task 1 in the RC+ simulator (14/12)</b></td>
    <td align="center"><b>Task 2 in the RC+ simulator (v5.2)</b></td>
  </tr>
  <tr>
    <td align="center"><img src="media/task1-pick-and-place-simulation.gif" width="240"></td>
    <td align="center"><img src="media/task2-stacking-simulation.gif" width="240"></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><b>Task 2 from the HMI</b></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="media/hmi-task2-run.gif" width="240"></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><b>Task 3 - Claw machine, final presentation (YouTube, 8 min)</b></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><a href="https://youtu.be/DMJR1f3G8ls"><img src="https://i.ytimg.com/vi/DMJR1f3G8ls/maxresdefault.jpg" width="480" alt="Video of Task 3 on YouTube"></a><br><sub>Click the picture to <a href="https://youtu.be/DMJR1f3G8ls">watch the video</a></sub></td>
  </tr>
  <tr>
    <td align="center"><b>Task 3 - Claw machine (cabinet)</b></td>
    <td align="center"><b>Task 3 - Screen of the game (HMI)</b></td>
  </tr>
  <tr>
    <td align="center"><img src="media/task3-cabinet-front.jpg" width="240"></td>
    <td align="center"><img src="media/hmi-claw-screen.png" width="300"></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><b>Main page of the HMI</b></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="media/hmi-main-screen-final.png" width="300"></td>
  </tr>
</table>

<sub>All GIFs are sped up 4x. The full videos are in [`media/`](media/)
(`hmi-task2-run.mp4`, `task1-pick-and-place-simulation.mp4`,
`task2-stacking-simulation.mp4`), and the one of Task 3 is on
[YouTube](https://youtu.be/DMJR1f3G8ls). How we made the simulation is in
[`simulation/`](simulation/README.md).</sub>

## The robot cell

- **Robot:** Epson C3-A600S (6-axis), programmed in **Epson RC+** with the SPEL+ language.
- **End effector:** vacuum nozzle. The vacuum is switched with **output bit 8** (`On 8` / `Off 8`).
- **Sensors:** vacuum pressure switch (inputs 16 and 17) and, since Dec 21, an **infrared sensor E18-D80NK** in front of the prize tray of Task 3 (input 18, fed with 5 V by a converter), which decides WIN / MISS.
- **Fixtures on the table:** infeed (stacks of parts), alignment station, tray ("part rack") and the TCP setup tool.
- **Parts:** round tokens and rectangular blocks (20 x 24 mm), both 6 mm thick.

Before writing any code we had to calibrate the tool (TCP) and define a local
coordinate system for each fixture. That is explained in
[`docs/workcell-setup.md`](docs/workcell-setup.md), and both tasks depend on it.
The wiring of the whole cell (I/O, vacuum, sensors, 24 V, network) is in
[`docs/wiring/`](docs/wiring/README.md).

We also ran Task 1 and Task 2 in the **RC+ simulator**, in a virtual
controller with our tool, locals, points and a model of our end effector:
[`simulation/README.md`](simulation/README.md).

For the exam the three tasks are also run from a **touch screen (HMI)**:
Weintek MT8072iP connected to the controller by Ethernet. How we set it up and
the problems we found are in [`hmi/README.md`](hmi/README.md). Since Dec 21
the claw machine of Task 3 is played from the HMI too, with its own screen,
countdown, EASY / HARD levels, DEMO mode and music on the notebook:
[`task3-custom-project/hmi/`](task3-custom-project/hmi/README.md).

## Repository structure

```
.
├── README.md                     <- you are here
├── docs/
│   ├── workcell-setup.md         <- cell layout, TCP calibration, local coordinates
│   └── wiring/                   <- as-built wiring of the whole cell (Robot 2), v3 with the IR sensor
├── task1-pick-and-place/
│   ├── README.md                 <- how the Task 1 program works
│   ├── Main.prg                  <- SPEL+ program (version of 14/12, tray rotated)
│   └── Points.pts                <- first points (17/11); the points of 14/12 are in the README
├── task2-stacking/
│   ├── README.md                 <- how the stacking program works and how we tested it
│   ├── Main.prg                  <- SPEL+ program (final version v5.2, 13/12)
│   └── Points.pts                <- points of Task 2 (infeed, Retract_Safe, Stack_Base)
├── task3-custom-project/
│   ├── README.md                 <- how the claw machine works, I/O and remote control
│   ├── Main.prg                  <- SPEL+ program v1.21 (game with the I/O box + I/O test)
│   ├── Points.pts                <- points of v1.21 (13/12, P20-P22 for Task 3)
│   ├── hmi/                      <- HMI of the claw machine (screens, buttons)
│   │   ├── Final_HMI/            <- FINAL RC+ program of the exam (1.prg, v1.31) and its 3 point files
│   │   ├── macros/               <- EasyBuilder macros of the CLAW screen
│   │   └── music/                <- claw_music.ps1 + Start_Music.bat (music on the notebook)
│   ├── wiring/                   <- wiring of the claw machine (diagram v3), I/O pin table, photos of the panel
│   └── cad/                      <- 3D-printed cabinet and capsules (STL, STEP, CadQuery code)
├── simulation/
│   ├── README.md                 <- Task 1 and Task 2 in the RC+ simulator (virtual controller, layout, times)
│   └── cad/                      <- model of our vacuum end effector (STEP, VRML, CadQuery code)
├── hmi/
│   └── README.md                 <- Weintek HMI: connection, controller settings, main page, problems we solved
└── media/                        <- GIFs, photos and videos of the runs (HMI, simulation)
```

## How to run the programs

1. In Epson RC+, open (or copy) the project and replace the content of `Main.prg`
   with the file from the task folder.
2. Copy the `Points.pts` of the task folder into the project (Task 2 has its
   own points since 08/12, with `Stack_Base` for the tower since 13/12). For
   Task 1 the points of 14/12 (tray rotated) are only in the table of its
   README, so they have to be taught or typed in Robot Manager.
   The final claw machine (HMI version) is a project of its own:
   [`task3-custom-project/hmi/Final_HMI/`](task3-custom-project/hmi/Final_HMI/), see the
   [HMI of Task 3](task3-custom-project/hmi/README.md#the-rc-project-final_hmi).
3. Check that **Tool 1** and the **locals** are still the ones of our group
   (they are stored in the controller, and other groups use the same robot).
   Task 2 sets its Local 2 by code, so before Task 1 we put Local 2 back
   ([values](docs/workcell-setup.md#update-1412-rotated-tray-for-task-1)).
4. **Project > Build**, then **Run > Run Window > Start**, always at low speed
   first with a hand near the emergency stop.

## Progress log

| Date | What we did |
|---|---|
| Oct 2026 | Measured the cell, calibrated the TCP (Tool 1) and created the local coordinates. Started the Task 1 project in RC+. |
| Nov 17, 2026 | Task 1 (pick and place) working on the real robot, saved the final points and program. |
| Nov 21, 2026 | Task 2 (stacking): wrote the program, did the dry run without I/O and then the full run with the vacuum. The tower was built correctly. |
| Nov 22, 2026 | Added the videos (as GIFs) and photos of Task 1 and Task 2. |
| Nov 23, 2026 | Chose the Task 3 project: a robot claw machine. |
| Nov 24-30, 2026 | Task 3 program (first versions) and CAD of the cabinet and capsules. Fixed our Tool 1 / locals after another group changed them. |
| Dec 5, 2026 | Task 3: cabinet printed and screwed to the table, points taught, I/O box re-wired (buzzer on output 12) and the claw machine working with vacuum. Played it fully automatic with the I/O box (Remote I/O + Auto). |
| Dec 5, 2026 (night) | Task 3 finished: vacuum pressure switch set by hand and used to detect real wins, printed capsules as prizes, final test of everything in automatic mode. |
| Dec 8, 2026 | Task 2 changed for the exam: 10 + 10 parts, the tower starts with a block, new infeed and tray points. |
| Dec 13, 2026 | Task 2 final version: tower on the table (`Stack_Base`), measured part heights, release fix, smooth `Jump3` arch moves, automatic with the I/O box. From 65 s to 45.5 s for 20 parts; 8 of 10 test runs built the full tower. Task 3: cabinet moved a little, taught the two reference marks again and played it again. |
| Dec 13, 2026 (later) | Task 3 documentation: wiring diagram (PDF) with the pin table of the I/O board, photos of the panel, and all the CAD files (STL + STEP + code). |
| Dec 13, 2026 (night) | HMI working: one RC+ project (`Final_HMI`) with the three tasks, and from the Weintek screen we can log in, choose Task 1/2/3 and START / PAUSE / CONTINUE / STOP / RESET. Found that the Weintek driver reads the RC+ 5 status shifted by one flag and fixed the lamp addresses. Started the Task 3 "joystick" mode for the HMI. |
| Dec 14, 2026 | Task 1 with the tray in a new position and rotated: new Local 2 and Local 3, all points taught again and the moves of the program adjusted (pockets now along X). Ran Task 1 and Task 2 in the RC+ simulator with a virtual controller, our layout and a CAD model of the end effector. |
| Dec 21, 2026 | New version (v3) of the cell wiring diagram: as-built wiring of the vacuum, pressure switch, I/O box and HMI, plus the new infrared sensor E18-D80NK on Input 18 (with a HW-316 24 V to 5 V converter). |
| Dec 21, 2026 | Task 3 on the HMI: the controller ignores memory writes from the network, so every button of the CLAW screen starts its own short program. Continuous sweeps with two STOP buttons, countdown (EASY 30 s / HARD 20 s), DEMO, RESET SCORE and score on the screen. Music on the notebook (Modbus from the HMI). The vacuum with the printed capsules was not reliable, so WIN / MISS is now decided by an IR sensor at the prize exit (input 18). Cabinet moved, P20-P22 taught again. New cell wiring diagram (v3). |
| Dec 22, 2026 | Added the final files from the lab notebook: RC+ project `Final_HMI` (v1.31) with its three point files, and the real Task 3 points of Dec 13 and Dec 21. Final CLAW screen of the HMI, and the v3 wiring diagram also in the Task 3 folder. |
| Dec 22, 2026 (night) | Added the [video of the Task 3 presentation](https://youtu.be/DMJR1f3G8ls): we explain the claw machine and our classmates play it from the HMI. |
