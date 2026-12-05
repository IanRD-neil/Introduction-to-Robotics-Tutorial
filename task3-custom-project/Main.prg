'==============================================================
' TASK 3 - ROBOT CLAW MACHINE   (Epson C3, vacuum nozzle)   v1.21
' Printed cabinet: the claw always goes back to the prize hole and
' releases there. The prize falls down the shaft, slides on the
' internal ramp and comes out on the platform at the front.
'
' How to play:
'   1. Switch START (green) ON. If START is not set, FORWARD (blue) starts.
'      (green, orange and red latch: they act only when switched ON,
'      switching them OFF does nothing)
'   2. The claw sweeps left/right  -> press FORWARD (blue) to stop it.
'   3. The claw sweeps front/back  -> press REVERSE (white) to stop it.
'   4. It goes down with the vacuum on. The pressure switch tells if it
'      caught a prize. Then the claw goes back to the prize hole and
'      releases. Caught -> the prize falls to the door (win sound).
'      Missed -> lose sound. The claw keeps sweeping until you press.
'   If the claw is stopped over the prize hole, it doesn't go down.
'   If it is stopped close to the green guard, it only goes down half way.
'   RESET (orange) clears the score, STOP (red) ends the program.
'
' Cabinet coordinate system (same idea as a Local from the lab class):
'   origin = centre of the play floor, +X = to the right (seen from the
'   front of the cabinet), +Y = to the back, Z = 0 at the top of a capsule.
'   It is calculated in the code from the 2 "+" marks of the play floor,
'   which are at (-82, -82) and (+82, +82) mm in the CAD model. So we
'   don't need a Local in the controller (other groups can change those).
'
' Points - teach them with TOOL 1 and LOCAL 0 (world), nozzle pointing
' straight down (V = 0, W = 180), all with the same orientation.
' Leave the point LABEL empty, the #define below already names them.
'   RefA      (P20) FRONT-LEFT "+" mark, nozzle touching the TOP of a capsule
'   RefB      (P21) BACK-RIGHT "+" mark, nozzle touching the TOP of a capsule
'   HoleDrop  (P22) above the centre of the prize hole (only X and Y are used)
'
' main  = the game
' main1 = I/O test, prints every input that changes (to find the buttons)
'
' v1.2: Tool 1 is set by code at the start (shared controller)
' v1.3: test points from the Task 1/2 points (removed in v1.6)
' v1.4: the sweeps move in small steps (StepMM) and check the button
'       between steps (no Till / P*, they gave error 4066)
' v1.5: linear moves inside the cabinet, no grab near the prize hole
' v1.6: cabinet coordinate system from the 2 reference marks, so the
'       sweeps always follow the cabinet (left/right and front/back) even
'       if the cabinet is turned on the table. Only 3 points to teach.
' v1.7: HoleDrop is P22, buzzer on output 12, and the down height follows
'       the small height difference between RefA and RefB (table not flat).
' v1.8: safe start: first straight UP from wherever the robot is, then over
'       to the hole up high (SafeH). Home is higher, sweeps a bit higher too.
' v1.9: goes down a bit more to grab (GrabPress, the nozzle has a spring)
'       and faster moves (Power High, faster sweeps).
' v1.10: medium sweep speed, and ALL up/down moves at DownS (slow enough
'        to react and press the emergency stop if something goes wrong).
' v1.11: no limit of sweeps, the claw keeps moving until the player
'        presses the button. STOP (red) also works during the sweeps.
' v1.12: safety zone next to the green guard of the prize hole: the vacuum
'        elbow (tube fitting) sticks out to the side and would hit the guard,
'        so there the claw only goes down half way (ZoneH) and grabs nothing.
' v1.13: SpeedPct = speed factor of the whole program (like the Speed
'        Factor of the Run Window, but it also works in Auto / Remote mode).
' v1.14: slower move to the start corner at the beginning of each game
'        (CornerS), the other speeds are the same.
' v1.15: CornerS = 100, and a bit slower going back to the hole (HoleS).
' v1.16: the latching buttons (green, orange, red) only act when they are
'        switched ON (OFF -> ON). Switching them OFF does nothing.
' v1.17: vacuum pressure switch (Chelic PSV-40, OUT1 = input 16) tells if
'        the claw really caught a prize. Sensor set in kPa, manual mode,
'        P_1 = -50.0 (ON) and P_2 = -47.0 (OFF). Free nozzle ~ -44 kPa,
'        holding a token/block ~ -51 to -54 kPa. Waits up to 2 s for it.
' v1.18: PrizeAbove = how much taller the prize is than a token (the points
'        were taught on a token). Capsules (20 mm) -> 14, tokens/blocks -> 0.
' v1.19: after going down it lifts higher (CarryH) and goes back to the
'        prize hole at that height.
' v1.20: with capsules the vacuum elbow stays above the green guard, so the
'        hole zone is OFF and the guard zone is only 12 mm (the suction cup
'        itself). With tokens (PrizeAbove < 12) the big 45 mm zone is used.
' v1.21: second check of the vacuum sensor above the prize hole, just
'        before releasing. This one decides WIN or MISS (if the prize fell
'        on the way it is a miss, if the vacuum was slow at the bottom but
'        it is holding the prize now, it is a win).
'==============================================================

