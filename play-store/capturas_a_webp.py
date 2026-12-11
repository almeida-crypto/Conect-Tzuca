"""Pasa las capturas de play-store/web-capturas/ a WebP ligeros para la página web.

Uso (desde la raíz del repositorio):  py -I play-store/capturas_a_webp.py
Celular: 360 px de ancho y 720 px (2x). Computadora: 1280 px. También el logo del gavilán.
"""
from pathlib import Path
import sys
from PIL import Image

raiz = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('.')
origen = raiz / 'play-store' / 'web-capturas'
destino = raiz / 'play-store' / 'web' / 'img' / 'app'
destino.mkdir(parents=True, exist_ok=True)

def guardar(img, ruta, ancho):
    alto = round(img.height * ancho / img.width)
    img.resize((ancho, alto), Image.LANCZOS).save(ruta, 'WEBP', quality=82, method=6)
    print(f'{ruta.name}: {ruta.stat().st_size // 1024} KB')

for png in sorted(origen.glob('*.png')):
    img = Image.open(png).convert('RGB')
    if png.name.startswith('celular-'):
        guardar(img, destino / f'{png.stem}.webp', 720)
    else:
        guardar(img, destino / f'{png.stem}.webp', 1280)

logo = Image.open(raiz / 'gavilan_app' / 'assets' / 'hawk' / 'gavilan.png').convert('RGBA')
logo.thumbnail((512, 512), Image.LANCZOS)
ruta = destino.parent / 'gavilan-logo.webp'
logo.save(ruta, 'WEBP', quality=88, method=6)
print(f'{ruta.name}: {ruta.stat().st_size // 1024} KB {logo.size}')
