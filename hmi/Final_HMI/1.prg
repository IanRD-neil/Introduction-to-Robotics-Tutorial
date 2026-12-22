'==============================================================
' FINAL_HMI - the 3 exam tasks in one project, started from the
' Weintek HMI (Remote Ethernet: START n runs main n).
' v1.26 (21/12): all the mains are now the Task 3 HMI game (one START
' per button of the CLAW page, see the Task 3 part):
'   main3 = MACHINE ON   main1 = PLAY (sweep left/right)   main2 = DROP
'   main4 = sweep front/back (started by STOP <->)   main = END
'   main5 = RESET SCORE   main6 = EASY/HARD   main7 = DEMO
' Task 1, Task 2 (already evaluated) and the I/O test are kept as
' Task1Main, Task2Main and IOTestMain (they can't be started now).
' Old mains of 13/12:
'   main  = only printed a help text
'   main1 = Task 1  pick and place + way back (tray -> infeed)
'   main2 = Task 2  stacking v5.2 (tower on Stack_Base)
'   main3 = Task 3  claw machine (buttons box game)
'   main4 = Task 3  I/O test (does not move the robot)
'
' Every task loads its OWN point file first (LoadPoints), because
' Task 1 and Task 2 use the same point names with different values:
'   Task1.pts  = copy of PICKANDPLACETRUEONE\Points.pts (12/12)
'   Points.pts = copy of Task2_Stacking\Points.pts (13/12, Stack_Base)
'   Task3.pts  = copy of Task3_ClawMachine\Points.pts (13/12, P20-P22)
' To change points: Robot Manager > Points > choose the Point File.
'
' Built 13/12/2026 from the working files of each task:
'   Task 1: PICKANDPLACETRUEONE\Main.prg + way back (new, NOT tested yet)
'   Task 2: Task2_Stacking\1.prg (= 1_v5_2_FINAL.prg) - only main -> main2
'   Task 3: Task3_ClawMachine\1.prg (v1.21) - main -> main3,
'           main1 -> main4, VacOn/VacOff -> ClawVacOn/ClawVacOff
' Old version of this file: 1_old_2026-12-08.prg
'==============================================================

' Task 3 point names
#define RefA P20
#define RefB P21
#define HoleDrop P22


'##############################################################
'#  TASK 1 - PICK AND PLACE (course code) + WAY BACK
'#  Forward: infeed -> alignment -> tray (3 tokens, 3 blocks).
'#  Back:    tray -> infeed directly, skipping the alignment
'#           (exam rule). The infeed stacks are rebuilt from the
'#           bottom up: tray slot k goes back to stack level k.
'#  Uses Tool 1 and Locals 1, 2, 3 of the controller (Local 3 =
'#  the tray, set in the exam setup). -Z is UP in our locals.
'##############################################################

Integer Tokens
Integer Blocks
Double TokenHeight
Double BlockHeight
Double BackGap       ' way back: release this many mm above the stack [mm]

Function Task1Main

LoadPoints "Task1.pts"   ' Task 1 points (Infeed, Align, Tray, Retract_Safe)

Motor On
Power High
Speed 30
Accel 30, 30
SpeedS 500
AccelS 5000
Tool 1

Tokens = 2
Blocks = 2
TokenHeight = 6.0
BlockHeight = 6.0
BackGap = 0.5
Integer TokenID
Integer BlockID
Integer k

Go Retract_Safe

For TokenID = Tokens To 0 Step -1
	Pick_Infeed_Token()
	Alignment_Token()
	Place_Tray_Token()
Next TokenID

For BlockID = Blocks To 0 Step -1
	Pick_Infeed_Block()
	Alignment_Block()
	Place_Tray_Block()
Next BlockID

' ---- way back: tray -> infeed, without the alignment ----
For k = 0 To 2
	Back_Token(k)
Next k

For k = 0 To 2
	Back_Block(k)
Next k

Go Retract_Safe

Fend

Function Pick_Infeed_Token
	'Pick Token from Infeed
	Print "Picking Token from Infeed. Token ID = ", Tokens
	Go Infeed_Token -Z(50 + (Tokens * TokenHeight)) CP
	Move Infeed_Token -Z(Tokens * TokenHeight)
	On 8
	Wait .5
	Move Infeed_Token +X(-1) -Z(50 + (Tokens * TokenHeight)) CP
	'Tokens = Tokens - 1
Fend

Function Pick_Infeed_Block
	'Pick Block from Infeed
	Print "Picking Block from Infeed. Block ID = ", Blocks
	Go Infeed_Block -Z(50 + (Blocks * BlockHeight)) CP
	Move Infeed_Block -Z(Blocks * BlockHeight)
	On 8
	Wait .5
	Move Infeed_Block +X(-1) +Y(1) -Z(60 + (Blocks * BlockHeight)) CP
	'Blocks = Blocks - 1
Fend

Function Alignment_Token
	'Alignment Token
	Print "Aligning Token. Token ID = ", Tokens
	Go Align_Token -Z(20) CP
	Move Align_Token
	Off 8
	Move Align_Token +X(5)
	Move Align_Token +X(5) -Z(5) CP
	Go Align_Token -Z(5) CP
	Move Align_Token
	On 8
	Wait .5
	Move Align_Token -Z(20) CP
Fend