' Point names used in the program
#define RefA P20
#define RefB P21
#define HoleDrop P22

' ---------- I/O numbers (fill in after running main1) ----------
Integer BtnStart     ' green  (latching)   -1 = not used
Integer BtnStop      ' red    (latching)   -1 = not used
Integer BtnReset     ' orange (latching)   -1 = not used
Integer BtnX         ' blue   (momentary)  stops the left/right sweep
Integer BtnY         ' white  (momentary)  stops the front/back sweep
Integer VacIn        ' vacuum pressure switch input, -1 = no sensor
Integer VacOkLevel   ' value of VacIn when a part is held (1 or 0)
Integer BuzzerOut    ' buzzer output, -1 = no buzzer
Integer VacOut       ' vacuum output

' ---------- Game settings ----------
Boolean UseVacuum    ' False = dry run (vacuum never turns on)
Integer SpeedPct     ' speed factor of the whole program [%] (100 = full speed)
Integer TravelS      ' normal linear speed [mm/s]
Integer CornerS      ' speed going to the start corner at the beginning of a game [mm/s]
Integer HoleS        ' speed going back to the prize hole with the prize [mm/s]
Integer SweepS       ' sweep speed [mm/s] (higher = harder)
Integer DownS        ' speed of every up/down move [mm/s] (slow, to have time to react)
Double StepMM        ' sweep step [mm], the button is checked every step
Double VacWait       ' max time to wait for the vacuum sensor [s]
Integer WeakClaw     ' % chance that the claw drops the prize (0 = fair)
Double TravelH       ' sweep height above the prize tops [mm]
Double SafeH         ' home height above the prize tops [mm] (start, end, between games)
Double CarryH        ' height when it goes back to the hole with the prize [mm]
Double GrabPress     ' how much lower than the taught height it goes to grab [mm]
Double PrizeAbove    ' prize height minus token height [mm] (capsule 20 - token 6 = 14)
Double MarkC         ' the "+" marks are at (-MarkC,-MarkC) and (+MarkC,+MarkC) [mm]
Double HoleR         ' no grab if the claw stops closer than this to the hole [mm]
Double FitR          ' safety distance to the green guard: vacuum elbow + margin [mm]
Double ZoneH         ' near the guard the claw only goes down to this height [mm]
Double GuardX, GuardY  ' green guard (L) of the prize hole, cabinet coordinates (CAD)

' ---------- Cabinet coordinate system (calculated) ----------
Double Xc0, Yc0      ' world X, Y of the centre of the play floor
Double CosT, SinT    ' rotation of the cabinet on the table
Double Hx, Hy        ' prize hole centre in cabinet coordinates
Double ZAB           ' height of RefB minus height of RefA [mm]

' ---------- Working variables ----------
Double Xs, Ys        ' where the claw stopped (cabinet coordinates)
Integer StopPrev
Boolean StopReq      ' True when STOP (red) was pressed during a game
Global Preserve Integer gGames     ' kept even after a power cut
Global Preserve Integer gWins

