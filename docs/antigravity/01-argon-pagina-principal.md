# Antigravity · Tarea 01 · Página principal de ARGON

## Cómo usar este archivo (para ti, no para Antigravity)

1. **Antes de pegar nada**, revisa la sección "Textos que decides tú" y cambia lo que no te guste.
2. En una terminal, dentro de `C:\Users\mende\PROYEC-INVEN`, crea una rama aparte para que nada toque `main`:
   `git checkout -b argon-pagina`
3. Abre la carpeta `PROYEC-INVEN` en Antigravity y pega **todo lo que está debajo de la línea "PROMPT"**.
4. Cuando Antigravity termine, **no publiques nada**. Avísame: yo reviso la rama, corrijo lo necesario, lo dejo
   ligero y lo publico en `argonscy.com`.
5. Si Antigravity pide permiso para algo fuera de `sitios/argon/` (instalar programas, tocar otras carpetas,
   entrar a Supabase o Cloudflare), dile que **no**.

### Textos que decides tú (Antigravity usará estos)

- **Frase principal:** "Proyectos hechos aquí, para negocios de aquí." *(cámbiala si quieres)*
- **Quiénes somos:** "ARGON reúne proyectos creados en Yucatán: software para negocios, piezas impresas en 3D
  y lo que venga. Cada proyecto nuevo nace con el respaldo de los anteriores."
- **¿Mostrar sus nombres y fotos?** No, por ahora. *(si quieren, se agrega después)*
- **Contacto:** `contacto@argonscy.com` (por ahora no hay WhatsApp de ARGON).

---

## PROMPT (pega desde aquí)

Eres un desarrollador web front-end. Vas a crear la página principal de **ARGON**, una marca madre que reúne
varios negocios pequeños de Yucatán, México. La página vivirá en `https://argonscy.com`. Todo el texto visible va
en **español de México**, claro y cercano, sin tecnicismos.

### Qué es ARGON y qué debe lograr la página
- ARGON es la marca que agrupa los proyectos de dos amigos. Su idea: que cada negocio nuevo no empiece de cero,
  sino con el nombre y la confianza que ya construyó ARGON.
- La página debe: (1) presentar ARGON en pocos segundos, (2) mostrar sus negocios como tarjetas que llevan a la
  página de cada uno, y (3) dejar claro que vendrán más.
- Público: gente y dueños de negocios de pueblos de Yucatán, casi todos desde un **celular sencillo con datos**.

### Concepto visual: "la tabla de ARGON"
- El argón es un gas noble que **brilla en tonos violeta/lila** dentro de los tubos de luz. Ese es el color de la
  marca: fondo oscuro, acentos violeta brillante, como un letrero de neón de argón.
- Cada negocio es un **"elemento"** de una tabla periódica propia, en un mosaico cuadrado con:
  número, símbolo de 2 letras, nombre y una línea de qué hace. ARGON es el elemento 18 (símbolo **Ar**).
- Se ve moderno y tecnológico, pero cálido y confiable (no frío ni de "empresa grande").

### Contenido (en este orden)
1. **Inicio:** logotipo de texto "ARGON" con un brillo de neón violeta que "enciende" al cargar (una vez, suave),
   la frase principal y un botón "Ver proyectos" que baja a la tabla.
   - Frase principal: "Proyectos hechos aquí, para negocios de aquí."
2. **Proyectos (la tabla):** las tarjetas salen de `sitios/argon/negocios.json` (ver formato abajo), no van
   escritas a mano en el HTML. Tarjeta activa = enlace a su página. Tarjeta "próximamente" = sin enlace, con
   aspecto apagado. Debe haber siempre una tarjeta final "Próximamente: tu siguiente proyecto" con estilo vacío.
3. **Quiénes somos:** un párrafo corto:
   "ARGON reúne proyectos creados en Yucatán: software para negocios, piezas impresas en 3D y lo que venga. Cada
   proyecto nuevo nace con el respaldo de los anteriores."
4. **Contacto:** botón de correo a `contacto@argonscy.com`.
5. **Pie:** "© 2026 ARGON · argonscy.com".