Function Alignment_Block
	'Alignment Block
	Print "Aligning Block. Block ID = ", Blocks
	Go Align_Block -Z(30) +Y(0.85) -X(0.5) CP
	Move Align_Block
	Off 8
	Move Align_Block +Y(5)
	Move Align_Block +X(5) +Y(6) CP
	Move Align_Block +X(5) +Y(6) -Z(5) CP
	Go Align_Block -Z(5) CP
	Move Align_Block
	On 8
	Wait .5
	Move Align_Block -Z(25) CP
Fend

Function Place_Tray_Token
	'Tray Token
	Print "Placing Token in Tray. Tray Position ID = ", Tokens
	Go Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens) -Z(20) CP
	Move Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens)
	Off 8
	Wait .5
	Move Tray_Token +X(-.05 * Tokens) +Y(-30. * Tokens) -Z(50) CP
	Tokens = Tokens - 1
Fend

Function Place_Tray_Block
	'Tray Block
	Print "Placing Block in Tray. Block Position ID = ", Blocks
	Go Tray_Block +X(-.05 * Blocks) +Y(-30. * Blocks) -Z(20) CP
	Move Tray_Block +X(-.05 * Blocks) +Y(-30. * Blocks)
	Off 8
	Wait .5
	Move Tray_Block +X(-.05 * Blocks) +Y(-30. * Blocks) -Z(50) CP
	Blocks = Blocks - 1
Fend

'--------------------------------------------------------------
' Way back (new): take the token in tray slot k and put it back
' on the infeed stack at level k (0 = bottom). Straight from the
' tray to the infeed, the alignment is skipped.
'--------------------------------------------------------------
Function Back_Token(k As Integer)
	Print "Way back: token from tray slot ", k, " to infeed level ", k
	Go Tray_Token +X(-.05 * k) +Y(-30. * k) -Z(20) CP
	Move Tray_Token +X(-.05 * k) +Y(-30. * k)
	On 8
	Wait .5
	Move Tray_Token +X(-.05 * k) +Y(-30. * k) -Z(50) CP
	Go Infeed_Token -Z(50 + (k * TokenHeight)) CP
	Move Infeed_Token -Z((k * TokenHeight) + BackGap)    ' straight down between the pins
	Off 8
	Wait .5
	Move Infeed_Token -Z(50 + (k * TokenHeight)) CP      ' straight up
Fend

Function Back_Block(k As Integer)
	Print "Way back: block from tray slot ", k, " to infeed level ", k
	Go Tray_Block +X(-.05 * k) +Y(-30. * k) -Z(20) CP
	Move Tray_Block +X(-.05 * k) +Y(-30. * k)
	On 8
	Wait .5
	Move Tray_Block +X(-.05 * k) +Y(-30. * k) -Z(50) CP
	Go Infeed_Block -Z(60 + (k * BlockHeight)) CP
	Move Infeed_Block -Z((k * BlockHeight) + BackGap)    ' straight down between the pins
	Off 8
	Wait .5
	Move Infeed_Block -Z(60 + (k * BlockHeight)) CP      ' straight up
Fend

'##############################################################
'#  TASK 2 - STACKING v5.2  (from Task2_Stacking\1.prg)
'##############################################################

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

Function Task2Main

	LoadPoints "Points.pts"   ' Task 2 points (Infeed, Retract_Safe, Stack_Base)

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

