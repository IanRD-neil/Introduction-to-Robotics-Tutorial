@echo off
rem Double-click to start the claw machine music (keep this window open)
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0claw_music.ps1"
pause
