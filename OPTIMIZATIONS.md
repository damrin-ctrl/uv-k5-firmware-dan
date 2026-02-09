# UV-K5 Firmware Optimizations for Dan

## 🎯 Project Overview
Custom build system and optimizations for the egzumer UV-K5 firmware tailored to Dan's needs.

## 📁 Files Created

### 1. `build.sh` - Build Automation Script
A comprehensive build helper that provides:
- **Profile-based builds** - Pre-configured feature sets for different use cases
- **Size analysis** - Check if firmware fits before flashing
- **Quick commands** - Easy build/test cycle

**Usage:**
```bash
./build.sh profile optimized    # Apply optimized feature set
./build.sh build                # Build the firmware
./build.sh analyze              # Check build size
./build.sh size-check           # Verify it fits in flash
```

### 2. `size_estimator.py` - Feature Size Calculator
Estimates flash space usage before building:

**Commands:**
```bash
python3 size_estimator.py profiles              # List all profiles
python3 size_estimator.py profile optimized     # Analyze specific profile
python3 size_estimator.py features              # List all features with sizes
python3 size_estimator.py compare               # Compare all profiles
```

## 🔧 Dan's Optimized Profile

Your custom "optimized" profile includes:

| Feature | Purpose | Size |
|---------|---------|------|
| AM_FIX | Better AM reception | +1,200B |
| SPECTRUM | Spectrum analyzer | +2,800B |
| SCAN_RANGES | Custom scan ranges | +800B |
| FASTER_CHANNEL_SCAN | Quick scanning | +400B |
| RSSI_BAR | Signal strength meter | +300B |
| AUDIO_BAR | TX audio meter | +400B |
| WIDE_RX | 18MHz-1300MHz RX | +400B |
| DTMF_CALLING | DTMF functions | +2,000B |
| BIG_FREQ | Large frequency display | +400B |
| CUSTOM_MENU_LAYOUT | Better menu UI | +800B |
| BLMIN_TMP_OFF | Backlight control | +150B |
| And more... | | |

**Estimated size:** 58,600 bytes (98.7% of flash) - fits with ~792 bytes to spare!

## 📊 Available Profiles

| Profile | Size | Remaining | Best For |
|---------|------|-----------|----------|
| **optimized** | 58,600 | 792 | Dan's balanced build |
| repeater | 54,650 | 4,742 | Repeater operators |
| gmrs | 56,950 | 2,442 | GMRS/FRS users |
| scanner | 58,450 | 942 | Spectrum/scanning |
| ham | 60,950 | -1,558 | ❌ Too large |
| emergency | 68,050 | -8,658 | ❌ Too large |

## 🚀 Next Steps to Complete Setup

### Option 1: Install ARM Toolchain (Local Build)
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install gcc-arm-none-eabi binutils-arm-none-eabi

# Then build:
./build.sh profile optimized
make clean && make -j$(nproc)
```

### Option 2: Use Docker (Recommended - Smaller Binaries)
```bash
# Install Docker
sudo apt install docker.io
sudo usermod -aG docker $USER
# Log out and back in

# Build with Docker
./compile-with-docker.sh
```

### Option 3: GitHub Codespaces (Easiest)
1. Push this repo to GitHub
2. Open in GitHub Codespaces
3. Run: `./compile-with-docker.sh`

## 🔨 Build Commands

Once toolchain is installed:

```bash
# Quick build with optimized profile
cd ~/workspace/uv-k5-firmware
./build.sh profile optimized
./build.sh build

# Manual build with custom settings
make clean
ENABLE_SPECTRUM=1 ENABLE_AM_FIX=1 make -j$(nproc)

# Check size
ls -la compiled-firmware/firmware.packed.bin
```

## 📡 Flashing the Firmware

Use the [online flasher](https://egzumer.github.io/uvtools):
1. Connect radio via USB cable
2. Turn on radio while holding PTT + side button (enter flash mode)
3. Open the flasher website
4. Select `firmware.packed.bin`
5. Flash!

## 🎛️ Potential Code Optimizations

Future improvements to explore:

1. **Spectrum Analyzer Compression**
   - Optimize drawing routines
   - Reduce buffer sizes
   - Simplify peak detection

2. **Menu System Cleanup**
   - Consolidate menu handlers
   - Remove redundant code
   - Optimize string storage

3. **Audio Processing**
   - Optimize AM fix algorithms
   - Reduce sample buffer sizes
   - Inline small functions

4. **Compiler Optimizations**
   - `-flto` (Link Time Optimization) already enabled
   - Try `-Oz` instead of `-Os` with clang
   - Dead code elimination

5. **Feature Trade-offs**
   - Remove DTMF_CALLING (+2KB) if not needed
   - Remove AUDIO_BAR (+400B) to save space
   - Disable WIDE_RX (+400B) for standard bands only

## 📈 Size Analysis

Current optimized profile leaves ~792 bytes free. If you need more space:
- Remove AUDIO_BAR: +400 bytes
- Remove DTMF_CALLING: +2,000 bytes  
- Remove CUSTOM_MENU_LAYOUT: +800 bytes
- Remove SCAN_RANGES: +800 bytes

Or add:
- ENABLE_FMRADIO (+2,500B) - would need to remove something else
- ENABLE_NOAA (+1,800B) - for weather alerts

## 🔗 Resources

- [Original Firmware](https://github.com/egzumer/uv-k5-firmware-custom)
- [Online Flasher](https://egzumer.github.io/uvtools)
- [Wiki/Manual](https://github.com/egzumer/uv-k5-firmware-custom/wiki)

---

*Built for Dan's UV-K5 - February 2026*
