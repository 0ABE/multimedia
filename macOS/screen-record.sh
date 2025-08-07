#!/bin/zsh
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
# Script to record the screen using ffmpeg on macOS.

# Function to display usage
usage() {
    echo "Usage: screen-record.sh [device_index] [audio_device]"
    echo ""
    echo "Parameters:"
    echo "  device_index    Video device index (default: 1 for main display)"
    echo "  audio_device    Audio device (default: none, use 'default' for system audio)"
    echo ""
    echo "Examples:"
    echo "  screen-record.sh                    - Record main display, no audio"
    echo "  screen-record.sh 1 default         - Record main display with system audio"
    echo "  screen-record.sh 2 none            - Record secondary display, no audio"
    echo ""
    echo "To list available devices, run:"
    echo "  ffmpeg -f avfoundation -list_devices true -i \"\""
    echo ""
    echo "Press Q to stop recording when running"
    exit 1
}

# Check for help flags
if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    usage
fi

# Set default values
device_index="${1:-1}"
audio_device="${2:-none}"

# Set up audio input parameter
if [[ "$audio_device" == "none" ]]; then
    audio_input=""
    input_format="${device_index}:none"
else
    audio_input=""
    input_format="${device_index}:${audio_device}"
fi

echo "Recording macOS screen from device $device_index"
if [[ "$audio_device" != "none" ]]; then
    echo "Audio input: $audio_device"
else
    echo "No audio recording"
fi
echo "Press Q to stop recording"

# Generate timestamp
timestamp=$(date +"%Y%m%d_%H%M%S")

# Record screen using AVFoundation (macOS)
ffmpeg -f avfoundation -framerate 30 -i "$input_format" -c:v libx264 -preset ultrafast -pix_fmt yuv420p "recording_${timestamp}.mp4"

echo "Recording saved as recording_${timestamp}.mp4"
