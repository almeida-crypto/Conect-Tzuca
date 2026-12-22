"""Dibuja las figuras de los productos (assets/figuras/*.png).

    py -I tool/figuras.py

Cada figura es un SVG de 48x48 hecho para Gavilán. Se sacan en una sola hoja con Edge y se recortan.
El nombre del archivo es el que se guarda en products.icon: no cambiar los que ya existen.
"""
import subprocess, sys, tempfile, time
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
SALIDA = RAIZ / 'assets' / 'figuras'
EDGE = r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
LADO, COLS = 192, 8

# r = rojo, v = verde, a = amarillo, z = azul, n = naranja, c = café, p = papel, g = gris
C = dict(r='#E5484D', v='#3FA66B', a='#F7C948', z='#4A90D9', n='#F08A3C', c='#9A6239', p='#FFF8EC', g='#B9C2CC',
         m='#8E6BC4', k='#F29BB2', t='#5CC4BE', o='#3B2A22')

F = {
 # Bebidas
 'refresco': '<path d="M20 4h8v6l5 7v24a3 3 0 0 1-3 3H18a3 3 0 0 1-3-3V17l5-7z" fill="#7A3B2A"/><path d="M15 21h18v12H15z" fill="{r}"/><path d="M20 4h8v4h-8z" fill="{r}"/><path d="M18 28c4-4 8 3 12-1" stroke="#fff" fill="none"/>',
 'agua': '<path d="M20 4h8v5l4 5v27a3 3 0 0 1-3 3H19a3 3 0 0 1-3-3V14l4-5z" fill="#CDEBFA"/><path d="M16 21h16v12H16z" fill="{z}"/><path d="M20 4h8v4h-8z" fill="{z}"/><path d="M24 23c3 3.500 3 7 0 7s-3-3.500 0-7z" fill="#fff" stroke="none"/>',
 'jugo': '<path d="M28 13l3-9h5" fill="none"/><path d="M11 13h26l-3 31H14z" fill="{n}"/><path d="M11 13h26l-.8 7H11.800z" fill="{p}"/><circle cx="24" cy="31" r="7" fill="{a}"/><path d="M24 24v14M18 28l12 6M30 28l-12 6" stroke-width="1.500"/>',
 'cerveza': '<path d="M33 19h5a4 4 0 0 1 4 4v8a4 4 0 0 1-4 4h-5" fill="none" stroke-width="3.500"/><path d="M10 14h23v27a3 3 0 0 1-3 3H13a3 3 0 0 1-3-3z" fill="{a}"/><path d="M8 15a5 5 0 0 1 5-7 6 6 0 0 1 10-1 5 5 0 0 1 8 2 4 4 0 0 1 3 7 4 4 0 0 1-7 2 4 4 0 0 1-6 0v5a2 2 0 0 1-5 0v-5a5 5 0 0 1-8-3z" fill="#fff"/><path d="M17 29v9M26 25v13" stroke-width="2"/>',
 'cafe': '<path d="M17 4c-3 4 3 5 0 9M26 4c-3 4 3 5 0 9" fill="none"/><path d="M34 22h4a5 5 0 0 1 0 11h-5" fill="none" stroke-width="3.200"/><path d="M8 18h27v13a9 9 0 0 1-9 9h-9a9 9 0 0 1-9-9z" fill="{r}"/><path d="M8 18h27v4H8z" fill="#5B3420"/><path d="M5 44h33"/>',
 # Comida
 'taco': '<path d="M9 24c3-9 25-13 32-1z" fill="{v}"/><circle cx="17" cy="19" r="4" fill="{r}"/><circle cx="27" cy="15" r="4" fill="{c}"/><circle cx="35" cy="19" r="4" fill="{r}"/><path d="M4 37a19 19 0 0 1 38 0 3 3 0 0 1-3 3H7a3 3 0 0 1-3-3z" fill="{a}"/><path d="M13 32h1M21 28h1M29 32h1M20 35h1" stroke-width="3"/>',
 'platillo': '<ellipse cx="24" cy="29" rx="21" ry="13" fill="#fff"/><ellipse cx="24" cy="27" rx="15" ry="8.500" fill="#E8EEF3"/><path d="M11 27a7 6 0 0 1 13-3v8c-6 1-13 0-13-5z" fill="{p}"/><path d="M24 23a7 5 0 0 1 13 4c0 5-7 6-13 5z" fill="#7A3B2A"/><path d="M17 13c-2-3 2-4 0-7M24 13c-2-3 2-4 0-7M31 13c-2-3 2-4 0-7" fill="none"/>',
 'torta': '<path d="M6 22C6 11 14 7 24 7s18 4 18 15z" fill="{n}"/><path d="M4 26c3-5 6 1 10-2s6 2 10 0 7 2 10 0 7-3 10 2z" fill="{v}"/><path d="M6 27h36v6H6z" fill="#7A3B2A"/><path d="M6 33h36v3a5 5 0 0 1-5 5H11a5 5 0 0 1-5-5z" fill="{n}"/><path d="M17 14h1M25 12h1M32 16h1" stroke="{p}" stroke-width="3"/>',
 'pizza': '<path d="M5 12C16 4 32 4 43 12L24 45z" fill="{a}"/><path d="M4 12C15 3 33 3 44 12l-3 5C31 10 17 10 7 17z" fill="{c}"/><circle cx="19" cy="21" r="3.600" fill="{r}"/><circle cx="29" cy="22" r="3.600" fill="{r}"/><circle cx="24" cy="32" r="3.400" fill="{r}"/>',
 'carne': '<path d="M9 15C15 5 33 4 40 14c6 9 1 17-8 17-6 0-6 9-14 10C7 43 2 28 9 15z" fill="{r}"/><path d="M13 19c5-8 17-9 22-3 4 6 0 10-6 10-8 0-8 9-12 9-6 0-8-9-4-16z" fill="#F4797C" stroke="{p}"/><circle cx="19" cy="23" r="4" fill="{p}"/>',
 'pollo': '<path d="M17 28C9 19 16 6 28 6c10 0 16 9 13 18-3 8-14 12-21 7z" fill="{n}"/><path d="M19 27l3 3-8 8a4 4 0 1 1-5 4 4 4 0 1 1 1-6z" fill="{p}"/><path d="M26 12c5-2 10 2 9 7" stroke="{p}" fill="none"/>',
 'pescado': '<path d="M33 24l11-9v18z" fill="{z}"/><path d="M4 24C10 12 27 10 36 24 27 38 10 36 4 24z" fill="{z}"/><path d="M18 14c4 6 4 14 0 20" fill="none"/><path d="M4 24C8 17 13 14 18 14c4 6 4 14 0 20-5 0-10-3-14-10z" fill="#9CC9EF"/><circle cx="12" cy="22" r="1.600" fill="{o}"/>',
 'postre': '<path d="M5 24L30 9c8 1 13 7 13 15z" fill="{k}"/><path d="M5 24h38v17H5z" fill="{p}"/><path d="M5 30h38v5H5z" fill="{r}"/><circle cx="27" cy="9" r="4.500" fill="{r}"/><path d="M5 24h38v17H5z" fill="none"/>',
 # Despensa
 'botana': '<path d="M11 6l3 3 3-3 3 3 3-3 3 3 3-3 3 3 3-3v5c-2 8-2 18 0 26v5l-3-3-3 3-3-3-3 3-3-3-3 3-3-3-3 3v-5c2-8 2-18 0-26z" fill="{r}"/><ellipse cx="23" cy="24" rx="8.500" ry="6.500" fill="{a}" transform="rotate(-20 23 24)"/><path d="M18 26c3 0 5-4 9-4" fill="none" stroke-width="1.600"/>',
 'dulce': '<path d="M14 24L4 15v18zM34 24l10-9v18z" fill="{k}"/><circle cx="24" cy="24" r="11.500" fill="{r}"/><path d="M24 12.500c-7 7 7 16 0 23M15 17c1 6 5 9 4 17M33 31c-1-6-5-9-4-17" stroke="#fff" fill="none"/>',
 'galleta': '<circle cx="24" cy="24" r="19" fill="#D79A5B"/><g fill="#5B3420" stroke="none"><circle cx="17" cy="16" r="3.200"/><circle cx="30" cy="15" r="2.800"/><circle cx="34" cy="26" r="3.200"/><circle cx="23" cy="26" r="3.200"/><circle cx="14" cy="29" r="2.800"/><circle cx="27" cy="36" r="3"/></g>',
 'pan': '<path d="M5 31c0-14 9-20 19-20s19 6 19 20c0 5-3 7-6 7H11c-3 0-6-2-6-7z" fill="#E7A65A"/><path d="M24 11v27M24 11C15 15 12 26 13 38M24 11c9 4 12 15 11 27" fill="none" stroke="{p}" stroke-width="3"/><path d="M5 31c0-14 9-20 19-20s19 6 19 20c0 5-3 7-6 7H11c-3 0-6-2-6-7z" fill="none"/>',
 'tortilla': '<ellipse cx="24" cy="34" rx="19" ry="8" fill="{a}"/><ellipse cx="24" cy="28" rx="19" ry="8" fill="{a}"/><ellipse cx="24" cy="22" rx="19" ry="8" fill="{a}"/><ellipse cx="24" cy="16" rx="19" ry="8" fill="#FBE08A"/><path d="M15 15h1M23 18h1M31 14h1M25 12h1" stroke="{c}" stroke-width="3"/>',
 'huevo': '<path d="M24 4c8 0 15 13 15 23a15 15 0 0 1-30 0C9 17 16 4 24 4z" fill="{p}"/><path d="M4 30l5 3 5-3 5 3 5-3 5 3 5-3 5 3 5-3-3 12a3 3 0 0 1-3 2H10a3 3 0 0 1-3-2z" fill="{g}"/>',
 'leche': '<path d="M13 16l5-9h12l5 9v26a2 2 0 0 1-2 2H15a2 2 0 0 1-2-2z" fill="#fff"/><path d="M17 4h14v4H17z" fill="{z}"/><path d="M13 16h22" /><path d="M13 27c5-4 8 4 13 1 4-2 6-2 9 0v11H13z" fill="{z}"/>',
 'grano': '<path d="M14 12h20c8 9 9 32 0 32H14c-9 0-8-23 0-32z" fill="#E3C08D"/><path d="M12 5c4 3 20 3 24 0l-3 8H15z" fill="#E3C08D"/><path d="M14 13h20" stroke="{r}" stroke-width="3.500"/><g fill="{p}" stroke-width="1.500"><ellipse cx="18" cy="28" rx="2.600" ry="4" transform="rotate(20 18 28)"/><ellipse cx="29" cy="26" rx="2.600" ry="4" transform="rotate(-25 29 26)"/><ellipse cx="24" cy="36" rx="2.600" ry="4" transform="rotate(60 24 36)"/></g>',
 'lata': '<path d="M9 10v28c0 8 30 8 30 0V10z" fill="{g}"/><path d="M9 17c0 7 30 7 30 0v15c0 7-30 7-30 0z" fill="{v}"/><ellipse cx="24" cy="10" rx="15" ry="5.500" fill="#E3E8ED"/><path d="M21 10h6" stroke-width="3"/><path d="M16 29c4-6 11-6 14 0-3 5-10 5-14 0zM30 29l4-3v6z" fill="{p}" stroke-width="1.600"/>',
 'aceite': '<path d="M19 4h8v7l6 7v23a3 3 0 0 1-3 3H16a3 3 0 0 1-3-3V18l6-7z" fill="{a}"/><path d="M19 4h8v5h-8z" fill="{v}"/><path d="M13 23h20v13H13z" fill="{p}"/><path d="M23 25c4 4 4 9 0 9s-4-5 0-9z" fill="{a}" stroke-width="1.700"/>',
 'fruta': '<path d="M24 15c-5-5-18-3-18 9 0 11 8 20 13 20 3 0 3-1 5-1s2 1 5 1c5 0 13-9 13-20 0-12-13-14-18-9z" fill="{r}"/><path d="M24 15c0-4 1-7 3-10" fill="none" stroke-width="3"/><path d="M27 9c4-6 9-5 12-5 0 5-5 9-12 5z" fill="{v}"/><path d="M13 23c0-3 2-5 5-5" stroke="#fff" fill="none"/>',
 'verdura': '<path d="M20 17C15 11 12 9 9 10M22 16C20 9 20 5 24 3M25 17c3-7 8-9 13-8" stroke="{v}" stroke-width="5" fill="none"/><path d="M13 20c5-7 17-6 20 1 3 9-9 21-19 24-5-6-6-17-1-25z" fill="{n}"/><path d="M15 26l6 1M25 30l5 1M16 35l5 1" fill="none"/>',
 'helado': '<path d="M14 24h20L24 45z" fill="#E7A65A"/><path d="M18 27l9 10M30 27l-9 10" stroke-width="1.500"/><path d="M10 22a14 14 0 1 1 28 0c0 5-5 5-7 2-2 5-6 4-7 0-2 4-6 4-7 0-2 3-7 3-7-2z" fill="{k}"/><circle cx="24" cy="7" r="3.500" fill="{r}"/>',
 # Casa y cuidado
 'limpieza': '<path d="M17 5h13l7 4-6 2v6H20v-6l-3-1z" fill="{r}"/><path d="M20 17h11c2 5 6 7 6 13v11a3 3 0 0 1-3 3H17a3 3 0 0 1-3-3V30c0-6 4-8 6-13z" fill="{z}"/><path d="M14 30h23v8H14z" fill="{p}"/><path d="M11 6L6 4M11 9H5M11 12l-5 2" fill="none"/>',
 'papel': '<path d="M9 16v20c0 8 25 8 25 0V16z" fill="#fff"/><path d="M34 16v26h8V18c0-4-4-9-9-9z" fill="#E8EEF3"/><ellipse cx="21.500" cy="16" rx="12.500" ry="7" fill="#fff"/><ellipse cx="21.500" cy="16" rx="4.500" ry="2.500" fill="{c}"/><path d="M34 34h8" stroke-dasharray="2 3"/>',
 'higiene': '<path d="M24 12V6h9" fill="none" stroke-width="3.500"/><path d="M17 12h14v6H17z" fill="{g}"/><path d="M14 18h20a4 4 0 0 1 4 4v19a3 3 0 0 1-3 3H13a3 3 0 0 1-3-3V22a4 4 0 0 1 4-4z" fill="{m}"/><path d="M10 27h28v10H10z" fill="{p}"/><circle cx="20" cy="32" r="2.500" fill="{t}" stroke-width="1.500"/><circle cx="28" cy="31" r="3" fill="{t}" stroke-width="1.500"/>',
 'bebe': '<path d="M20 7a4 4 0 0 1 8 0v4h-8z" fill="#E7A65A"/><path d="M14 11h20v6H14z" fill="{t}"/><path d="M15 17h18v24a3 3 0 0 1-3 3H18a3 3 0 0 1-3-3z" fill="#fff"/><path d="M15 29h18v12a3 3 0 0 1-3 3H18a3 3 0 0 1-3-3z" fill="{p}"/><path d="M15 24h6M15 30h6M15 36h6"/>',
 'farmacia': '<path d="M18 5h12v5H18z" fill="{g}"/><path d="M14 10h20v5H14z" fill="#fff"/><path d="M12 15h24v26a3 3 0 0 1-3 3H15a3 3 0 0 1-3-3z" fill="{n}"/><path d="M12 21h24v16H12z" fill="#fff"/><path d="M24 23.500v11M18.500 29h11" stroke="{r}" stroke-width="4.500"/>',
 'mascota': '<path d="M24 23c7 0 13 8 13 14 0 5-5 6-8 5s-7-1-10 0-8 0-8-5c0-6 6-14 13-14z" fill="{c}"/><ellipse cx="9" cy="21" rx="4.500" ry="6" fill="{c}"/><ellipse cx="18.500" cy="11.500" rx="4.500" ry="6.500" fill="{c}"/><ellipse cx="29.500" cy="11.500" rx="4.500" ry="6.500" fill="{c}"/><ellipse cx="39" cy="21" rx="4.500" ry="6" fill="{c}"/>',
 # Ropa y arreglo
 'ropa': '<path d="M17 6L4 14l5 10 5-3v23h20V21l5 3 5-10L31 6c-1 6-13 6-14 0z" fill="{z}"/><path d="M14 29h20M14 35h20" stroke="#fff" stroke-width="3"/>',
 'zapato': '<path d="M5 15c4 3 9 2 12-2 5 9 12 12 20 13 5 1 7 4 7 9H5z" fill="{r}"/><path d="M4 34h41v5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z" fill="#fff"/><path d="M19 21l4-3M24 25l4-3" stroke="#fff" stroke-width="3"/>',
 'accesorio': '<path d="M15 21v-6a9 9 0 0 1 18 0v6" fill="none" stroke-width="3.500"/><path d="M8 18h32l3 23a3 3 0 0 1-3 3H8a3 3 0 0 1-3-3z" fill="{m}"/><path d="M7 27h34" stroke-width="2"/><path d="M20 24h8v8h-8z" fill="{a}"/>',
 'belleza': '<path d="M17 21V11l10-6v16z" fill="{r}"/><path d="M15 20h14v10H15z" fill="{a}"/><path d="M12 29h20v15H12z" fill="#4A3A5E"/><path d="M39 6l1.500 4 4 1.500-4 1.500-1.500 4-1.500-4-4-1.500 4-1.500z" fill="{a}" stroke-width="1.500"/>',
 # Lo demás
 'papeleria': '<path d="M8 6h23a3 3 0 0 1 3 3v32a3 3 0 0 1-3 3H8z" fill="{z}"/><path d="M14 13h14v9H14z" fill="#fff"/><path d="M5 13h6M5 21h6M5 29h6M5 37h6"/><path d="M37 14l6 3-12 22-6 4 0-7z" fill="{a}"/><path d="M37 14l6 3-2 4-6-3z" fill="{k}"/>',
 'herramienta': '<path d="M20 19l6 5-13 19a4 4 0 0 1-7-5z" fill="{c}"/><path d="M13 13C18 5 28 3 36 8l7 8-6 6-5-4c-2 1-3 3-4 6l-9-7c1-2 1-3 0-4-2 0-4 0-6 0z" fill="{g}"/>',
 'electrico': '<path d="M24 4a14 14 0 0 1 8 25c-2 2-2 3-2 5H18c0-2 0-3-2-5a14 14 0 0 1 8-25z" fill="{a}"/><path d="M18 34h12v7a3 3 0 0 1-3 3h-6a3 3 0 0 1-3-3z" fill="{g}"/><path d="M18 39h12M20 20l4 4 4-4M24 24v10" fill="none"/>',
 'celular': '<path d="M15 3h18a4 4 0 0 1 4 4v34a4 4 0 0 1-4 4H15a4 4 0 0 1-4-4V7a4 4 0 0 1 4-4z" fill="#4A3A5E"/><path d="M15 9h18v27H15z" fill="{t}"/><path d="M26 11l-8 12h6l-2 10 9-13h-6z" fill="{a}" stroke-width="1.700"/><path d="M22 41h4" stroke="#fff"/>',
 'juguete': '<circle cx="12" cy="12" r="6" fill="{c}"/><circle cx="36" cy="12" r="6" fill="{c}"/><path d="M24 6c11 0 17 8 17 18s-7 19-17 19S7 34 7 24 13 6 24 6z" fill="{c}"/><ellipse cx="24" cy="31" rx="9" ry="7.500" fill="{p}"/><path d="M21 28h6l-3 3z" fill="{o}"/><path d="M24 31v3M16 20h.5M31.500 20h.5" stroke-width="4"/>',
 'regalo': '<path d="M8 21h32v20a3 3 0 0 1-3 3H11a3 3 0 0 1-3-3z" fill="{t}"/><path d="M5 14h38v8H5z" fill="{t}"/><path d="M20 14h8v30h-8z" fill="{r}"/><path d="M24 14C14 14 11 4 17 4c4 0 6 5 7 10 1-5 3-10 7-10 6 0 3 10-7 10z" fill="{r}"/>',
 'otro': '<path d="M5 15l19-9 19 9v20l-19 9-19-9z" fill="#D9A56B"/><path d="M5 15l19 9 19-9-19-9z" fill="#EBC492"/><path d="M24 24v20" /><path d="M14 10.500l19 9v7l-4-2-3 1v-4z" fill="{p}" stroke-width="1.700"/><path d="M5 15l19 9 19-9" fill="none"/>',
}