Function main

	' ---- I/O numbers ----
	BtnStart = 2         ' green   (I/O mapped again on 5 Dec 2026)
	BtnStop = 0          ' red
	BtnReset = 1         ' orange
	BtnX = 3             ' blue
	BtnY = 4             ' white
	VacIn = 16           ' Chelic PSV-40 OUT1 (black cable): ON = prize held
	VacOkLevel = 1
	BuzzerOut = 12       ' yellow cable, pin 44 of the I/O board (pin 7 is an INPUT!)
	VacOut = 8

	' ---- Game settings ----
	UseVacuum = True     ' True = vacuum on output 8. False = dry run
	SpeedPct = 50        ' the program always starts at 50 % speed
	TravelS = 400
	CornerS = 100        ' slower than TravelS, so the start of the game is calm
	HoleS = 300          ' a bit slower than TravelS when it carries the prize
	SweepS = 110         ' sweep speed: higher = harder game
	DownS = 60           ' up/down speed
	StepMM = 4
	VacWait = 2.0        ' the vacuum needs a bit of time to build up
	WeakClaw = 0
	TravelH = 50         ' sweeps: about 30 mm above the green guard
	SafeH = 100          ' home: well above the whole cabinet
	CarryH = 70          ' going back to the hole: 20 mm higher than the sweeps
	GrabPress = 1        ' 1 mm lower than the top of the prize
	PrizeAbove = 14      ' CAPSULES = 14 (20 mm tall). TOKENS / BLOCKS = 0
	MarkC = 82
	HoleR = 0            ' over the prize hole: 0 = OFF (it goes down and misses). 50 = no grab there
	' safety distance to the green guard (guard top = 19 mm above a token):
	If PrizeAbove >= 12 Then
		FitR = 12        ' capsules: elbow stays above the guard, only the cup could touch it
	Else
		FitR = 45        ' tokens: the elbow (~36 mm to the side) would hit the guard
	EndIf
	ZoneH = 25           ' guard top is 19 mm above the prizes -> stay above it
	GuardX = 42          ' CAD: guard wall on the left side of the hole (x = 42)
	GuardY = -39         ' CAD: guard wall on the back side of the hole (y = -39)

	' apply the speed factor to all the speeds
	TravelS = TravelS * SpeedPct / 100
	CornerS = CornerS * SpeedPct / 100
	HoleS = HoleS * SpeedPct / 100
	SweepS = SweepS * SpeedPct / 100
	DownS = DownS * SpeedPct / 100
	Print "Speed factor = ", SpeedPct, " %"

	If BtnX < 0 Or BtnY < 0 Then
		Print "ERROR: set BtnX and BtnY first (run main1 to find the inputs)"
		Exit Function
	EndIf

	If PDef(RefA) = False Or PDef(RefB) = False Or PDef(HoleDrop) = False Then
		Print "ERROR: teach P20, P21 and P22 first (RefA, RefB, HoleDrop)"
		Exit Function
	EndIf

	If SetupCabinet() = False Then
		Exit Function
	EndIf

	Motor On
	Power High           ' Power Low limits the speed a lot
	Speed Int(25 * SpeedPct / 100)   ' Go moves (only the first move to home)
	Accel 50, 50
	SpeedS TravelS
	AccelS 3000
	TLSet 1, XY(-0.762, -2.677, 74.499, 0, 0, 0)   ' our vacuum nozzle
	Tool 1
	Randomize

	VacOff()
	If BuzzerOut >= 0 Then
		Off BuzzerOut                  ' buzzer always starts quiet
	EndIf
	' safe start: first straight up, then over to the hole (up high)
	If CZ(Here) < CZ(RefA) + SafeH Then
		SpeedS DownS
		Move Here +Z(CZ(RefA) + SafeH - CZ(Here))
		SpeedS TravelS
	EndIf
	GoCab(Hx, Hy, SafeH, 0)            ' home = high above the prize hole
	If BtnStop >= 0 Then
		StopPrev = Sw(BtnStop)
	EndIf
	StopReq = False

	Do
		Print "Games = ", gGames, "   Wins = ", gWins
		Print "Press START to play"
		If WaitForStart() = False Then
			Exit Do
		EndIf
		PlayOneGame()
		If StopReq = True Then
			Exit Do
		EndIf
	Loop

	VacOff()
	SpeedS DownS
	GoCab(Hx, Hy, SafeH, 1)
	Print "Claw machine stopped"

Fend