'##############################################################
'#  TASK 3 - CLAW MACHINE v1.21  (from Task3_ClawMachine\1.prg)
'##############################################################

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
' main3 = the game (was main)
' main4 = I/O test (was main1), prints every input that changes (to find the buttons)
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
' v1.22 (13/12, Final_HMI): HMI mode. The CLAW page of the Weintek HMI
'        writes memory bits (MEMIO_BIT) and the robot answers in memory
'        words (MEMIO_WORD), so a game can also be played from the screen:
'        PLAY, arrows (one tap = one step of HmiStep mm), DROP, END and
'        RESET SCORE. Time limit HmiTime s (then it drops by itself).
'        Steps instead of sweeps because the network adds ~0.1-0.3 s of
'        delay. The buttons box game (green + blue/white) is the same.
'          memory bits (HMI -> robot): 0 PLAY, 1 LEFT, 2 RIGHT, 3 FRONT,
'                                      4 BACK, 5 DROP, 6 END, 7 RESET SCORE
'          memory words (robot -> HMI): 2 games, 3 wins, 4 state, 5 time left
'          state: 0 press PLAY, 1 HMI game, 2 box game, 3 going down,
'                 4 WIN, 5 MISS, 6 machine stopped
' v1.23 (21/12): the RC180 (RC+ 5.4.7) answers OK to $SetMemIO over Remote
'        Ethernet but never changes the memory bit, so the HMI buttons
'        now use free OUTPUTS ($SetIO works). The robot reads them with
'        Oport() and turns them Off after using them. Remote Control
'        Outputs Paused..Warning (2-7) were set to Not used for this.
'          outputs (HMI -> robot): 2 PLAY, 3 LEFT, 4 RIGHT, 5 FRONT,
'                                  6 BACK, 7 DROP, 13 END, 14 RESET SCORE
'          memory words (robot -> HMI): same as v1.22
' v1.24 (21/12): v1.23 did not work either: with a program RUNNING the
'        controller answers !SetIO,20 (not ready) to every write. Only
'        START / STOP / PAUSE... are accepted. So now every HMI button
'        starts a short main that does one thing and ends (see the
'        "HMI GAME" part). The game is kept between them in Global
'        Preserve variables. MACHINE ON also clears the score (there
'        are only 8 mains, main..main7, so no RESET SCORE button).
'        Time limit: checked at every arrow tap (no main runs between
'        taps, so TIME only changes when you tap).
' v1.25 (21/12): OUT2 of the pressure switch (white cable, input 17) is
'        used too, with a lower level (P_3 -47.5 / P_4 -45.5 kPa, mode
'        2nO). OUT1 (-50 kPa) = firm grip, OUT2 only = weak grip. A weak
'        grip still holds the capsule, so it counts as a WIN too (this
'        fixes the "Missed" when the claw had the prize). MACHINE ON
'        checks that input 17 is OFF with the vacuum off; if not (switch
'        still in 2nC), OUT2 is not used.
' v1.26 (21/12): the arrows felt too jumpy, so the HMI game is like the
'        buttons box again: PLAY sweeps left/right, STOP <-> (HMI macro:
'        STOP + START 4) freezes it and starts the front/back sweep,
'        STOP (HMI macro: STOP) freezes it, DROP goes down where the claw
'        is (it reads Here). STOP is accepted while a program runs, so
'        the claw stops at once. Memory word 6 = phase (1 left/right
'        sweep, 2 front/back sweep, 0 none) for the HMI macros, word 7 =
'        level (0 EASY, 1 HARD). New: RESET SCORE, EASY/HARD (sweep
'        speed 110 or 180 mm/s at 100 %), DEMO (the robot plays alone,
'        the score does not change). The arrows (ClawArrow) are not used.
' v1.27 (21/12): TIME counts down on the HMI during the sweeps (EASY 30 s,
'        HARD 20 s). The sweeps move in small CP steps again (like the
'        box game) so the time is checked and shown at every step. When
'        the time is up the claw stops and goes down where it is.
'        (After STOP the sweep is not running, so TIME waits until DROP.)
' v1.28 (21/12): the 4 mm steps stuttered, so the HMI sweeps use longer
'        CP steps (HmiSweepStep = 16 mm). STOP still stops at once.
' v1.29 (21/12): the vacuum level changes a lot from day to day (free
'        nozzle -21 one time, -45 another), but holding a capsule is
'        always 8-10 kPa more. So WIN is now RELATIVE: just before going
'        down (vacuum on, nozzle still free) the program counts how many
'        outputs of the pressure switch are ON (0, 1 or 2) = base level.
'        Above the prize hole it counts again: more outputs ON than the
'        base = WIN. Set OUT2 ~4 kPa and OUT1 ~9 kPa more negative than
'        the free value, both with ~1 kPa hysteresis.
' v1.30 (21/12): WIN if the level went up at the BOTTOM (pressed, best
'        seal) OR above the prize hole. Before, only the check above the
'        hole decided, and the seal gets worse on the way.
' v1.31 (21/12): WIN / MISS is decided by the IR proximity sensor of the
'        prize chute (input 18), not by the pressure switch any more:
'        the claw releases over the hole and, if the sensor sees the
'        prize falling within PrizeWait s, it is a WIN, if not a MISS.
'        It waits for the sensor to CHANGE from its state just before
'        the release, so it works with a NO or an NC sensor. The
'        pressure switch is still read, but only for the Run Window.
'==============================================================

' Point names used in the program
' (#define RefA/RefB/HoleDrop moved to the top of the file)

' ---------- I/O numbers (fill in after running main4) ----------
Integer BtnStart     ' green  (latching)   -1 = not used
Integer BtnStop      ' red    (latching)   -1 = not used
Integer BtnReset     ' orange (latching)   -1 = not used
Integer BtnX         ' blue   (momentary)  stops the left/right sweep
Integer BtnY         ' white  (momentary)  stops the front/back sweep
' Integer VacIn  -> declared in the Task 2 part (same name, set again in main3)
' Integer VacOkLevel  -> declared in the Task 2 part (same name, set again in main3)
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
' Double VacWait  -> declared in the Task 2 part (same name, set again in main3)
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

' ---- HMI mode (v1.22) ----
Boolean HmiMode      ' True = this game is played from the HMI (arrows + DROP)
Double HmiStep       ' one tap of an arrow moves the claw this much [mm]
Double HmiTime       ' time limit of an HMI game [s] (0 = no limit)
Integer MPlay, MLeft, MRight, MFront, MBack, MDrop, MEnd, MReset   ' memory bits HMI -> robot
Integer WGames, WWins, WState, WTime                                ' memory words robot -> HMI
Global Preserve Integer gGames     ' kept even after a power cut
Global Preserve Integer gWins
' ---- HMI game (v1.24): kept between the short mains ----
Global Preserve Integer gInGame    ' 1 = a game is running (after PLAY, before DROP)
Global Preserve Double gXs, gYs    ' where the claw is now (cabinet coordinates)
Global Preserve Long gT0           ' second of the day when PLAY was pressed
Global Preserve Integer gUseOut2   ' 1 = OUT2 of the pressure switch is OK to use (v1.25)
Global Preserve Integer gHard      ' 1 = HARD level, faster sweeps (v1.26)
Double HmiSweepStep                ' CP step of the HMI sweeps [mm] (v1.28)
Integer WPhase, WLevel             ' memory words: phase of the game, level (v1.26)
Integer VacIn2       ' pressure switch OUT2 (white cable), weak grip level (v1.25)
Boolean WeakGrip     ' True = the last check saw only OUT2 (weak grip)
Integer VacBase      ' v1.29: outputs ON with the free nozzle, just before going down
Integer PrizeIn      ' v1.31: IR sensor of the prize chute (input 18), -1 = not used
Double PrizeWait     ' v1.31: max time for the prize to reach the sensor [s]

