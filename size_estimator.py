#!/usr/bin/env python3
"""
UV-K5 Firmware Feature Size Estimator
Estimates flash space usage for different feature combinations
"""

import sys

# Approximate size costs (in bytes) for each feature
# These are estimates based on typical builds
FEATURE_SIZES = {
    # Stock features
    "ENABLE_UART": 1200,
    "ENABLE_AIRCOPY": 2000,
    "ENABLE_FMRADIO": 2500,
    "ENABLE_NOAA": 1800,
    "ENABLE_VOICE": 8000,  # Voice prompts are large
    "ENABLE_VOX": 400,
    "ENABLE_ALARM": 300,
    "ENABLE_TX1750": 200,
    "ENABLE_PWRON_PASSWORD": 300,
    "ENABLE_DTMF_CALLING": 2000,
    "ENABLE_FLASHLIGHT": 200,
    
    # Custom mods
    "ENABLE_BIG_FREQ": 400,
    "ENABLE_SMALL_BOLD": 300,
    "ENABLE_CUSTOM_MENU_LAYOUT": 800,
    "ENABLE_KEEP_MEM_NAME": 200,
    "ENABLE_WIDE_RX": 400,
    "ENABLE_TX_WHEN_AM": 200,
    "ENABLE_F_CAL_MENU": 300,
    "ENABLE_CTCSS_TAIL_PHASE_SHIFT": 200,
    "ENABLE_BOOT_BEEPS": 100,
    "ENABLE_SHOW_CHARGE_LEVEL": 200,
    "ENABLE_REVERSE_BAT_SYMBOL": 100,
    "ENABLE_NO_CODE_SCAN_TIMEOUT": 150,
    "ENABLE_AM_FIX": 1200,  # AM fix is substantial
    "ENABLE_AM_FIX_SHOW_DATA": 400,
    "ENABLE_SQUELCH_MORE_SENSITIVE": 200,
    "ENABLE_FASTER_CHANNEL_SCAN": 400,
    "ENABLE_RSSI_BAR": 300,
    "ENABLE_AUDIO_BAR": 400,
    "ENABLE_COPY_CHAN_TO_VFO": 300,
    "ENABLE_SPECTRUM": 2800,  # Spectrum analyzer is large
    "ENABLE_REDUCE_LOW_MID_TX_POWER": 150,
    "ENABLE_BYP_RAW_DEMODULATORS": 300,
    "ENABLE_BLMIN_TMP_OFF": 150,
    "ENABLE_SCAN_RANGES": 800,
    "ENABLE_AGC_SHOW_DATA": 300,
    "ENABLE_UART_RW_BK_REGS": 200,
}

# Base firmware size (with no optional features)
BASE_SIZE = 46000

# Flash limit
FLASH_LIMIT = 59392

