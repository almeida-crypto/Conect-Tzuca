# Tarea para Antigravity · Nueva página de Gavilán (gavilan.argonscy.com)

## Cómo usar este archivo (para ti, no para Antigravity)

1. Llena **"Lo que decides tú"**.
2. En una terminal crea una rama para que nada toque `main`:
   `cd C:\Users\mende\PROYEC-INVEN; git checkout -b pagina-gavilan`
3. Abre la carpeta `C:\Users\mende\PROYEC-INVEN` en Antigravity y pega todo lo que está debajo de **"PROMPT"**.
   Esta carpeta tiene el código de la app: el prompt le prohíbe tocar algo fuera de `play-store/web/`.
   Si te pide permiso para otra cosa (la app, Supabase, instalar programas), dile que **no**.
4. Cuando termine, avísame: reviso, la dejo ligera y la publico.

### Lo que decides tú

- **WhatsApp para la beta** (el mismo de ARGON, 10 dígitos): `9971288373`
- **Frase principal:** "El punto de venta de tu negocio, aunque no haya internet." *(cámbiala si quieres)*

### Para volver a sacar las capturas (cuando cambie la app)

```powershell
cd C:\Users\mende\PROYEC-INVEN\gavilan_app; flutter test test/web_assets_test.dart --run-skipped -t golden; cd ..; py -I play-store/capturas_a_webp.py .
```

---

## PROMPT (pega desde aquí)

