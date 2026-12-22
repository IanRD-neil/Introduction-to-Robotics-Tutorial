'==============================================================
' TASK 2 - STACKING  (Epson C3-A600S, vacuum nozzle)
'
' Based on our Task 1 (pick and place). Only 2 locals are used:
'   Local 1 = Infeed     (Infeed_Token, Infeed_Block, Retract_Safe)
'   Local 2 = Alignment  (Stack_Base, on the table next to it)
' The tray (Local 3) is NOT used anymore.
'
' The robot builds ONE tower at Stack_Base (P8):
'   level 0 = block, level 1 = token, level 2 = block, ...
' Parts are taken from the infeed stacks, from the top down.
'
' Update 13/12 (v5.2): v5.1 video: 20 parts in ~50.7 s. Goal ~45-46 s.
'  Only the trip tower -> infeed is faster, because the nozzle is EMPTY
'  there (nothing can fall and the tower is not touched):
'  EmptyDepDec, EmptyAppAcc, EmptyAppDec = 3000 (were 2000 / 1500).
'  TowerDepAcc 600 -> 1000. PickWait 0.3 -> 0.25. PtpSpeed 80 -> 90.
'  The PTP accelerations (table shaking) and everything with a part on
'  the nozzle stay the same.
' Update 13/12 (v5.1): v5.0 video: 20 parts in ~54.5 s (too close to 55).
'  - blocks release faster (BlkRelWait 0.25); tokens keep 0.4 (they stick)
'  - after releasing on the tower it starts going up extra soft
'    (TowerDepAcc), so a token that is still a bit stuck is not pulled
'  - approach above the tower 40 -> 25 mm (Arch 1 and 2 changed too)
'  - PtpSpeed 80, PtpAccel 35, PtpDecel 25
'  - no useless waits at the start/end, first pick without slow zone
' Update 13/12 (v5.0): smooth and fast (goal: 20 parts in < 55 s).
'  Every trip is ONE Jump3 command with arch motion (Arch 1 and 2):
'  up -> across -> down in one smooth curve, without stopping at the
'  corners. The robot only stops where it has to: on the part (pick)
'  and on the tower (release). The vacuum turns on in parallel when the
'  nozzle is already away from the tower (!D10; On 8!).
'  Soft start going up (DepAcc) and soft landing (AppDec) instead of
'  the old slow zones. UseArch = False -> old step-by-step moves (v4.9).
' Update 13/12 (v4.9): the tower uses its own height per level
'  (StackHTok, StackHBlk); the heights measured on the infeed pins are
'  bigger, so the parts were released too high (~12 mm at level 19).
' Update 13/12 (v4.8): a token stayed stuck to the nozzle after the
'  release and flew off -> ReleaseOnTower (vacuum off, wait, wait for
'  the pressure switch to say "no vacuum").
' Update 13/12 (v4.7): PickGap 0 (touching) and PickWait 0.3.
' Update 13/12 (v4.6): softer accelerations (the table shook and the
'  blocks turned on the nozzle).
' Update 13/12 (v4.5): measured infeed heights (token 6.646, block 6.592).
' Update 13/12 (v4.2): VacIn = -1, the pressure switch is NOT used to
'  check the pick (the checks only work with VacIn = 16).
'
'  - Stack_Base is taught with Tool 1 / Local 2, nozzle touching the
'    TOP of a block that is lying on the table. Only its X, Y, Z are
'    used; U = PlaceU (0, like the infeed) so the parts don't rotate.
'  - Infeed_Token / Infeed_Block: Tool 1 / Local 1, nozzle touching the
'    top of the BOTTOM part of the stack.
'
' Note: in our locals -Z points UP (same as in Task 1).
'
' Tool 1 and Locals 1 and 2 are set by code at the start of main,
' because the controller is shared and other groups change them.
'==============================================================

