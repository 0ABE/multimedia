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
# Script to convert MP4 video files to GIF format using ffmpeg.
# It generates a palette for better color quality and applies dithering for smoother gradients.

# Function to display usage
usage() {
    echo "Usage: mp4-to-gif.sh input.mp4 [width]"
    echo ""
    echo "Parameters:"
    echo "  input.mp4    Source MP4 file to convert"
    echo "  width        Output width in pixels (default: 800)"
    echo ""
    echo "Examples:"
    echo "  mp4-to-gif.sh recording.mp4"
    echo "  mp4-to-gif.sh recording.mp4 640"
    exit 1
}

# Check for help flags or missing arguments
if [[ "$1" == "" || "$1" == "-h" || "$1" == "--help" ]]; then
    usage
fi

# Check if input file exists
if [[ ! -f "$1" ]]; then
    echo "Error: Input file not found"
    exit 1
fi

# Set variables
input="$1"
output="${1%.*}.gif"
width="${2:-800}"

echo "Converting $input to $output with width $width..."

# Generate a palette with more colors for better quality
ffmpeg -i "$input" -vf "fps=12,scale=$width:-1:flags=lanczos,palettegen=max_colors=256:stats_mode=full" palette.png

# Convert using the palette with compression
ffmpeg -i "$input" -i palette.png -lavfi "fps=12,scale=$width:-1:flags=lanczos [x]; [x][1:v] paletteuse=dither=floyd_steinberg:diff_mode=rectangle" -compression_level 9 "$output"

# Clean up temporary palette file
rm -f palette.png

echo "Conversion complete: $output"
