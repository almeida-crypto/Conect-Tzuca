#!/usr/bin/env bash
# Graba los videos "gancho" (4 a 7) con música y efectos en videos-nuevos/ (1080x1920, 30 fps).
#   bash exportar-ganchos.sh                (todos)
#   bash exportar-ganchos.sh 5-cambio       (uno)
#   SOLO_SONIDO=1 bash exportar-ganchos.sh  (no vuelve a grabar la imagen, solo rehace el sonido)
# Cada video se graba en 3 tramos a la vez y luego se unen. Necesita ffmpeg, Node, Python con numpy y Microsoft Edge.
set -e
cd "$(dirname "$0")"
B="${FFMPEG_BIN:-$(ls -d "$(cygpath -u "$LOCALAPPDATA")"/Microsoft/WinGet/Packages/Gyan.FFmpeg*/ffmpeg-*/bin | head -1)}"
export FFMPEG="$B/ffmpeg.exe" PERFIL="${PERFIL:-$TEMP\\gavilan-video-edge}"
TMP_="$(cygpath -m "${TRAMOS:-$TEMP/gavilan-tramos}")"; mkdir -p "$TMP_" videos-nuevos/sin-musica

graba() { # video
  local n=$1 d base; base=$((9500 + ${n%%-*} * 10))
  d=$(grep -oE 'const DURACION = [0-9.]+' "videos/$n.html" | grep -oE '[0-9.]+$')
  local a b; a=$(awk "BEGIN{print int($d/3)}"); b=$(awk "BEGIN{print int($d*2/3)}")
  local pids=()
  (cd videos && DESDE=0  HASTA=$a PUERTO=$((base+1)) node grabar.mjs $n.html "$TMP_/$n-1.mp4" >/dev/null) & pids+=($!)
  (cd videos && DESDE=$a HASTA=$b PUERTO=$((base+2)) node grabar.mjs $n.html "$TMP_/$n-2.mp4" >/dev/null) & pids+=($!)
  (cd videos && DESDE=$b          PUERTO=$((base+3)) node grabar.mjs $n.html "$TMP_/$n-3.mp4" >/dev/null) & pids+=($!)
  for p in "${pids[@]}"; do wait "$p"; done
  printf "file '%s'\n" "$TMP_/$n-1.mp4" "$TMP_/$n-2.mp4" "$TMP_/$n-3.mp4" > "$TMP_/$n.txt"
  "$FFMPEG" -v error -y -f concat -safe 0 -i "$TMP_/$n.txt" -c copy -movflags +faststart "videos-nuevos/sin-musica/$n.mp4"
}
suena() { # video, canción, segundo donde empieza
  local v="videos-nuevos/sin-musica/$1.mp4" d; d=$("$B/ffprobe.exe" -v error -show_entries format=duration -of csv=p=0 "$v" | tr -d '\r')
  "$FFMPEG" -v error -y -ss "$3" -i "musica/$2.mp3" -t "$d" -ac 1 -ar 44100 -f s16le "$TMP_/$1.raw"
  py -I sonido.py "videos/$1.html" "$d" "$TMP_/$1.raw" "$TMP_/$1.wav"
  "$FFMPEG" -v error -y -i "$v" -i "$TMP_/$1.wav" -map 0:v -map 1:a -c:v copy -af "loudnorm=I=-15:TP=-1.5:LRA=11" -c:a aac -b:a 192k -ar 44100 -ac 2 -shortest -movflags +faststart "videos-nuevos/$1.mp4"
}
hace() { [ -n "$SOLO_SONIDO" ] || graba "$1"; suena "$@"; echo "listo: videos-nuevos/$1.mp4"; }

R=coma-media-rock-trip-651325; H=hitslab-happy-happy-music-651708
quiero() { [ -z "$SOLO" ] || [ "$SOLO" = "$1" ]; }
SOLO=$1
# De dos en dos, para no saturar la computadora.
quiero 4-libreta  && { hace 4-libreta  $R 7  & } ; quiero 5-cambio  && { hace 5-cambio  $H 24 & } ; wait
quiero 6-ganancia && { hace 6-ganancia $H 77 & } ; quiero 7-comanda && { hace 7-comanda $R 7  & } ; wait