# Recommended profiles with their features
PROFILES = {
    "scanner": {
        "desc": "Optimized for scanning/spectrum analysis",
        "features": [
            "ENABLE_UART",
            "ENABLE_VOX",
            "ENABLE_DTMF_CALLING",
            "ENABLE_FLASHLIGHT",
            "ENABLE_BIG_FREQ",
            "ENABLE_SMALL_BOLD",
            "ENABLE_CUSTOM_MENU_LAYOUT",
            "ENABLE_KEEP_MEM_NAME",
            "ENABLE_WIDE_RX",
            "ENABLE_NO_CODE_SCAN_TIMEOUT",
            "ENABLE_AM_FIX",
            "ENABLE_SQUELCH_MORE_SENSITIVE",
            "ENABLE_FASTER_CHANNEL_SCAN",
            "ENABLE_RSSI_BAR",
            "ENABLE_AUDIO_BAR",
            "ENABLE_COPY_CHAN_TO_VFO",
            "ENABLE_SPECTRUM",
            "ENABLE_SCAN_RANGES",
        ]
    },
    "repeater": {
        "desc": "Repeater operator focused",
        "features": [
            "ENABLE_UART",
            "ENABLE_VOX",
            "ENABLE_DTMF_CALLING",
            "ENABLE_BIG_FREQ",
            "ENABLE_SMALL_BOLD",
            "ENABLE_CUSTOM_MENU_LAYOUT",
            "ENABLE_KEEP_MEM_NAME",
            "ENABLE_NO_CODE_SCAN_TIMEOUT",
            "ENABLE_AM_FIX",
            "ENABLE_SQUELCH_MORE_SENSITIVE",
            "ENABLE_FASTER_CHANNEL_SCAN",
            "ENABLE_RSSI_BAR",
            "ENABLE_COPY_CHAN_TO_VFO",
            "ENABLE_SCAN_RANGES",
        ]
    },
    "emergency": {
        "desc": "Emergency communications focused",
        "features": [
            "ENABLE_UART",
            "ENABLE_VOX",
            "ENABLE_NOAA",
            "ENABLE_VOICE",
            "ENABLE_ALARM",
            "ENABLE_DTMF_CALLING",
            "ENABLE_FLASHLIGHT",
            "ENABLE_BIG_FREQ",
            "ENABLE_SMALL_BOLD",
            "ENABLE_CUSTOM_MENU_LAYOUT",
            "ENABLE_WIDE_RX",
            "ENABLE_NO_CODE_SCAN_TIMEOUT",
            "ENABLE_AM_FIX",
            "ENABLE_SQUELCH_MORE_SENSITIVE",
            "ENABLE_FASTER_CHANNEL_SCAN",
            "ENABLE_RSSI_BAR",
            "ENABLE_AUDIO_BAR",
            "ENABLE_SPECTRUM",
            "ENABLE_SCAN_RANGES",
        ]
    },
    "gmrs": {
        "desc": "GMRS/FRS focused",
        "features": [
            "ENABLE_UART",
            "ENABLE_FMRADIO",
            "ENABLE_VOX",
            "ENABLE_DTMF_CALLING",
            "ENABLE_FLASHLIGHT",
            "ENABLE_BIG_FREQ",
            "ENABLE_SMALL_BOLD",
            "ENABLE_CUSTOM_MENU_LAYOUT",
            "ENABLE_KEEP_MEM_NAME",
            "ENABLE_NO_CODE_SCAN_TIMEOUT",
            "ENABLE_AM_FIX",
            "ENABLE_SQUELCH_MORE_SENSITIVE",
            "ENABLE_RSSI_BAR",
            "ENABLE_COPY_CHAN_TO_VFO",
            "ENABLE_SCAN_RANGES",
        ]
    },
    "ham": {
        "desc": "General ham radio use - balanced",
        "features": [
            "ENABLE_UART",
            "ENABLE_FMRADIO",
            "ENABLE_VOX",
            "ENABLE_DTMF_CALLING",
            "ENABLE_FLASHLIGHT",
            "ENABLE_BIG_FREQ",
            "ENABLE_SMALL_BOLD",
            "ENABLE_CUSTOM_MENU_LAYOUT",
            "ENABLE_KEEP_MEM_NAME",
            "ENABLE_WIDE_RX",
            "ENABLE_NO_CODE_SCAN_TIMEOUT",
            "ENABLE_AM_FIX",
            "ENABLE_SQUELCH_MORE_SENSITIVE",
            "ENABLE_FASTER_CHANNEL_SCAN",
            "ENABLE_RSSI_BAR",
            "ENABLE_AUDIO_BAR",
            "ENABLE_COPY_CHAN_TO_VFO",
            "ENABLE_SPECTRUM",
            "ENABLE_SCAN_RANGES",
        ]
    },
    "optimized": {
        "desc": "Dan's optimized build - best features that fit",
        "features": [
            "ENABLE_UART",
            "ENABLE_VOX",
            "ENABLE_DTMF_CALLING",
            "ENABLE_FLASHLIGHT",
            "ENABLE_BIG_FREQ",
            "ENABLE_SMALL_BOLD",
            "ENABLE_CUSTOM_MENU_LAYOUT",
            "ENABLE_KEEP_MEM_NAME",
            "ENABLE_WIDE_RX",
            "ENABLE_NO_CODE_SCAN_TIMEOUT",
            "ENABLE_AM_FIX",
            "ENABLE_SQUELCH_MORE_SENSITIVE",
            "ENABLE_FASTER_CHANNEL_SCAN",
            "ENABLE_RSSI_BAR",
            "ENABLE_AUDIO_BAR",
            "ENABLE_COPY_CHAN_TO_VFO",
            "ENABLE_SPECTRUM",
            "ENABLE_SCAN_RANGES",
            "ENABLE_BLMIN_TMP_OFF",
        ]
    },
}

def calculate_size(enabled_features):
    """Calculate total firmware size for given features"""
    total = BASE_SIZE
    for feature in enabled_features:
        total += FEATURE_SIZES.get(feature, 0)
    return total

