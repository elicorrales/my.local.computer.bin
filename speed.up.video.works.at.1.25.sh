#!/usr/bin/env bash
orig="${1%.mp4}"
speed=$2;
ffmpeg -i "${orig}.mp4" -filter_complex \
"[0:v]setpts=PTS/1.25[v];[0:a]atempo=${speed}[a]" \
-map "[v]" -map "[a]" \
-c:v libx264 -crf 18 -preset medium \
-c:a aac -b:a 192k \
"${orig}_${speed}x.mp4"