Eres un desarrollador web front-end. Vas a rediseñar la página de **Gavilán**, una app de punto de venta para
negocios pequeños de Yucatán, México (tienditas, fondas, papelerías, ferreterías, tiendas de ropa y zapatos).
La página vive en `https://gavilan.argonscy.com` y hoy es muy simple: una lista de funciones en texto.
Quiero una página que **enseñe la app de verdad**, con capturas reales y animaciones, y que dé confianza.
Todo el texto en **español de México**, claro y cercano, sin tecnicismos (nada de "POS", "SaaS", "sincronización
en la nube": di "punto de venta", "se respalda solo").

### Reglas de oro (no negociables)
- **Solo puedes crear o cambiar archivos dentro de `play-store/web/`.** Esta carpeta es parte del repositorio de
  la app: no toques `gavilan_app/`, `docs/`, `cloudflare/`, ni nada más. No instales programas, no uses llaves,
  contraseñas, Supabase ni Cloudflare. No publiques nada.
- `privacidad.html` y `borrar-cuenta.html` son textos legales: **no cambies su texto**. Solo puedes darles el mismo
  encabezado, pie y estilo visual que la página nueva.
- HTML, CSS y JavaScript **sin frameworks y sin compilar** (nada de React, Vite, npm ni Tailwind compilado).
  Sin librerías externas desde internet. Archivos: `index.html`, `estilos.css`, `app.js`, más las páginas que ya existen.
- Sin cookies, analíticas, rastreadores ni formularios.

### La marca de Gavilán (usa estos valores)
- Colores: marca naranja `#E2582B` (oscuro `#B8431B`, suave `#FCE9E1`); verde "cenote" `#0E7A70` (oscuro
  `#095A53`, suave `#DDF1EE`) que es el color del botón Cobrar; amarillo "Izamal" `#F2AE1C`; fondo `#F5F4F1`;
  tinta `#1B1A19`; tinta suave `#66625D`; líneas `#E3E0DA`.
- Letra: la app usa **Manrope**. Descárgala como `.woff2` (latín, pesos 500 y 800, máximo 2 archivos) en
  `play-store/web/fuentes/` con `font-display: swap`. Si no puedes, usa la del sistema.
- Logo: `img/gavilan-logo.webp` (un gavilán en vuelo, fondo transparente, 512×293).
- Estilo: cálido, claro y confiable, como la app (fondo crema, tarjetas blancas redondeadas). No oscuro.

### Capturas reales de la app (ya están, úsalas tal cual; no inventes pantallas)
En `play-store/web/img/app/`, de una "tiendita de ejemplo" (Abarrotes Doña Mary):
- Celular (720 px de ancho, proporción 360×740): `celular-cobrar.webp`, `celular-inventario.webp`,
  `celular-fiados.webp`, `celular-caja.webp`
- Computadora (1280×800): `compu-cobrar.webp`, `compu-inventario.webp`, `compu-fiados.webp`, `compu-caja.webp`

### Contenido (en este orden)
1. **Inicio:** logo, "Gavilán", la frase principal "El punto de venta de tu negocio, aunque no haya internet.",
   un texto corto ("Cobra, fía, aparta y lleva tu inventario desde tu celular o tu computadora."), botón principal
   "Quiero probarla" (WhatsApp, ver abajo) y un **celular dibujado con CSS** que muestra `celular-cobrar.webp`.
   Detrás del celular, la vista de computadora `compu-cobrar.webp` dentro de una laptop/monitor dibujado con CSS,
   un poco más atrás, para mostrar que funciona en los dos.
2. **Cinta de confianza:** tres datos cortos con ícono: "Funciona sin internet", "Celular y computadora",
   "Hecho en Yucatán".
3. **Recorrido por la app** (la parte principal): pestañas o pasos **Cobrar · Inventario · Fiados · Caja**.
   Al elegir uno, el celular cambia de captura con una transición suave y al lado aparece su explicación:
   - **Cobrar:** toca los productos o usa el lector de códigos; efectivo, tarjeta o transferencia; ticket por WhatsApp.
   - **Inventario:** existencias, aviso cuando algo se acaba, tallas y colores, conteo de la tienda.
   - **Fiados:** quién te debe y cuánto, abonos, apartados con sus reglas, saldo a favor.
   - **Caja:** cuánto debe haber en el cajón, corte del día, lo que se vendió.
   En celular, las pestañas se pueden deslizar y avanzan solas cada 6 segundos (se detiene si la persona toca algo
   o si tiene "reducir movimiento").
4. **En la computadora también:** la captura `compu-*.webp` correspondiente dentro del monitor, con el texto
   "En el mostrador, con teclado y lector de códigos. Atajos como F2 para cobrar."
5. **Para qué negocios:** fichas con ícono: Tienditas y abarrotes · Fondas y cocinas · Papelerías ·
   Ferreterías · Ropa y zapatos.
6. **Tu equipo:** "Tus cajeros entran con su propio acceso y no ven lo que solo le toca al dueño."
7. **Beta cerrada:** recuadro destacado: "Gavilán se está probando con negocios de la región. Durante la prueba
   tienes todo incluido, sin costo." Botón "Quiero probarla" (WhatsApp).
8. **Pie:** ligas a "Aviso de privacidad" (`/privacidad`), "Borrar mi cuenta" (`/borrar-cuenta`), "Contacto"
   (`mailto:contacto@argonscy.com`), y "Gavilán es un proyecto de ARGON" con liga a `https://argonscy.com`.

### WhatsApp
- Número: (pegar aquí). Liga: `https://wa.me/52XXXXXXXXXX?text=Hola%2C%20quiero%20probar%20Gavil%C3%A1n%20en%20mi%20negocio`
- Si no hay número, los botones van a `mailto:contacto@argonscy.com?subject=Quiero%20probar%20Gavil%C3%A1n`.
- No pongas botón de Google Play todavía (la app aún no es pública).

### Animaciones (vistosas pero ligeras)
- El gavilán del logo entra "volando" una vez al cargar (desliza y se asienta).
- El celular del inicio flota muy despacio (sube y baja unos px).
- Secciones y fichas aparecen al hacer scroll (`IntersectionObserver`).
- Cambio de captura en el recorrido: deslizamiento o fundido de 300 ms.
- **Obligatorio:** con `prefers-reduced-motion: reduce`, todo quieto y visible.
- En celular, no cargues la captura de computadora del inicio (ahorra datos): muéstrala solo desde 768 px.

### Peso y rendimiento
- HTML + CSS + JS + fuentes: menos de **150 KB**. Página completa en celular (con las capturas que se ven):
  menos de **500 KB**.
- Todas las `<img>` con `width`, `height`, `alt` descriptivo, `decoding="async"`, y `loading="lazy"` salvo la
  del inicio.
- Celular primero: perfecta a 360 px, sin desplazamiento horizontal.

### SEO y al compartir
- `<title>` "Gavilán · Punto de venta para negocios de Yucatán", `meta description`, Open Graph con imagen
  `img/compartir.png` de 1200×630 (créala con el logo, el nombre y una captura; menos de 150 KB).
- `lang="es"`, `theme-color` `#E2582B`, favicon con el gavilán.

### Cómo comprobar antes de entregar
- Capturas de toda la página a 360 px, 768 px y 1280 px.
- Cero errores en la consola. Que `privacidad.html` y `borrar-cuenta.html` conserven su texto completo.
- Con "reducir movimiento", nada se mueve.
- Prueba los botones de WhatsApp o correo.

### Qué entregar
- Resumen de archivos creados o cambiados (todos dentro de `play-store/web/`), peso total y capturas.
- Lo que no pudiste cumplir, dicho claramente.