def analyze_profile(profile_name):
    """Analyze a specific profile"""
    if profile_name not in PROFILES:
        print(f"Unknown profile: {profile_name}")
        print(f"Available: {', '.join(PROFILES.keys())}")
        return
    
    profile = PROFILES[profile_name]
    size = calculate_size(profile["features"])
    remaining = FLASH_LIMIT - size
    percent = (size / FLASH_LIMIT) * 100
    
    print(f"\n{'='*50}")
    print(f"Profile: {profile_name}")
    print(f"Description: {profile['desc']}")
    print(f"{'='*50}")
    print(f"\nEstimated size: {size} bytes")
    print(f"Flash limit: {FLASH_LIMIT} bytes")
    print(f"Usage: {percent:.1f}%")
    print(f"Remaining: {remaining} bytes")
    
    if size > FLASH_LIMIT:
        print(f"\n⚠️  WARNING: Profile EXCEEDS flash limit by {size - FLASH_LIMIT} bytes!")
    elif percent > 95:
        print(f"\n⚠️  Warning: Flash nearly full ({percent:.1f}%)")
    else:
        print(f"\n✓ Size OK - {remaining} bytes available")
    
    print(f"\nEnabled features ({len(profile['features'])}):")
    for feat in sorted(profile["features"]):
        size_cost = FEATURE_SIZES.get(feat, 0)
        print(f"  ✓ {feat:<35} (+{size_cost} bytes)")

def list_all_features():
    """List all available features and their sizes"""
    print(f"\n{'='*50}")
    print("All Available Features")
    print(f"{'='*50}")
    print(f"\nBase firmware: {BASE_SIZE} bytes")
    print(f"Flash limit: {FLASH_LIMIT} bytes")
    print(f"Available for features: {FLASH_LIMIT - BASE_SIZE} bytes\n")
    
    # Group by category
    stock = []
    custom = []
    debug = []
    
    for feat, size in sorted(FEATURE_SIZES.items()):
        if feat.startswith("ENABLE_"):
            if "SHOW_DATA" in feat or "REGS" in feat:
                debug.append((feat, size))
            elif feat in ["ENABLE_UART", "ENABLE_AIRCOPY", "ENABLE_FMRADIO", "ENABLE_NOAA", 
                         "ENABLE_VOICE", "ENABLE_VOX", "ENABLE_ALARM", "ENABLE_TX1750",
                         "ENABLE_PWRON_PASSWORD", "ENABLE_DTMF_CALLING", "ENABLE_FLASHLIGHT"]:
                stock.append((feat, size))
            else:
                custom.append((feat, size))
    
    print("Stock Features:")
    for feat, size in stock:
        print(f"  {feat:<35} +{size:>5} bytes")
    
    print("\nCustom Mods:")
    for feat, size in custom:
        print(f"  {feat:<35} +{size:>5} bytes")
    
    print("\nDebug Features:")
    for feat, size in debug:
        print(f"  {feat:<35} +{size:>5} bytes")

def compare_profiles():
    """Compare all profiles side by side"""
    print(f"\n{'='*70}")
    print("Profile Comparison")
    print(f"{'='*70}")
    print(f"{'Profile':<12} {'Size':>8} {'%':>6} {'Remaining':>10} {'Status':<15}")
    print("-" * 70)
    
    for name, profile in PROFILES.items():
        size = calculate_size(profile["features"])
        percent = (size / FLASH_LIMIT) * 100
        remaining = FLASH_LIMIT - size
        
        if size > FLASH_LIMIT:
            status = "❌ TOO LARGE"
        elif percent > 95:
            status = "⚠️  Near limit"
        else:
            status = "✓ OK"
        
        print(f"{name:<12} {size:>8} {percent:>6.1f}% {remaining:>10} {status:<15}")

def main():
    if len(sys.argv) < 2:
        print("UV-K5 Firmware Feature Size Estimator")
        print("")
        print("Usage:")
        print("  python3 size_estimator.py profiles          - List all profiles")
        print("  python3 size_estimator.py profile [name]    - Analyze specific profile")
        print("  python3 size_estimator.py features          - List all features")
        print("  python3 size_estimator.py compare           - Compare all profiles")
        print("")
        print("Examples:")
        print("  python3 size_estimator.py profile scanner")
        print("  python3 size_estimator.py compare")
        return
    
    cmd = sys.argv[1]
    
    if cmd == "profiles":
        print("\nAvailable Profiles:")
        for name, profile in PROFILES.items():
            print(f"  {name:<12} - {profile['desc']}")
    
    elif cmd == "profile" and len(sys.argv) > 2:
        analyze_profile(sys.argv[2])
    
    elif cmd == "features":
        list_all_features()
    
    elif cmd == "compare":
        compare_profiles()
    
    else:
        print(f"Unknown command: {cmd}")
        print("Use: profiles, profile [name], features, or compare")

if __name__ == "__main__":
    main()
