#!/usr/bin/env bash
# Graba los videos de videos/*.html como MP4 vertical (1080x1920, 30 fps) en videos-beta/.
#   bash exportar-videos.sh               (todos)
#   bash exportar-videos.sh 2-sin-internet (uno)
# Necesita ffmpeg (winget install Gyan.FFmpeg) y Microsoft Edge.
set -e
cd "$(dirname "$0")/videos"
export FFMPEG="${FFMPEG:-$(ls -d "$(cygpath -u "$LOCALAPPDATA")"/Microsoft/WinGet/Packages/Gyan.FFmpeg*/ffmpeg-*/bin | head -1)/ffmpeg.exe}"
export PERFIL="${PERFIL:-$TEMP\\gavilan-video-edge}"
mkdir -p ../videos-beta
for f in ${1:-[1-3]*}.html; do
  n=$(basename "$f" .html)
  echo "== $n"
  node grabar.mjs "$f" "../videos-beta/$n.mp4"
done
