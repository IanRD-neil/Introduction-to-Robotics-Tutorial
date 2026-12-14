# Robot 2 - Cell wiring

The lab gives us a printed sheet called **"Robot 2,3,4"** with the wiring of
the cell (I/O terminal, 24 V supply, solenoid valves, sensors and vacuum). We
redrew it in the same style, but with what we actually found on **our** cell
(Robot 2) when we did Task 3, and with the things we added. This one is for
the whole cell (all three tasks and the HMI). The pin-by-pin detail with the
real wire colours is still in the
[Task 3 wiring diagram](../../task3-custom-project/wiring/README.md).

**Diagram:** [`robot2-cell-wiring.pdf`](robot2-cell-wiring.pdf)
(also as [PNG](robot2-cell-wiring.png) and [SVG](robot2-cell-wiring.svg))

![Robot 2 cell wiring](robot2-cell-wiring.png)

## What is in the diagram

- **Left:** the RC180 standard I/O (50 pins, NPN) as it arrives at the green
  terminal board WHDF50. Only the pins that have something connected are drawn.
- **I/O box (button box):** the 5 buttons on Input 0-4, plus the buzzer on
  Output 12. On the lab sheet this box is called "Teach Pendant".
- **24 V supply** (Mean Well LRS-100-24): red = +24 V, blue = 0 V. The first
  -V/+V pair powers the I/O box (we connected it), the second one is the 24 V
  bus of the cell.
- **Right:** the 4 solenoid valves of the panel, drawn with the same symbols
  as the lab sheet (5/2 valve, adjustable flow control with bypass):
  #1 vacuum (Output 8), #2 cylinder X (Output 9), #3 cylinder Y (Output 10)
  and #4 gripper (Output 11), and the sensors of the cylinders and gripper
  (Input 8-13).
- **Vacuum switch** Chelic PSV-40-02-PT on the nozzle line (the lab sheet calls
  it "Pressure Gauge"): OUT1 to Input 16, OUT2 to Input 17.
- **Bottom:** Ethernet network (router 192.168.50.1, HMI .2, controller .3),
  USB to the laptop and the emergency stop.
- **Right panel:** which task uses each I/O, the Remote Control settings, and
  the differences we found with the lab sheet.

## Differences with the lab sheet

| | Lab sheet "Robot 2,3,4" | What we found on Robot 2 |
|---|---|---|
| Button box inputs | In 1, 2, 4, 6 (pins 3, 4, 6, 8) | In 0-4 (pins 2-6), found with the I/O test `main1` (Dec 5) |
| Box outputs | lamps on Out 1-3 (pins 11-13) | we don't use Out 1-3; the buzzer is on Out 12 (pin 44), added by us |
| "Pressure Gauge" | on Input 16 / 17 | it's the vacuum switch PSV-40-02-PT, OUT1 = In 16 is used by Task 3 |
| Out 11 (pin 43), sensor order on In 8-13 | gripper valve, X / Y / gripper sensors | copied from the sheet, **not tested** (dashed in the diagram) |
| Supply | AC 110 V | the LRS-100-24 accepts 100-240 V AC |

The pinout of the sheet (pin numbers of In 8-13, Out 8-11, In 16-17 and the
commons) is the same as the table of the RC180 manual that we used for Task 3,
so nothing in our Task 3 wiring had to change.

## Who uses what

| I/O | Device | Used by |
|---|---|---|
| Out 8 | vacuum nozzle | Task 1, 2, 3 |
| In 3 | blue button: Remote Start | Task 2, 3 |
| In 0 | red button: Remote Stop / stop the game | Task 2 / Task 3 |
| In 1, 2, 4 | orange (reset score), green (start game), white (stop Y) | Task 3 |
| In 16 | vacuum switch OUT1 (prize held) | Task 3 |
| Out 12 | buzzer | Task 3 |
| Ethernet | HMI (TASK 1 / 2 / 3, START, STOP...) | all |
| In 8-13, Out 9-11 | cylinders and gripper of the lab | not used |

Remember that **Remote I/O** (buttons) and **Remote Ethernet** (HMI) are both
set in Setup > Controller > Control Device, so only one can be active at a
time. To teach points with RC+ it has to be on **PC** (and we leave it on PC
when we finish, because the controller is shared).
