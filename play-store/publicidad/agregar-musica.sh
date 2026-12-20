#!/usr/bin/env bash
# Pone la música de musica/ a los videos de videos-beta/sin-musica/ y deja el resultado en videos-beta/.
# Canciones de Pixabay (licencia de contenido de Pixabay: uso comercial, sin dar crédito):
#   - "Rock Trip" de Coma-Media     → musica/coma-media-rock-trip-651325.mp3
#   - "Happy Happy Music" de HitsLab → musica/hitslab-happy-happy-music-651708.mp3
# Cada línea: video | canción | segundo de la canción donde empieza.
set -e
cd "$(dirname "$0")"
B="${FFMPEG_BIN:-$(ls -d "$(cygpath -u "$LOCALAPPDATA")"/Microsoft/WinGet/Packages/Gyan.FFmpeg*/ffmpeg-*/bin | head -1)}"
mkdir -p videos-beta/sin-musica
shopt -s nullglob
for v in videos-beta/*.mp4; do [ -f "videos-beta/sin-musica/$(basename "$v")" ] || mv "$v" videos-beta/sin-musica/; done

mezcla() {  # video, canción, inicio
  local dur; dur=$("$B/ffprobe.exe" -v error -show_entries format=duration -of csv=p=0 "videos-beta/sin-musica/$1.mp4")
  "$B/ffmpeg.exe" -v error -y -i "videos-beta/sin-musica/$1.mp4" -ss "$3" -i "musica/$2.mp3" \
    -filter_complex "[1:a]atrim=0:${dur},asetpts=PTS-STARTPTS,afade=t=in:st=0:d=0.5,afade=t=out:st=$(awk "BEGIN{print $dur - 2}"):d=2,loudnorm=I=-15:TP=-1.5:LRA=11[a]" \
    -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k -ar 44100 -shortest -movflags +faststart "videos-beta/$1.mp4"
  echo "listo: videos-beta/$1.mp4 ($2 desde el segundo $3)"
}

mezcla 1-cobrar        hitslab-happy-happy-music-651708 24
mezcla 2-sin-internet  coma-media-rock-trip-651325      2   # la guitarra entra fuerte cuando vuelve la señal
mezcla 3-restaurante   hitslab-happy-happy-music-651708 77