'--------------------------------------------------------------
' Calculates the cabinet coordinate system from RefA and RefB.
' The marks are on a 45 deg diagonal of the cabinet, so the angle of the
' line RefA -> RefB minus 45 deg is the rotation of the cabinet.
' Returns False if the points don't make sense.
'--------------------------------------------------------------
Function SetupCabinet As Boolean
	Double dxw, dyw, dAB, ux, uy, wx, wy

	SetupCabinet = False
	dxw = CX(RefB) - CX(RefA)
	dyw = CY(RefB) - CY(RefA)
	dAB = Sqr(dxw * dxw + dyw * dyw)
	Print "Distance RefA-RefB = ", dAB, " mm (CAD: ", 2 * MarkC * Sqr(2), ")"
	If Abs(dAB - 2 * MarkC * Sqr(2)) > 8 Then
		Print "ERROR: check P20 and P21, they must be on the 2 + marks"
		Exit Function
	EndIf
	If Abs(CZ(RefB) - CZ(RefA)) > 3 Then
		Print "ERROR: P20 and P21 must have the same height (top of a capsule)"
		Exit Function
	EndIf

	' unit vector RefA -> RefB, which is the (1, 1) diagonal of the cabinet
	ux = dxw / dAB
	uy = dyw / dAB
	CosT = (ux + uy) / Sqr(2)
	SinT = (uy - ux) / Sqr(2)
	ZAB = CZ(RefB) - CZ(RefA)
	Xc0 = (CX(RefA) + CX(RefB)) / 2
	Yc0 = (CY(RefA) + CY(RefB)) / 2

	' prize hole centre in cabinet coordinates (CAD: about X +70, Y -69)
	wx = CX(HoleDrop) - Xc0
	wy = CY(HoleDrop) - Yc0
	Hx = wx * CosT + wy * SinT
	Hy = -wx * SinT + wy * CosT
	Print "Prize hole at X = ", Hx, "  Y = ", Hy, " (cabinet mm)"
	If Hx < 20 Or Hy > -20 Then
		Print "ERROR: the hole must be FRONT-RIGHT. Are P20 and P21 swapped?"
		Exit Function
	EndIf
	SetupCabinet = True
Fend

'--------------------------------------------------------------
' Moves the claw to (xc, yc) in cabinet coordinates, dz above the
' capsule tops. mvType 0 = Go, 1 = Move, 2 = Move CP (for the sweeps)
'--------------------------------------------------------------
Function GoCab(xc As Double, yc As Double, dz As Double, mvType As Integer)
	Double ox, oy, oz
	ox = Xc0 + xc * CosT - yc * SinT - CX(RefA)
	oy = Yc0 + xc * SinT + yc * CosT - CY(RefA)
	' the height changes a little from RefA to RefB (along the diagonal)
	oz = dz + ZAB * ((xc + yc) / (4 * MarkC) + 0.5)
	If mvType = 0 Then
		Go RefA +X(ox) +Y(oy) +Z(oz)
	ElseIf mvType = 1 Then
		Move RefA +X(ox) +Y(oy) +Z(oz)
	Else
		Move RefA +X(ox) +Y(oy) +Z(oz) CP
	EndIf
Fend

