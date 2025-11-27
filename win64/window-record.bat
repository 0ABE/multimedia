@echo off
setlocal enabledelayedexpansion

REM 
REM  .d8888b.        d8888 888888b.   8888888888
REM d88P  Y88b      d88888 888  "88b  888
REM 888    888     d88P888 888  .88P  888
REM 888    888    d88P 888 8888888K.  8888888
REM 888    888   d88P  888 888  "Y88b 888
REM 888    888  d88P   888 888    888 888
REM Y88b  d88P d8888888888 888   d88P 888
REM  "Y8888P" d88P     888 8888888P"  8888888888
REM 
REM Copyright (c) 2025, Abe Mishler
REM Licensed under the Universal Permissive License v 1.0
REM as shown at https://oss.oracle.com/licenses/upl/.
REM 
REM This script records a specific window using FFmpeg on Windows.
REM It uses PowerShell to get the active window dimensions.

if "%~1"=="/?" goto :usage
if "%~1"=="-h" goto :usage
if "%~1"=="--help" goto :usage

REM Set the audio device name here
REM You may need to run ffmpeg -list_devices true -f dshow -i dummy
set "audio=What U Hear (Sound Blaster Recon3Di)"

echo.
echo ========================================
echo   Active Window Screen Recorder
echo ========================================
echo.
echo Instructions:
echo   1. Press any key to start the countdown
echo   2. You have 5 seconds to click on the window you want to record
echo   3. Keep that window active/focused
echo   4. Recording will start automatically
echo   5. Press Q in the FFmpeg window to stop
echo.
pause

echo.
echo You have 5 seconds to click and focus on your target window NOW!
echo.
timeout /t 5

REM Get the active window position and size using PowerShell
for /f "tokens=1-4 delims=," %%a in ('powershell -ExecutionPolicy Bypass -File "%~dp0get-window-rect.ps1"') do (
    set "left=%%a"
    set "top=%%b"
    set "right=%%c"
    set "bottom=%%d"
)

REM Calculate width and height
set /a "width=right-left"
set /a "height=bottom-top"

REM Adjust for Windows invisible borders and shadows (typically 7-8 pixels on each side)
REM This trims the shadow effects and captures only the actual window content
set /a "left=left+8"
set /a "top=top+8"
set /a "width=width-16"
set /a "height=height-16"

REM Remove title bar (typically 30-32 pixels, adjusting for 25)
set /a "top=top+25"
set /a "height=height-25"

REM Ensure dimensions are divisible by 2 (required by FFmpeg)
set /a "width=width - (width %% 2)"
set /a "height=height - (height %% 2)"

REM Validate dimensions
if not defined left (
    echo Error: Could not detect window
    pause
    exit /b 1
)

if %width% LEQ 0 (
    echo Error: Invalid window dimensions detected
    echo Width: %width%, Height: %height%
    pause
    exit /b 1
)

if %height% LEQ 0 (
    echo Error: Invalid window dimensions detected
    echo Width: %width%, Height: %height%
    pause
    exit /b 1
)

echo.
echo Detected window:
echo   Position: (%left%, %top%)
echo   Size: %width%x%height%
echo.
echo Starting recording in 2 seconds with audio...
echo Press Q to stop recording
timeout /t 2 /nobreak > nul

set TIMESTAMP=%DATE:~10,4%%DATE:~4,2%%DATE:~7,2%_%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%

ffmpeg -f gdigrab -framerate 30 -offset_x %left% -offset_y %top% -video_size %width%x%height% -i desktop -f dshow -i audio="%audio%" -c:v libx264 -preset ultrafast -pix_fmt yuv420p -c:a aac -b:a 128k "recording_%TIMESTAMP%.mp4"

echo.
echo Recording saved as recording_%TIMESTAMP%.mp4
pause
goto :eof

:usage
echo Usage: screen-record-window.bat
echo.
echo This script automatically detects and records the active window.
echo.
echo Instructions:
echo   1. Run this script
echo   2. Click on the window you want to record when prompted
echo   3. Return to this window and wait
echo   4. Recording will start automatically
echo   5. Press Q in the FFmpeg window to stop recording
echo.
echo The recording will be saved with a timestamp in the current directory.
exit /b 1
