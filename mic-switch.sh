#!/bin/bash

# Detect microphones and manage default input device based on USB mic presence
# Also check if EasyEffects is running and route through it if applicable

# Built-in mic name
builtin_mic="alsa_input.pci-0000_00_1f.3.analog-stereo"

# Check for USB mic (get just the source name, no extra columns)
usb_mic=$(pactl list short sources | grep usb | awk '{print $1}')

# Check if EasyEffects is running (by detecting the source)
easyeffects_source=$(pactl list short sources | grep easyeffects_source | awk '{print $1}')

if [[ -n "$usb_mic" ]]; then
    echo "✅ USB mic detected: $usb_mic"

    if [[ -n "$easyeffects_source" ]]; then
        echo "🎛️ EasyEffects source found: $easyeffects_source"
        echo "🎤 Setting EasyEffects source as default..."
        pactl set-default-source "$easyeffects_source"
    else
        echo "⚠️ EasyEffects source not found. Is EasyEffects running?"
        echo "🎤 Setting USB mic directly as default..."
        if pactl set-default-source "$usb_mic"; then
            echo "✅ Default source set to USB mic."
        else
            echo "❌ Failed to set USB mic as default source!"
        fi
    fi

    echo "🔇 Muting built-in mic..."
    pactl set-source-mute "$builtin_mic" true

else
    echo "⚠️ USB mic not detected."

    if [[ -n "$easyeffects_source" ]]; then
        echo "🎛️ EasyEffects source found: $easyeffects_source"
        echo "🎤 Setting EasyEffects source (built-in mic) as default..."
        pactl set-default-source "$easyeffects_source"
    else
        echo "⚠️ EasyEffects not running. Using built-in mic unprocessed."
        echo "🔊 Unmuting built-in mic..."
        pactl set-source-mute "$builtin_mic" false
        echo "🎤 Setting built-in mic as default..."
        pactl set-default-source "$builtin_mic"
    fi
fi

