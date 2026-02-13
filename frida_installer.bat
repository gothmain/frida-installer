@echo off
cd /d "%~dp0"

cls
echo.
type ascii.txt
echo.
echo.

echo Checking root...
choice /c yn /m "Is your device rooted? "
if errorlevel 2 goto noroot
if errorlevel 1 goto rooted

:noroot
echo You have to root your device before using this script
pause
exit

:rooted
echo Starting ADB...
adb start-server
adb wait-for-device
echo Found device

echo Killing old frida...
adb shell "su -c 'pkill -9 frida-server 2>/dev/null'"
timeout /t 2 /nobreak > nul

if not exist "frida-server_17.5.2" (
    echo Error: Missing frida-server_17.5.2
    echo Make sure frida-server_17.5.2 is in the same folder as this script
    pause
    exit /b 1
)

echo Frida install...
adb push frida-server_17.5.2 /data/local/tmp/frida-server

if errorlevel 1 (
    echo Failed to push frida-server to device
    pause
    exit /b 1
)

echo Execution rights...
adb shell "su -c 'chmod 755 /data/local/tmp/frida-server'"

echo Starting Frida...
adb shell "su -c '/data/local/tmp/frida-server &'"

echo Frida is started
echo.

timeout /t 3 /nobreak > nul
echo Process check...
adb shell "ps | grep frida"
echo.

echo Done! Press any key to exit...
pause > nul