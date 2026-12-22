// Graba un video HTML (con DURACION y pintar(t)) a MP4, cuadro por cuadro, con Edge sin ventana y ffmpeg.
//   node grabar.mjs 1-cobrar.html ../videos-beta/1-cobrar.mp4
// Variables: FFMPEG (ruta de ffmpeg.exe), PERFIL (carpeta temporal para Edge), FPS (30 por defecto).
import { spawn, spawnSync } from "node:child_process";
import { pathToFileURL } from "node:url";
import path from "node:path";

const [, , html, salida] = process.argv;
const FPS = Number(process.env.FPS || 30);
const EDGE = "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe";
const puerto = Number(process.env.PUERTO) || 9400 + Math.floor(Math.random() * 400); // PUERTO fijo para grabar varios a la vez
const espera = (ms) => new Promise((r) => setTimeout(r, ms));
// Cierra Edge con todos sus procesos hijos (solo los que abrió este script).
const perfilEdge = `${process.env.PERFIL}-${puerto}`;
// Cierra Edge con todos sus procesos (solo los que usan el perfil temporal de esta grabación).
const cerrarEdge = () => {
  const marca = perfilEdge.replace(/'/g, "''");
  spawnSync("powershell", ["-NoProfile", "-Command",
    `Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like '*${marca}*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }`,
  ], { stdio: "ignore" });
};

const edge = spawn(EDGE, [
  "--headless=new", "--disable-gpu", "--hide-scrollbars", "--mute-audio",
  `--remote-debugging-port=${puerto}`, `--user-data-dir=${perfilEdge}`,
  "--window-size=1080,1920", "--force-device-scale-factor=1", "about:blank",
], { stdio: "ignore" });

let pagina;
for (let i = 0; i < 80 && !pagina; i++) {
  try {
    const lista = await (await fetch(`http://127.0.0.1:${puerto}/json/list`)).json();
    pagina = lista.find((x) => x.type === "page");
  } catch {}
  if (!pagina) await espera(250);
}
if (!pagina) { cerrarEdge(); throw new Error("Edge no arrancó"); }

const ws = new WebSocket(pagina.webSocketDebuggerUrl);
await new Promise((r) => (ws.onopen = r));
let n = 0;
const pendientes = new Map();
const oyentes = [];
ws.onmessage = (e) => {
  const m = JSON.parse(e.data);
  if (m.id && pendientes.has(m.id)) {
    const p = pendientes.get(m.id);
    pendientes.delete(m.id);
    m.error ? p.rej(new Error(m.error.message)) : p.res(m.result);
  } else if (m.method) oyentes.forEach((f) => f(m));
};
const cdp = (method, params = {}) => new Promise((res, rej) => {
  const id = ++n;
  pendientes.set(id, { res, rej });
  ws.send(JSON.stringify({ id, method, params }));
});
const evalua = async (expr) => {
  const r = await cdp("Runtime.evaluate", { expression: expr, awaitPromise: true, returnByValue: true });
  if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description || r.exceptionDetails.text);
  return r.result.value;
};

await cdp("Page.enable");
await cdp("Emulation.setDeviceMetricsOverride", { width: 1080, height: 1920, deviceScaleFactor: 1, mobile: false });
const cargo = new Promise((r) => oyentes.push((m) => m.method === "Page.loadEventFired" && r()));
await cdp("Page.navigate", { url: pathToFileURL(path.resolve(html)).href });
await cargo;
await evalua("M.listo.then(() => true)");

// Modo revisión: CUADROS="2,6.5,12" guarda esos instantes como JPG junto a la salida, sin hacer video.
if (process.env.CUADROS) {
  const fs = await import("node:fs");
  for (const t of process.env.CUADROS.split(",").map(Number)) {
    await evalua(`pintar(${t}); new Promise(r => requestAnimationFrame(() => r(true)))`);
    const { data } = await cdp("Page.captureScreenshot", { format: "jpeg", quality: 80 });
    fs.writeFileSync(`${salida}-${t}.jpg`, Buffer.from(data, "base64"));
  }
  ws.close(); cerrarEdge(); await espera(300); process.exit(0);
}

// DESDE y HASTA (en segundos) graban solo un tramo; exportar-ganchos.sh los graba a la vez y luego los une.
const total = Math.round(Math.min(await evalua("DURACION"), Number(process.env.HASTA || 1e9)) * FPS);
const inicio = Math.round(Number(process.env.DESDE || 0) * FPS);
const ff = spawn(process.env.FFMPEG, [
  "-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", String(FPS), "-c:v", "mjpeg", "-i", "-",
  "-c:v", "libx264", "-preset", "slow", "-crf", "19", "-pix_fmt", "yuv420p", "-movflags", "+faststart", salida,
], { stdio: ["pipe", "inherit", "inherit"] });

for (let i = inicio; i < total; i++) {
  await evalua(`pintar(${i / FPS}); true`);
  const { data } = await cdp("Page.captureScreenshot", { format: "jpeg", quality: 94, optimizeForSpeed: true });
  if (!ff.stdin.write(Buffer.from(data, "base64"))) await new Promise((r) => ff.stdin.once("drain", r));
  if (i % 90 === 0) process.stdout.write(`${Math.round((i / total) * 100)}% `);
}
ff.stdin.end();
await new Promise((r) => ff.on("close", r));
ws.close();
cerrarEdge();
console.log(`\nlisto: ${salida}`);
