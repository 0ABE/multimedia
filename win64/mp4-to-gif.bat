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
REM This script converts an MP4 video file to a GIF using FFmpeg.
REM It generates a palette for better color quality and applies dithering for smoother gradients.

@echo off
if "%~1"=="" goto :usage
if "%~1"=="/?" goto :usage
if "%~1"=="-h" goto :usage
if "%~1"=="--help" goto :usage

if not exist "%~1" (
    echo Error: Input file not found
    exit /b 1
)

set "input=%~1"
set "output=%~n1.gif"
set "width=800"
set "fps=12"

if not "%~2"=="" (
    set "width=%~2"
)

if not "%~3"=="" (
    set "fps=%~3"
)

REM Generate a palette with more colors for better quality
ffmpeg -i "%input%" -vf "fps=%fps%,scale=%width%:-1:flags=lanczos,palettegen=max_colors=256:stats_mode=full" palette.png

REM Convert using the palette with compression
ffmpeg -i "%input%" -i palette.png -lavfi "fps=%fps%,scale=%width%:-1:flags=lanczos [x]; [x][1:v] paletteuse=dither=floyd_steinberg:diff_mode=rectangle" -compression_level 9 "%output%"

del palette.png

echo Conversion complete: %output%
pause
goto :eof

:usage
echo Usage: mp4-to-gif.bat input.mp4 [width] [fps]
echo.
echo Parameters:
echo   input.mp4    Source MP4 file to convert
echo   width        Output width in pixels (default: 800)
echo   fps          Frames per second (default: 12)
echo.
echo Examples:
echo   mp4-to-gif.bat recording.mp4
echo   mp4-to-gif.bat recording.mp4 640
echo   mp4-to-gif.bat recording.mp4 640 15
exit /b 1