'--------------------------------------------------------------
' ClawSetup (v1.24): everything the old main3 did before moving: points,
' I/O numbers, settings, cabinet system, motors, Tool 1. Every Task 3
' main calls it first. Returns False if something is wrong.
'--------------------------------------------------------------
Function ClawSetup As Boolean

	ClawSetup = False
	LoadPoints "Task3.pts"    ' Task 3 points (P20 RefA, P21 RefB, P22 HoleDrop)

	' ---- I/O numbers ----
	BtnStart = 2         ' green   (I/O mapped again on 5 Dec 2026)
	BtnStop = 0          ' red
	BtnReset = 1         ' orange
	BtnX = 3             ' blue
	BtnY = 4             ' white
	VacIn = 16           ' Chelic PSV-40 OUT1 (black cable): ON = prize held
	VacIn2 = 17          ' Chelic PSV-40 OUT2 (white cable): ON = weak grip (v1.25)
	PrizeIn = 18         ' v1.31: IR proximity sensor in the prize chute -> WIN / MISS
	PrizeWait = 3.0      ' v1.31: seconds to wait for the prize after the release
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
	If gHard = 1 Then
		SweepS = 180     ' HARD level (v1.26)
	EndIf
	DownS = 60           ' up/down speed
	StepMM = 4
	HmiSweepStep = 32    ' v1.28: CP step of the HMI sweeps [mm] (4 stuttered)
	VacWait = 2.0        ' the vacuum needs a bit of time to build up
	WeakClaw = 0
	TravelH = 50         ' sweeps: about 30 mm above the green guard
	SafeH = 100          ' home: well above the whole cabinet
	CarryH = 70          ' going back to the hole: 20 mm higher than the sweeps
	GrabPress = 6        ' 6 mm lower than the top of the prize (21/12: 1 -> 3 -> 4 -> 6, better seal)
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

	' ---- HMI mode (v1.22) ----
	HmiStep = 10         ' mm per tap of an arrow
	HmiTime = 30         ' s per HMI game, then it drops by itself (0 = no limit)
	If gHard = 1 Then
		HmiTime = 20     ' HARD level: less time (v1.27)
	EndIf
	MPlay = 2            ' outputs written by the HMI (OUT_BIT n), v1.23
	MLeft = 3
	MRight = 4
	MFront = 5
	MBack = 6
	MDrop = 7
	MEnd = 13
	MReset = 14
	WGames = 2           ' memory words read by the HMI (MEMIO_WORD n)
	WWins = 3
	WState = 4
	WTime = 5
	WPhase = 6           ' v1.26: 1 left/right sweep, 2 front/back sweep, 0 none
	WLevel = 7           ' v1.26: 0 EASY, 1 HARD

	' apply the speed factor to all the speeds
	TravelS = TravelS * SpeedPct / 100
	CornerS = CornerS * SpeedPct / 100
	HoleS = HoleS * SpeedPct / 100
	SweepS = SweepS * SpeedPct / 100
	DownS = DownS * SpeedPct / 100
	Print "Speed factor = ", SpeedPct, " %"

	If BtnX < 0 Or BtnY < 0 Then
		Print "ERROR: set BtnX and BtnY first (run main4 to find the inputs)"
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
	ClawSetup = True
Fend

'--------------------------------------------------------------
' ClawBoxGame: the old main3 (buttons box game, sweeps). Not started by
' the HMI any more (v1.24), kept for reference.
'--------------------------------------------------------------
Function ClawBoxGame

	If ClawSetup() = False Then
		Exit Function
	EndIf

	ClawVacOff()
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
	HmiClear()           ' clear the HMI buttons (outputs)
	MemOutW WTime, 0
	HmiMode = False
	HmiShow(0)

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

	ClawVacOff()
	SpeedS DownS
	GoCab(Hx, Hy, SafeH, 1)
	HmiShow(6)
	Print "Claw machine stopped"

Fend

'##############################################################
'#  v1.24 HMI GAME: one START per button of the CLAW page.
'#  RC+ 5 rejects every write ($SetIO, $SetMemIO...) while a
'#  program runs, but START n is accepted when the robot is ready.
'#  So every button starts a short main that does ONE thing:
'#    main3 MACHINE ON (home, score = 0)   main1 PLAY   main2 DROP
'#    main4 front/back sweep   main5 RESET SCORE   main6 EASY/HARD
'#    main7 DEMO   main END      (v1.26, the arrows are not used)
'#  The game is kept in Global Preserve variables between them.
'##############################################################

