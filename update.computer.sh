#!/usr/bin/env bash

sudo apt autoremove --purge -y;
sudo apt clean;

sudo apt update && sudo apt upgrade -y;

sudo journalctl --vacuum-time=7d

flatpak update -y;

# Delete only regular files in /tmp but exclude AppImage mount directories and suppress errors
sudo find /tmp -type f ! -path "/tmp/.mount_appima*" -delete 2>/dev/null