' ---------- Settings (change here) ----------
Integer NTokens      ' number of tokens in the infeed stack
Integer NBlocks      ' number of blocks in the infeed stack
Double PartHTok      ' height of one token ON THE INFEED PINS [mm]
Double PartHBlk      ' height of one block ON THE INFEED PINS [mm]
Double StackHTok     ' height that one token adds to the TOWER [mm]
Double StackHBlk     ' height that one block adds to the TOWER [mm]
Boolean UseArch      ' True = smooth Jump3 trips (v5.0). False = old moves (v4.9)
Boolean UseCP        ' old moves only: the moves going up blend into the next one
Double PlaceGap      ' release the part a little above the tower [mm]
Double ApproachH     ' approach height above the tower [mm]
Double PickClear     ' approach height above the infeed part [mm]
Double DepTok        ' going up after picking a token [mm]
Double DepBlk        ' going up after picking a block [mm]
Double PickGap       ' stop this many mm above the part when picking [mm]
Double MinGap        ' lowest gap when retrying (0 = touching) [mm]
Double RetryStep     ' go down this many mm on every retry [mm]
Double SlowZone      ' old moves only: last mm done slow [mm]
Double PickWait      ' time on the part so the vacuum seals [s]
Double VacWait       ' max time waiting for the pressure switch [s]
Double VacShort      ' same, for the quick checks [s]
Double LiftUp        ' old moves only: first mm going up are slow [mm]
Double PlaceU        ' U angle used at the tower [deg]
Integer MaxTries     ' max attempts for one part
Integer PtpSpeed     ' Speed for the PTP part of the trip [%]
Integer PtpAccel     ' Accel for the PTP part [%]
Integer PtpDecel     ' Decel for the PTP part [%]
Integer LinAccel     ' AccelS for straight moves [mm/s2]
Integer DepAcc       ' AccelS going up (depart): soft start [mm/s2]
Integer DepDec       ' AccelS going up (depart), braking [mm/s2]
Integer AppAcc       ' AccelS going down (approach) [mm/s2]
Integer AppDec       ' AccelS going down (approach), braking = soft landing [mm/s2]
Double ReleaseWait   ' time after vacuum off before going up (infeed retries) [s]
Double PlaceRelWait  ' same, but on the tower, for TOKENS [s]
Double BlkRelWait    ' same, on the tower, for BLOCKS (heavier, they don't stick) [s]
Integer TowerDepAcc  ' AccelS going up right after the release on the tower: extra soft [mm/s2]
Integer EmptyDepDec  ' AccelS tower -> infeed (EMPTY nozzle): braking going up [mm/s2]
Integer EmptyAppAcc  ' AccelS tower -> infeed (EMPTY nozzle): going down onto the part [mm/s2]
Integer EmptyAppDec  ' AccelS tower -> infeed (EMPTY nozzle): landing on the part [mm/s2]
Integer RelIn        ' pressure switch input used only to wait for the release (-1 = off)
Double RelMax        ' max extra time waiting for "no vacuum" on the tower [s]
Integer FastS        ' SpeedS for the straight parts [mm/s]
Integer SlowS        ' old moves only [mm/s]
Integer PickS        ' old moves only [mm/s]
Boolean UseIO        ' False = dry run (vacuum never turns on)
                     ' True  = uses output 8 (vacuum)
Integer VacIn        ' pressure switch input for the pick check (-1 = no sensor)
Integer VacOkLevel   ' value of VacIn when a part is held

' ---------- Working variables ----------
Integer TokLeft      ' tokens left in the infeed
Integer BlkLeft      ' blocks left in the infeed
Integer StackLvl     ' tower level where the next part goes
Double TowerH        ' height of the tower built so far [mm]
Boolean gAbort       ' True = stop the program (pick failed too many times)
Boolean gAtTower     ' True = the nozzle is still down on the tower (just released)
Double gZUp          ' release height used on the tower last time [mm]
Double gPickZ        ' height where the last part was picked [mm]

Function main2
	Call main
	