' main3 = MACHINE ON
Function main3
	If ClawSetup() = False Then
		Exit Function
	EndIf
	ClawVacOff()
	If BuzzerOut >= 0 Then
		Off BuzzerOut                  ' buzzer always starts quiet
	EndIf
	ClawHome()
	' OUT2 check (v1.25): with the vacuum off, input 17 must be OFF.
	' If it is ON, the switch is still in 2nC mode -> don't use OUT2.
	If Sw(VacIn2) = 1 Then
		gUseOut2 = 0
		Print "Input 17 is ON with the vacuum off: OUT2 not used (set it to 2nO)"
	Else
		gUseOut2 = 1
	EndIf
	gGames = 0                         ' MACHINE ON also clears the score
	gWins = 0
	gInGame = 0
	MemOutW WTime, 0
	MemOutW WPhase, 0
	MemOutW WLevel, gHard
	HmiShow(0)
	Print "Claw machine ON - press PLAY"
Fend

' main1 = PLAY: to the start corner, then sweep left/right until the
' HMI sends STOP (button STOP <->)
Function main1
	If ClawSetup() = False Then
		Exit Function
	EndIf
	ClawVacOff()
	ClawUp(SafeH)
	gGames = gGames + 1
	Buzz(2, 0.1)
	SpeedS CornerS
	GoCab(-MarkC, -MarkC, SafeH, 1)    ' over to the start corner, up high
	SpeedS DownS
	GoCab(-MarkC, -MarkC, TravelH, 1)  ' then straight down to travel height
	gInGame = 1
	gT0 = NowSec()                     ' the time starts now (v1.27)
	MemOutW WTime, HmiTime
	MemOutW WPhase, 1
	HmiShow(1)
	Xs = -MarkC
	Ys = -MarkC
	If HmiSweep(False) = True Then     ' ends with STOP, or True = time is up
		ClawTimeUp()
	EndIf
Fend

' main2 = DROP: down where the claw is now, grab, back to the hole
Function main2
	If gInGame <> 1 Then
		Exit Function                  ' no game running
	EndIf
	If ClawSetup() = False Then
		Exit Function
	EndIf
	HereCab()                          ' Xs, Ys = where the claw stopped
	gXs = Xs
	gYs = Ys
	ClawDropHere()
Fend
 
' main4 = front/back sweep at the X where the claw stopped (started by
' the HMI macro of STOP <-> after the STOP)
Function main4
	If gInGame <> 1 Then
		Exit Function
	EndIf
	If ClawSetup() = False Then
		Exit Function
	EndIf
	HereCab()
	SpeedS DownS
	GoCab(Xs, Ys, TravelH, 1)          ' (same height as the sweep)
	MemOutW WPhase, 2
	Wait 0.3
	If HmiSweep(True) = True Then      ' ends with STOP, or True = time is up
		ClawTimeUp()
	EndIf
Fend

'--------------------------------------------------------------
' HmiSweep (v1.27): sweeps left/right (useY = False, along the front) or
' front/back (useY = True, at Xs) in small CP steps, from where the claw
' is (Xs, Ys), and shows the time left on the HMI. It only ends with
' STOP (the HMI aborts the program) or when the time is up: then it
' returns True with the claw stopped at (Xs, Ys).
'--------------------------------------------------------------
Function HmiSweep(useY As Boolean) As Boolean
	Double f, df
	Integer sweepDir
	Long tLeft, lastT

	HmiSweep = False
	df = HmiSweepStep /(2 * MarkC)
	sweepDir = 1
	lastT = -1
	If useY = True Then
		f = (Ys + MarkC) /(2 * MarkC)
	Else
		f = (Xs + MarkC) /(2 * MarkC)
	EndIf
	SpeedS SweepS

	Do
		If HmiTime > 0 Then
			tLeft = HmiTimeLeft()
			If tLeft <> lastT Then
				MemOutW WTime, tLeft
				lastT = tLeft
			EndIf
			If tLeft <= 0 Then
				' finish the last step (no CP) and stop there
				If useY = True Then
					GoCab(Xs, -MarkC + f * 2 * MarkC, TravelH, 1)
				Else
					GoCab(-MarkC + f * 2 * MarkC, -MarkC, TravelH, 1)
				EndIf
				HereCab()
				HmiSweep = True
				Exit Function
			EndIf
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
Fend

'--------------------------------------------------------------
' HmiTimeLeft (v1.27): seconds left of the HMI game (0..HmiTime)
'--------------------------------------------------------------
Function HmiTimeLeft As Long
	Long tUsed
	tUsed = NowSec() - gT0
	If tUsed < 0 Then
		tUsed = tUsed + 86400              ' the game went past midnight
	EndIf
	HmiTimeLeft = HmiTime - tUsed
	If HmiTimeLeft < 0 Then
		HmiTimeLeft = 0
	EndIf
Fend

'--------------------------------------------------------------
' ClawTimeUp (v1.27): the time is up, the claw goes down where it stopped
'--------------------------------------------------------------
Function ClawTimeUp
	Print "Time is up!"
	gXs = Xs
	gYs = Ys
	ClawDropHere()
Fend

' main5 = RESET SCORE
Function main5
	If ClawSetup() = False Then
		Exit Function
	EndIf
	gGames = 0
	gWins = 0
	MemOutW WGames, 0
	MemOutW WWins, 0
	Print "Score cleared (HMI)"
	Buzz(1, 0.4)
Fend

' main6 = EASY / HARD (only between games)
Function main6
	If gInGame = 1 Then
		Exit Function
	EndIf
	If ClawSetup() = False Then
		Exit Function
	EndIf
	If gHard = 1 Then
		gHard = 0
		Print "Level: EASY"
		Buzz(1, 0.1)
	Else
		gHard = 1
		Print "Level: HARD"
		Buzz(2, 0.1)
	EndIf
	MemOutW WLevel, gHard
