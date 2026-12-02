@echo off
rem Starts two copies on this PC for a System Link / co-op test (127.0.0.1 and 127.0.0.2), verbose logs
cd /d "%~dp0out\build\release"
set XBE_LOG=info
start "GR2 host" cmd /c ""%~dp0out\build\release\GhostRecon2.exe" --instance 1 > "%~dp0run_log_1.txt" 2>&1"
timeout /t 3 /nobreak > nul
start "GR2 client" cmd /c ""%~dp0out\build\release\GhostRecon2.exe" --instance 2 > "%~dp0run_log_2.txt" 2>&1"
