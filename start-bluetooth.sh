#!/bin/bash

if systemctl is-active --quiet bluetooth; then
  echo "Bluetooth service is already running."
else
  echo "Starting Bluetooth service..."
  sudo systemctl start bluetooth
  if systemctl is-active --quiet bluetooth; then
    echo "Bluetooth started successfully."
  else
    echo "Failed to start Bluetooth service."
    exit 1
  fi
fi

# Wait for adapter to be powered on and ready
MAX_RETRIES=10
SLEEP_INTERVAL=2
for ((i=1; i<=MAX_RETRIES; i++)); do
  powered=$(bluetoothctl show | grep "Powered:" | awk '{print $2}')
  if [ "$powered" == "yes" ]; then
    echo "Bluetooth adapter is powered on."
    break
  else
    echo "Waiting for Bluetooth adapter to power on... ($i/$MAX_RETRIES)"
    sleep $SLEEP_INTERVAL
  fi
done

if [ "$powered" != "yes" ]; then
  echo "Bluetooth adapter failed to power on. Exiting."
  exit 1
fi

echo "Connecting to headphones..."
bluetoothctl connect 38:18:4C:6D:A2:4E

echo "Waiting for Bluetooth audio sink..."
for ((i=1; i<=MAX_RETRIES; i++)); do
  sink=$(pactl list short sinks | grep bluez | awk '{print $1}')
  if [ -n "$sink" ]; then
    echo "Bluetooth sink found: $sink"
    pactl set-default-sink "$sink"
    echo "Switched audio output to Bluetooth sink."
    break
  else
    echo "Bluetooth sink not found yet... ($i/$MAX_RETRIES)"
    sleep $SLEEP_INTERVAL
  fi
done

if [ -z "$sink" ]; then
  echo "Failed to find Bluetooth sink."
  exit 1
fi

echo "Done."