'--------------------------------------------------------------
' One game: two sweeps, go down, check, back to the hole, release
'--------------------------------------------------------------
Function PlayOneGame
	Boolean caught, held
	Double fx, fy, dxH, dyH

	gGames = gGames + 1
	Buzz(2, 0.1)

	' 1) left/right sweep along the front, at travel height
	SpeedS CornerS
	GoCab(-MarkC, -MarkC, SafeH, 1)    ' over to the start corner, up high (slower)
	SpeedS DownS
	GoCab(-MarkC, -MarkC, TravelH, 1)  ' then straight down to sweep height
	SpeedS SweepS
	Print "Stop the claw with FORWARD (blue)"
	fx = ClawSweep(BtnX, False)
	Xs = -MarkC + fx * 2 * MarkC
	If StopReq = True Then
		Print "STOP pressed"
		SpeedS DownS
		GoCab(Xs, -MarkC, SafeH, 1)
		SpeedS TravelS
		Exit Function
	EndIf

	' 2) front/back sweep
	Print "Now stop it with REVERSE (white)"
	Wait 0.3
	fy = ClawSweep(BtnY, True)
	Ys = -MarkC + fy * 2 * MarkC
	If StopReq = True Then
		Print "STOP pressed"
		SpeedS DownS
		GoCab(Xs, Ys, SafeH, 1)
		SpeedS TravelS
		Exit Function
	EndIf

	' 3) go down with the vacuum on and check the sensor
	'    (not over the prize hole: there is nothing to grab there)
	dxH = Xs - Hx
	dyH = Ys - Hy
	If HoleR > 0 And Sqr(dxH * dxH + dyH * dyH) < HoleR Then
		Print "That is the prize hole, nothing to grab!"
		caught = False
	ElseIf NearGuard(Xs, Ys) = True Then
		' too close to the green guard: the vacuum elbow would hit it,
		' so only go down half way and come back up (no grab)
		Print "Too close to the prize chute, the claw can't reach!"
		SpeedS DownS
		GoCab(Xs, Ys, ZoneH, 1)
		Wait 0.5
		GoCab(Xs, Ys, CarryH, 1)
		caught = False
	Else
		VacOn()
		SpeedS DownS
		GoCab(Xs, Ys, PrizeAbove - GrabPress, 1)
		caught = CheckVacuum()
		GoCab(Xs, Ys, CarryH, 1)       ' lift higher with the prize
	EndIf
	SpeedS TravelS

	' optional "weak claw", like a real arcade machine
	If caught = True And WeakClaw > 0 Then
		If Rnd(100) < WeakClaw Then
			Print "Oops! The claw is weak..."
			VacOff()
			caught = False
		EndIf
	EndIf

	' 4) back to the prize hole and release (always, like a real machine)
	If caught = False Then
		SpeedS DownS
		GoCab(Xs, Ys, CarryH, 1)       ' (hole corner case: it never went down)
	EndIf
	SpeedS HoleS
	GoCab(Hx, Hy, CarryH, 1)

	' 5) second check, above the hole: is it still holding the prize?
	held = StillHolding(caught)
	If caught = True And held = False Then
		Print "Oh no, the prize fell on the way!"
	EndIf
	If caught = False And held = True Then
		Print "It was holding the prize after all!"
	EndIf
	caught = held
	VacOff()
	SpeedS DownS
	GoCab(Hx, Hy, SafeH, 1)            ' back up to home
	SpeedS TravelS
	If caught = True Then
		gWins = gWins + 1
		Print "YOU WIN! Take your prize from the door"
		Buzz(3, 0.15)
	Else
		Print "Missed... try again!"
		Buzz(1, 1.0)
	EndIf
Fend

'--------------------------------------------------------------
' NearGuard: True if (xc, yc) (cabinet coordinates) is closer than FitR to
' the green guard. The guard is an L: one wall at x = GuardX (from the
' front wall back to y = GuardY) and one wall at y = GuardY (from x = GuardX
' to the right wall). 1.2 mm = half of the guard thickness.
'--------------------------------------------------------------
Function NearGuard(xc As Double, yc As Double) As Boolean
	Double d1, d2, dc

	dc = Sqr((xc - GuardX) * (xc - GuardX) + (yc - GuardY) * (yc - GuardY))
	' distance to the wall at x = GuardX
	If yc <= GuardY Then
		d1 = Abs(xc - GuardX)
	Else
		d1 = dc
	EndIf
	' distance to the wall at y = GuardY
	If xc >= GuardX Then
		d2 = Abs(yc - GuardY)
	Else
		d2 = dc
	EndIf
	If d1 < FitR + 1.2 Or d2 < FitR + 1.2 Then
		NearGuard = True
	Else
		NearGuard = False
	EndIf
Fend

'--------------------------------------------------------------
' ClawSweep: moves the claw back and forth in small steps until the button
' is pressed (no time limit). STOP (red) ON also ends it (StopReq = True).
' Returns where it stopped as a fraction:
' 0 = left / front mark, 1 = right / back mark.
' useY = False -> left/right along the front, useY = True -> front/back at Xs
'--------------------------------------------------------------
Function ClawSweep(btn As Integer, useY As Boolean) As Double
	Double f, df
	Integer sweepDir

	f = 0
	sweepDir = 1
	df = StepMM / (2 * MarkC)

	Do
		If Sw(btn) = On Then
			Exit Do
		EndIf
		If StopPressed() = True Then
			StopReq = True
			Exit Do
		EndIf
		f = f + sweepDir * df
		If f >= 1 Then
			f = 1
			sweepDir = -1
		EndIf
		If f <= 0 Then
			f = 0
			sweepDir = 1
		EndIf
		If useY = True Then
			GoCab(Xs, -MarkC + f * 2 * MarkC, TravelH, 2)
		Else
			GoCab(-MarkC + f * 2 * MarkC, -MarkC, TravelH, 2)
		EndIf
	Loop
	ClawSweep = f
Fend

