# Multimedia Scripts

A collection of cross-platform scripts for screen recording and MP4 to GIF conversion.

## Overview

This repository contains scripts for two main functions:
1. **Screen Recording**: Capture screen recordings in MP4 format
2. **MP4 to GIF Conversion**: Convert MP4 files to optimized GIF format

Both functionalities are available for Windows (batch files), Linux (bash scripts), and macOS (zsh scripts).

## Directory Structure

```
multimedia/
├── win64/
│   ├── mp4-to-gif.bat         # Windows MP4 to GIF converter
│   └── screen-record.bat      # Windows screen recorder
├── linux/
│   ├── mp4-to-gif.sh          # Linux MP4 to GIF converter
│   └── screen-record.sh       # Linux screen recorder
├── macOS/
│   ├── mp4-to-gif.sh          # macOS MP4 to GIF converter
│   ├── screen-record.sh       # macOS screen recorder
│   └── screen-record-crop.sh  # macOS screen recorder with cropping
├── LICENSE
└── README.md
```

## Prerequisites

Both platforms require **FFmpeg** to be installed and available in the system PATH.

### Installing FFmpeg

**Windows:**
- Download from [ffmpeg.org](https://ffmpeg.org/download.html)
- Add to system PATH

**Linux:**
```bash
# Ubuntu/Debian
sudo apt update && sudo apt install ffmpeg

# CentOS/RHEL/Fedora
sudo dnf install ffmpeg
# or
sudo yum install ffmpeg
```

**macOS:**
```bash
# Using Homebrew (recommended)
brew install ffmpeg

# Using MacPorts
sudo port install ffmpeg
```

**Note:** macOS scripts use zsh (default shell in macOS Catalina+) instead of bash.

## Usage

### Screen Recording

**Windows:**
```cmd
win64\screen-record.bat [x] [y] [width] [height]
```

**Linux:**
```bash
linux/screen-record.sh [x] [y] [width] [height]
```

**macOS:**
```bash
# Basic screen recording
macOS/screen-record.sh [device_index] [audio_device]

# Screen recording with cropping
macOS/screen-record-crop.sh [device_index] [x] [y] [width] [height] [audio_device]
```

#### Parameters:

**Windows/Linux:**
- `x`: Screen X coordinate (default: 0)
- `y`: Screen Y coordinate (default: 0)
- `width`: Recording width in pixels (default: 1920)
- `height`: Recording height in pixels (default: 1080)

**macOS:**
- `device_index`: Video device index (default: 1 for main display)
- `audio_device`: Audio device (default: none, use 'default' for system audio)
- `x`, `y`, `width`, `height`: Crop coordinates (only for screen-record-crop.sh)

#### Examples:

**Windows/Linux:**
```bash
# Record full screen (1920x1080)
./screen-record.sh

# Record from position 100,50 with default size
./screen-record.sh 100 50

# Record 800x600 area from top-left corner
./screen-record.sh 0 0 800 600
```

**macOS:**
```bash
# List available devices first
ffmpeg -f avfoundation -list_devices true -i ""

# Record main display, no audio
./screen-record.sh

# Record main display with system audio
./screen-record.sh 1 default

# Record secondary display
./screen-record.sh 2 none

# Record cropped area (800x600 at position 100,50)
./screen-record-crop.sh 1 100 50 800 600
```

**Output:** `recording_YYYYMMDD_HHMMSS.mp4`

### MP4 to GIF Conversion

**Windows:**
```cmd
win64\mp4-to-gif.bat input.mp4 [width]
```

**Linux:**
```bash
linux/mp4-to-gif.sh input.mp4 [width]
```

**macOS:**
```bash
macOS/mp4-to-gif.sh input.mp4 [width]
```

#### Parameters:
- `input.mp4`: Source MP4 file to convert
- `width`: Output width in pixels (default: 800)

#### Examples:
```bash
# Convert with default 800px width
./mp4-to-gif.sh recording.mp4

# Convert with custom 640px width
./mp4-to-gif.sh recording.mp4 640
```

**Output:** `[filename].gif` (same name as input, different extension)

## Features

### Screen Recording
- Cross-platform screen capture
- Customizable recording area and position
- Timestamped output files
- H.264 encoding with ultrafast preset
- Press 'Q' to stop recording

### MP4 to GIF Conversion
- Optimized GIF output with custom palette generation
- Configurable output width (height auto-calculated)
- 12 FPS for smaller file sizes
- Floyd-Steinberg dithering for better quality
- Maximum 128 colors for compression
- Automatic cleanup of temporary files

## Technical Details

### Platform Differences

| Feature | Windows | Linux | macOS |
|---------|---------|-------|-------|
| Screen Capture | `gdigrab` | `x11grab` | `avfoundation` |
| Display Format | `desktop` | `:0.0+x,y` | `device_index:audio_device` |
| Timestamp | `%DATE%_%TIME%` | `date +"%Y%m%d_%H%M%S"` | `date +"%Y%m%d_%H%M%S"` |
| File Operations | `del` | `rm` | `rm` |
| Audio Support | No | No | Yes (system/mic) |
| Cropping Method | Capture-time | Capture-time | Post-processing filter |

### FFmpeg Parameters Used

**Screen Recording:**
- Format: H.264 (libx264)
- Preset: ultrafast (for real-time recording)
- Pixel Format: yuv420p (wide compatibility)
- Frame Rate: 30 FPS (Windows/Linux/macOS)

**GIF Conversion:**
- Frame Rate: 12 FPS (reduced for smaller files)
- Palette: Custom generated with max 128 colors
- Scaling: Lanczos algorithm for quality
- Dithering: Floyd-Steinberg for smooth gradients
- Compression: Level 9 (maximum)

## Troubleshooting

### Common Issues

1. **"ffmpeg not found"**
   - Ensure FFmpeg is installed and in system PATH
   - Test with `ffmpeg -version`

2. **Permission denied (Linux/macOS)**
   - Make scripts executable: `chmod +x *.sh`

3. **Display not found (Linux)**
   - Ensure you're running in a graphical environment
   - Check display with `echo $DISPLAY`

4. **Screen recording permission denied (macOS)**
   - Grant screen recording permissions in System Preferences > Security & Privacy > Privacy > Screen Recording
   - Add Terminal or your terminal app to the allowed list

5. **No devices found (macOS)**
   - List available devices: `ffmpeg -f avfoundation -list_devices true -i ""`
   - Ensure you're using the correct device index

6. **Large file sizes**
   - Reduce recording area or duration
   - For GIFs, use smaller width parameter

7. **Shell compatibility (macOS)**
   - macOS scripts use zsh (default in macOS Catalina+)
   - If you get "zsh: command not found", ensure zsh is installed
   - Alternatively, you can run with bash: `bash macOS/script-name.sh`

### Performance Tips

- Use smaller recording areas for better performance
- For GIFs, widths of 400-800px are usually optimal
- Recording duration affects GIF file size significantly
- Consider recording at lower frame rates for longer content

## License

This work is licensed under the Universal Permissive License (UPL), Version 1.0. See the [LICENSE](LICENSE) file for details.