Fend

' main7 = DEMO: the robot plays one game alone (the score does not change)
Function main7
	Integer keepG, keepW
	Double tx, ty

	If gInGame = 1 Then
		Exit Function
	EndIf
	If ClawSetup() = False Then
		Exit Function
	EndIf
	keepG = gGames
	keepW = gWins
	ClawVacOff()
	ClawUp(SafeH)
	Buzz(2, 0.1)
	SpeedS CornerS
	GoCab(-MarkC, -MarkC, SafeH, 1)
	SpeedS DownS
	GoCab(-MarkC, -MarkC, TravelH, 1)
	HmiShow(1)
	tx = -MarkC + Rnd(2 * MarkC)       ' random place inside the two marks
	ty = -MarkC + Rnd(2 * MarkC)
	SpeedS SweepS
	GoCab(tx, -MarkC, TravelH, 1)      ' "sweep" left/right
	Wait 0.4
	GoCab(tx, ty, TravelH, 1)          ' "sweep" front/back
	Wait 0.4
	Xs = tx
	Ys = ty
	MemOutW WPhase, 0
	HmiShow(3)
	ClawGrabAndRelease()
	gGames = keepG
	gWins = keepW
	MemOutW WGames, gGames
	MemOutW WWins, gWins
	Print "Demo finished"
Fend

' main = END: up, home over the hole, machine OFF
Function main
	If ClawSetup() = False Then
		Exit Function
	EndIf
	ClawVacOff()
	gInGame = 0
	ClawHome()
	MemOutW WTime, 0
	MemOutW WPhase, 0
	HmiShow(6)
	Print "Claw machine stopped"
Fend

'--------------------------------------------------------------
' ClawArrow: moves the claw one step (HmiStep) in cabinet X (sx) or
' Y (sy). If the time is up, it drops instead.
'--------------------------------------------------------------
Function ClawArrow(sx As Integer, sy As Integer)
	Double nx, ny
	Long tUsed, tLeft

	If gInGame <> 1 Then
		Exit Function                  ' no game: the arrows do nothing
	EndIf
	If ClawSetup() = False Then
		Exit Function
	EndIf

	If HmiTime > 0 Then
		tUsed = NowSec() - gT0
		If tUsed < 0 Then
			tUsed = tUsed + 86400      ' the game went past midnight
		EndIf
		tLeft = HmiTime - tUsed
		If tLeft <= 0 Then
			MemOutW WTime, 0
			Print "Time is up!"
			ClawDropHere()
			Exit Function
		EndIf
		MemOutW WTime, tLeft
	EndIf

	nx = gXs + sx * HmiStep
	ny = gYs + sy * HmiStep
	' stay between the two "+" marks (same area as the sweeps)
	If nx < -MarkC Then
		nx = -MarkC
	EndIf
	If nx > MarkC Then
		nx = MarkC
	EndIf
	If ny < -MarkC Then
		ny = -MarkC
	EndIf
	If ny > MarkC Then
		ny = MarkC
	EndIf
	SpeedS TravelS
	GoCab(nx, ny, TravelH, 1)
	gXs = nx
	gYs = ny
Fend

'--------------------------------------------------------------
' ClawDropHere: ends the HMI game where the claw is now
'--------------------------------------------------------------
Function ClawDropHere
	gInGame = 0
	Xs = gXs
	Ys = gYs
	MemOutW WTime, 0
	MemOutW WPhase, 0
	HmiShow(3)
	ClawGrabAndRelease()
Fend

'--------------------------------------------------------------
' HereCab (v1.26): where the claw is now, in cabinet coordinates -> Xs, Ys
' (the inverse of GoCab), kept between the two "+" marks
'--------------------------------------------------------------
Function HereCab
	Double wx, wy
	wx = CX(Here) - Xc0
	wy = CY(Here) - Yc0
	Xs = wx * CosT + wy * SinT
	Ys = -wx * SinT + wy * CosT
	If Xs < -MarkC Then
		Xs = -MarkC
	EndIf
	If Xs > MarkC Then
		Xs = MarkC
	EndIf
	If Ys < -MarkC Then
		Ys = -MarkC
	EndIf
	If Ys > MarkC Then
		Ys = MarkC
	EndIf
Fend

'--------------------------------------------------------------
' ClawUp: straight up until h mm above the prize tops (if lower)
'--------------------------------------------------------------
Function ClawUp(h As Double)
	If CZ(Here) < CZ(RefA) + h Then
		SpeedS DownS
		Move Here +Z(CZ(RefA) + h - CZ(Here))
		SpeedS TravelS
	EndIf
Fend

'--------------------------------------------------------------
' ClawHome: safe way home (straight up, then high over the prize hole)
'--------------------------------------------------------------
Function ClawHome
	ClawUp(SafeH)
	GoCab(Hx, Hy, SafeH, 0)
Fend

