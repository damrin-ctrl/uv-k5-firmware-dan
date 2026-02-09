#!/bin/bash
# UV-K5 Firmware Optimization Build Script
# This script helps optimize the egzumer UV-K5 firmware build

set -e

FIRMWARE_DIR="/home/magus/.openclaw/workspace/uv-k5-firmware"
BUILD_DIR="$FIRMWARE_DIR/compiled-firmware"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

show_help() {
    echo "UV-K5 Firmware Optimizer"
    echo ""
    echo "Usage: $0 [command] [options]"
    echo ""
    echo "Commands:"
    echo "  build              Build firmware with current settings"
    echo "  build-optimized    Build with size-optimized settings"
    echo "  build-max          Build with maximum features that fit"
    echo "  build-minimal      Build minimal firmware for max space"
    echo "  analyze            Analyze current build size"
    echo "  size-check         Check if firmware fits in flash (60KB limit)"
    echo "  profile [name]     Use predefined feature profile"
    echo "  edit-features      Open Makefile to edit features"
    echo ""
    echo "Profiles:"
    echo "  optimized         Dan's optimized build - best features that fit"
    echo "  scanner           Optimized for scanner use (spectrum, fast scan)"
    echo "  repeater          Repeater operator focused"
    echo "  emergency         Emergency communications focused"
    echo "  gmrs              GMRS/FRS focused"
    echo "  ham               General ham radio use"
    echo ""
    echo "Examples:"
    echo "  $0 build-optimized"
    echo "  $0 profile scanner"
    echo "  $0 analyze"
}

# Flash size limit in bytes (60KB - 2KB for bootloader = 58KB for firmware)
FLASH_LIMIT=59392

analyze_size() {
    echo -e "${BLUE}=== Build Size Analysis ===${NC}"
    
    if [ ! -f "$BUILD_DIR/firmware.packed.bin" ]; then
        echo -e "${RED}No firmware found. Run build first.${NC}"
        return 1
    fi
    
    SIZE=$(stat -c%s "$BUILD_DIR/firmware.packed.bin" 2>/dev/null || stat -f%z "$BUILD_DIR/firmware.packed.bin")
    PERCENT=$((SIZE * 100 / FLASH_LIMIT))
    REMAINING=$((FLASH_LIMIT - SIZE))
    
    echo "Firmware size: $SIZE bytes"
    echo "Flash limit:   $FLASH_LIMIT bytes"
    echo "Used:          $PERCENT%"
    echo "Remaining:     $REMAINING bytes"
    
    if [ $SIZE -gt $FLASH_LIMIT ]; then
        echo -e "${RED}⚠️  FIRMWARE TOO LARGE! Over by $((SIZE - FLASH_LIMIT)) bytes${NC}"
        return 1
    elif [ $PERCENT -gt 95 ]; then
        echo -e "${YELLOW}⚠️  Warning: Flash nearly full (${PERCENT}%)${NC}"
    else
        echo -e "${GREEN}✓ Size OK - ${REMAINING} bytes available for more features${NC}"
    fi
}

