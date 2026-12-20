/* Motor de los videos: cada video define DURACION y pintar(t); grabar.mjs pide cada cuadro. Sin animaciones CSS,
   así cada cuadro sale exacto y el video nunca se traba. */
(function () {
  const M = (window.M = {});
  M.clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
  M.ease = (x) => 1 - Math.pow(1 - x, 3);
  M.inOut = (x) => (x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2);
  M.back = (x) => { const c1 = 1.4, c3 = c1 + 1; return 1 + c3 * Math.pow(x - 1, 3) + c1 * Math.pow(x - 1, 2); };
  M.p = (t, a, b, f = M.ease) => f(M.clamp((t - a) / (b - a)));
  M.$ = (s) => document.querySelector(s);

  M.pon = (el, { o = 1, x = 0, y = 0, s = 1, r = 0 } = {}) => {
    if (typeof el === "string") el = M.$(el);
    el.style.opacity = o;
    el.style.visibility = o <= 0.002 ? "hidden" : "visible";
    el.style.transform = `translate(${x}px, ${y}px) scale(${s}) rotate(${r}deg)`;
  };

  /* Aparece en a (subiendo dy), se va en b (si b no es null). */
  M.entra = (el, t, a, b, { dy = 40, dx = 0, d = 0.55, s0 = 1, f = M.ease } = {}) => {
    if (typeof el === "string") el = M.$(el);
    if (t < a) return M.pon(el, { o: 0 });
    const k = M.p(t, a, a + d, f);
    const fuera = b == null ? 0 : M.p(t, b - 0.35, b);
    M.pon(el, {
      o: Math.min(M.clamp((t - a) / (d * 0.55)), 1 - fuera),
      x: (1 - k) * dx,
      y: (1 - k) * dy - fuera * 24,
      s: s0 + (1 - s0) * k,
    });
  };

  /* Círculo de "toque" sobre la pantalla. */
  M.toque = (el, t, a) => {
    if (typeof el === "string") el = M.$(el);
    const k = M.clamp((t - a) / 0.65);
    if (t < a || k >= 1) return M.pon(el, { o: 0 });
    M.pon(el, { o: k < 0.2 ? k * 5 : (1 - k) * 1.2, s: 0.45 + M.ease(k) * 0.9 });
  };

  /* Tarjeta final con el WhatsApp. */
  M.final = (t, a) => {
    const f = M.$("#final");
    M.pon(f, { o: M.p(t, a, a + 0.45) });
    f.querySelectorAll("[data-i]").forEach((h) => {
      M.entra(h, t, a + 0.25 + Number(h.dataset.i) * 0.13, null, { dy: 60, d: 0.7, f: M.back });
    });
    const wa = M.$("#final .wa");
    if (t > a + 1.4) M.pon(wa, { s: 1 + Math.sin((t - a - 1.4) * 4.2) * 0.025 });
  };

  M.listo = Promise.all([
    document.fonts.ready,
    ...[...document.images].map((i) => i.decode().catch(() => {})),
  ]);
})();