'--------------------------------------------------------------
' NowSec: second of the day from the controller clock (0..86399)
'--------------------------------------------------------------
Function NowSec As Long
	String ts$
	ts$ = Time$
	NowSec = Val(Left$(ts$, 2)) * 3600 + Val(Mid$(ts$, 4, 2)) * 60 + Val(Right$(ts$, 2))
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
	Double fx, fy

	gGames = gGames + 1
	Buzz(2, 0.1)

	' 1) left/right sweep along the front, at travel height
	SpeedS CornerS
	GoCab(-MarkC, -MarkC, SafeH, 1)    ' over to the start corner, up high (slower)
	SpeedS DownS
	GoCab(-MarkC, -MarkC, TravelH, 1)  ' then straight down to sweep height
	SpeedS SweepS
	If HmiMode = True Then
		' ---- HMI game: arrows + DROP (v1.22) ----
		HmiShow(1)
		If HmiMoveClaw() = False Then
			Print "STOP pressed"
			SpeedS DownS
			GoCab(Xs, Ys, SafeH, 1)
			SpeedS TravelS
			Exit Function
		EndIf
	Else
		' ---- buttons box game: two sweeps (same as v1.21) ----
		HmiShow(2)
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
	EndIf
	HmiShow(3)
	ClawGrabAndRelease()
Fend

'--------------------------------------------------------------
' ClawGrabAndRelease (v1.24, was the end of PlayOneGame): goes down at
' (Xs, Ys), grabs, goes back to the prize hole, releases, WIN or MISS.
'--------------------------------------------------------------
Function ClawGrabAndRelease
	Boolean caught, held
	Double dxH, dyH

	VacBase = 0                        ' (no vacuum = level 0)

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
		ClawVacOn()
		Wait 0.3                       ' let the free-nozzle vacuum settle
		VacBase = VacLevel()           ' v1.29: base level (nozzle still free)
		Print "Vacuum base level (free nozzle) = ", VacBase
		If VacBase >= 2 Then
			Print "WARNING: both outputs ON with a free nozzle -> set P_1/P_3 more negative"
		EndIf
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
			ClawVacOff()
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
		Print "Weaker vacuum above the hole, but it grabbed at the bottom -> WIN"
	EndIf
	If caught = False And held = True Then
		Print "It was holding the prize after all!"
	EndIf
	' v1.30: WIN if the bottom check OR the check above the hole said yes
	If held = True Then
		caught = True
	EndIf
	If PrizeIn >= 0 Then
		' v1.31: release and let the IR sensor of the chute decide
		If caught = True Then
			Print "Pressure switch: holding something"
		Else
			Print "Pressure switch: nothing held"
		EndIf
		caught = PrizeDropped()
	Else
		ClawVacOff()                   ' no prize sensor: pressure switch decides
	EndIf
	SpeedS DownS
	GoCab(Hx, Hy, SafeH, 1)            ' back up to home
	SpeedS TravelS
	If caught = True Then
		gWins = gWins + 1
		If WeakGrip = True Then
			Print "YOU WIN! (weak grip, only OUT2 was ON)"
		Else
			Print "YOU WIN! Take your prize from the door"
		EndIf
		HmiShow(4)
		Buzz(3, 0.15)
	Else
		Print "Missed... try again!"
		HmiShow(5)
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
				HmiMode = False
				WaitForStart = True
				Exit Function
			EndIf
			sPrev = sNow
		Else
			If Sw(BtnX) = On Then
				Do While Sw(BtnX) = On      ' wait until it is released
					Wait 0.02
				Loop
				HmiMode = False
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
				HmiShow(0)
				Buzz(1, 0.4)
			EndIf
			rPrev = rNow
		EndIf

		' HMI (v1.22): PLAY starts an HMI game, END works like STOP,
		' RESET SCORE like the orange button
		If Oport(MPlay) = On Then
			Off MPlay
			HmiMode = True
			WaitForStart = True
			Exit Function
		EndIf
		If Oport(MEnd) = On Then
			Off MEnd
			WaitForStart = False
			Exit Function
		EndIf
		If Oport(MReset) = On Then
			Off MReset
			gGames = 0
			gWins = 0
			Print "Score cleared (HMI)"
			HmiShow(0)
			Buzz(1, 0.4)
		EndIf

		Wait 0.05
	Loop
Fend

'--------------------------------------------------------------
' StopPressed: True only when STOP (red, latching) goes OFF -> ON.
' StopPrev keeps the last state (read at the start of main3).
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
		If VacLevel() > VacBase Then   ' v1.29: relative to the free nozzle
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
'--------------------------------------------------------------
' VacHeld (v1.25): True if the pressure switch says the claw holds a
' prize: OUT1 (firm grip) or, if it is OK to use, OUT2 (weak grip).
' WeakGrip = True when only OUT2 is ON.
'--------------------------------------------------------------
Function VacHeld As Boolean
	VacHeld = False
	WeakGrip = False
	If Sw(VacIn) = VacOkLevel Then
		VacHeld = True
	ElseIf gUseOut2 = 1 And VacIn2 >= 0 Then
		If Sw(VacIn2) = 1 Then
			VacHeld = True
			WeakGrip = True
		EndIf
	EndIf
Fend

'--------------------------------------------------------------
' VacLevel (v1.29): how many outputs of the pressure switch are ON now
' (OUT1 on input 16, OUT2 on input 17 if it is OK to use). WeakGrip =
' True when only one of them is ON.
'--------------------------------------------------------------
Function VacLevel As Integer
	Integer n
	n = 0
	If Sw(VacIn) = VacOkLevel Then
		n = n + 1
	EndIf
	If gUseOut2 = 1 And VacIn2 >= 0 Then
		If Sw(VacIn2) = 1 Then
			n = n + 1
		EndIf
	EndIf
	If n = 1 Then
		WeakGrip = True
	Else
		WeakGrip = False
	EndIf
	VacLevel = n
