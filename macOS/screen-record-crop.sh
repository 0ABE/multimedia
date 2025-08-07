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
# Script to record the screen with cropping using ffmpeg on macOS.

# Function to display usage
usage() {
    echo "Usage: screen-record-crop.sh [device_index] [x] [y] [width] [height] [audio_device]"
    echo ""
    echo "Parameters:"
    echo "  device_index    Video device index (default: 1 for main display)"
    echo "  x              Crop X coordinate (default: 0)"
    echo "  y              Crop Y coordinate (default: 0)" 
    echo "  width          Crop width in pixels (default: full width)"
    echo "  height         Crop height in pixels (default: full height)"
    echo "  audio_device   Audio device (default: none, use 'default' for system audio)"
    echo ""
    echo "Examples:"
    echo "  screen-record-crop.sh                           - Record full screen"
    echo "  screen-record-crop.sh 1 100 50 800 600         - Record 800x600 area at 100,50"
    echo "  screen-record-crop.sh 1 0 0 1920 1080 default  - Record 1920x1080 with audio"
    echo ""
    echo "To list available devices, run:"
    echo "  ffmpeg -f avfoundation -list_devices true -i \"\""
    echo ""
    echo "Note: Cropping is done via post-processing filter, not capture area"
    echo "Press Q to stop recording when running"
    exit 1
}

# Check for help flags
if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    usage
fi

# Set default values
device_index="${1:-1}"
crop_x="${2:-0}"
crop_y="${3:-0}"
crop_width="${4:-}"
crop_height="${5:-}"
audio_device="${6:-none}"

# Set up audio input parameter
if [[ "$audio_device" == "none" ]]; then
    input_format="${device_index}:none"
else
    input_format="${device_index}:${audio_device}"
fi

# Set up crop filter if dimensions are provided
crop_filter=""
if [[ -n "$crop_width" && -n "$crop_height" ]]; then
    crop_filter="-vf crop=${crop_width}:${crop_height}:${crop_x}:${crop_y}"
    echo "Recording macOS screen from device $device_index with crop ${crop_width}x${crop_height} at ${crop_x},${crop_y}"
else
    echo "Recording full macOS screen from device $device_index"
fi

if [[ "$audio_device" != "none" ]]; then
    echo "Audio input: $audio_device"
else
    echo "No audio recording"
fi
echo "Press Q to stop recording"

# Generate timestamp
timestamp=$(date +"%Y%m%d_%H%M%S")

# Record screen using AVFoundation (macOS) with optional cropping
if [[ -n "$crop_filter" ]]; then
    ffmpeg -f avfoundation -framerate 30 -i "$input_format" $crop_filter -c:v libx264 -preset ultrafast -pix_fmt yuv420p "recording_${timestamp}.mp4"
else
    ffmpeg -f avfoundation -framerate 30 -i "$input_format" -c:v libx264 -preset ultrafast -pix_fmt yuv420p "recording_${timestamp}.mp4"
fi

echo "Recording saved as recording_${timestamp}.mp4"