def main():
    ids = list(F)
    filas = -(-len(ids) // COLS)
    celdas = ''.join(
        f'<svg viewBox="0 0 48 48" width="{LADO}" height="{LADO}" fill="none" stroke="{C["o"]}" stroke-width="2.4" '
        f'stroke-linejoin="round" stroke-linecap="round">{dibujo.format(**C)}</svg>' for dibujo in F.values())
    html = ('<!doctype html><style>html,body{margin:0;background:transparent}svg{display:block}'
            f'body{{display:grid;grid-template-columns:repeat({COLS},{LADO}px);width:{COLS*LADO}px}}</style>{celdas}')
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as t:
        t = Path(t); (t / 'h.html').write_text(html, encoding='utf-8'); png = t / 'h.png'
        subprocess.run([EDGE, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--default-background-color=00000000',
                        f'--user-data-dir={t/"perfil"}', f'--window-size={COLS*LADO},{filas*LADO}', f'--screenshot={png}',
                        (t / 'h.html').as_uri()], check=True, capture_output=True, timeout=60)
        # Edge a veces regresa antes de terminar de guardar la imagen.
        for _ in range(100):
            if png.exists() and png.stat().st_size: break
            time.sleep(.2)
        time.sleep(.5)
        hoja = Image.open(png).convert('RGBA')
    SALIDA.mkdir(parents=True, exist_ok=True)
    for i, nombre in enumerate(ids):
        x, y = i % COLS * LADO, i // COLS * LADO
        fig = hoja.crop((x, y, x + LADO, y + LADO))
        assert fig.getbbox(), nombre
        fig.quantize(96, method=Image.Quantize.FASTOCTREE).save(SALIDA / f'{nombre}.png', optimize=True)
    print(len(ids), 'figuras,', sum(f.stat().st_size for f in SALIDA.glob('*.png')) // 1024, 'KB')
    if len(sys.argv) > 1:  # hoja de revisión
        fondo = Image.new('RGB', hoja.size, '#FCE9E1'); fondo.paste(hoja, (0, 0), hoja); fondo.resize((COLS*110, filas*110)).save(sys.argv[1])

main()