apply_profile() {
    local profile=$1
    local makefile="$FIRMWARE_DIR/Makefile"
    
    echo -e "${BLUE}Applying profile: $profile${NC}"
    
    case $profile in
        optimized)
            # Dan's optimized build - best features that fit
            sed -i 's/ENABLE_AIRCOPY.*=.*/ENABLE_AIRCOPY ?= 0/' $makefile
            sed -i 's/ENABLE_FMRADIO.*=.*/ENABLE_FMRADIO ?= 0/' $makefile
            sed -i 's/ENABLE_NOAA.*=.*/ENABLE_NOAA ?= 0/' $makefile
            sed -i 's/ENABLE_VOICE.*=.*/ENABLE_VOICE ?= 0/' $makefile
            sed -i 's/ENABLE_ALARM.*=.*/ENABLE_ALARM ?= 0/' $makefile
            sed -i 's/ENABLE_TX1750.*=.*/ENABLE_TX1750 ?= 0/' $makefile
            sed -i 's/ENABLE_PWRON_PASSWORD.*=.*/ENABLE_PWRON_PASSWORD ?= 0/' $makefile
            sed -i 's/ENABLE_FLASHLIGHT.*=.*/ENABLE_FLASHLIGHT ?= 1/' $makefile
            sed -i 's/ENABLE_AM_FIX.*=.*/ENABLE_AM_FIX ?= 1/' $makefile
            sed -i 's/ENABLE_SPECTRUM.*=.*/ENABLE_SPECTRUM ?= 1/' $makefile
            sed -i 's/ENABLE_FASTER_CHANNEL_SCAN.*=.*/ENABLE_FASTER_CHANNEL_SCAN ?= 1/' $makefile
            sed -i 's/ENABLE_SCAN_RANGES.*=.*/ENABLE_SCAN_RANGES ?= 1/' $makefile
            sed -i 's/ENABLE_RSSI_BAR.*=.*/ENABLE_RSSI_BAR ?= 1/' $makefile
            sed -i 's/ENABLE_AUDIO_BAR.*=.*/ENABLE_AUDIO_BAR ?= 1/' $makefile
            sed -i 's/ENABLE_WIDE_RX.*=.*/ENABLE_WIDE_RX ?= 1/' $makefile
            sed -i 's/ENABLE_BLMIN_TMP_OFF.*=.*/ENABLE_BLMIN_TMP_OFF ?= 1/' $makefile
            sed -i 's/ENABLE_BIG_FREQ.*=.*/ENABLE_BIG_FREQ ?= 1/' $makefile
            sed -i 's/ENABLE_SMALL_BOLD.*=.*/ENABLE_SMALL_BOLD ?= 1/' $makefile
            sed -i 's/ENABLE_CUSTOM_MENU_LAYOUT.*=.*/ENABLE_CUSTOM_MENU_LAYOUT ?= 1/' $makefile
            sed -i 's/ENABLE_KEEP_MEM_NAME.*=.*/ENABLE_KEEP_MEM_NAME ?= 1/' $makefile
            sed -i 's/ENABLE_NO_CODE_SCAN_TIMEOUT.*=.*/ENABLE_NO_CODE_SCAN_TIMEOUT ?= 1/' $makefile
            sed -i 's/ENABLE_SQUELCH_MORE_SENSITIVE.*=.*/ENABLE_SQUELCH_MORE_SENSITIVE ?= 1/' $makefile
            sed -i 's/ENABLE_COPY_CHAN_TO_VFO.*=.*/ENABLE_COPY_CHAN_TO_VFO ?= 1/' $makefile
            sed -i 's/ENABLE_DTMF_CALLING.*=.*/ENABLE_DTMF_CALLING ?= 1/' $makefile
            echo -e "${GREEN}✓ Optimized profile applied${NC}"
            ;;
            
        scanner)
            # Optimized for scanning/spectrum analysis
            sed -i 's/ENABLE_AIRCOPY.*=.*/ENABLE_AIRCOPY ?= 0/' $makefile
            sed -i 's/ENABLE_FMRADIO.*=.*/ENABLE_FMRADIO ?= 0/' $makefile
            sed -i 's/ENABLE_NOAA.*=.*/ENABLE_NOAA ?= 0/' $makefile
            sed -i 's/ENABLE_VOICE.*=.*/ENABLE_VOICE ?= 0/' $makefile
            sed -i 's/ENABLE_ALARM.*=.*/ENABLE_ALARM ?= 0/' $makefile
            sed -i 's/ENABLE_TX1750.*=.*/ENABLE_TX1750 ?= 0/' $makefile
            sed -i 's/ENABLE_PWRON_PASSWORD.*=.*/ENABLE_PWRON_PASSWORD ?= 0/' $makefile
            sed -i 's/ENABLE_FLASHLIGHT.*=.*/ENABLE_FLASHLIGHT ?= 0/' $makefile
            sed -i 's/ENABLE_AM_FIX.*=.*/ENABLE_AM_FIX ?= 1/' $makefile
            sed -i 's/ENABLE_SPECTRUM.*=.*/ENABLE_SPECTRUM ?= 1/' $makefile
            sed -i 's/ENABLE_FASTER_CHANNEL_SCAN.*=.*/ENABLE_FASTER_CHANNEL_SCAN ?= 1/' $makefile
            sed -i 's/ENABLE_SCAN_RANGES.*=.*/ENABLE_SCAN_RANGES ?= 1/' $makefile
            sed -i 's/ENABLE_RSSI_BAR.*=.*/ENABLE_RSSI_BAR ?= 1/' $makefile
            sed -i 's/ENABLE_WIDE_RX.*=.*/ENABLE_WIDE_RX ?= 1/' $makefile
            echo -e "${GREEN}✓ Scanner profile applied${NC}"
            ;;
            
        repeater)
            # Repeater operator focused
            sed -i 's/ENABLE_AIRCOPY.*=.*/ENABLE_AIRCOPY ?= 0/' $makefile
            sed -i 's/ENABLE_FMRADIO.*=.*/ENABLE_FMRADIO ?= 0/' $makefile
            sed -i 's/ENABLE_NOAA.*=.*/ENABLE_NOAA ?= 0/' $makefile
            sed -i 's/ENABLE_VOICE.*=.*/ENABLE_VOICE ?= 0/' $makefile
            sed -i 's/ENABLE_ALARM.*=.*/ENABLE_ALARM ?= 0/' $makefile
            sed -i 's/ENABLE_FLASHLIGHT.*=.*/ENABLE_FLASHLIGHT ?= 0/' $makefile
            sed -i 's/ENABLE_AM_FIX.*=.*/ENABLE_AM_FIX ?= 1/' $makefile
            sed -i 's/ENABLE_DTMF_CALLING.*=.*/ENABLE_DTMF_CALLING ?= 1/' $makefile
            sed -i 's/ENABLE_COPY_CHAN_TO_VFO.*=.*/ENABLE_COPY_CHAN_TO_VFO ?= 1/' $makefile
            sed -i 's/ENABLE_KEEP_MEM_NAME.*=.*/ENABLE_KEEP_MEM_NAME ?= 1/' $makefile
            echo -e "${GREEN}✓ Repeater profile applied${NC}"
            ;;
            
        emergency)
            # Emergency comms focused
            sed -i 's/ENABLE_FMRADIO.*=.*/ENABLE_FMRADIO ?= 0/' $makefile
            sed -i 's/ENABLE_NOAA.*=.*/ENABLE_NOAA ?= 1/' $makefile
            sed -i 's/ENABLE_VOICE.*=.*/ENABLE_VOICE ?= 1/' $makefile
            sed -i 's/ENABLE_ALARM.*=.*/ENABLE_ALARM ?= 1/' $makefile
            sed -i 's/ENABLE_FLASHLIGHT.*=.*/ENABLE_FLASHLIGHT ?= 1/' $makefile
            sed -i 's/ENABLE_AM_FIX.*=.*/ENABLE_AM_FIX ?= 1/' $makefile
            sed -i 's/ENABLE_SPECTRUM.*=.*/ENABLE_SPECTRUM ?= 1/' $makefile
            sed -i 's/ENABLE_WIDE_RX.*=.*/ENABLE_WIDE_RX ?= 1/' $makefile
            sed -i 's/ENABLE_FASTER_CHANNEL_SCAN.*=.*/ENABLE_FASTER_CHANNEL_SCAN ?= 1/' $makefile
            echo -e "${GREEN}✓ Emergency profile applied${NC}"
            ;;
            
        gmrs)
            # GMRS/FRS focused
            sed -i 's/ENABLE_FMRADIO.*=.*/ENABLE_FMRADIO ?= 1/' $makefile
            sed -i 's/ENABLE_NOAA.*=.*/ENABLE_NOAA ?= 1/' $makefile
            sed -i 's/ENABLE_VOICE.*=.*/ENABLE_VOICE ?= 0/' $makefile
            sed -i 's/ENABLE_ALARM.*=.*/ENABLE_ALARM ?= 0/' $makefile
            sed -i 's/ENABLE_TX1750.*=.*/ENABLE_TX1750 ?= 0/' $makefile
            sed -i 's/ENABLE_PWRON_PASSWORD.*=.*/ENABLE_PWRON_PASSWORD ?= 0/' $makefile
            sed -i 's/ENABLE_WIDE_RX.*=.*/ENABLE_WIDE_RX ?= 0/' $makefile
            sed -i 's/ENABLE_AM_FIX.*=.*/ENABLE_AM_FIX ?= 1/' $makefile
            echo -e "${GREEN}✓ GMRS profile applied${NC}"
            ;;
            
        ham)
            # General ham use - balanced features
            sed -i 's/ENABLE_AIRCOPY.*=.*/ENABLE_AIRCOPY ?= 0/' $makefile
            sed -i 's/ENABLE_FMRADIO.*=.*/ENABLE_FMRADIO ?= 1/' $makefile
            sed -i 's/ENABLE_NOAA.*=.*/ENABLE_NOAA ?= 0/' $makefile
            sed -i 's/ENABLE_VOICE.*=.*/ENABLE_VOICE ?= 0/' $makefile
            sed -i 's/ENABLE_ALARM.*=.*/ENABLE_ALARM ?= 0/' $makefile
            sed -i 's/ENABLE_AM_FIX.*=.*/ENABLE_AM_FIX ?= 1/' $makefile
            sed -i 's/ENABLE_SPECTRUM.*=.*/ENABLE_SPECTRUM ?= 1/' $makefile
            sed -i 's/ENABLE_WIDE_RX.*=.*/ENABLE_WIDE_RX ?= 1/' $makefile
            sed -i 's/ENABLE_DTMF_CALLING.*=.*/ENABLE_DTMF_CALLING ?= 1/' $makefile
            echo -e "${GREEN}✓ Ham radio profile applied${NC}"
            ;;
            
        *)
            echo -e "${RED}Unknown profile: $profile${NC}"
            echo "Available: scanner, repeater, emergency, gmrs, ham"
            return 1
            ;;
    esac
}

