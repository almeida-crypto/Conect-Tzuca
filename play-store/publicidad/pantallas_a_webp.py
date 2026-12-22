"""Pasa las capturas de pantallas/*.png a WebP (más ligeras) y borra los PNG. Uso: py -I pantallas_a_webp.py"""
from pathlib import Path
from PIL import Image

for f in sorted((Path(__file__).parent / 'pantallas').glob('*.png')):
    Image.open(f).convert('RGB').save(f.with_suffix('.webp'), quality=90, method=6)
    f.unlink()
    print(f.stem)
