# ==============================================================
# claw_music.ps1 - Task 3 claw machine: music on the notebook,
# controlled by the game state on the Weintek HMI. (v4, 21/12)
#
# The HMI is a MODBUS server (MODBUS IDA -> Server, port 8000).
# Two Data Transfers (Global) in the HMI copy:
#   robot MEMIO_WORD 4 (game state) -> LW 200
#   robot MEMIO_WORD 7 (level)      -> LW 201
# The PLAY macro (StartPlay) adds 1 to LW 202 every time it starts a
# game, so the music starts right when PLAY is pressed (v3).
# This script reads LW 200-202 every 0.3 s.
#
# Rules (v4):
#   - The music starts ONLY when PLAY is pressed (the LW 202 counter
#     changes). DEMO, MACHINE ON or the level button never start it.
#   - WIN / MISS stop the music and play win.mp3 / lose.mp3 once, but
#     only for a game started with PLAY (a DEMO plays no sound at all).
#   - After win/lose nothing plays until the next PLAY.
#   - Press PLAY, END, MACHINE ON (state 0 or 6) also stop the music.
#
# Game state: 0 press PLAY, 1 playing, 2 box game, 3 claw going down,
#             4 WIN, 5 MISS, 6 machine OFF
# Level:      0 EASY, 1 HARD
#
# Files in the same folder as this script:
#   music_easy.mp3, music_hard.mp3 (loop while playing), win.mp3, lose.mp3
#   (music.mp3 is used if one of the two musics is missing)
#
# Run:  powershell -ExecutionPolicy Bypass -File .\claw_music.ps1
# Only test the sound (no HMI):  ... -File .\claw_music.ps1 -TestSound
# Stop: Ctrl+C
# ==============================================================

param(
    [string]$HmiIp  = "192.168.50.10",   # IP of the HMI (HMI-4f25)
    [int]   $Port   = 8000,              # MODBUS server port set in EasyBuilder
    [int]   $Unit   = 1,                 # station number of the MODBUS server
    [int]   $LwAddr = 200,               # LW with the game state (LW+1 = level, LW+2 = PLAY count)
    [int]   $PollMs = 300,
    [switch]$TestSound
)

# ---------- audio (Windows built-in media player, no extra program) ----------
Add-Type -AssemblyName PresentationCore
$folder    = Split-Path -Parent $MyInvocation.MyCommand.Path
$easyFile  = Join-Path $folder "music_easy.mp3"
$hardFile  = Join-Path $folder "music_hard.mp3"
$musicFile = Join-Path $folder "music.mp3"
$winFile   = Join-Path $folder "win.mp3"
$loseFile  = Join-Path $folder "lose.mp3"

$music = New-Object System.Windows.Media.MediaPlayer
$music.Volume = 0.8
$fx = New-Object System.Windows.Media.MediaPlayer
$fx.Volume = 1.0
$script:nowPlaying = ""

function Start-Music([int]$level) {
    if ($level -eq 1) { $file = $hardFile } else { $file = $easyFile }
    if (-not (Test-Path $file)) { $file = $musicFile }
    if (-not (Test-Path $file)) { Write-Host "No music file found in $folder"; return }
    if ($script:nowPlaying -eq $file) { return }            # already playing it
    $music.Open([Uri]$file)
    $music.Play()
    $script:nowPlaying = $file
    Write-Host "  music: $(Split-Path -Leaf $file)"
}
function Stop-Music {
    $music.Stop()
    $script:nowPlaying = ""
}
function Play-Fx($file) {
    if (Test-Path $file) {
        $fx.Open([Uri]$file)
        $fx.Play()
        Write-Host "  sound: $(Split-Path -Leaf $file)"
    } else { Write-Host "  $file not found" }
}
# loop the music: when it reaches the end, start it again
function Keep-Looping {
    if ($script:nowPlaying -ne "" -and $music.NaturalDuration.HasTimeSpan) {
        if ($music.Position -ge $music.NaturalDuration.TimeSpan) {
            $music.Position = [TimeSpan]::Zero
            $music.Play()
        }
    }
}