Fend

Function main

	NTokens = 10
	NBlocks = 10
	PartHTok = 6.646     ' measured 13/12: 10 tokens, top Z -59.950, bottom -0.133
	PartHBlk = 6.592     ' measured 13/12: 10 blocks, top Z -59.548, bottom -0.223
	StackHTok = 6.15     ' TOWER height per level. Video estimate ~6.07 -> 6.15 (a bit high = safe).
	StackHBlk = 6.15     ' Exact value: touch the top of the 20-part tower (Local 2, Tool 1),
	                     ' read Z  ->  StackH = (3.761 - Z) / 19  (Stack_Base Z = 3.761)
	UseArch = True       ' False = go back to the old moves (v4.9)
	UseCP = True
	PlaceGap = 1.0       ' releases 1 mm above the tower (it never presses the tower)
	ApproachH = 25       ' Jump3 approach above the tower (was 40)
	PickClear = 50       ' Jump3 approach above the infeed part
	DepTok = 50          ' up after a token (same as before)
	DepBlk = 60          ' up after a block (same as before)
	PickGap = 0.0        ' 0 = nozzle just touches the part
	MinGap = 0.0
	RetryStep = 0.5
	SlowZone = 5
	PickWait = 0.25      ' time on the part so the vacuum seals (was 0.3; vacuum is already on when it lands)
	VacWait = 1.0
	VacShort = 0.4
	LiftUp = 5
	PlaceU = 0           ' same as the infeed points (Stack_Base was taught with U = -90)
	MaxTries = 3
	PtpSpeed = 90        ' was 80
	PtpAccel = 35        ' was 30 (40 = more shaking)
	PtpDecel = 25        ' was 20 (braking with the part above the tower)
	LinAccel = 2000
	DepAcc = 1200        ' soft start going up (the part is not pulled)
	DepDec = 2000
	AppAcc = 2000
	AppDec = 1500        ' soft landing on the part / tower
	ReleaseWait = 0.3
	PlaceRelWait = 0.4   ' tokens (they stay a bit stuck)
	BlkRelWait = 0.25    ' blocks
	TowerDepAcc = 1000   ' soft start going up from the tower (was 600)
	EmptyDepDec = 3000   ' empty nozzle only (tower -> infeed)
	EmptyAppAcc = 3000
	EmptyAppDec = 3000
	RelIn = 16           ' -1 = don't wait for the pressure switch
	RelMax = 0.5
	FastS = 800
	SlowS = 50
	PickS = 50
	UseIO = True
	VacIn = -1           ' -1 = pick check WITHOUT the pressure switch.  16 = use it
	VacOkLevel = 1

	Motor On
	Power High
	Speed PtpSpeed
	Accel PtpAccel, PtpDecel
	SpeedS FastS
	AccelS LinAccel, LinAccel, DepAcc, DepDec, AppAcc, AppDec

	' Arch table for the Jump3 trips: (up before going across, down after going across)
	' The corners are rounded only near the top, so the nozzle still
	' goes up and comes down almost straight (pins and tower are safe).
	Arch 1, 45, 20       ' infeed -> tower:  up 50/60 -> across -> last 20 mm straight down
	Arch 2, 20, 45       ' tower  -> infeed: up 25   -> across -> last 45 mm straight down

	' Our tool and locals (same values as in docs/workcell-setup.md)
	TLSet 1, XY(-0.762, -2.677, 74.499, 0, 0, 0)       ' vacuum nozzle
	Local 1, XY(336.263, -34.705, 16.586, 0, 0, 180)   ' infeed
	Local 2, XY(337.263, 82.653, 17.086, 0, 0, 180)    ' alignment
	Tool 1

	TokLeft = NTokens
	BlkLeft = NBlocks
	StackLvl = 0
	TowerH = 0
	gAbort = False
	gAtTower = False

	If UseIO = True Then
		Print "Task 2 - Stacking WITH I/O (vacuum on output 8)"
	Else
		Print "Task 2 - Stacking WITHOUT I/O (dry run, infeed and table must be empty)"
	EndIf
	Print "Levels to build = ", NTokens + NBlocks
	If UseIO = True Then
		Off 8                ' no wait needed here
	EndIf
	Go Retract_Safe

	' Alternate block, token, block, token... until the infeed is empty
	Do While (TokLeft > 0 Or BlkLeft > 0) And gAbort = False

		If BlkLeft > 0 Then
			If DoPart(True) = True Then
				StackLvl = StackLvl + 1
			Else
				Print "WARNING: no block could be picked"
			EndIf
		EndIf

		If TokLeft > 0 And gAbort = False Then
			If DoPart(False) = True Then
				StackLvl = StackLvl + 1
			Else
				Print "WARNING: no token could be picked"
			EndIf
		EndIf

	Loop

	If UseIO = True Then
		Off 8                ' already released, no wait
	EndIf
	If gAtTower = True Then
		Move Stack_Base :U(PlaceU) -Z(gZUp + ApproachH)   ' straight up first, never sideways on the tower
		gAtTower = False
	EndIf
	Go Retract_Safe
	Print "Done. Levels in the tower = ", StackLvl