Fend

'--------------------------------------------------------------
' PrizeDropped (v1.31): releases the prize over the hole and waits up to
' PrizeWait s for the IR sensor of the chute (PrizeIn) to change from the
' state it had just before the release. Changed = the prize fell = True.
' (Wait with a condition checks the input all the time, so even a short
' pulse of a falling capsule is seen.)
'--------------------------------------------------------------
Function PrizeDropped As Boolean
	Integer rest

	PrizeDropped = False
	rest = Sw(PrizeIn)                 ' sensor state before the release
	If UseVacuum = True Then
		Off VacOut                     ' release now (no wait before the check)
	EndIf
	If rest = 0 Then
		Wait Sw(PrizeIn) = 1, PrizeWait
	Else
		Wait Sw(PrizeIn) = 0, PrizeWait
	EndIf
	If Tw = False Then
		PrizeDropped = True            ' the sensor changed: the prize fell
		Print "Prize sensor (input ", PrizeIn, "): prize detected"
	Else
		Print "Prize sensor (input ", PrizeIn, "): nothing in ", PrizeWait, " s"
	EndIf
Fend

Function StillHolding(firstCheck As Boolean) As Boolean
	Integer k

	If UseVacuum = False Or VacIn < 0 Then
		StillHolding = firstCheck
		Exit Function
	EndIf

	For k = 1 To 10
		If VacLevel() > VacBase Then   ' v1.29: relative to the free nozzle
			StillHolding = True
			Exit Function
		EndIf
		Wait 0.05
	Next
	StillHolding = False
Fend

'--------------------------------------------------------------
' HmiMoveClaw (v1.22): HMI game. Every tap of an arrow on the HMI sets an
' output (v1.23); the robot moves one step (HmiStep) and clears it.
' The claw stays between the two "+" marks. DROP (or the time limit)
' ends the moving. END on the HMI or STOP (red) cancel the game
' (returns False, StopReq = True). Leaves the position in Xs, Ys.
'--------------------------------------------------------------
Function HmiMoveClaw As Boolean
	Double nx, ny, tLeft
	Integer lastT

	HmiMoveClaw = True
	Xs = -MarkC
	Ys = -MarkC
	HmiClear()                ' forget taps made before the game started
	TmReset 5
	lastT = -1
	Print "HMI game: move the claw with the arrows, then DROP"

	Do
		' time limit, shown on the HMI in whole seconds
		If HmiTime > 0 Then
			tLeft = HmiTime - Tmr(5)
			If tLeft <= 0 Then
				MemOutW WTime, 0
				Print "Time is up!"
				Exit Do
			EndIf
			If Int(tLeft) <> lastT Then
				lastT = Int(tLeft)
				MemOutW WTime, lastT + 1
			EndIf
		EndIf

		If Oport(MDrop) = On Then
			Off MDrop
			Exit Do
		EndIf
		If Oport(MEnd) = On Then
			Off MEnd
			StopReq = True
		EndIf
		If StopPressed() = True Then
			StopReq = True
		EndIf
		If StopReq = True Then
			MemOutW WTime, 0
			HmiMoveClaw = False
			Exit Function
		EndIf

		nx = Xs
		ny = Ys
		If Oport(MLeft) = On Then
			Off MLeft
			nx = Xs - HmiStep
		ElseIf Oport(MRight) = On Then
			Off MRight
			nx = Xs + HmiStep
		ElseIf Oport(MBack) = On Then
			Off MBack
			ny = Ys + HmiStep
		ElseIf Oport(MFront) = On Then
			Off MFront
			ny = Ys - HmiStep
		EndIf
		' stay between the two "+" marks (same area as the sweeps)
		If nx < -MarkC Then
			nx = -MarkC
		EndIf
		If nx > MarkC Then
			nx = MarkC
		EndIf
		If ny < -MarkC Then
			ny = -MarkC
		EndIf
		If ny > MarkC Then
			ny = MarkC
		EndIf

		If nx <> Xs Or ny <> Ys Then
			Xs = nx
			Ys = ny
			GoCab(Xs, Ys, TravelH, 1)
		Else
			Wait 0.02
		EndIf
	Loop
	MemOutW WTime, 0
Fend

'--------------------------------------------------------------
' HmiClear (v1.23): turns off all the HMI button outputs
'--------------------------------------------------------------
Function HmiClear
	' v1.24: does nothing. The HMI buttons don't use outputs any more,
	' and outputs 2-7 can be Remote Control outputs again (Off 2 would
	' give an error then).
Fend

'--------------------------------------------------------------
' HmiShow (v1.22): score and game state for the HMI (memory words)
'--------------------------------------------------------------
Function HmiShow(st As Integer)
	MemOutW WGames, gGames
	MemOutW WWins, gWins
	MemOutW WState, st
Fend

'--------------------------------------------------------------
' Vacuum and buzzer helpers
'--------------------------------------------------------------
Function ClawVacOn
	If UseVacuum = True Then
		On VacOut
	EndIf
	Wait 0.5
Fend

Function ClawVacOff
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
' main4: I/O test. Press the buttons and watch the Run Window.
' Stop it with the Stop button of the Run Window.
'--------------------------------------------------------------
Function IOTestMain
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