### Datos de los negocios: `sitios/argon/negocios.json`
Crea este archivo con este formato y estos dos negocios; la página lo lee al cargar. Agregar un negocio futuro debe
ser solo agregar un objeto más.
```json
[
  {
    "numero": 1,
    "simbolo": "Gv",
    "nombre": "Gavilán",
    "descripcion": "Punto de venta para tienditas, fondas y tiendas de ropa. Funciona sin internet.",
    "url": "https://gavilan.argonscy.com",
    "estado": "activo",
    "color": "#E2582B"
  },
  {
    "numero": 3,
    "simbolo": "Li",
    "nombre": "Lithium",
    "descripcion": "Piezas impresas en 3D para negocios y personas, a tu medida.",
    "url": "https://lithium.argonscy.com",
    "estado": "proximamente",
    "color": "#7FD1AE"
  }
]
```
Si el archivo no carga (por ejemplo, abierto sin servidor), la página debe mostrar estos dos negocios igual
(copia de respaldo dentro del JavaScript), nunca una sección vacía.

### Animaciones (que se sientan "chidas" pero ligeras)
- Encendido de neón del logotipo al cargar (parpadeo breve + brillo que se queda).
- Las tarjetas aparecen una tras otra al hacer scroll (usa `IntersectionObserver`).
- Al pasar el mouse o tocar una tarjeta activa: se eleva un poco, se inclina en 3D unos grados y su borde brilla
  con el color del negocio.
- Fondo: partículas o "gas" violeta muy sutil que se mueve lento. Debe pausarse cuando la pestaña no está visible.
- **Obligatorio:** si el sistema tiene `prefers-reduced-motion: reduce`, quita todas las animaciones y deja todo
  visible y quieto.

### Reglas técnicas (no negociables)
- Solo **HTML, CSS y JavaScript sin frameworks y sin paso de compilación** (nada de React, Next, Vite, npm ni
  Tailwind compilado). Archivos: `index.html`, `estilos.css`, `app.js`, `negocios.json`, `404.html` y una carpeta
  `img/` si hace falta. Todo dentro de `sitios/argon/`.
- **No toques ningún archivo fuera de `sitios/argon/`.** No instales programas. No uses ni pidas llaves,
  contraseñas, Supabase ni Cloudflare. No publiques nada.
- Sin librerías externas de JavaScript ni CSS desde internet. Si usas una tipografía, descárgala como `.woff2`
  dentro de `sitios/argon/fuentes/` (máximo 2 archivos) con `font-display: swap`; si no, usa la del sistema.
- **Peso máximo:** HTML + CSS + JS + JSON juntos menos de **100 KB** sin comprimir; la página completa con
  fuentes e imágenes, menos de **400 KB**. Imágenes en `.webp` o SVG.
- **Celular primero:** debe verse perfecto a 360 px de ancho, sin desplazamiento horizontal, con márgenes de
  16 px. Luego tableta y computadora.
- Accesible: contraste suficiente (texto claro sobre fondo oscuro), botones y enlaces con foco visible, las
  tarjetas se pueden usar con teclado, `lang="es"`, textos alternativos en imágenes.
- `<title>` "ARGON · Proyectos hechos en Yucatán" y una `<meta name="description">` de una línea. Agrega
  etiquetas Open Graph (`og:title`, `og:description`, `og:image` con `img/compartir.png` de 1200×630) para que se
  vea bien al compartir la liga por WhatsApp y Facebook.
- Sin cookies, sin analíticas, sin rastreadores, sin formularios.
- `404.html` con el mismo estilo: "Esta página no existe" y botón al inicio.

### Cómo comprobar antes de entregar
- Abre la página con un servidor local simple (por ejemplo, el que trae Antigravity) y revisa a 360 px, 768 px y
  1280 px. Haz capturas de las tres.
- Revisa la consola del navegador: cero errores.
- Activa "reducir movimiento" (o emúlalo en las herramientas del navegador) y confirma que no se mueve nada.
- Confirma que al quitar un negocio del JSON desaparece su tarjeta, y al agregar uno aparece.

### Qué entregar
- Los archivos dentro de `sitios/argon/`.
- Un resumen corto: qué archivos creaste, el peso total, y las 3 capturas.
- Cualquier cosa que no pudiste cumplir de estas reglas, dicha claramente.