Fend

'--------------------------------------------------------------
' Pick one part (block or token) and put it on the tower.
' Returns False if there are no more parts of that type.
'--------------------------------------------------------------
Function DoPart(isBlock As Boolean) As Boolean
	Integer t
	Double zUp

	zUp = TowerH + PlaceGap             ' real height of the tower + gap

	For t = 1 To MaxTries
		If PickPart(isBlock) = False Then
			DoPart = False
			Exit Function
		EndIf

		Print "Place on tower, level = ", StackLvl

		If UseArch = True Then
			' ONE smooth trip: up from the infeed -> across -> down onto the tower
			If isBlock = True Then
				Jump3 Infeed_Block +X(-1) +Y(1) -Z(gPickZ + DepBlk), Stack_Base :U(PlaceU) -Z(zUp + ApproachH), Stack_Base :U(PlaceU) -Z(zUp) C1
			Else
				Jump3 Infeed_Token +X(-1) -Z(gPickZ + DepTok), Stack_Base :U(PlaceU) -Z(zUp + ApproachH), Stack_Base :U(PlaceU) -Z(zUp) C1
			EndIf
			ReleaseOnTower(isBlock)
			gZUp = zUp
			gAtTower = True                 ' the next Jump3 goes straight up from here
			AddLevel(isBlock)
			DoPart = True
			Exit Function
		EndIf

		' ----- old moves (UseArch = False) -----
		Go Stack_Base :U(PlaceU) -Z(zUp + ApproachH)  ' above the tower
		If CheckVac(VacShort) = True Then
			Move Stack_Base :U(PlaceU) -Z(zUp + SlowZone)
			SpeedS SlowS
			Move Stack_Base :U(PlaceU) -Z(zUp)
			ReleaseOnTower(isBlock)
			Move Stack_Base :U(PlaceU) -Z(zUp + LiftUp)
			SpeedS FastS
			If UseCP = True Then
				Move Stack_Base :U(PlaceU) -Z(zUp + ApproachH) CP
			Else
				Move Stack_Base :U(PlaceU) -Z(zUp + ApproachH)
			EndIf
			AddLevel(isBlock)
			DoPart = True
			Exit Function
		EndIf

		Print "Part lost on the way! Taking another one of the same type"
		VacOff()
	Next

	DoPart = False
Fend

Function AddLevel(isBlock As Boolean)
	If isBlock = True Then
		TowerH = TowerH + StackHBlk
	Else
		TowerH = TowerH + StackHTok
	EndIf
Fend

