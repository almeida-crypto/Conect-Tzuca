#!/usr/bin/env bash
# Saca cada diseño de diseno/*.html como PNG al tamaño exacto, con Edge sin ventana.
#   bash exportar.sh            (todas)
#   bash exportar.sh 1-post-beta (una)
set -e
cd "$(dirname "$0")"
EDGE="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
mkdir -p beta
tam() {
  case "$1" in
    2-carrusel-*) echo "1080,1080" ;;
    5-historia) echo "1080,1920" ;;
    6-portada-argon) echo "1640,856" ;;
    *) echo "1080,1350" ;;
  esac
}
for f in diseno/${1:-*}.html; do
  n=$(basename "$f" .html)
  ruta=$(cygpath -m "$PWD/$f")
  "$EDGE" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --default-background-color=00000000 --virtual-time-budget=3000 \
    --window-size="$(tam "$n")" --screenshot="$(cygpath -w "$PWD/beta/$n.png")" "file:///$ruta" >/dev/null 2>&1
  echo "$n"
done
