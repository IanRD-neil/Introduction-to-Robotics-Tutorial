# Robot 2 - Cell wiring

As-built wiring of our cell (Robot 2): vacuum pickup, pressure switch, the new
infrared sensor, the I/O box (operator controls), the HMI and the network.
This is the third version of the diagram (v3, Dec 21). Compared to the first
one (redrawn from the lab sheet "Robot 2,3,4"), we only drew what is really
connected and used now, and we added the **infrared proximity sensor
E18-D80NK** on Input 18. The pin-by-pin detail of the Task 3 wiring with photos
of the panel is still in the
[Task 3 wiring](../../task3-custom-project/wiring/README.md).

**Diagram:** [`robot2-cell-wiring.pdf`](robot2-cell-wiring.pdf) (3 pages,
also as PNG below)

## Fig. 1 - Wiring of the vacuum pickup, IR sensor and operator controls

![Fig. 1](robot2-cell-wiring-fig1.png)

- **PS1** Mean Well LRS-100-24 (24 V DC, 4.5 A) feeds the +24 V / 0 V bus:
  HMI, pressure switch, solenoid valve, I/O box and the 24 V to 5 V converter.
- **X1** green terminal board WHDF50 (the numbers on the board are the pins of
  the RC180 connector, not the I/O numbers):

| Pin | RC180 signal | In the program | Device |
|---|---|---|---|
| 34 | Input common 16-23 | +24 V | |
| 33 | Output common 8-15 | 0 V | |
| 35 | Input 16 | `VacIn` | pressure switch OUT1 (black) |
| 36 | Input 17 | `VacIn2` (only read) | pressure switch OUT2 (white) |
| 37 | Input 18 | `PrizeIn` | IR sensor OUT (black) |
| 29 | Output 8 | `VacOut` | vacuum solenoid valve (black) |
| 1 | Input common 0-7 | 0 V | I/O box button common (blue) |
| 2 | Input 0 | `BtnStop` | red, end game (latching) |
| 3 | Input 1 | `BtnReset` | orange, reset score (latching) |
| 4 | Input 2 | `BtnStart` | green, start game (latching) |
| 5 | Input 3 | `BtnX` | blue, stop X motion (momentary) |
| 6 | Input 4 | `BtnY` | white, stop Y motion (momentary) |
| 44 | Output 12 | `BuzzerOut` | buzzer (yellow) |

## Fig. 2 - Control, communication and pneumatics

![Fig. 2](robot2-cell-wiring-fig2.png)

- **Network:** router 192.168.50.1, HMI 192.168.50.2, RC180 controller
  192.168.50.3. The HMI talks to the controller with Remote Ethernet
  (TCP 5000). The PC with Epson RC+ is connected by USB.
- **Controller:** standard I/O port (24 inputs, 16 outputs) to the WHDF50
  board with the D-sub 50 cable WHDF50/1.0, emergency stop, and the M/C
  cable to the robot (Epson C3-A600S).
- **Pneumatics:** air supply > solenoid valve Y1 > vacuum generator and flow
  control with bypass > vacuum filter > nozzle on the wrist. The pressure
  switch B1 reads the vacuum on the nozzle line.

## Fig. 3 - IR sensor E18-D80NK and HW-316 converter

![Fig. 3](robot2-cell-wiring-fig3.png)

The cell works with 24 V, but the E18-D80NK is a 5 V sensor and can't take
24 V. So we had to put a HW-316 step-down converter (24 V to 5 V) that only
feeds the sensor. The signal wire (black, NPN output) goes directly
to pin 37 (Input 18), with the common of inputs 16-23 at +24 V (pin 34).

| From | To | Wire | Function |
|---|---|---|---|
| PS1 +V | PS2 IN+ | brown | 24 V supply |
| PS1 -V | PS2 IN- | blue | supply return |
| PS2 OUT+ | B2 VCC | brown | 5 V supply |
| PS2 OUT- | B2 GND | blue | sensor return |
| B2 OUT | X1 pin 37 (Input 18) | black | presence detection |

**Note:** the converter solves the supply of the sensor. The output wire still
goes directly to an input whose common is at +24 V, and we didn't check in the
datasheet how much voltage that output can take, so it is drawn as installed.

<p align="center">
  <img src="../../media/task3-ir-sensor.jpg" width="360"><br>
  <sub>The infrared sensor E18-D80NK in front of the PRIZE tray, pointing at the exit</sub>
</p>

## Remote control reminder

**Remote I/O** (buttons) and **Remote Ethernet** (HMI) are both set in
Setup > Controller > Control Device, so only one can be active at a time. To
teach points with RC+ it has to be on **PC** (and we leave it on PC when we
finish, because the controller is shared).
