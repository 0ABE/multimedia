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
REM This script records the screen using FFmpeg on Windows.

if "%~1"=="/?" goto :usage
if "%~1"=="-h" goto :usage
if "%~1"=="--help" goto :usage

set "x=0"
set "y=0"
set "width=1920"
set "height=1080"

REM Set the audio device name here
REM You may need to run ffmpeg -list_devices true -f dshow -i dummy
set "audio=What U Hear (Sound Blaster Recon3Di)"

if not "%~1"=="" set "x=%~1"
if not "%~2"=="" set "y=%~2"
if not "%~3"=="" set "width=%~3"
if not "%~4"=="" set "height=%~4"

echo Recording screen at position (%x%,%y%) with size %width%x%height% with audio
echo Press Q to stop recording

set TIMESTAMP=%DATE:~10,4%%DATE:~4,2%%DATE:~7,2%_%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%

ffmpeg -f gdigrab -framerate 30 -offset_x %x% -offset_y %y% -video_size %width%x%height% -i desktop -f dshow -i audio="%audio%" -c:v libx264 -preset ultrafast -pix_fmt yuv420p -c:a aac -b:a 128k "recording_%TIMESTAMP%.mp4"

echo Recording saved as recording_%TIMESTAMP%.mp4
pause
goto :eof

:usage
echo Usage: screen-record.bat [x] [y] [width] [height]
echo.
echo Parameters:
echo   x        Screen X coordinate (default: 0)
echo   y        Screen Y coordinate (default: 0)
echo   width    Recording width in pixels (default: 1920)
echo   height   Recording height in pixels (default: 1080)
echo.
echo Examples:
echo   screen-record.bat            - Records at 0,0 with size 1920x1080
echo   screen-record.bat 100 50     - Records at 100,50 with size 1920x1080
echo   screen-record.bat 0 0 800 600  - Records at 800x600
echo.
echo Press Q to stop recording when running
exit /b 1