'--------------------------------------------------------------
' Pick the top part of the infeed stack (block or token).
' Infeed_Token / Infeed_Block are taught on the bottom part, so the
' top of part idx is at idx * PartHTok (or PartHBlk).
' First try with UseArch: ONE smooth Jump3 from the tower to the part.
' If it is not held: goes down RetryStep mm (never lower than MinGap),
' then up and tries again with the old moves. After MaxTries it stops
' the program (gAbort). Returns False if nothing was picked.
' With UseArch the part is NOT lifted here: DoPart's Jump3 does it.
'--------------------------------------------------------------
Function PickPart(isBlock As Boolean) As Boolean
	Integer t, nLeft
	Double zTop, z, zLow, h
	Boolean got

	For t = 1 To MaxTries

		If isBlock = True Then
			nLeft = BlkLeft
			h = PartHBlk
		Else
			nLeft = TokLeft
			h = PartHTok
		EndIf
		If nLeft <= 0 Then
			PickPart = False
			Exit Function
		EndIf

		zTop = (nLeft - 1) * h              ' top of the top part
		zLow = zTop + MinGap                ' never go lower than this
		z = zTop + PickGap

		If isBlock = True Then
			Print "Pick block from infeed, idx = ", nLeft - 1, "  try ", t
		Else
			Print "Pick token from infeed, idx = ", nLeft - 1, "  try ", t
		EndIf

		If UseArch = True And gAtTower = True And t = 1 Then
			JumpToPick(isBlock, z)          ' tower -> infeed in one smooth trip
		Else
			If gAtTower = True Then
				Move Stack_Base :U(PlaceU) -Z(gZUp + ApproachH)
			EndIf
			VacOn()
			GoPick(isBlock, z + PickClear)
			If UseArch = True Then
				MovePick(isBlock, z)        ' one straight move down (first pick)
			Else
				MovePick(isBlock, z + SlowZone)
				SpeedS PickS
				MovePick(isBlock, z)
				SpeedS FastS
			EndIf
		EndIf
		gAtTower = False

		got = CheckVac(VacWait)

		' No vacuum: go down a little (only down to zLow) and check again
		Do While got = False And z > zLow + 0.001
			z = z - RetryStep
			If z < zLow Then
				z = zLow
			EndIf
			Print "  no vacuum, going down to gap ", z - zTop
			MovePick(isBlock, z)
			got = CheckVac(VacShort)
		Loop

		If got = True Then
			gPickZ = z
			If isBlock = True Then
				BlkLeft = nLeft - 1
			Else
				TokLeft = nLeft - 1
			EndIf

			If UseArch = False Then
				MovePick(isBlock, z + LiftUp)
				If CheckVac(VacShort) = False Then
					Print "  part dropped while going up"
					got = False
				Else
					If isBlock = True Then
						If UseCP = True Then
							Move Infeed_Block +X(-1) +Y(1) -Z(60 + z) CP
						Else
							Move Infeed_Block +X(-1) +Y(1) -Z(60 + z)
						EndIf
					Else
						If UseCP = True Then
							Move Infeed_Token +X(-1) -Z(50 + z) CP
						Else
							Move Infeed_Token +X(-1) -Z(50 + z)
						EndIf
					EndIf
				EndIf
			EndIf

			If got = True Then
				PickPart = True
				Exit Function
			EndIf

			' dropped while going up: count it back and try again
			If isBlock = True Then
				BlkLeft = nLeft
			Else
				TokLeft = nLeft
			EndIf
		Else
			Print "  no vacuum even touching the part"
		EndIf

		' Not held: vacuum off here (nothing falls from high up), go up, try again
		VacOff()
		MovePick(isBlock, z + PickClear)
	Next

	Print "STOP: the vacuum sensor never said OK. Check the part / air / sensor."
	gAbort = True
	PickPart = False
Fend