'--------------------------------------------------------------
' Waits for START. Also handles STOP and RESET while waiting.
' Returns False when STOP was pressed.
'--------------------------------------------------------------
Function WaitForStart As Boolean
	Integer sPrev, rPrev, sNow, rNow

	sPrev = 0
	rPrev = 0
	If BtnStart >= 0 Then
		sPrev = Sw(BtnStart)
	EndIf
	If BtnReset >= 0 Then
		rPrev = Sw(BtnReset)
	EndIf

	Do
		' START (green, latching): a game starts only when it goes OFF -> ON
		If BtnStart >= 0 Then
			sNow = Sw(BtnStart)
			If sNow = 1 And sPrev = 0 Then
				WaitForStart = True
				Exit Function
			EndIf
			sPrev = sNow
		Else
			If Sw(BtnX) = On Then
				Do While Sw(BtnX) = On      ' wait until it is released
					Wait 0.02
				Loop
				WaitForStart = True
				Exit Function
			EndIf
		EndIf

		' STOP (red, latching): ends the program when it goes OFF -> ON
		If StopPressed() = True Then
			WaitForStart = False
			Exit Function
		EndIf

		' RESET (orange, latching): clears the score when it goes OFF -> ON
		If BtnReset >= 0 Then
			rNow = Sw(BtnReset)
			If rNow = 1 And rPrev = 0 Then
				gGames = 0
				gWins = 0
				Print "Score cleared"
				Buzz(1, 0.4)
			EndIf
			rPrev = rNow
		EndIf

		Wait 0.05
	Loop
Fend

'--------------------------------------------------------------
' StopPressed: True only when STOP (red, latching) goes OFF -> ON.
' StopPrev keeps the last state (read at the start of main).
'--------------------------------------------------------------
Function StopPressed As Boolean
	Integer stNow

	StopPressed = False
	If BtnStop < 0 Then
		Exit Function
	EndIf
	stNow = Sw(BtnStop)
	If stNow = 1 And StopPrev = 0 Then
		StopPressed = True
	EndIf
	StopPrev = stNow
Fend

'--------------------------------------------------------------
' True if the vacuum sensor says a part is held
'--------------------------------------------------------------
Function CheckVacuum As Boolean
	Integer k

	If UseVacuum = False Or VacIn < 0 Then
		Wait 0.5
		CheckVacuum = True       ' no sensor: assume caught (to test the path)
		Exit Function
	EndIf

	For k = 1 To Int(VacWait / 0.05)
		If Sw(VacIn) = VacOkLevel Then
			CheckVacuum = True
			Exit Function
		EndIf
		Wait 0.05
	Next
	CheckVacuum = False
Fend

'--------------------------------------------------------------
' StillHolding: second check above the prize hole, before releasing.
' Looks at the vacuum sensor for up to 0.5 s. Without sensor (or dry run)
' it keeps the result of the first check.
'--------------------------------------------------------------
Function StillHolding(firstCheck As Boolean) As Boolean
	Integer k

	If UseVacuum = False Or VacIn < 0 Then
		StillHolding = firstCheck
		Exit Function
	EndIf

	For k = 1 To 10
		If Sw(VacIn) = VacOkLevel Then
			StillHolding = True
			Exit Function
		EndIf
		Wait 0.05
	Next
	StillHolding = False
Fend

'--------------------------------------------------------------
' Vacuum and buzzer helpers
'--------------------------------------------------------------
Function VacOn
	If UseVacuum = True Then
		On VacOut
	EndIf
	Wait 0.5
Fend

Function VacOff
	If UseVacuum = True Then
		Off VacOut
	EndIf
	Wait 0.3
Fend

Function Buzz(n As Integer, t As Double)
	Integer i
	If BuzzerOut < 0 Then
		Exit Function
	EndIf
	For i = 1 To n
		On BuzzerOut
		Wait t
		Off BuzzerOut
		Wait t
	Next
Fend

'--------------------------------------------------------------
' main1: I/O test. Press the buttons and watch the Run Window.
' Stop it with the Stop button of the Run Window.
'--------------------------------------------------------------
Function main1
	Integer i
	Integer prev(23)

	For i = 0 To 23
		prev(i) = Sw(i)
	Next
	Print "I/O test: press each button. Every input that changes is printed."

	Do
		For i = 0 To 23
			If Sw(i) <> prev(i) Then
				prev(i) = Sw(i)
				Print "Input ", i, " = ", prev(i)
			EndIf
		Next
		Wait 0.05
	Loop
Fend
