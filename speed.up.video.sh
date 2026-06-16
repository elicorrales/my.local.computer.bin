#!/usr/bin/env bash

orig="${1%.mp4}"
speed="$2"

ffmpeg -fflags +genpts -i "${orig}.mp4" \
-filter_complex \
"[0:v]setpts=PTS/${speed}[v];[0:a]atempo=${speed}[a]" \
-map "[v]" -map "[a]" \
-r 30 \
-c:v libx264 -crf 18 -preset medium \
-c:a aac -b:a 192k \
"${orig}_${speed}x.mp4"