'--------------------------------------------------------------
' Tower -> infeed in ONE smooth Jump3 (Arch 2).
' Straight up from the tower, across, straight down onto the part.
' The vacuum turns on in parallel at 10% of the trip, when the nozzle
' is already away from the part that was just released.
'--------------------------------------------------------------
Function JumpToPick(isBlock As Boolean, z As Double)
	AccelS LinAccel, LinAccel, TowerDepAcc, EmptyDepDec, EmptyAppAcc, EmptyAppDec   ' empty nozzle: faster
	If UseIO = True Then
		If isBlock = True Then
			Jump3 Stack_Base :U(PlaceU) -Z(gZUp + ApproachH), Infeed_Block -Z(z + PickClear), Infeed_Block -Z(z) C2 ! D10; On 8 !
		Else
			Jump3 Stack_Base :U(PlaceU) -Z(gZUp + ApproachH), Infeed_Token -Z(z + PickClear), Infeed_Token -Z(z) C2 ! D10; On 8 !
		EndIf
	Else
		If isBlock = True Then
			Jump3 Stack_Base :U(PlaceU) -Z(gZUp + ApproachH), Infeed_Block -Z(z + PickClear), Infeed_Block -Z(z) C2
		Else
			Jump3 Stack_Base :U(PlaceU) -Z(gZUp + ApproachH), Infeed_Token -Z(z + PickClear), Infeed_Token -Z(z) C2
		EndIf
	EndIf
	AccelS LinAccel, LinAccel, DepAcc, DepDec, AppAcc, AppDec        ' back to normal (pick -> tower)
Fend

'--------------------------------------------------------------
' Helpers to move above the infeed. z = height above the taught
' point (the taught point is the top of the bottom part).
'--------------------------------------------------------------
Function MovePick(isBlock As Boolean, z As Double)
	If isBlock = True Then
		Move Infeed_Block -Z(z)
	Else
		Move Infeed_Token -Z(z)
	EndIf
Fend

Function GoPick(isBlock As Boolean, z As Double)
	If isBlock = True Then
		Go Infeed_Block -Z(z)
	Else
		Go Infeed_Token -Z(z)
	EndIf
Fend

'--------------------------------------------------------------
' True if the pressure switch says a part is held.
' Waits at most maxT seconds. Dry run / no sensor: always True
' (the main pick check waits PickWait so the vacuum seals).
'--------------------------------------------------------------
Function CheckVac(maxT As Double) As Boolean
	Integer k

	If UseIO = False Or VacIn < 0 Then
		If maxT >= VacWait Then
			Wait PickWait
		EndIf
		CheckVac = True
		Exit Function
	EndIf

	For k = 0 To Int(maxT / 0.05)
		If Sw(VacIn) = VacOkLevel Then
			CheckVac = True
			Exit Function
		EndIf
		Wait 0.05
	Next
	CheckVac = False
Fend

'--------------------------------------------------------------
' Vacuum: only touches output 8 when UseIO = True
'--------------------------------------------------------------
Function VacOn
	If UseIO = True Then
		On 8
	EndIf
Fend

Function VacOff
	If UseIO = True Then
		Off 8
	EndIf
	Wait ReleaseWait
Fend

'--------------------------------------------------------------
' Release the part on the tower. The vacuum needs some time to go
' away; if the nozzle goes up too early the part goes up with it.
' 1) vacuum off and wait PlaceRelWait
' 2) if RelIn >= 0: also wait until the pressure switch says there is
'    no vacuum anymore (max RelMax, so it never gets stuck here)
'--------------------------------------------------------------
Function ReleaseOnTower(isBlock As Boolean)
	Integer k

	If UseIO = True Then
		Off 8
	EndIf
	If isBlock = True Then
		Wait BlkRelWait
	Else
		Wait PlaceRelWait
	EndIf

	If UseIO = True And RelIn >= 0 Then
		For k = 0 To Int(RelMax / 0.05)
			If Sw(RelIn) <> VacOkLevel Then
				Exit Function
			EndIf
			Wait 0.05
		Next
		Print "  WARNING: still vacuum on the nozzle after the release"
	EndIf
Fend