build_firmware() {
    echo -e "${BLUE}=== Building UV-K5 Firmware ===${NC}"
    cd $FIRMWARE_DIR
    
    # Clean previous builds
    make clean 2>/dev/null || true
    
    # Build
    make -j$(nproc) 2>&1 | tee build.log
    
    # Check for success
    if [ -f "$BUILD_DIR/firmware.packed.bin" ]; then
        echo -e "${GREEN}✓ Build successful!${NC}"
        analyze_size
    else
        echo -e "${RED}✗ Build failed${NC}"
        echo "Check build.log for errors"
        return 1
    fi
}

case "${1:-}" in
    build)
        build_firmware
        ;;
    build-optimized)
        echo -e "${BLUE}Building with optimized settings...${NC}"
        apply_profile ham
        build_firmware
        ;;
    analyze)
        analyze_size
        ;;
    size-check)
        analyze_size
        ;;
    profile)
        if [ -z "${2:-}" ]; then
            echo "Usage: $0 profile [scanner|repeater|emergency|gmrs|ham]"
            exit 1
        fi
        apply_profile $2
        ;;
    edit-features)
        ${EDITOR:-nano} $FIRMWARE_DIR/Makefile
        ;;
    help|--help|-h|"")
        show_help
        ;;
    *)
        echo -e "${RED}Unknown command: $1${NC}"
        show_help
        exit 1
        ;;
esac
