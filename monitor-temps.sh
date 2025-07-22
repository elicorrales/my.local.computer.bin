#!/bin/bash

function cleanup {
  xrandr --output eDP-1 --brightness 1
  exit
}

trap cleanup INT TERM EXIT

while true; do
  cpu_temp=$(sensors | awk '/^Package id 0:/ {gsub("\\+|°C", "", $4); print $4+0}')
  ssd_temp=$(sensors | awk '/^Composite:/ {gsub("\\+|°C", "", $2); print $2+0}')

  cpu_status="OK"
  ssd_status="OK"

  if [[ $cpu_temp -ge 95 ]]; then
    cpu_status="CRITICAL"
  elif [[ $cpu_temp -ge 85 ]]; then
    cpu_status="WARNING"
  fi

  if [[ $ssd_temp -ge 80 ]]; then
    ssd_status="CRITICAL"
  elif [[ $ssd_temp -ge 70 ]]; then
    ssd_status="WARNING"
  fi

  clear
  echo -e "\e[1;97m🧠 CPU TEMP:  $cpu_temp°C [$cpu_status]\e[0m"
  echo -e "\e[1;97m💾 SSD TEMP:  $ssd_temp°C [$ssd_status]\e[0m"

  if [[ $cpu_status != "OK" || $ssd_status != "OK" ]]; then
    xrandr --output eDP-1 --brightness 0.5
    sleep 0.5
    xrandr --output eDP-1 --brightness 1
  else
    sleep 1
  fi
done

