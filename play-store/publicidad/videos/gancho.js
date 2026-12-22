/* Ayudas de los videos "gancho" (va después de motor.js). */
(function () {
  const M = window.M, WA = "M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413Z";
  const L = M.$(".lienzo");
  M.iconoWa = `<svg viewBox="0 0 24 24" fill="currentColor"><path d="${WA}"/></svg>`;

  /* Celular con todas sus pantallas y los toques: M.tel("tel", ["venta-0", ...], [[x, y], ...]) */
  M.tel = (id, pantallas, toques = [], extra = "") => {
    L.insertAdjacentHTML("beforeend", `<div class="tel capa" id="${id}"><div class="tel__p">${pantallas.map((p) => `<img data-p="${p}" src="../pantallas/${p}.webp" alt="">`).join("")}${extra}${toques.map(([x, y], i) => `<span class="toque" id="${id}-k${i}" style="left:${x * 100}%;top:${y * 100}%"></span>`).join("")}</div></div>`);
  };
  /* Qué pantalla se ve: [[segundo, "pantalla"], ...]. Si lleva "sube", entra como hoja desde abajo. */
  M.pantallas = (id, t, lista) => {
    const imgs = document.querySelectorAll(`#${id} img[data-p]`);
    imgs.forEach((i) => { i.style.opacity = 0; i.style.zIndex = 0; i.style.clipPath = "none"; });
    lista.forEach(([a, n], k) => {
      if (t < a && k) return;
      const im = document.querySelector(`#${id} img[data-p="${n}"]`);
      im.style.opacity = k ? M.clamp((t - a) / 0.12) : 1;
      im.style.zIndex = k + 1 > 2 ? 2 : k + 1;
      if (k) im.parentNode.insertBefore(im, im.parentNode.querySelector("span"));
    });
  };
  /* Cámara: cada parada pone el punto (fx, fy) de la pantalla en el punto (X, Y) del cuadro, con tamaño s y giro r. */
  M.cam = (id, t, paradas) => {
    let a = paradas[0], b = a, k = 0;
    for (let i = 0; i < paradas.length; i++) {
      if (t >= paradas[i].t) { a = b = paradas[i]; k = 0; const n = paradas[i + 1]; if (n && t > n.t - (n.d || 0.7)) { b = n; k = M.inOut(M.clamp((t - n.t + (n.d || 0.7)) / (n.d || 0.7))); } }
    }
    const v = (c, def = 0) => (a[c] ?? def) + ((b[c] ?? def) - (a[c] ?? def)) * k, el = M.$("#" + id);
    const s = v("s", 1) * (1 + Math.sin(t * 1.3) * 0.004), px = 18 + v("fx") * 764, py = 18 + v("fy") * 1570;
    el.style.opacity = t < paradas[0].t ? 0 : 1;
    el.style.visibility = t < paradas[0].t ? "hidden" : "visible";
    el.style.transformOrigin = `${px}px ${py}px`;
    el.style.transform = `translate(${v("X", 540) - px}px, ${v("Y", 1100) - py}px) scale(${s}) rotate(${v("r")}deg)`;
  };
  /* Subtítulo: entra de golpe (se lee desde el primer cuadro) y sale rápido. */
  M.cap = (id, t, a, b) => {
    const el = M.$("#" + id);
    if (t < a || (b != null && t >= b)) return M.pon(el, { o: 0 });
    const k = a <= 0 ? 1 : M.p(t, a, a + 0.22, M.back);
    M.pon(el, { o: 1, s: 0.72 + 0.28 * k, r: (1 - k) * -3 });
  };
  /* El gavilán cruza la pantalla de lado a lado. */
  M.vuela = (t, a, d = 1.15) => {
    const el = M.$(".gavi"), k = (t - a) / d;
    if (k < 0 || k > 1) return M.pon(el, { o: 0 });
    const x = -1350 + k * 2700, y = 500 + Math.pow(k * 2 - 1, 2) * -420 + 260;
    el.style.opacity = 1; el.style.visibility = "visible";
    el.style.transform = `translate(${x}px, ${y}px) rotate(${16 - k * 36}deg) scaleY(${1 - Math.abs(Math.sin(k * 9)) * 0.13})`;
  };
  M.quita = (t, a) => M.p(t, a, a + 0.5, (x) => x * x);

  if (!document.body.dataset.imagen) L.insertAdjacentHTML("beforeend", `<img class="gavi capa" src="../../../gavilan_app/assets/hawk/gavilan.png" alt="">
  <div id="cierre" class="capa">
    <div class="arr"></div><div class="aba"></div>
    <div class="z" id="z0" style="top:225px"><img src="../../../gavilan_app/assets/hawk/gavilan.png" alt="" style="width:470px"></div>
    <div class="z" id="z1" style="top:505px;font-size:128px;font-weight:800;letter-spacing:-.045em;line-height:1">Gavilán</div>
    <div class="z" id="z2" style="top:676px;font-size:62px;font-weight:800;letter-spacing:-.03em;line-height:1.12">Pruébala gratis en tu negocio.<br>Nosotros vamos y te enseñamos.</div>
    <div class="z" id="z3" style="top:905px"><div class="wa">${M.iconoWa}997 128 8373</div></div>
    <div class="z" id="z4" style="top:1078px;font-size:40px;font-weight:700">Tzucacab y alrededores · Celular Android</div>
    <div class="z" id="z5" style="top:1240px"><div style="font-size:38px;font-weight:600;color:#A9B1C0">Un proyecto de</div>
      <img src="../diseno/argon/logo-argon.svg" alt="" style="width:214px;margin:18px auto 14px;display:block">
      <div style="font-size:62px;letter-spacing:.05em;font-weight:800">ARGON <span style="font-weight:500;color:#C6CFD9">SCY</span></div></div>
  </div>`);
  M.cierre = (t, a) => {
    const k = M.p(t, a, a + 0.5, M.inOut), el = M.$("#cierre");
    el.style.opacity = t < a ? 0 : 1; el.style.visibility = t < a ? "hidden" : "visible";
    M.$("#cierre .arr").style.transform = `translateY(${(1 - k) * -1200}px)`;
    M.$("#cierre .aba").style.transform = `translateY(${(1 - k) * 760}px)`;
    [0.2, 0.32, 0.45, 0.65, 0.8, 0.75].forEach((r, i) => M.entra("#z" + i, t, a + r, null, { dy: i === 5 ? 90 : 60, dx: i ? 0 : -420, d: 0.55, f: M.back }));
    if (t > a + 1.4) M.pon("#z3", { s: 1 + Math.sin((t - a - 1.4) * 5) * 0.025 });
  };
  M.listo = Promise.all([document.fonts.ready, ...[...document.images].map((i) => i.decode().catch(() => {}))]);
})();
