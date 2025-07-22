#!/bin/bash

echo "Switching audio sink back to USB/analog..."
pactl set-default-sink alsa_output.pci-0000_00_1f.3.analog-stereo

echo "Stopping Bluetooth service..."
sudo systemctl stop bluetooth

if systemctl is-active --quiet bluetooth; then
  echo "Failed to stop Bluetooth service."
else
  echo "Bluetooth service stopped successfully."
fi

