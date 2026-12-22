# Task 3 - Wiring

Wiring of the I/O that the claw machine uses on Robot 2. Most of the cell was
already wired by the lab (terminal board, power supply, valves, sensors). For
Task 3 we added the **buzzer wire**, the **power of the I/O box** and the
**infrared sensor of the prize exit** (Dec 21), and we found which pin is
which I/O.

**Wiring diagram (v3, Dec 21):** [`robot2-cell-wiring.pdf`](../../docs/wiring/robot2-cell-wiring.pdf)

![Wiring of the vacuum pickup, IR sensor and operator controls](../../docs/wiring/robot2-cell-wiring-fig1.png)

The IR sensor with its 24 V to 5 V converter:

![IR sensor E18-D80NK and HW-316 converter](../../docs/wiring/robot2-cell-wiring-fig3.png)

The page with the network, the HMI and the pneumatics, and the explanation of
every figure, are in [`docs/wiring/`](../../docs/wiring/README.md).

## How the I/O gets to the controller

The RC180 controller has one 50-pin standard I/O connector (24 inputs, 16
outputs). A 1:1 cable (WHDF50/1.0) brings it to the green terminal board
**WHDF50** on the panel. **The numbers printed on the board are the pins of
the connector, not the I/O numbers.** We learned it the hard way: we put the
buzzer on terminal 7 thinking it was output 7, and it beeped all the time,
because pin 7 is Input 5. The table of the RC180 manual:

| Pins | Signal |
|---|---|
| 1 | Input common 0-7 |
| 2 - 9 | Input 0 - 7 |
| 10 - 15 | Output 0 - 5 |
| 17 | Output common 0-7 |
| 18 | Input common 8-15 |
| 19 - 26 | Input 8 - 15 |
| 27 - 31 | Output 6 - 10 |
| 33 | Output common 8-15 |
| 34 | Input common 16-23 |
| 35 - 42 | Input 16 - 23 |
| 43 - 47 | Output 11 - 15 |
| 16, 32, 48 - 50 | not used |

## What Task 3 uses

| Device | Wire | Board pin | I/O | In the program |
|---|---|---|---|---|
| I/O box common | blue | 1 | Input common 0-7 | |
| Red button (latching) | red | 2 | Input 0 | `BtnStop` |
| Orange button (latching) | orange | 3 | Input 1 | `BtnReset` |
| Green button (latching) | green | 4 | Input 2 | `BtnStart` |
| Blue button (push) | blue | 5 | Input 3 | `BtnX`, also Remote Start |
| White button (push) | white | 6 | Input 4 | `BtnY` |
| Buzzer (in the I/O box) | yellow | 44 | Output 12 | `BuzzerOut` |
| I/O box power | brown / black | - | free +V / -V terminals of the 24 V supply | |
| Vacuum switch OUT1 | black | 35 | Input 16 | `VacIn` |
| Vacuum switch OUT2 | white | 36 | Input 17 | `VacIn2` (only read since v1.31) |
| IR sensor E18-D80NK (prize exit) | black | 37 | Input 18 | `PrizeIn` |
| Vacuum solenoid valve | black | 29 | Output 8 | `VacOut` |

Funny detail: the colours of the button wires are the same as the buttons
(red wire = red button, etc.), except the blue one, there are two blue wires
(common and blue button).

The rest of the board is lab wiring that we didn't touch: inputs 8-13 (pins
19-24, light blue wires) are the sensors of the X / Y cylinders and the
gripper, outputs 9 and 10 (pins 30, 31) are the cylinder valves.

## Power supply

Mean Well **LRS-100-24**: 100-240 V AC in (white wires on L and N), 24 V DC /
4.5 A out. It has two -V and two +V terminals:
- first -V / +V: black (0 V) and brown (+24 V) of the I/O box (we connected these),
- second -V / +V: thick blue and brown wires to the 24 V bus of the cell
  (red-covered terminal strips), which feeds the valves, the sensors and the
  vacuum switch.

## Infrared sensor (E18-D80NK)

In front of the PRIZE tray, to see the capsule coming out (WIN / MISS). It's a
5 V sensor and can't take the 24 V of the cell, so a HW-316 converter (24 V to
5 V) feeds only this sensor.
Brown +5 V, blue 0 V, black NPN output to pin 37 (Input 18). How the program
uses it is in the [Task 3 README](../README.md#win--miss-with-the-infrared-sensor-v131).

<p align="center">
  <img src="../../media/task3-ir-sensor.jpg" width="360"><br>
  <sub>The infrared sensor E18-D80NK in front of the PRIZE tray, pointing at the exit</sub>
</p>

## Vacuum switch (Chelic PSV-40-02-PT)

Since the infrared sensor (v1.31) it doesn't decide WIN / MISS any more, the
program only prints its state.

On the vacuum line of the nozzle. Range 10.0 to -101.3 kPa, supply 12-24 V,
two NPN outputs: brown +, blue 0 V, black OUT1, white OUT2. We set it by hand
(kPa, OUT1 = 1nO, 192 ms, P_1 = -50.0 / P_2 = -47.0); the details and the
measured values are in the [Task 3 README](../README.md#did-you-really-win-vacuum-pressure-switch-until-v130).
In the photo below it shows 0.3 kPa because the vacuum is off.

## Photos

(From Dec 13, before we added the IR sensor on pin 37.)

<table align="center">
  <tr>
    <td align="center"><img src="../../media/task3-wiring-panel-overview.jpg" width="330"></td>
    <td align="center"><img src="../../media/task3-wiring-terminal-board-top.jpg" width="330"></td>
  </tr>
  <tr>
    <td align="center"><sub>The whole panel: router, vacuum switch and filter, terminal strips, 4 valves, terminal board WHDF50 and power supply</sub></td>
    <td align="center"><sub>Terminal board from above: buttons on pins 1-6, sensors on 18-24, valves on 29-31, vacuum switch on 34-36, buzzer (yellow) on 44</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../../media/task3-wiring-terminal-board.jpg" width="330"></td>
    <td align="center"><img src="../../media/task3-wiring-power-supply.jpg" width="330"></td>
  </tr>
  <tr>
    <td align="center"><sub>Terminal board from the front, pins 1-6 = I/O box buttons</sub></td>
    <td align="center"><sub>Power supply LRS-100-24: thin black / brown = I/O box, thick blue / brown = 24 V bus</sub></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="../../media/task3-wiring-pressure-switch.jpg" width="420"></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><sub>Vacuum switch Chelic PSV-40-02-PT and the vacuum filter of the nozzle line</sub></td>
  </tr>
</table>
