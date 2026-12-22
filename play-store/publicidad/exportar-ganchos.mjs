// Saca cada diseño de ganchos/*.html como PNG al tamaño exacto (lo lee de <meta name="tam">), con Edge sin ventana.
//   node exportar.mjs              (todas)
//   node exportar.mjs 2-don-beto      (una)
import { spawn, spawnSync } from "node:child_process";
import { pathToFileURL } from "node:url";
import path from "node:path";
import os from "node:os";
import fs from "node:fs";

const EDGE = "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe";
const puerto = 9850 + Math.floor(Math.random() * 100);
const espera = (ms) => new Promise((r) => setTimeout(r, ms));
// Cierra Edge con todos sus procesos hijos (solo los que abrió este script).
const perfilEdge = `${process.env.PERFIL || path.join(os.tmpdir(), "gavilan-ganchos-edge")}-${puerto}`;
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

const aqui = path.dirname(new URL(import.meta.url).pathname.replace(/^\/([A-Z]:)/, "$1"));
const salida = path.join(aqui, "imagenes-nuevas");
fs.mkdirSync(salida, { recursive: true });
const solo = process.argv[2];
const archivos = fs.readdirSync(path.join(aqui, "ganchos")).filter((f) => f.endsWith(".html") && (!solo || f === `${solo}.html`));
await cdp("Page.enable");
for (const f of archivos) {
  const ruta = path.join(aqui, "ganchos", f);
  const [w, h] = fs.readFileSync(ruta, "utf8").match(/name="tam" content="(\d+)x(\d+)"/).slice(1).map(Number);
  await cdp("Emulation.setDeviceMetricsOverride", { width: w, height: h, deviceScaleFactor: 1, mobile: false });
  const cargo = new Promise((r) => oyentes.push((m) => m.method === "Page.loadEventFired" && r()));
  await cdp("Page.navigate", { url: pathToFileURL(ruta).href });
  await cargo;
  await evalua(`(async () => { await document.fonts.ready; await Promise.all([...document.images].map(i => i.decode().catch(() => {}))); await new Promise(r => setTimeout(r, 300)); return true; })()`);
  const { data } = await cdp("Page.captureScreenshot", { format: "png", clip: { x: 0, y: 0, width: w, height: h, scale: 1 } });
  fs.writeFileSync(path.join(salida, f.replace(".html", ".png")), Buffer.from(data, "base64"));
  console.log(f, `${w}x${h}`);
}
ws.close(); cerrarEdge(); await espera(300); process.exit(0);