# ---------- sound test only ----------
if ($TestSound) {
    Write-Host "Sound test: music_easy 4 s, music_hard 4 s, win, lose"
    Start-Music 0; Start-Sleep 4; Stop-Music
    Start-Music 1; Start-Sleep 4; Stop-Music
    Play-Fx $winFile;  Start-Sleep 3
    Play-Fx $loseFile; Start-Sleep 3
    Write-Host "Done"
    return
}

# ---------- MODBUS TCP (read holding registers, function 03) ----------
$script:client = $null
$script:stream = $null
$script:tid = 0

function Connect-Hmi {
    try {
        $script:client = New-Object System.Net.Sockets.TcpClient
        $script:client.Connect($HmiIp, $Port)
        $script:stream = $script:client.GetStream()
        $script:stream.ReadTimeout = 2000
        Write-Host "Connected to the HMI $HmiIp`:$Port"
        return $true
    } catch {
        Write-Host "Can't connect to the HMI ($HmiIp`:$Port), trying again..."
        $script:stream = $null
        return $false
    }
}

function Read-Registers([int]$addr, [int]$count) {
    $script:tid = ($script:tid + 1) % 65536
    $req = [byte[]](
        [byte]($script:tid -shr 8), [byte]($script:tid -band 0xFF),   # transaction id
        0, 0, 0, 6,                                                   # protocol, length
        [byte]$Unit, 3,                                               # unit, function 03
        [byte]($addr -shr 8), [byte]($addr -band 0xFF),               # start address
        0, [byte]$count)                                              # quantity
    $script:stream.Write($req, 0, $req.Length)
    $buf = New-Object byte[] 64
    $n = $script:stream.Read($buf, 0, $buf.Length)
    if ($n -lt (9 + 2 * $count) -or $buf[7] -ne 3) {
        throw "Bad MODBUS answer ($n bytes, function $($buf[7]))"
    }
    $vals = @()
    for ($i = 0; $i -lt $count; $i++) {
        $vals += ([int]$buf[9 + 2 * $i] -shl 8) + [int]$buf[10 + 2 * $i]
    }
    return ,$vals
}

# ---------- main loop ----------
Write-Host "Claw machine music - Ctrl+C to stop"
$last = -1
$lastPlay = $null
$inGame = $false        # True only between PLAY and the end of that game
while ($true) {
    if ($script:stream -eq $null) {
        if (-not (Connect-Hmi)) { Start-Sleep -Seconds 2; continue }
    }
    try {
        $vals  = Read-Registers $LwAddr 3
        $state = $vals[0]
        $level = $vals[1]
        $play  = $vals[2]                     # +1 every time PLAY starts a game
    } catch {
        Write-Host "Lost the HMI: $($_.Exception.Message)"
        try { $script:client.Close() } catch {}
        $script:stream = $null
        Start-Sleep -Seconds 1
        continue
    }

    # PLAY was pressed (the counter changed): music right away
    if ($lastPlay -ne $null -and $play -ne $lastPlay) {
        Write-Host "PLAY pressed"
        $inGame = $true
        Start-Music $level
    }
    $lastPlay = $play

    if ($state -ne $last) {
        $lvlText = "EASY"; if ($level -eq 1) { $lvlText = "HARD" }
        Write-Host ("State {0} -> {1}   level {2}" -f $last, $state, $lvlText)
        switch ($state) {
            4 {                                      # WIN
                Stop-Music
                if ($inGame) { Play-Fx $winFile } else { Write-Host "  (demo: no sound)" }
                $inGame = $false
            }
            5 {                                      # MISS
                Stop-Music
                if ($inGame) { Play-Fx $loseFile } else { Write-Host "  (demo: no sound)" }
                $inGame = $false
            }
            0 { Stop-Music; $inGame = $false }       # press PLAY (MACHINE ON)
            6 { Stop-Music; $inGame = $false }       # machine OFF (END)
            default { }                              # 1, 2, 3: never START the music here
        }
        $last = $state
    }
    Keep-Looping
    Start-Sleep -Milliseconds $PollMs
}
