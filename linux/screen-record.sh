#!/bin/bash
# 
#  .d8888b.        d8888 888888b.   8888888888
# d88P  Y88b      d88888 888  "88b  888
# 888    888     d88P888 888  .88P  888
# 888    888    d88P 888 8888888K.  8888888
# 888    888   d88P  888 888  "Y88b 888
# 888    888  d88P   888 888    888 888
# Y88b  d88P d8888888888 888   d88P 888
#  "Y8888P" d88P     888 8888888P"  8888888888
# 
# Copyright (c) 2025, Abe Mishler
# Licensed under the Universal Permissive License v 1.0
# as shown at https://oss.oracle.com/licenses/upl/.
# 
# Script to record the screen using ffmpeg on Linux.

# Function to display usage
usage() {
    echo "Usage: screen-record.sh [x] [y] [width] [height]"
    echo ""
    echo "Parameters:"
    echo "  x        Screen X coordinate (default: 0)"
    echo "  y        Screen Y coordinate (default: 0)"
    echo "  width    Recording width in pixels (default: 1920)"
    echo "  height   Recording height in pixels (default: 1080)"
    echo ""
    echo "Examples:"
    echo "  screen-record.sh            - Records at 0,0 with size 1920x1080"
    echo "  screen-record.sh 100 50     - Records at 100,50 with size 1920x1080"
    echo "  screen-record.sh 0 0 800 600  - Records at 800x600"
    echo ""
    echo "Press Q to stop recording when running"
    exit 1
}

# Check for help flags
if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    usage
fi

# Set default values
x="${1:-0}"
y="${2:-0}"
width="${3:-1920}"
height="${4:-1080}"

echo "Recording screen at position ($x,$y) with size ${width}x${height}"
echo "Press Q to stop recording"

# Generate timestamp
timestamp=$(date +"%Y%m%d_%H%M%S")

# Record screen using X11grab (Linux equivalent of gdigrab)
ffmpeg -f x11grab -framerate 30 -video_size "${width}x${height}" -i ":0.0+${x},${y}" -c:v libx264 -preset ultrafast -pix_fmt yuv420p "recording_${timestamp}.mp4"

echo "Recording saved as recording_${timestamp}.mp4"
