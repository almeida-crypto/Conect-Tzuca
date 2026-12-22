"""Pista de sonido de un video "gancho": música bajita + efectos hechos aquí mismo (sin descargar nada).
Uso: py -I sonido.py video.html duracion musica.raw salida.wav   (musica.raw = s16le mono 44100; los efectos salen de SONIDOS del HTML)"""
import re, subprocess, sys, wave
from pathlib import Path
import numpy as np

SR = 44100
AQUI = Path(__file__).parent
rng = np.random.default_rng(4)
html, dur, musica, salida = Path(sys.argv[1]), float(sys.argv[2]), sys.argv[3], sys.argv[4]


def tiempo(d): return np.arange(int(SR * d)) / SR
def tono(f, d, caida, v=1.0): t = tiempo(d); return v * np.sin(2 * np.pi * f * t) * np.exp(-t * caida)
def suave(x, n): return np.convolve(x, np.ones(n) / n, 'same')
def ruido(d, n=6): x = suave(rng.standard_normal(int(SR * d)), n); return x / np.abs(x).max()
def junta(*partes):
    out = np.zeros(max(int(a * SR) + len(x) for a, x in partes))
    for a, x in partes: i = int(a * SR); out[i:i + len(x)] += x
    return out
def barrido(f0, f1, d, caida): t = tiempo(d); return np.sin(2 * np.pi * (f0 * t + (f1 - f0) * t * t / (2 * d))) * np.exp(-t * caida)
def onda(d, n): t = tiempo(d); return ruido(d, n) * np.sin(np.pi * t / d) ** 2
def wav(n):
    w = wave.open(str(AQUI / '../../gavilan_app/assets/sonidos' / n)); x = np.frombuffer(w.readframes(w.getnframes()), np.int16) / 32768
    return np.interp(np.arange(0, len(x), w.getframerate() / SR), np.arange(len(x)), x[::w.getnchannels()] if w.getnchannels() > 1 else x)
def moneda(v=1.0):
    f = rng.uniform(3600, 5200); return junta((0, tono(f, .22, 26, v)), (0, tono(f * 1.52, .18, 34, v * .6)))


FX = {
    'golpe': lambda: junta((0, barrido(150, 45, .3, 14)), (0, ruido(.05, 3) * .5)) * .9,
    'agua': lambda: junta((0, onda(.7, 9) * .5), *[(rng.uniform(0, .6), barrido(500, 1300, .08, 30) * .25) for _ in range(9)]),
    'raya': lambda: onda(.5, 3) * .22,
    'papel': lambda: onda(.24, 2) * .5,
    'hoja': lambda: onda(.28, 14) * .4,
    'vuelo': lambda: junta(*[(i * .17, onda(.24, 26) * (.95 - i * .1)) for i in range(5)]),
    'pop': lambda: barrido(420, 1050, .11, 24) * .6,
    'toque': lambda: junta((0, tono(1500, .05, 90, .5)), (0, ruido(.012, 2) * .3)),
    'tic': lambda: junta((0, tono(1050, .09, 45, .6)), (.0, tono(2100, .05, 80, .25))),
    'monedas': lambda: junta(*[(rng.uniform(0, 1.35), moneda(rng.uniform(.08, .2))) for _ in range(60)]),
    'barre': lambda: junta((0, onda(1.2, 12) * .45), *[(rng.uniform(.1, 1.2), moneda(rng.uniform(.05, .13))) for _ in range(30)]),
    'caja': lambda: junta((0, ruido(.03, 2) * .4), (.05, tono(2093, .9, 5, .4)), (.05, tono(4186, .6, 8, .2)), (.13, tono(2637, .9, 5, .4))),
    'mensaje': lambda: junta((0, tono(1175, .16, 16, .5)), (.11, tono(1568, .3, 12, .5))),
    'comanda': lambda: wav('comanda.wav') * 1.1, 'listo': lambda: wav('listo.wav') * 1.1,
    'cierre': lambda: junta((0, onda(.45, 20) * .6), (.5, barrido(150, 50, .3, 12) * .7)),
}

lineas = [l for l in html.read_text(encoding='utf-8').splitlines() if re.match(r'const (T|SONIDOS) =', l)]
import json
eventos = json.loads(subprocess.run(['node', '-e', '\n'.join(lineas) + '\nconsole.log(JSON.stringify(SONIDOS))'], capture_output=True, text=True, check=True).stdout)

n = int(SR * dur)
m = np.frombuffer(Path(musica).read_bytes(), np.int16)[:n].astype(float) / 32768
m = np.pad(m, (0, n - len(m)))
m *= .13 / (np.sqrt(np.mean(m ** 2)) + 1e-9)
fx = np.zeros(n)
for a, nombre in eventos:
    x = FX[nombre](); i = int(a * SR); k = min(len(x), n - i); fx[i:i + k] += x[:k] * .75
# La música baja un poco cuando suena un efecto.
env = suave(np.maximum.reduceat(np.abs(fx), np.arange(0, n, 441)), 9)
m *= 1 - .45 * np.clip(np.interp(np.arange(n), np.arange(len(env)) * 441, env) * 5, 0, 1)
t = np.arange(n) / SR
y = m * np.clip(t / .15, 0, 1) * np.clip((dur - t) / 1.4, 0, 1) + fx
y = np.tanh(y * 1.1) * .92
with wave.open(salida, 'wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype(np.int16).tobytes())
print(f'{html.stem}: {len(eventos)} efectos')
