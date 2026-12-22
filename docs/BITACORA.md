# Bitácora

Registro de lo que se ha hecho, en orden. Las entradas nuevas van al final.

---

## 20 de octubre de 2026 · Sesión 1

### 1. Lectura del documento maestro
Se leyó el PDF del ecosistema. Puntos clave que guían todo lo demás:
- Dos productos separados: **Directorio Tzucacab** (B2C, ya existe) y **Sistema POS** (B2B, este).
- El POS debe funcionar **sin internet** (offline-first), en celular y con un panel web ligero para laptop.
- Módulos por giro: mostrador y escáner, restaurante (meseros, cocina, caja), fiados y apartados, pacas y lotes, ventas por tanda.
- Costo de servidor cerca de $0: tickets como imagen generados en el teléfono, fotos comprimidas a WebP 600×600 y plan gratis solo con iconos.
- Monetización por suscripción (Semilla gratis, Emprendedor, Negocio/Restaurante), sin anuncios.

Nota: al extraer el texto del PDF, la tabla de planes salió desordenada. Algún detalle de los límites puede necesitar confirmación.

### 2. Elección de tecnología
- Se compararon Flutter, React Native con Expo y PWA.
- **Decisión:** Flutter para la app móvil, porque el usuario ya sabe Dart y tiene Android Studio instalado, y Next.js para el panel web más adelante.
- El POS tiene **su propio proyecto de Supabase**, separado del Directorio. Ver [DECISIONES.md](DECISIONES.md).

### 3. Base de datos
- Se escribió el esquema completo en `pos-backend/supabase/migrations/0001_init.sql`.
- Primer intento de aplicarlo: ningún proyecto existente servía. *Proyecto-Tzuca* y *Tzuca-pruebas* son del Directorio y ya tenían tablas con los mismos nombres. Se pidió crear uno nuevo.
- El usuario creó **proyecto-Gavilan** y ahí se aplicó la migración `pos_init`: 21 tablas, todas con RLS.
- El revisor de seguridad de Supabase avisó que tres funciones auxiliares se podían llamar sin sesión. Se corrigió con la migración `pos_lock_down_functions` (`0002_lock_down_functions.sql`).
- Detalle en [BASE_DE_DATOS.md](BASE_DE_DATOS.md).

### 4. Diseño: primera maqueta
- Maqueta interactiva en HTML con las pantallas Cobrar, Fiados, Inventario y Caja, y un inicio animado.
- Dirección visual: papel y tinta, "talonario" para la cuenta, sellos PAGADO y FIADO, sin degradados ni efectos de moda.
- El usuario la sintió genérica y pidió que el gavilán **cruce planeando y deje el nombre escrito**. El lema "ojo de gavilán para tu negocio" le gustó desde el inicio.

### 5. Diseño: el gavilán, varias rondas
- Los primeros dibujos se hicieron sin poder verlos y salieron mal: uno parecía pato.
- Se montó un **servidor local** (`design-lab/server.js`) para ver cada versión en el navegador integrado y corregir viendo.
- Con dos referencias del usuario (una foto de vuelo y una ilustración plana con contorno) se hizo un ave ilustrada nueva, con el **ala articulada en hombro y muñeca** para un aleteo natural.
- Se basó en el **gavilán caminero**, el gavilán común de Yucatán.
- La cara se rehízo dos veces. La versión final sigue la foto que mandó el usuario: cabeza redonda gris, ojo amarillo grande, cera amarilla que corre bajo el ojo y pico corto en gancho.
- Toque yucateco en el inicio: **greca maya** bajo el nombre y franja de **bordado de hipil** al pie, más el texto "hecho en Tzucacab, Yucatán".
- El usuario lo aprobó así, sabiendo que se puede ajustar en el futuro.
- Detalle en [DISENO.md](DISENO.md).

### 6. App Flutter
Se creó `gavilan_app/` (Flutter 3.47.6, Dart 3.13.5) con:
- **Inicio animado:** el mismo gavilán por piezas, con dos aleteos, planeo y el nombre revelado tras la cola. Siguen la greca, el lema, el hipil y la entrada a la app. Un toque lo salta.
- **Cobrar:**
  - Cuadrícula de productos y búsqueda por nombre o código. El lector USB funciona escribiendo el código y Enter.
  - Venta rápida por monto, cuenta editable y cobro con "¿con cuánto paga?" y cambio.
  - Efectivo, tarjeta o transferencia, fiar a un cliente nuevo o existente, y ticket con sello que se comparte por WhatsApp como texto.
- **Fiados:**
  - Total en la calle y deudores ordenados por atraso, con raya roja a partir de 2 semanas.
  - Abonos, historial por cliente y recordatorio por WhatsApp.
- **Inventario:**
  - Existencias con barra y aviso de productos por acabarse.
  - Alta y edición de productos con icono, entrada de mercancía y opción de ocultar.
- **Caja:**
  - Abrir con fondo, gastos y entradas.
  - Corte calculado con las ventas, abonos y movimientos reales.
  - Efectivo contado contra esperado ("te sobran" o "te faltan"), cierre con confirmación e historial.
- **Más:** módulos con el plan que los incluye, y "Mi plan" con comparación y vista previa de cada plan.
- **Planes:** límites del plan gratis aplicados, con 30 productos, 20 deudores, sin fotos y marca de agua en el ticket.

Verificación:
- `flutter analyze` sin problemas.
- 8 pruebas pasan: lógica de caja y fiados, arranque y flujo de cobro hasta el ticket.
- Una prueba de cuadros visuales del inicio queda en pausa a propósito.
- Probado en el navegador con tamaño de celular: una venta de $78 pagada con $100 dio $22 de cambio, el corte subió exactamente $78 y el inventario se descontó.

Errores encontrados y corregidos durante las pruebas:
- Los bordes de "tecla" de botones y fichas rompían el dibujo en Flutter (borde redondeado con colores distintos por lado).
- El sello del ticket tapaba la marca de agua.
- El botón "Transferencia" se cortaba en pantallas angostas.

### 7. Documentación
Se creó esta carpeta `docs/` y el `README.md` de la raíz para llevar el control.

---

## 26 de octubre de 2026 · Sesión 2

### 1. Repositorio en GitHub
- El usuario creó [almeida-crypto/Conect-Tzuca](https://github.com/almeida-crypto/Conect-Tzuca). Es **público**.
- Se inició git en la carpeta, con la rama `main`, y se subió el primer commit con todo el proyecto.
- **Decisión del usuario:** dejarlo público pero **sin el PDF maestro**, que tiene la estrategia de negocio. El PDF se queda solo en la copia local y `.gitignore` excluye cualquier `.pdf`.
- `.gitignore` también deja fuera la carpeta `build` de Flutter (154 MB), los `.env`, las llaves de firma y la configuración local de Claude Code.
- `.gitattributes` fija los saltos de línea en LF, para evitar ruido entre Windows y GitHub.
- Antes de subir se revisó que no hubiera llaves ni contraseñas en los archivos.

### 2. Etapa 1: la app guarda los datos en el teléfono
- Se agregaron **Drift 2.35** y `drift_flutter`: una base SQLite dentro del teléfono (`gavilan_app/lib/data/`).
- **Tablas locales** con los mismos nombres que en Supabase: productos, clientes, ventas y renglones, fiados, cortes, movimientos de caja y un `meta` con el nombre del negocio, el folio y el plan.
- **`StoreRepository`:** la interfaz entre la app y el guardado. Hoy usa Drift; después se podrá cambiar a PowerSync sin tocar las pantallas.
- **Al abrir:** se carga todo lo guardado antes de mostrar la app.
- **En cada cambio:** venta, abono, gasto, producto, apertura o cierre de caja y plan se escriben al momento, en orden. La venta va completa en una transacción.
- **Primer arranque:** después del gavilán aparece la bienvenida. Se escribe el nombre del negocio y se empieza vacío, o se prueba la tiendita de ejemplo.
- **En Más:** "Borrar todo y empezar de nuevo", con confirmación.
- **En el navegador:** sigue trabajando en memoria, porque es solo la vista previa.

Errores que encontraron las pruebas nuevas, ya corregidos:
- **El plan se perdía:** si se cambiaba de plan justo después de cargar el ejemplo, el guardado del ejemplo terminaba después y regresaba el plan a Semilla. Ahora el plan entra a la misma fila de escrituras.
- **La existencia podía regresar:** si se vendía un producto con su ficha de edición abierta, al guardar se regresaba la existencia vieja. Ahora el formulario parte del producto como está al momento de guardar.

Verificación:
- 13 pruebas pasan, entre ellas guardar, cerrar y reabrir sobre SQLite real: ventas, cambio, fiados, corte, inventario, folio y plan siguen ahí.
- También pasan la de la bienvenida y la de borrar todo.

### 3. Prueba en Android (emulador)
- Se compiló la app para Android y se instaló en el emulador `almeida-manuel`. El primer intento se quedó "offline" y arrancó con un arranque limpio.
- **Inicio, bienvenida y tiendita de ejemplo** se ven bien en el teléfono.
- **Venta de 2 kg de huevo, 4 pagados con 00:** dio 6 de cambio.
- **Cierre forzado y reapertura:** la app entró directo al negocio. El corte conservó las 6 ventas, 98 en efectivo y 68 esperados en caja.
- **Reinstalación encima (actualización):** los datos siguieron ahí y el folio continuó en A-0044.
- **Corregido:** en pantallas de teléfono el sello PAGADO tapaba los montos de Recibió y Cambio. Ahora cae en un espacio libre al pie del ticket.
- **Visto y anotado en pendientes:** al abrir, Android muestra un instante la pantalla blanca con el logo de Flutter.

### 4. Sincronización con Supabase e inicio de sesión
- **Decisión del usuario:** sincronización propia sobre Supabase, sin PowerSync. Así no hay cuenta nueva ni costo extra. El plan gratis de PowerSync se desactiva tras 7 días sin uso, y el de pago empieza en ~$49 USD al mes.
- **Migración `0003_sync.sql`** (`pos_sync`), aplicada en proyecto-Gavilan cuando la base aún estaba vacía:
  - Columnas para lo que guarda la app: forma de pago y cuánto se recibió en cada venta, orden de los renglones, y forma de pago y turno de cada abono.
  - `synced_at` con la hora del servidor en cada fila.
  - `create_business` acepta el id del teléfono.
  - Candado: el plan solo lo cambia el sistema de cobro.
  - El revisor de seguridad sigue con solo los 3 avisos intencionales.
- **Fila de pendientes (`outbox`)** en el teléfono. La base local pasó a la versión 2, con migración automática.
- **Motor de sincronización** (`lib/state/sync.dart`):
  - Sube en orden y se detiene si algo falla.
  - Baja solo cuando no queda nada por subir.
  - Corre al abrir, cada minuto, después de cada cambio y al volver la red.
- **Cuenta opcional** con correo y contraseña, en la pantalla "Cuenta y respaldo". Se abre desde la pastilla del encabezado, desde Más o desde la bienvenida ("¿Ya tienes cuenta?").
- **Pastilla real** en el encabezado: Sin internet, Sin respaldo, Por subir, Respaldado o Revisar respaldo. Reemplaza la simulación anterior.

Error encontrado por las pruebas y corregido:
- **El motor dejaba de reintentar:** si no alcanzaba el servidor, se marcaba "sin internet" y esperaba un aviso de red que, con Wi-Fi conectado pero sin salida, nunca llega. Ahora solo deja de intentar cuando el sistema dice que no hay ninguna red.

Verificación:
- **21 pruebas pasan.** 8 son de sincronización, contra un servidor simulado que se comporta como Supabase:
  - Subir un negocio existente.
  - Otro teléfono lo baja y ve ventas nuevas.
  - Dos teléfonos venden sin internet y la existencia cuadra (21 − 4 − 3 = 14 en ambos).
  - El ejemplo no se sube.
  - Alta de un negocio con sesión iniciada.
  - Conflicto entre dos negocios.
  - Un error del servidor no pierde nada.
  - Sin sesión no se anota nada.
- **Emulador:** la actualización conservó los datos (migración v1 → v2), y la pastilla y la pantalla de cuenta se ven bien.
- **No probado todavía contra el Supabase real:** hace falta que el usuario cree su cuenta desde la app.

---

## 31 de octubre de 2026 · Sesión 3

Supabase seguía sin cuentas ni datos: la prueba del respaldo espera a que el usuario cree su cuenta desde la app. Mientras, se completó el mostrador.

### 1. Escáner con la cámara (`mobile_scanner` 7.4)
- Pantalla nueva `lib/ui/scan/`, que se abre desde el botón de cámara de Cobrar. Tiene dos modos:
  - **Cobrar:** cada código suma el producto a la cuenta, con vibración y "+1 Coca · $18".
  - **¿Cuánto cuesta?:** muestra el precio en grande y la existencia, sin tocar la cuenta.
- **Código desconocido:** ofrece "Darlo de alta". Abre la ficha con el código ya puesto, respeta el límite del plan y, al guardar, suma el producto a la cuenta.
- **Ficha de producto:** botón para leer el código con la cámara.
- La lógica está en `ScanSession`, en Dart puro. Si el mismo código se queda frente a la cámara, cuenta una vez; vuelve a contar si se retira y se acerca otra vez.
- Linterna y mensajes claros si no hay permiso de cámara.

### 2. Ticket como imagen
- "Mandar por WhatsApp" convierte el ticket en PNG (`RepaintBoundary`) y abre el menú de compartir. Se genera en el teléfono y no se guarda en ningún servidor.
- Si algo falla, se manda como texto. También hay un botón "Mandar como texto".

### 3. Arreglos encontrados en el camino
- **Faltaba el permiso de internet** en la versión final de Android. En depuración Flutter lo agrega solo, por eso no se notaba, pero la app compilada para entregar no habría podido respaldar. Ya está en el manifiesto.
- **El nombre de la app** en el teléfono era "gavilan"; ahora es "Gavilán" en Android e iPhone. También se agregó el texto que pide permiso de cámara en iPhone.
- **Pantalla del escáner, dos errores de diseño vistos en el emulador:**
  - El panel de abajo salía pegado arriba.
  - Después, la barra de arriba quedó a media pantalla.

  Los dos ya están corregidos.

### Verificación
- 29 pruebas pasan, 8 nuevas del escáner.
- En el emulador:
  - El permiso de cámara se pide con el nombre "Gavilán".
  - La cámara abre con su marco de lectura.
  - El cambio de modo funciona.
  - Una venta de $18 abre el menú de compartir con el ticket como imagen, con sello y marca de agua.
- **No probado:** leer un código real (el emulador no tiene cámara que apunte a uno) y WhatsApp (no está instalado en el emulador).
- **Visto y anotado:** un error interno de Flutter 3.47 con su efecto de estiramiento de listas. Sigue igual después de una compilación limpia y no detiene la app.

### 4. Primera prueba en el celular del usuario
- Se entregó la app como APK de versión final, en dos variantes de menos de 30 MB: `Gavilan-celular-moderno.apk` (arm64) y `Gavilan-celular-antiguo.apk` (armeabi-v7a). Se compilan con `flutter build apk --release --split-per-abi`.
- **El usuario probó** el escáner con un producto real (alta, cobro y "¿Cuánto cuesta?"), el inventario, una venta, salir y volver a entrar sin perder nada, y el ticket como imagen por WhatsApp. También creó su cuenta y confirmó el correo. Comentó que la app se siente muy fluida.
- **En Supabase llegó todo:**
  - 1 usuario confirmado.
  - El negocio "Don Buky", con el usuario como dueño.
  - El producto con su código de barras.
  - La venta con su renglón y el corte.
  - El movimiento de inventario, con la existencia ya restada por el servidor (9).
- La cadena completa quedó probada de punta a punta: escanear, vender, guardar en el teléfono, subir a la nube y sumar existencias en el servidor.

### 5. Módulos: pacas y lotes, apartados y pedidos por tanda
Se abren desde **Más → Módulos** con el plan Emprendedor o superior. Los tres guardan en el teléfono y se respaldan en la nube como lo demás.

- **Pacas y lotes:**
  - Se registra la inversión.
  - Cada venta se anota con botones rápidos ($20 a $200) o con un monto libre.
  - Una barra muestra cuánto falta para recuperar lo invertido y, después, la ganancia.
  - Lo cobrado entra en efectivo al corte de caja. El plan gratis permite 1 paca activa.
- **Apartados:**
  - Cliente, artículo, precio, anticipo, forma de pago y fecha límite (30 días de inicio).
  - Abonos hasta liquidar; al cubrir el total queda "liquidado" solo.
  - Aviso de vencido, cancelación sin borrar lo abonado y comprobante por WhatsApp.
  - Al corte entra lo pagado en efectivo; tarjeta y transferencia van en su renglón.
  - El anticipo se distingue de los abonos en la lista y en el comprobante.
- **Pedidos por tanda** (cochinita del domingo, marquesitas, cenas):
  - Pedidos con cliente, detalle, total y WhatsApp opcional.
  - Entrega (pendiente, listo, entregado) y pago en un toque cada uno.
  - Resumen de vendido, cobrado, por cobrar, insumos y ganancia.
  - Aviso por WhatsApp cuando el pedido está listo.
  - No entra al corte de caja; queda anotado decidirlo.
- **Base de datos:**
  - Migración `0004_modules_sync`: `synced_at` en las seis tablas de módulos y turno de caja en las ventas de paca y los abonos de apartado.
  - En el teléfono, la base pasa a la versión 3. La actualización conserva los datos que ya había.
- **Otros cambios:**
  - Los calendarios ahora salen en español (es_MX).
  - El selector de clientes acepta un título ("¿Quién aparta?").

### Verificación
- 38 pruebas pasan. Las nuevas cubren:
  - Cada módulo y su efecto en el corte.
  - Que se guarden y vuelvan al abrir la app.
  - Que se suban y otro teléfono los baje, incluido un apartado que se liquida en un teléfono y llega liquidado al otro.
- **En el emulador:**
  - La app pasó de la base versión 2 a la 3 sin perder ventas.
  - Pacas: una paca de $3,500 con ventas.
  - Apartados: vestido de $600, $200 de anticipo y $400 de abono; quedó liquidado.
  - Tandas: cochinita con un pedido de $180, marcado listo y pagado.
  - El corte cuadró: $954 antes de los módulos, más $350 de pacas y $600 de apartados, da $1,554.
- **Arreglado en la revisión:**
  - "1 pedidos" ahora dice "1 pedido".
  - El anticipo aparecía como "Abono".

## 1 de noviembre de 2026 · Sesión 4

### Gavilán nuevo en el inicio
- El usuario quería un gavilán mejor dibujado, sin cambiar nada más del inicio.
- Se descartó pedir la animación a un editor externo: Flow (Google) solo genera imágenes y video. Un video no tiene fondo transparente, así que taparía el nombre y la greca.
- Con un prompt nuestro, el usuario generó en Flow una ilustración plana con grecas mayas y la paleta de la app.
- Se le quitó el fondo y se separó en tres capas PNG: ala lejana, cuerpo y ala cercana. El lomo que tapaba el ala se pintó en el cuerpo, para que no quede hueco al aletear.
- La animación es la misma de antes: dos aleteos, planeo, el nombre que se revela detrás de la cola y los mismos tiempos. El ave quedó un poco más grande (250 en lugar de 240 de ancho de diseño).
- Se borraron las piezas SVG viejas del vuelo. `gavilan.svg` se queda porque lo usan la bienvenida y el encabezado.
- **Verificación:**
  - Las 38 pruebas pasan.
  - Los cuadros de prueba del inicio están regenerados.
  - Se grabó el inicio en el emulador y el usuario lo aprobó.

### Pulido para entregar
- **Icono:** la cabeza del gavilán nuevo sobre óxido, en Android (adaptable, se ve bien en círculo o cuadro) e iPhone. Reemplaza el logo de Flutter.
- **Pantalla de carga:** fondo papel en Android e iPhone, sin destello blanco. En Android 12 o más aparece el icono en el centro y luego entra el inicio animado.
- **Fuentes dentro de la app:** Archivo y Space Mono con su licencia OFL. Ya no necesitan internet la primera vez.
- **Gavilán nuevo en la bienvenida y el encabezado.** Se quitó `flutter_svg`, que ya no se usaba.
- **Enlaces de los correos de la cuenta:**
  - Confirmar cuenta: el enlace abre la app, abre la sesión y enlaza el teléfono solo.
  - "Olvidé mi contraseña": manda un correo cuyo enlace abre la app en "Contraseña nueva".
  - Enlace vencido o ya usado: avisa en español.
  - Si el enlace se abre en otro celular, explica qué hacer.
- **Pendiente del usuario:** agregar `mx.gavilan.gavilan://**` en Supabase → Authentication → URL Configuration → Redirect URLs. Sin eso, Supabase sigue mandando a la página que no carga.

### Verificación
- 39 pruebas pasan. La nueva cubre los enlaces de confirmación, la contraseña nueva y el caso de otro celular.
- **En el emulador, sin internet y con la app recién instalada:**
  - Icono en el cajón de apps.
  - Pantalla de carga papel con el icono.
  - Bienvenida con el gavilán nuevo y las fuentes correctas.
  - Encabezado con el gavilán.
  - Un enlace vencido abierto con `adb` muestra "El enlace ya venció o ya se usó".
- **No probado:** el correo real de confirmación y el de contraseña nueva, porque falta el ajuste de Redirect URLs en Supabase.
- **Después:** el usuario agregó la dirección en Redirect URLs y probó "Olvidé mi contraseña" en su celular. Funcionó de punta a punta: llegó el correo, se abrió la app y cambió la contraseña.

## 9 de noviembre de 2026 · Sesión 5

### Supabase estaba pausado
- El plan gratis pausó proyecto-Gavilan tras 7 días sin uso y se reactivó desde aquí. Los datos seguían completos.
- Queda como pendiente **Alta**: pasar a plan Pro antes de tener clientes.

### Varios celulares en un negocio
- **Folios por teléfono:** cada teléfono genera una clave de 2 letras (sin I, O, 0 ni 1) y numera sus ventas: "K7-0043".
  - Dos teléfonos sin internet ya no repiten folio.
  - La clave sube como `device_id` y se queda aunque se borre todo.
  - La base local pasa a la versión 4 (columna `device` en ventas).
- **Equipo con código de invitación** (migración `0005_team`):
  - En **Más → Equipo y roles** (plan Negocio) el dueño ve quién usa la app y crea códigos para cajeros o administradores.
  - El código se manda por WhatsApp con instrucciones. Sirve una vez y vence en 7 días.
  - Quien lo recibe toca **"Me invitaron a un negocio"**, escribe el código, crea su cuenta y la app baja el negocio. Si tiene que confirmar el correo, el código se guarda y se usa al volver.
  - El dueño puede cancelar códigos y quitar a alguien del equipo.
  - En la base ya nadie puede darse de alta ni cambiarse de rol directo: solo por las funciones, que revisan permisos.
- **Permisos en la app según el rol:**
  - El cajero vende, cobra fiados y apartados y hace el corte.
  - No puede dar de alta ni editar productos, ni siquiera desde el escáner, ni borrar todo.
  - El rol se revisa al abrir la app y se queda aunque cierre sesión.

### Verificación
- **En el servidor**, dentro de una transacción que se deshizo:
  - El dueño crea un código de 8 letras.
  - Un código inventado da `invalid_invite`.
  - El dueño no puede usar su propio código (`already_member`).
  - Un extraño no puede invitar ni ver códigos.
  - Nadie puede insertarse en `business_members` directo.
- 41 pruebas pasan. Las nuevas cubren:
  - Folios de dos teléfonos sin internet.
  - El flujo completo: el dueño invita, el cajero se une, vende y la venta llega al dueño; el cajero no puede editar el catálogo; un código usado ya no sirve y el dueño quita al cajero.
- **En el emulador:**
  - Bienvenida con "Me invitaron a un negocio".
  - Formulario "Unirme a un negocio" con el campo del código.
  - "Equipo y roles" sin cuenta pide respaldar primero.
- **No probado:** el flujo con dos cuentas reales. No se crean cuentas desde aquí; lo prueba el usuario con su celular y otro.

### Restaurante: mesas, comandas y cocina
- **Migración `0006_restaurant_sync`:** `synced_at` en `restaurant_tables`, `orders` y `order_items`, orden de las mesas, nombre de la comanda para llevar, hora de cierre y hora en que se sirvió.
- **En el teléfono:** la base pasa a la versión 5 con mesas, comandas y platillos, y la venta guarda la comanda que se cobró.
- **Más → Mesas y cocina** (plan Negocio):
  - **Mesas:** cuadrícula de mesas. Libre en papel; ocupada en ocre, con el total, los minutos y cuántos platillos están listos. El dueño agrega mesas (+1, +2, +4, +6), las renombra o las quita (con confirmación).
  - **Para llevar:** comanda a nombre de alguien.
  - **Comanda:**
    - Se elige lo que piden en una lista con buscador. La comanda se crea hasta que se anota el primer platillo.
    - Se ajusta la cantidad y se agregan indicaciones ("bien fría").
    - "A cocina" manda lo pendiente. Lo que se agrega después sale en otra tanda.
    - Cuando cocina avisa, el mesero toca "Servir".
    - "Cobrar" usa la misma hoja de pago del mostrador: efectivo, tarjeta, transferencia o fiado. La venta entra al corte, sale el ticket y la mesa queda libre.
    - También se puede cancelar la cuenta.
  - **Cocina:** una tarjeta por comanda, la que lleva más tiempo primero, con los minutos en ocre (8 min) o rojo (15 min). Tocar un platillo lo pasa de "En cola" a "Preparando" y a "Listo"; también hay "Todo listo". Cada comanda nueva suena y vibra.
- **Al instante entre celulares:** lo del restaurante se sube a los 0.3 segundos y los demás teléfonos lo bajan al recibir el aviso de Supabase Realtime.
- **Equipo:** ya se invita a meseros y cocina. A ellos la app les abre directo en mesas o cocina, sin caja ni inventario, y no pueden cobrar.

### Verificación
- 46 pruebas pasan. Las nuevas cubren:
  - Mesas numeradas sin repetir.
  - Comanda completa: juntar platillos iguales, no mandar dos veces, cocina, servir y cobrar con efecto en el corte.
  - Cancelar.
  - Guardar y volver a abrir.
  - Mesero y cocina en dos teléfonos: la cocina recibe la comanda sola por el aviso y el mesero ve el "Listo".
- **En el emulador:** 6 mesas, Mesa 2 con 2 Cocas ("bien fría") y un café.
  - A cocina, preparando, todo listo.
  - La mesa muestra "2 listos". Servir y cobrar con $100: cambio de $29 y ticket con folio UJ-0043.
  - La mesa quedó libre.
  - Para llevar a nombre de Juan.
- **Arreglado en la revisión:**
  - Quitar mesa ahora pide confirmación (un toque la borraba).
  - "Servido" se confundía con un estado: ahora el botón dice "Servir".
  - El botón "Agregar" se cortaba.
- **No probado:** Realtime con dos celulares reales; en las pruebas se simula el aviso.

### Diseño 2: colores, tarjetas y animaciones
- **Por qué:** el usuario enseñó la app a conocidos. El inicio les gustó, pero por dentro la vieron rara, poco llamativa y "muy de IA": todo beige, botones con borde grueso de tecla, montos en letra de máquina y colores terrosos apagados.
- **Paleta nueva:**
  - Fondo claro neutro y tarjetas blancas.
  - Achiote (`#E2582B`) para la marca y las acciones.
  - Cenote (`#0E7A70`) para el dinero.
  - Izamal (`#F2AE1C`) para los avisos.
  - Los nombres de los colores en el código ahora dicen su trabajo (`fondo`, `superficie`, `marca`, `cenote`, `izamal`).
- **El inicio no cambió:** sus colores quedaron aparte en `IntroColors`.
- **Componentes:**
  - Botones redondeados con sombra de su color.
  - Fichas de producto blancas, con icono en un cuadro del color de su tipo.
  - Barra de pestañas con pastilla animada.
  - Hojas inferiores redondeadas con asa.
  - Campos que se iluminan en achiote.
  - El estado del respaldo pasó a un icono de nube en el encabezado, para que no corte el nombre del negocio.
- **Pantallas:**
  - Cobrar: panel de la cuenta flotante, con total animado y botón Cobrar en cenote.
  - Fiados: tarjeta "En la calle" y clientes en tarjetas con inicial y "Abonar".
  - Inventario: lista en tarjeta, con barras de existencia de color según cuánto queda.
  - Caja: cifra "Debe haber en caja", cuenta limpia sin puntos, gastos con flechas y "¿cuadra?" en pastilla.
  - Más: tarjeta del plan en degradado achiote y módulos con iconos de color.
  - Mesas, comanda y cocina: también pasaron a tarjetas.
- **Animaciones:** se describen en [DISENO.md](DISENO.md#animaciones). La más visible es la comanda nueva en cocina: entra deslizándose con "Nueva" y un brillo que late.
- **Verificación:**
  - 46 pruebas pasan. Se arreglaron dos desbordes que encontraron: la ficha con nombre de dos renglones y el aviso de cuenta vacía.
  - En el emulador se revisaron las cinco pestañas, cobrar, el ticket, Más, mesas, comanda, cocina (grabada para ver la animación) y apartados.

## 11 de noviembre de 2026 · Sesión 6

- El usuario probó el diseño 2 en su celular y le gustó.

### Zonas de mesas
- **Migración `0007_table_zones`:** columna `zone` en `restaurant_tables`. La base local pasa a la versión 6.
- **Zonas:** "Planta baja", "Segunda planta", "Terraza" o la que quiera el negocio.
  - Cada zona lleva su propia numeración (Mesa 1 en la terraza y Mesa 1 en planta baja).
  - En la pantalla de mesas se agrupan con su título y cuántas están libres ("Terraza · 6 de 6 libres").
  - La cocina ve el nombre completo: "Mesa 1 · Terraza".
- **Acomodar mesas:** se elige "Agregar en" una zona (o se crea una nueva) y se agregan +1, +2, +4 o +6. Al tocar una mesa se cambia su nombre o su zona.
- **Tiempos largos legibles:** "2 h 5 min" o "3 días" en lugar de "2309 min".

### Verificación
- 47 pruebas pasan. Cubren numeración por zona, orden de los grupos, nombre en cocina, cambiar de zona y que la zona llegue a otro teléfono.
- **En el emulador:**
  - La base pasó de la versión 5 a la 6 sin perder mesas ni cuentas abiertas.
  - Se creó la zona Terraza con 6 mesas.
  - La confirmación de "Quitar mesa" evitó un borrado por un toque accidental.

### Panel web: reportes de ventas
- **Carpeta `panel-web/`:** Next.js 16 con React 19 y Tailwind 4. Entra con la misma cuenta de la app; solo dueño y administradores ven los reportes.
- **Lee de Supabase:** ventas, renglones (con costo), abonos de fiados, cortes cerrados, saldos (`customer_balances`, que respeta RLS) y productos por acabarse. Pide de 1000 en 1000.
- **Pantalla:**
  - Periodos: hoy, 7 días, 30 días, este mes y mes pasado.
  - Cifras: vendido, ventas y ticket promedio (con ▲▼ contra el periodo anterior) y ganancia.
  - Columnas de ventas por día y por hora: detalle al pasar el mouse o con el teclado, "Ver tabla" y el mejor momento marcado.
  - Barras de formas de pago y de lo más vendido (piezas o kg), cortes de caja con su diferencia, quién debe y por acabarse.
- **Diseño:** colores y letra de la app. Tarjetas que entran escalonadas y barras que se llenan. Se adapta a celular.
- **"Ver con datos de ejemplo":** una tiendita de abarrotes inventada, con más ventas temprano y al salir del trabajo. Sirve para enseñarlo sin cuenta.

### Verificación
- Compila (`next build`) y pasa TypeScript y ESLint.
- En el navegador, con los datos de ejemplo, se revisó en escritorio y en celular. Se arreglaron:
  - "7 De Noviembre" (ahora solo la primera letra en mayúscula).
  - Letras diminutas en la gráfica de media columna: ahora mide su ancho real.
  - Encabezado y flechas que se partían en celular.
  - "piezas" de huevo: ahora dice kg.
- La consola del navegador quedó sin errores.
- **No probado:** la entrada con una cuenta real. No se usan contraseñas desde aquí; lo prueba el usuario.

### Mostrador en la computadora
- **La misma app en el navegador:** se compila con `flutter build web`. Guarda los datos en el navegador (`sqlite3.wasm` y `drift_worker.js` en `web/`; si no hay OPFS usa IndexedDB) y se conecta a Supabase igual que el celular: respaldo, equipo, mesas y cocina al instante.
- **Acomodo de caja registradora** desde 900 px: menú lateral, catálogo y la cuenta (`CartPanel`) fija a la derecha. El renglón de la cuenta (`CartLineRow`) es el mismo en la hoja del celular y en el panel.
- **Lector láser USB:** en Cobrar, las teclas rápidas que terminan en Enter se buscan como código de barras, aunque no esté seleccionado el buscador. Si alguien escribe en un campo, ese campo manda.
- Las otras pestañas quedan a 820 px centradas, las hojas a 640 px y las mesas reparten columnas según el ancho.

### Verificación
- `flutter analyze` sin avisos y 47 pruebas pasan. `flutter build web --release` compila.
- En el navegador a 1280 px, con la tienda de ejemplo:
  - Se agregaron productos con el ratón y se cobró en efectivo con cambio (folio con el código del equipo).
  - Al recargar la página, la venta seguía: bajaron las existencias y el corte la contó.
  - Un código de barras tecleado rápido con Enter agregó la Coca a la cuenta.
- Se quitó el gavilán repetido del encabezado en la computadora.
- **No probado:** un lector USB físico (se simularon sus teclas) ni entrar con una cuenta real desde el navegador.

## 12 de noviembre de 2026 · Sesión 7

### Mostrador web: teclado, impresión y catálogo tipo Excel
- **Atajos en Cobrar:**
  - F2 cobra, F3 abre la venta rápida y F1 muestra la lista de atajos.
  - Esc borra la búsqueda o vacía la cuenta, con "Deshacer".
  - Con el buscador vacío, + y − cambian la cantidad del último producto.
  - Lo que se teclea sin dar clic va al buscador. Enter agrega el código exacto o el único resultado, y así entra también el lector láser.
- **Al cobrar:** las cifras se escriben solas en "Otro" y Enter cobra (F2, 100, Enter). La pista se ve solo en pantalla ancha.
- **Ticket:**
  - Enter o Esc empiezan la siguiente venta.
  - "Imprimir ticket", P o Ctrl+P imprimen una página aparte (`core/ticket_html.dart`, 72 mm de ancho) desde un marco invisible (`core/print/`).
  - Solo en el navegador; en el celular sigue WhatsApp.
- **Editar en tabla** (Inventario, computadora, dueño y administradores):
  - Producto, código, precio, costo, existencia y mínimo. Tab avanza, Enter baja y Ctrl+S guarda.
  - Pegar celdas de Excel las reparte y agrega renglones.
  - Renglones nuevos para dar de alta productos, respetando el límite del plan.
  - Avisa los errores celda por celda: precio vacío o código repetido.
  - Pregunta antes de salir sin guardar.
  - La existencia corregida se guarda como movimiento de "ajuste".
- **Página web:** se llama "Gavilán", en español, y bloquea F1, F3, Ctrl+S y Ctrl+P del navegador.

### Problemas que salieron al probar en el navegador
- Al mover el cursor al campo "Otro" se perdía la primera cifra: ahora la hoja escribe el monto sin mover el cursor.
- Después de imprimir el teclado dejaba de responder: ahora regresa a la app.
- Ctrl+S no llegaba con el cursor dentro de una celda: ahora se escucha a nivel de teclado.
- Pegar desde Excel perdía los saltos de renglón en celdas de una línea: las celdas aceptan varias líneas, y un Enter baja de renglón.

### Verificación
- `flutter analyze` sin avisos y 53 pruebas pasan, 6 nuevas en `test/desktop_test.dart`:
  - Teclado y cobro.
  - Lector de códigos.
  - Esc con "Deshacer".
  - Tabla con precio, existencia, pegar y Ctrl+S.
  - Pegar desde Excel.
  - El ticket en HTML escapa lo que no debe pasar.
- En el navegador (1280 px), con la tiendita de ejemplo:
  - Venta completa solo con teclado: "coca", Enter, F2, 100, Enter, cambio $82.
  - P mandó a imprimir el ticket (se revisó cómo sale) y después Enter siguió funcionando.
  - En la tabla se cambiaron precios con Enter para bajar, se pegaron 2 renglones y se guardó.
- **No probado:** una impresora térmica real ni un lector USB físico.

### Precio de venta, costo de compra y ganancia en el corte
- **Textos claros.** Un amigo del usuario que probó la app confundía "precio" y "costo". Ahora:
  - En la ficha y en la tabla dice **"Precio de venta"** (lo que paga el cliente) y **"Costo de compra"** (lo que pagas al proveedor).
  - En la ficha, al escribirlos, aparece "Ganas $4.50 por pieza · margen 25%" o "Pierdes…".
  - La tabla tiene una columna **Margen** que se calcula sola.
- **Ganancia en el corte** (pedido del mismo amigo):
  - En Caja, la tarjeta **"Ganancia del turno"** muestra el total y el margen.
  - Producto por producto muestra cuántos se vendieron, el precio de venta, el costo, lo que se ganó y el margen. Los de mayor ganancia van primero, con "Ver los N productos".
  - Lo vendido sin costo capturado se avisa aparte.
  - Los cortes anteriores ahora se pueden abrir y traen el mismo detalle.
  - Solo la ven dueño y administradores (`Permissions.seeProfit`).
- **Mesas:** al cobrar una cuenta de mesa ahora se guarda el costo de lo vendido. Antes se guardaba en cero y la ganancia del restaurante no contaba.
- **Costo escondido a meseros y cocina** (migración 0008, aplicada en proyecto-Gavilan):
  - `products` y `sale_items` solo los leen dueño, admin y cajero.
  - Todos bajan el catálogo con `pull_products()`, que a meseros y cocina les manda el precio de venta pero el costo vacío.
  - La app ya usa esa función.

### Verificación
- `flutter analyze` sin avisos y 57 pruebas pasan, 4 nuevas en `test/profit_test.dart`:
  - Margen.
  - Resumen del turno con y sin costo.
  - Costo al cobrar una mesa.
  - El corte en pantalla.
- **En la base**, en una transacción que se deshizo al final, con usuarios inventados:
  - El dueño ve el costo (13.50).
  - El mesero recibe la Coca a $18 con costo vacío y no puede leer la tabla directo.
  - Alguien de fuera no recibe nada.
  - Supabase quedó con 8 avisos WARN, todos intencionales.
- **En el navegador:**
  - Corte en celular con 8 productos y margen por producto.
  - Ficha de la Coca: "Ganas $4.50 por pieza · margen 25%".
  - Tabla con la columna Margen.
  - Se corrigieron "1 vendidos", la ayuda del costo cortada en celular y "MARGEN" partido en dos.
- **No probado:** con un mesero real en otro teléfono.

### Cocina solo cambia el estado y primer uso más fácil
- **Seguridad de cocina (migración 0009):**
  - La cocina ya no puede abrir ni cambiar cuentas.
  - No puede agregar platillos.
  - En los platillos que existen, un trigger deja todo como estaba salvo el estado y sus horas.
  - Probado en la base con un mesero y una cocina inventados, en una transacción que se deshizo:
    - La cocina subió un taco como "listo" con cantidad 9 y precio 0, y quedó listo con cantidad 2 y precio 20.
    - Agregar platillo, abrir cuenta y cancelarla quedaron bloqueados.
    - El mesero sí cambió la cantidad.
- **Primer uso:**
  - Con el negocio vacío, Cobrar e Inventario muestran "Agrega tus primeros productos" con tres opciones: elegir de una lista, agregar uno por uno y pegar desde Excel (computadora). En Cobrar también aparece la venta rápida.
  - **Lista de inicio** (`domain/starter_catalog.dart`): unos 65 productos de tiendita en 8 grupos. Escribir el precio marca el producto, y lo que ya existe dice "Ya lo tienes".
  - Respeta el límite del plan y no deja agregar productos marcados sin precio.
- **Código desconocido:** al pasar o teclear un código que no existe, el aviso trae "Darlo de alta". Abre la ficha con el código y, al guardar, el producto entra a la cuenta.

### Verificación
- `flutter analyze` sin avisos y 59 pruebas pasan, 2 nuevas en `test/first_use_test.dart`: lista de inicio con precio y validación, y código desconocido.
- En el navegador (celular), un negocio nuevo:
  - Muestra la tarjeta de inicio.
  - Al marcar Agua 1.5 L sin precio la avisa en rojo.
  - Con precio, agregó 2 productos y ya salen en Cobrar.
- Se cambió el ejemplo de precio a "ej. 20" porque parecía un precio puesto.

### Ventas del turno y cancelar una venta
- **Ventas del turno** (botón en Caja y en cada corte anterior): lista con hora, productos, folio, forma de pago y total, la más reciente arriba. Tocar una abre su ticket para mandarlo o imprimirlo otra vez ("Volver" en lugar de "Nueva venta").
- **Cancelar esta venta** (en el ticket, solo dueño y administradores, solo del turno abierto):
  - Se elige el motivo: se cobró mal, el cliente se arrepintió, producto en mal estado u otro.
  - El aviso dice qué pasa: devolver el efectivo, o lo cobrado con tarjeta o transferencia, o quitar la deuda.
  - Lo vendido regresa al inventario.
  - La venta deja de contar en la caja, en la ganancia y en el panel.
  - El ticket queda con sello gris CANCELADA, la hora y el motivo, también en el texto y en lo impreso.
  - En Fiados aparece "Venta cancelada".
- **Datos:**
  - Local: esquema 7 con `cancelledAt` y `cancelReason` en ventas.
  - Supabase (migración 0010):
    - `status = 'cancelled'` con el motivo en `notes`.
    - Un movimiento `return` por producto.
    - `reversal` en `credit_entries`, que la vista de saldos ya resta.

### Verificación
- `flutter analyze` sin avisos y 65 pruebas pasan, 6 nuevas en `test/cancel_sale_test.dart`:
  - Efectivo: inventario, caja y ganancia.
  - Fiado: deuda en cero sin contar como abono.
  - Turno cerrado.
  - Ida y vuelta con Supabase.
  - Se conserva al reabrir.
  - Flujo en pantalla.
- Capturas generadas con Flutter (no se subieron): lista con la venta cancelada tachada, diálogo con el motivo y el aviso, y ticket con el sello CANCELADA.

### Color de la pestaña seleccionada y APK 1.1.0
- A los amigos del usuario no les combinaba el naranja de la pestaña seleccionada (Cobrar, Fiados, Inventario, Caja, Más). Ahora es una pastilla cenote suave con el icono cenote, igual que el botón de cobrar y las barras de inventario.
- Versión 1.1.0+2. APK con todo lo de esta sesión:
  - Mostrador en la computadora.
  - Atajos, impresión y tabla tipo Excel.
  - Precio de venta y costo de compra con su ganancia.
  - Seguridad de cocina y costos.
  - Primer uso.
  - Ventas del turno y cancelar ventas.

### Pulido después de la prueba de un amigo (APK 1.1.0)
- **Números irreales:** en el celular del amigo entró un producto con precio de \$92 mil billones y existencia de 9 trillones, y la pantalla de Inventario se rompió.
  - `core/limits.dart` frena al escribir: dinero hasta \$999,999.99 con 2 decimales, cantidades hasta 99,999 con 3 decimales, y nombres y códigos con largo máximo.
  - Está en todos los campos: ficha, tabla tipo Excel (también al pegar), lista de inicio, cobro (también lo tecleado en "Otro"), caja, gastos, abonos, apartados, pacas y tandas.
  - `parseMoney` y `parseQty` rechazan lo que pasa del límite. Una cuenta no pasa de 9,999 piezas por producto.
  - La ficha avisa si el costo es más de 20 veces el precio.
  - Al abrir la app, lo que ya estuviera guardado fuera de rango se regresa al límite.
  - Las listas encogen una cifra larga en lugar de partirla.
  - Migración 0011: la base rechaza lo mismo.
- **Letra:** Manrope en lugar de Archivo, en la app y en el panel. Se descargó de Google Fonts y se comprobó con el sha256 que trae el paquete `google_fonts`.
- **Planes:**
  - Tarjetas redondeadas con sombra como el resto de la app y precio grande ("\$49 – \$69 al mes").
  - "Tu plan" en una pastilla achiote, y casillas de color por plan.
  - Botón "Probar este plan".
  - Solo lo que ya funciona; lo demás dice "Pronto" (fotos y logo, impresora Bluetooth, límite de crédito).
- **Más:** los iconos de módulos usan solo colores de la paleta (antes había morado y azul). "Panel web en la laptop" ahora dice "Gavilán en la computadora", y se cambió el aviso de "se construye en la siguiente etapa".

### Verificación
- `flutter analyze` sin avisos y 69 pruebas pasan, 4 nuevas en `test/limits_test.dart`. Ninguna pantalla de las pruebas se desborda con la letra nueva.
- Capturas generadas con Flutter (no se subieron): Cobrar, Caja con ganancia y Mi plan.
- Panel web: `tsc` sin errores con Manrope.

### Descuentos, devoluciones parciales y mesas
- **Descuento al cobrar:** botón "Descuento" junto al total.
  - En porcentaje (5, 10, 15, 20% o cualquiera) o en pesos, sin pasar de la cuenta.
  - La hoja muestra "Productos \$88 · Descuento -\$8.80" y el total.
  - Se guarda en la venta (`discountCents`, base local en esquema 8) y sube a Supabase en `sales.discount`, con `subtotal` y `total` correctos.
  - El ticket (pantalla, WhatsApp e impreso) muestra subtotal y descuento.
  - La ganancia reparte el descuento entre los productos.
- **Devolver algunos productos** (en el ticket, dueño y administradores, turno abierto):
  - Se marca cuánto regresa de cada producto (lo que va por kilo se regresa completo) y el motivo.
  - La original queda cancelada con "Devolvió … Queda en la venta K7-0044", y se abre el ticket de la venta nueva.
  - Devolverlo todo es cancelarla.
- **Restaurante:**
  - "Pasar a otra mesa" en el menú de la cuenta, solo a mesas libres.
  - El ticket de una mesa dice cuál era (pantalla, WhatsApp e impreso).
- **Error encontrado al revisar:** al cerrarse, la ventana de descuento liberaba su campo de texto antes de terminar la animación y fallaba. Se rehízo como ventana con su propio estado. Otras cinco ventanas tenían el mismo patrón (tanda, notas del platillo, mesas y zonas): ahora liberan el campo hasta que terminan de cerrarse (`disposeAfterClose`).
- **Se pospone:** límites del plan en la base, hasta que haya cobro real (ver decisión 65).

### Verificación
- `flutter analyze` sin avisos y 75 pruebas pasan, 6 nuevas en `test/sales_extras_test.dart`:
  - Descuento en caja, ganancia y Supabase.
  - El tope del descuento.
  - Devolución en efectivo y de un fiado.
  - Devolverlo todo.
  - Cambiar de mesa con la mesa en el ticket.
- Capturas generadas con Flutter, sin subir:
  - Diálogo de descuento.
  - Hoja de cobro con el descuento de 10% (\$79.20).
  - Ticket con subtotal y descuento.
  - Devolución de 1 Coca: \$16.20, que cuadra con la venta nueva de \$63.00.

## 13 de noviembre de 2026 · Sesión 8

### Extras con precio en el restaurante
- **Dar de alta** (dueño y administradores):
  - En Mesas, botón de extras arriba.
  - Lista con nombre y "+\$10"; tocar uno lo cambia y el bote lo quita.
  - El precio respeta los límites y puede ser \$0 (sin costo).
- **En la comanda:**
  - Tocar un platillo sin mandar abre "Indicaciones y extras".
  - Ahí van las notas y los extras como botones ("Extra queso +\$10"), y se ve el precio por pieza ("\$8 + \$10 de extras").
  - Un platillo con extras es otro renglón: dos panes con queso se juntan, pero no con uno sencillo.
- **Cocina:** cada extra en verde ("+ Extra queso"), antes de las notas.
- **Cobro:** el renglón de la venta dice "Pan dulce (extra queso)" con el precio completo, y así sale en el ticket y en la ganancia.
- **Datos:**
  - Local: esquema 9, con la tabla `extras` y la columna `extras` en platillos.
  - Supabase: migración 0012, sincronizada como las demás tablas.
- **Tiendita de ejemplo:** trae 3 extras (queso \$10, doble carne \$20, leche deslactosada \$5).

### Verificación
- `flutter analyze` sin avisos y 79 pruebas pasan, 4 nuevas en `test/extras_test.dart`:
  - Alta, cambio y baja de extras.
  - Cuenta, renglones y cobro.
  - Ida y vuelta con Supabase.
  - Se conservan al reabrir.
- Capturas generadas con Flutter (no se subieron): cuenta con extras, hoja de indicaciones y extras, cocina y lista de extras.
- Se corrigió que el toque de la lista de extras no se veía sobre la tarjeta.
- **No probado:** con mesero y cocina en dos celulares reales.

## 15 de noviembre de 2026 · Sesión 9

### Tipo de negocio y "Lo que uso"
- **Al crear el negocio:** después del nombre sale "¿Qué tipo de negocio es?", con cinco tarjetas que dicen qué incluye cada tipo:
  - Tienda o abarrotes.
  - Restaurante o fonda.
  - Ropa, pacas o boutique.
  - Comida por encargo.
  - Otro.
- **Qué se ve:** en Más solo aparecen los módulos prendidos. En restaurante (con un plan que lo incluya), las pestañas son Mesas, Cobrar, Inventario, Caja y Más, y Fiados queda como renglón en Más.
- **Más → "Lo que uso"** (dueño y administradores): cambiar el tipo (vuelve a prender los módulos de ese tipo) e interruptores para mesas, apartados, pacas y tandas.
- **Datos:**
  - Local: `business_type` y `modules` en meta.
  - Supabase: `businesses.business_type` y `businesses.modules`, que ya existían. Suben como actualización de la fila del negocio, y al bajarla se leen.
  - La tiendita de ejemplo y los negocios de antes no tienen tipo y ven todo.

### Verificación
- `flutter analyze` sin avisos y 84 pruebas pasan, 5 nuevas en `test/business_type_test.dart`:
  - Módulos por tipo.
  - Ida y vuelta con Supabase.
  - Se conservan al reabrir.
  - Pestañas de restaurante.
  - Tienda sin mesas.
- Las pruebas de primer arranque ya pasan por el paso del tipo.
- Capturas generadas con Flutter (no se subieron): pantalla del tipo, pestaña Mesas y "Lo que uso". Se corrigieron los interruptores apagados (se veían rosas) y "pacas y lotes y apartados".

### Varios negocios en una cuenta ("Mis negocios")
- **Servidor (migración 0013):** una cuenta puede estar en varios negocios, con un puesto en cada uno. `accept_invite` ya no rechaza a quien es de otro negocio y devuelve el id del negocio.
- **Teléfono:**
  - Cada negocio tiene su propio archivo de base (`GavilanDb.onDevice(name:)`).
  - `ProfileRegistry` (shared_preferences) guarda la lista y cuál está abierto. El archivo de siempre ("gavilan") es el primero, así que los teléfonos de antes no pierden nada.
  - `ProfileHost` (main.dart) abre el negocio activo y, al cambiar, cierra un archivo y abre el otro: la app arranca de nuevo con sus datos y sin la animación del inicio.
- **"Mis negocios"** se abre desde Más, desde el nombre del negocio en Cobrar (cuando hay más de uno), desde el botón de los meseros y la cocina en Mesas y desde la bienvenida de un negocio nuevo. Ahí se puede:
  - Cambiar a otro negocio del teléfono.
  - Ver los de la cuenta que todavía no están en el teléfono: se bajan al abrirlos ("Bajando…").
  - Unirse con un código: si el teléfono ya tiene negocio, el nuevo se abre aparte.
  - Crear otro: abre un archivo vacío y pide nombre y tipo.
  - Quitar uno del teléfono, lo que no borra lo de la nube.
- **Al entrar con la cuenta** en un teléfono con otro negocio, se agrega la opción "Tener los dos".
- **Sincronización:**
  - `myBusinesses()` reemplaza a `myBusiness()`.
  - La revisión del puesto mira el negocio del archivo abierto.
  - `ensureLinked(createIfNew:)` sube un negocio creado a propósito como uno más de la cuenta.
  - `joinWithCode` devuelve `joinedOther` cuando el teléfono ya tiene otro negocio.

### Verificación
- `flutter analyze` sin avisos y 87 pruebas pasan, 3 nuevas:
  - Una cuenta dueña de su negocio y mesera en otro, sin mezclarse, y el dueño del restaurante no ve el otro.
  - Crear otro negocio con la misma cuenta.
  - La lista de negocios del teléfono.
- El servidor de prueba ahora maneja varios negocios por cuenta.
- **En el navegador (celular):**
  - Tiendita de ejemplo, luego "Crear otro negocio", "Perfumes Ana" (tienda), cambiar desde el nombre: la tiendita conservó todo.
  - Al recargar abre el último usado.
  - "Volver a mis negocios" desde un negocio vacío lo quita de la lista.
- **No probado:** con cuentas reales (unirse con código y bajar un negocio de la cuenta).

## 16 de noviembre de 2026 · Sesión 10

### Cambio de cajero con PIN (una sola caja, "Entregar caja" opcional)
- **Para qué:** dos o más personas usan la misma computadora o el mismo celular en el mostrador. Cada quien entra con su nombre y un PIN de 4 cifras y lo que cobra queda a su nombre, sin cambiar de aparato.
- **Más › Personas del mostrador** (solo el dueño):
  - "Empezar con mi PIN": el dueño pone su nombre y PIN y se queda atendiendo.
  - Agregar personas con nombre, qué puede hacer (cajero, encargado o dueño) y PIN dos veces; cambiar el PIN o quitar a alguien.
  - "Bloquear solo": nunca, 1, 3, 5 (al activar), 10 o 30 minutos sin tocar la caja.
  - "Dejar de pedir PIN en este aparato".
- **"¿Quién atiende?":** al abrir la app (y al bloquear) tapa todo: se toca el nombre y se pone el PIN con el teclado de la pantalla o el de la computadora. 5 PIN equivocados: un minuto de espera. "¿Se te olvidó el PIN?": el dueño vuelve a entrar con la contraseña de su cuenta y se pone uno nuevo.
- **"Atiende: Ana"** arriba, junto al respaldo: al tocarlo (o con F4 en la computadora) se bloquea para que entre otra persona.
- **Permisos:** el cajero cobra, fía, recibe abonos y anota gastos, pero no cancela ventas, no ve ganancias ni cambia productos o mesas. Si hace falta cancelar o devolver, el dueño o un encargado pone su PIN ahí mismo sin cambiar quién atiende. El PIN nunca da más de lo que permite la cuenta del aparato.
- **A nombre de quien atiende:** ventas, gastos, entradas y abonos guardan `clerk_name`. El ticket dice "Te atendió: Ana" (en pantalla, WhatsApp e impreso) y la lista de ventas también.
- **Corte:** tarjeta "Ventas por persona" (cuántas ventas y cuánto, con barra) en el turno abierto y en los cortes cerrados. Las ventas de antes de usar PIN salen como "Sin nombre".
- **"Entregar caja":** quien se va elige a quién se la deja, cuenta el cajón y ve si cuadra. Se anota un movimiento `arqueo` ("Entregó la caja a Ana · sobraron $10.00") que no mete ni saca dinero, y la caja se bloquea para que entre la otra persona. El turno sigue abierto.
- **Servidor (migración 0014):** `clerk_name` en `sales`, `cash_movements` y `credit_entries`; `cash_movements.kind` acepta `count` (puede ser 0).
- **Teléfono:** base local versión 10 (columna `clerkName`). Las personas y sus PIN (huella SHA-256 con sal) viven en los datos sueltos del archivo del negocio y nunca suben a la nube.

### Verificación
- `flutter analyze` sin avisos y 99 pruebas pasan, 12 nuevas (`clerks_test.dart`):
  - PIN con huella y sal, solo 4 números, ida y vuelta en JSON.
  - Permisos de cajero, encargado y dueño; el PIN no pasa por encima de la cuenta.
  - 5 errores bloquean un minuto.
  - Venta, gasto y abono a nombre de quien atiende; "Ventas por persona".
  - "Entregar caja" no cambia lo que debe haber y sube como `count`.
  - Las personas se guardan al reabrir y no se encolan para la nube.
  - Pantalla: pide quién atiende, PIN equivocado, entra, F4 bloquea; un cajero cancela solo con el PIN del dueño.
- Revisión de pantallas en celular y computadora: bloqueo, "Atiende", corte, Entregar caja, Personas.
- **No probado:** en un celular real y con dos personas de verdad.

## 17 de noviembre de 2026 · Sesión 11

### Arreglos de la revisión de seguridad ([REVISION_SEGURIDAD.md](REVISION_SEGURIDAD.md))
- **I5 · APK fuera de git:** `*.apk` y `*.aab` en `.gitignore`. El cambio de `test/fake_server.dart` del commit `c0516bc` era solo una línea en blanco del formateador.
- **I1 · Firma propia (preparada):** `android/app/build.gradle.kts` lee `android/key.properties` y firma con esa llave; si el archivo no existe, sigue con la de prueba. Hay un ejemplo en `android/key.properties.example`. **Falta que el usuario cree su llave** (ver PENDIENTES).
- **I2 · Servidor (migración 0015):**
  - Ventas, renglones, pagos, fiados, movimientos de caja y de inventario: ya guardados, solo los cambian dueño y administrador (trigger `only_bosses_change`). Volver a subir el mismo renglón sin cambios sí pasa, porque la app reintenta con upsert.
  - Un corte cerrado solo lo cambian dueño y administrador (trigger `closed_cut_locked`); el cajero sí cierra el turno abierto.
  - Meseros y cocina ya no leen ventas, pagos, cortes, movimientos, fiados, clientes ni movimientos de inventario. La app no se rompe: esas tablas simplemente les llegan vacías.
- **I3 · Sin cuenta, nada (migración 0016):** se quitaron todos los permisos de tabla a `anon`, también para tablas futuras.
- **I4 · Contraseñas:** las cuentas nuevas y las contraseñas nuevas piden 8 caracteres. Al entrar se siguen aceptando las de 6 que ya existían. El mensaje del servidor sobre contraseña corta ahora dice "usa al menos 8".

### Verificación
- En la base, dentro de una transacción que se deshizo al final, con un cajero y un mesero simulados: el cajero vuelve a subir una venta igual (pasa) y no la puede cancelar (rechazada, 42501); el mesero ve 0 ventas, 0 clientes y 0 cortes; el dueño sí cambia la venta; sin cuenta no se lee nada (42501).
- `get_advisors`: quedan los mismos avisos de antes (funciones `SECURITY DEFINER` que revisan dentro quién llama, y la protección de contraseñas filtradas, que prende el usuario).
- El servidor de prueba de la app aplica las mismas reglas. Prueba nueva en `sync_test.dart`: el cajero no cancela por la nube, el dueño sí, y el mesero baja productos pero no ventas, cortes, fiados ni clientes.
- `flutter analyze` sin avisos y 100 pruebas pasan.
- No se hizo APK: el siguiente conviene firmarlo ya con la llave propia.

### Firma propia del APK (18/11/2026)
- El usuario creó su llave (`C:\Users\mende\gavilan-upload.jks`, alias `gavilan`) y escribió la contraseña en `gavilan_app/android/key.properties`. Ninguno de los dos está en el repositorio.
- APK 1.6.1+9 firmado con esa llave (huella SHA-256 del certificado: `7d2c87c3beb23e49ec0ef3ed68a33d7fed4dd3caae81bbace760761e8a72b08b`), comprobado con `apksigner`.
- Quien tenga un APK anterior (firmado con la llave de prueba) debe respaldar con su cuenta, desinstalar e instalar este una sola vez.

### El respaldo ya no se traba (18/11/2026)
- **Antes:** si el servidor rechazaba un cambio, se quedaba primero en la fila y no dejaba subir nada de lo que venía después, ni bajar lo de otros teléfonos.
- **Ahora:**
  - El cambio rechazado se **aparta** y los demás siguen subiendo; después se baja lo de la nube como siempre.
  - Lo que depende del apartado (por ejemplo, los productos de una venta rechazada) también lo rechaza el servidor y queda apartado junto con él.
  - Un apartado se vuelve a intentar solo en los siguientes respaldos, hasta 3 veces (`maxAutoRetries`), por si fue algo pasajero. Después espera al usuario.
- **En Más › Respaldo** sale un recuadro "N cambios no se pudieron subir" con qué era cada uno ("Venta, productos de una venta y pago de una venta"), la fecha y el motivo en palabras:
  - **Reintentar:** vuelve a mandar todos (por ejemplo, después de darle permisos a la cuenta).
  - **Descartar:** ese cambio ya no se sube y el teléfono vuelve a bajar esas tablas, así queda igual que la nube.
- La pastilla del encabezado dice "Revisar respaldo" mientras haya apartados; "Por subir" ya no los cuenta.
- **Código:** `SyncStore.pending(afterId:)` recorre la fila una vez por respaldo; nuevos `failed`, `failedCount`, `retryFailed`, `discardFailed`. `SyncStatus.failed`, `FailedChange`, `describeChange` y `friendlyRejection` en `state/sync.dart`; recuadro en `ui/account/failed_changes.dart`.

### Verificación
- `flutter analyze` sin avisos y 102 pruebas pasan, 3 nuevas o cambiadas en `sync_test.dart`:
  - Venta rechazada: el gasto que va después sí sube; tras 3 intentos espera; "Reintentar" la sube.
  - "Descartar" un precio rechazado regresa el precio de la nube.
  - Los nombres y motivos en palabras.
- Revisión de la pantalla con una imagen de prueba (borrada al terminar).

### Quitar del equipo borra los datos del negocio en ese celular (18/11/2026)
- **Cuándo:** la app revisa si la cuenta sigue en el negocio al abrirse y cada 5 minutos durante los respaldos (`checkMembership` / `_refreshRole`).
- **Solo borra si es seguro**, las tres cosas a la vez:
  - el servidor contestó (con internet) y el negocio ya no está en la lista de la cuenta;
  - el puesto guardado en el celular no es dueño (al dueño nunca se le borra nada);
  - la cuenta abierta es la misma que se confirmó en ese negocio (`linked_user`, dato nuevo en el archivo del negocio). Si alguien entra con otra cuenta en ese celular, no se borra: se le pregunta como siempre al enlazar.
- **Qué hace:** borra el archivo de ese negocio, lo quita de "Mis negocios", abre otro negocio del celular (o uno vacío) y enseña una vez "Saliste del equipo: Ya no eres parte de … Si fue un error, pídele al dueño un código nuevo". Los negocios propios de esa persona no se tocan.
- Lo que el empleado no alcanzó a subir se pierde: el servidor ya no se lo aceptaría.
- Para turnos o descansos no se quita a nadie (decidido con el usuario: solo "Quitar", sin "Pausar").
- **Código:** `SyncStore.linkedUser`, `BusinessSwitcher.forgetActive` y `hostNoticeProvider` (`state/profiles.dart`, `main.dart`), aviso `_NoticeOnce` en `app.dart`.

### Verificación
- `flutter analyze` sin avisos y 104 pruebas pasan, 2 nuevas en `sync_test.dart`:
  - El dueño saca al cajero: el celular del cajero queda vacío (también al reabrir) y el del dueño sigue igual.
  - El celular del dueño no se borra aunque el servidor no lo encuentre, y en un celular con otra cuenta abierta tampoco.
- **No probado:** con la lista de negocios real (`ProfileHost`) en un celular y cuentas reales.

### Tope de fiado (18/11/2026)
- **Lo pone el dueño** (o un administrador; con PIN, también un encargado). No hay tope predeterminado.
  - **Tope general** en Fiados ("Tope general: $1,000 · Cambiar"). Sin él, nadie tiene tope, como antes.
  - **Tope por cliente** en el detalle de cada cliente ("Tope · Cambiar"), con "Usar el general".
- **Al fiar** (hoja de cobro, también en el restaurante): si con la venta se pasa de su tope, sale "Don Beto se pasa de su tope. Debe $580.00 y su tope es $300. Con esta venta quedaría en $830.00".
  - Dueño y encargado: "Fiar de todos modos".
  - Cajero con PIN: "Pedir PIN" (el dueño o un encargado autoriza sin cambiar quién atiende).
  - Cajero sin PIN: solo "No fiar" y le dice que pida al dueño que suba el tope.
- **Lista de Fiados:** "más tiempo sin pagar primero"; los días sin abonar en ámbar desde 30 y en rojo desde 60 (antes rojo desde 14); "Pasó su tope de $300" en rojo.
- **Servidor (migración 0017):** `businesses.credit_limit` nueva; `customers.credit_limit` ya existía desde 0001 sin usar y ahora tiene rango. Trigger `credit_limit_bosses_only`: un cajero da de alta clientes, pero sin tope, y no lo cambia. Probado en la base con un cajero y el dueño simulados (transacción deshecha).
- **Teléfono:** base local versión 11 (`customers.creditLimitCents`); el tope general en los datos sueltos (`credit_limit`) y sube a la fila del negocio. `StoreState.creditLimitOf` y `creditCheck`, `Permissions.manageCredit`, `ui/fiados/credit_limit.dart`.
- La base no frena fiar de más: una venta puede llegar tarde desde un celular sin internet.

### Verificación
- `flutter analyze` sin avisos y 109 pruebas pasan, 5 nuevas (`credit_limit_test.dart`): tope del cliente, general y ninguno; se guarda, sube y baja; dentro del tope no pregunta; el dueño fía de todos modos; el cajero necesita el PIN y con "No fiar" no se fía.
- Revisión de pantallas (Fiados, tope de un cliente y aviso) con imágenes de prueba, borradas al terminar.

### Dividir la cuenta y pagos mixtos (18/11/2026)
- **Al cobrar se escoge** (el usuario pidió que sea a elegir):
  - **Todo junto**, como siempre.
  - **Pagar en partes** (mostrador) o **Dividir la cuenta** (mesa), junto a "Forma de pago":
    - **Partes iguales:** "¿Entre cuántos?" (2 a 20); la app reparte el total exacto (los centavos que sobran van en las primeras partes) y cada parte elige efectivo, tarjeta o transferencia.
    - **Varios métodos (pago mixto):** montos libres; el último se llena solo con lo que falta. "Con cuánto pagan" (opcional) da el cambio de lo de efectivo.
    - **Por platillos (solo mesas):** "¿Qué paga esta persona?" con + y − por platillo; se cobra aparte con su ticket (también con descuento, fiado o en partes). La cuenta sigue abierta con lo demás ("Pagado 2 de 3") y se cierra sola al pagar todo.
- **Corte:** cada pago cuenta según su método (antes la venta entera iba a un solo método). Devolver parte de una venta pagada en partes regresa primero el efectivo. El ticket (pantalla, WhatsApp e impreso) muestra cada pago.
- **Reglas:** lo pagado de un platillo no se puede quitar; cancelar una mesa con parte pagada deja lo pagado y la cierra como cobrada; si los pagos no suman exacto, el último absorbe la diferencia.
- **Servidor (migración 0018):** `order_items.paid_qty` (piezas ya cobradas). Trigger `order_item_paid_qty`: solo dueño, admin y cajero lo suben y nunca baja (una copia vieja en el celular de un mesero no lo regresa); la cocina tampoco lo toca. Los pagos van en `sale_payments` (ya existía) y la venta queda con `pay_method` vacío. Probado en la base con mesero y cajero simulados (transacción deshecha).
- **Teléfono:** base local versión 12 (tabla `sale_payments`, `order_items.paidQty`). `Sale.payments`, `paymentParts`, `cashCents`, `split`; `chargeOrderItems`; `ui/cobrar/split_pay_sheet.dart` y `ui/restaurant/split_items_sheet.dart`.
- **Panel web:** las ventas pagadas en partes reparten su total entre sus métodos ("Cómo te pagan").

### Verificación
- `flutter analyze` sin avisos y 116 pruebas pasan, 7 nuevas (`split_bill_test.dart`): partes iguales exactas; pago mixto en el corte y el cambio; un solo pago es pago normal; pagos que no cuadran; devolución de una venta en partes; guardar, subir y bajar los pagos; mesa por platillos (no se cobra dos veces, se libera al final, lo pagado no se quita, cancelar con parte pagada) y `paid_qty` hacia la nube.
- Panel: `tsc` y `eslint` sin errores.
- Revisión de pantallas (cobrar mesa, partes iguales, varios métodos, por platillos, mesa con parte pagada y ticket), imágenes borradas al terminar.

### Formas de pago que acepta el negocio (18/11/2026)
- **Más › Formas de pago:** efectivo siempre; transferencia y tarjeta se prenden o apagan (solo dueño y administradores, con PIN también el encargado).
- **Al cobrar y al recibir abonos** (fiados y apartados) solo salen las formas aceptadas. Si solo acepta efectivo, no hay botones de forma de pago ("Solo efectivo") y "Pagar en partes" va directo a partes iguales, sin "Varios métodos".
- **Dividir la cuenta** (por platillos y partes iguales) sigue siempre disponible.
- **Cómo empieza:** los negocios de antes con las tres (no se les cambia nada); los nuevos con efectivo y transferencia, y la tarjeta apagada hasta que el dueño la prenda.
- **Servidor (migración 0019):** `businesses.pay_methods` (text[]; null = las tres; siempre con efectivo). Sube y baja como el tipo de negocio.

### "Venta cobrada": botones nuevos
- **Nueva venta** primero, grande y en cenote (lo que más se hace); con historial dice "Volver".
- Debajo, botones iguales para **WhatsApp**, **Como texto** e **Imprimir** (este último en la computadora).
- Al final y aparte, en una tarjeta: **Devolver algunos productos** y **Cancelar esta venta**.
- El ticket no cambió.

### Verificación
- `flutter analyze` sin avisos y 118 pruebas pasan, 2 nuevas (`pay_methods_test.dart`): cómo empieza cada negocio, prender y apagar (el efectivo no se apaga), se guarda, sube y baja; con solo efectivo no salen los botones de forma de pago.
- Revisión de pantallas (cobrar solo efectivo, botones de "Venta cobrada" y Formas de pago), imágenes borradas al terminar.
- Versión 1.7.0+10.

## 18 de noviembre de 2026 · Sesión 12

### Arreglo: cada celular con su propia caja
- **El error:** los turnos de caja no guardaban de qué celular eran y "la caja abierta" era la primera que encontraba. Con dos celulares con caja, al bajar los datos uno podía anotar sus ventas, gastos y cortes en el turno del otro.
- **Ahora:** cada turno guarda la clave del celular (`CashSession.device`, la misma de los folios). La caja abierta y los "Cortes anteriores" de Caja son solo los de ese celular. Los turnos de antes (sin clave) se toman como propios si no tienen ventas de otro celular.
- Cancelar una venta se puede en cualquier turno abierto (el dueño cancela una venta del cajero); devolver una parte solo en el turno de este celular, porque la venta nueva entra a esta caja.
- **Servidor (migración 0020):** `cash_sessions.device_id`. Base local versión 13.

### Corte de todas las cajas
- **Caja › Todas las cajas** (dueño, administrador y encargado; sale cuando hay turnos de más de un celular).
- Por día (‹ Hoy ›): vendido en todas las cajas, cuánto debe haber en efectivo en total, tarjeta y transferencia, fiado, gastos y si los cortes cuadraron, sobró o faltó; "Ventas por persona" de todas.
- **Cada caja:** "Caja K7 · este celular", abierta o "Cerró a las 21:10", quién atendió, vendido, debe haber en efectivo, cuadró/sobró/faltó, sus ventas y su corte.
- Aviso: lo de cada celular llega cuando tiene internet.
- **Código:** `StoreState.cutsOn`, `DeviceCut`, `CashSummary +`, `salesByClerkIn`, `severalRegisters`; `ui/caja/all_cuts_screen.dart`.

### Verificación
- `flutter analyze` sin avisos y 119 pruebas pasan. Prueba nueva en `sync_test.dart`: el cajero no toma la caja del dueño, abre la suya, vende, y el dueño ve las dos cajas con sus montos y el total. Se corrigieron 3 pruebas que daban por bueno el error (el segundo celular tomaba la caja del primero).
- Revisión de la pantalla con tres cajas (abierta, cerrada con faltante, de otro celular), imágenes borradas al terminar.

### Nombre a cada caja
- En Caja, bajo el título: "Caja K7 · Ponerle nombre" (o "Mostrador · Cambiar"). Dueño, administrador y encargado le ponen nombre ("Mostrador", "Barra", "Caja 2"); se guarda en el celular y cada turno lo lleva a la nube.
- "Todas las cajas" muestra el nombre ("Mostrador · este celular"). Sin nombre se ve "Caja K7".
- Si la caja está abierta, el turno también cambia de nombre.

### Cancelar ventas de días pasados
- Desde el ticket de una venta de un corte ya cerrado (Caja › Cortes anteriores › Ver las ventas, o Todas las cajas › Ventas) sale "Cancelar esta venta".
- **El corte de ese día no cambia:** la venta sigue contando ahí (vendido, efectivo y ganancia). Queda con el sello CANCELADA y "(cancelada el 18/11)" en el motivo.
- **Hoy:** lo que se le devuelve en efectivo sale como gasto "Devolución de la venta K7-0043" en la caja abierta de este celular; lo de tarjeta o transferencia solo se avisa. Si fue fiada, se le quita la deuda. La mercancía regresa al inventario.
- Hace falta la caja abierta en ese celular (si no, avisa que la abra). Devolver solo una parte sigue siendo del turno abierto.
- **Servidor (migración 0021):** `cash_sessions.register_name` y `sales.cancelled_session_id`. Base local versión 14.

### Verificación
- `flutter analyze` sin avisos y 123 pruebas pasan, 4 nuevas (`late_cancel_test.dart`): venta de un corte cerrado (el corte no cambia, gasto solo por lo de efectivo, inventario, sin caja abierta no se puede, no se cancela dos veces); fiada de otro día; hacia la nube; nombre de la caja (se guarda, lo toma el turno, Todas las cajas).
- Revisión de pantallas (nombre en Caja, aviso al cancelar una venta de otro día, ticket viejo), imágenes borradas al terminar.

### Arreglo: "column sale_payments.synced_at does not exist" (18/11/2026)
- **Qué pasó:** desde la 1.7.0 la app baja `sale_payments` (pagos en partes), pero esa tabla del servidor nunca tuvo `synced_at`, la hora con la que cada celular baja lo que cambió. El respaldo fallaba al bajar y, en un celular nuevo, no se podía bajar el negocio al entrar con la cuenta. El usuario lo vio probando la 1.8.0.
- **Arreglo en el servidor (migración 0022):** `sale_payments.synced_at` con su trigger e índice, igual que las demás tablas. No hace falta otro APK: basta con "Respaldar ahora" o volver a entrar. Se comprobó la consulta que hace la app con un dueño simulado.
- Se revisaron las 19 tablas que baja la app: solo a esta le faltaba.
- **App:** el error al bajar ya no dice "Un cambio no se pudo subir", sino "No se pudo respaldar" (sale en el siguiente APK).
- **Por qué no lo vio ninguna prueba:** el servidor de prueba de la app no revisa columnas. Regla nueva en BASE_DE_DATOS.md: toda tabla que se agregue a `pullTables` necesita `synced_at` con su trigger.

### Comanda impresa en cocina
- En la computadora, en la vista Cocina: botón **"Imprimir comandas"** (se prende o se apaga, se guarda en ese aparato). Prendido, cada envío nuevo del mesero se imprime solo: la mesa en grande, la hora, los platillos con sus extras y las indicaciones en mayúsculas, sin precios.
- Cada comanda en pantalla tiene un botón para volver a imprimirla.
- Al abrir no se reimprime lo de antes (solo envíos de los últimos 3 minutos).
- Para que imprima sin preguntar, Chrome se abre con `--kiosk-printing` (ver PENDIENTES). En el celular falta la impresora Bluetooth.
- **Código:** `comandaHtml` (`core/ticket_html.dart`), `kitchenBatches` y `printComanda` (`restaurant_screen.dart`), `StoreState.kitchenPrint` (dato del aparato, no sube).

### Fotos de producto (planes Emprendedor y Negocio)
- En el formulario del producto: **Usar foto / Cambiar foto** → Tomar foto, Elegir de la galería o Quitar. Se reduce al tomarla a 600×600 JPEG (unos 50 KB).
- Se ve en Cobrar, en el Inventario y al agregar platillos a una mesa; si no hay foto (o no ha bajado), se ve el icono.
- **Sin internet:** la foto se guarda en el celular (tabla `product_photos`, base local versión 15) y se sube después. Los demás celulares la bajan solos (de 20 en 20 por respaldo). Cada foto nueva lleva otra ruta, así los demás saben que cambió; las anteriores se borran del celular.
- **Servidor (migración 0023):** bucket privado `product-photos` (máx. 512 KB, solo JPEG), carpeta por negocio. Las ven todos los del negocio; las suben, cambian o borran solo dueño y administradores. Probado: el dueño sube, el cajero no, una ruta rara no, el mesero la ve y alguien de fuera no. La ruta va en `products.image_path` (ya existía sin usar).
- "Mi plan": las fotos dejan de decir "Pronto".

### Arreglo: quitar un dato no se guardaba
- Al guardar un renglón en el celular, `insertOnConflictUpdate` de Drift ignora los campos vacíos y deja el valor viejo. Quitar el código de barras, el mínimo o la foto parecía funcionar, pero al reabrir (o al bajarlo en otro celular) regresaba el valor anterior.
- Ahora todas las escrituras guardan el renglón completo (`put`, en `repository.dart`). Lo descubrió la prueba de quitar la foto; se agregó una prueba que quita código, mínimo y foto y reabre.

### Verificación
- `flutter analyze` sin avisos y 126 pruebas pasan, 3 nuevas: la foto sube y el otro celular la baja (también al cambiarla y quitarla); quitar código, mínimo y foto se guarda al reabrir; la comanda (mesa, platillos, extras, indicaciones, sin precios, texto escapado).
- Revisión de pantallas (Cobrar con fotos y formulario con foto), imágenes borradas al terminar.

### Pruebas automáticas en GitHub
- `.github/workflows/pruebas.yml`: en cada cambio que se sube a `main` (y en cada PR) GitHub corre, sin secretos:
  - **App:** Flutter 3.47.6, formato (`dart format -l 120`), `flutter analyze` y las pruebas.
  - **Panel web:** `npm ci`, `next typegen` (tipos de las rutas que Next.js genera), `tsc` y `eslint`.
- La primera corrida marcó un error del panel (faltaban los tipos que Next.js genera solo en la computadora); se agregó `next typegen`.

### Archivos ordenados
- `state/store.dart` (1,492 líneas) se partió: `store_state.dart` (el estado), `store_restaurant.dart` (mesas, cocina, extras) y `store_modules.dart` (pacas, apartados, tandas) como `part`. `StoreNotifier` junta `_StoreCore` con los mixins `_RestaurantOps` y `_ModuleOps`.
- `data/repository.dart` (1,286) se partió: `repository_contracts.dart` (interfaces y repositorio en memoria) y `repository_rows.dart` (conversiones a renglones de Drift).
- Sin cambios de comportamiento: las mismas pruebas pasan.

### Seguridad que faltaba (de la revisión)
- **Códigos de invitación (migración 0024):** tabla `invite_attempts`; 10 códigos equivocados en 15 minutos bloquean a esa cuenta. Con un código equivocado `accept_invite` regresa null (si lanzara error, la base desharía la anotación) y la app muestra "Ese código no existe…"; al bloquear, "Demasiados códigos equivocados. Espera 15 minutos". Probado en la base.
  - Nota: la app 1.8.0 no entiende el null; con un código equivocado haría algo raro. La 1.9 ya lo maneja.
- **Versión web:** reglas de seguridad (CSP) en `web/index.html`: solo código propio y del motor de Flutter (gstatic), solo habla con Supabase de Gavilán, sin scripts sueltos (el de los atajos pasó a `web/atajos.js`), sin plugins. Se probó en el navegador: abre, cobra, el ticket se imprime, Supabase responde y una página ajena queda bloqueada.
  - En "Cuenta y respaldo" de la versión web: "Si esta computadora la usan otras personas, cierra sesión al terminar".
- **Panel web:** cabeceras `X-Frame-Options: DENY`, `frame-ancestors 'none'`, `nosniff`, `Referrer-Policy` y `Permissions-Policy` (sin cámara, micrófono ni ubicación). Comprobadas en el servidor de prueba.
- **PIN del mostrador:** la huella ahora es PBKDF2-HMAC-SHA256 con 20,000 vueltas (antes un solo SHA-256) y se compara sin dar pistas por el tiempo. Los PIN de antes siguen sirviendo y se rehacen solos al entrar. `enterAs` pasó a `enterWithoutPin`, con su advertencia.

### Verificación
- `flutter analyze` sin avisos y 128 pruebas pasan, 2 nuevas en `clerks_test.dart`: PBKDF2 contra los valores de la norma (RFC 7914) y un PIN de antes que sigue sirviendo y se rehace al entrar.
- En GitHub la app pasó a la primera; el panel, después de agregar `next typegen`.

### Logo del negocio en el ticket
- En **Más → Tu ticket → Logo del negocio** (dueño y administradores): elegir de la galería, tomarle foto o quitarlo. Desde el plan Emprendedor; en Semilla abre la invitación a subir de plan. En "Mi plan", Emprendedor dice "Ticket sin marca de agua y con tu logo" y ya no está en "lo que viene".
- `core/logo.dart` → `prepareLogo`: lo deja de hasta 600×240 sin deformarse, con fondo blanco (lo transparente saldría negro en la térmica) y en PNG; si pesa más de 450 KB lo achica.
- Sale arriba del ticket en pantalla (y en la imagen que se manda por WhatsApp) y en el ticket impreso, dentro del mismo HTML (`data:`), que la CSP de la versión web ya permitía.
- Se guarda con las fotos (tabla `product_photos` con id `logo`), su ruta en `businesses.logo_path` (la columna ya existía) y se sube al bucket `product-photos` como `<negocio>/logo-<hora>.png`. Los otros celulares lo bajan al respaldar; quitarlo también llega a ellos. Al enlazar un negocio que ya tenía logo, se sube.
- Migración **0025**: el bucket acepta también PNG.
- Pruebas: `logo_test.dart` (HTML con y sin logo, planes, `prepareLogo` con un PNG transparente, guardar y quitar al reabrir) y una nueva en `sync_test.dart` (un celular lo sube, el otro lo baja y lo quita). 133 pruebas pasan, `flutter analyze` sin avisos. Revisado a ojo el ticket en pantalla, la tarjeta de Más y el ticket impreso (Edge).

### Foto del apartado
- Al dar de alta un apartado hay "Foto del artículo" (opcional) y en su detalle se ve grande (tocarla la abre para acercar), con "Cambiar foto" o "Agregar foto del artículo". En la lista sale chiquita junto a la descripción. "Mandar comprobante" manda la foto con el texto.
- La foto va como las de producto (600×600 JPEG) en el bucket `product-photos`, como `<negocio>/layaway-<apartado>-<hora>.jpg`, y su ruta en `layaways.photo_path` (la columna ya existía). Los otros celulares la bajan al respaldar.
- Migración **0026**: el cajero también puede subir estas fotos (los apartados los registra él); las de producto y el logo siguen siendo solo del dueño y el administrador. Probado en la base: cajero sube la del apartado, no la de producto ni el logo; el mesero no sube.
- El selector de foto (cámara, galería, quitar) quedó en `ui/widgets/photo_picker.dart`, junto con el visor en grande; la ficha de producto lo usa también.
- Base local **v16**: `layaways.photoPath`.

### Etiquetas con código de barras
- En **Inventario → Etiquetas** (dueño y administrador): se eligen los productos y cuántas de cada uno ("Una de cada uno" de golpe), con o sin precio, en **hoja carta** (30 por hoja, 66.7×25.4 mm, como las de papelería) o **rollo 50×25 mm** para impresora de etiquetas. Sale un PDF: en el celular se comparte (guardar, imprimir, WhatsApp); en la computadora se descarga.
- A los productos sin código se les crea uno al hacer el PDF (con aviso): EAN-13 que empieza con 20, el rango para uso interno de las tiendas, y se guarda en el producto para que el lector lo encuentre.
- Las barras salen en EAN-13, EAN-8, UPC-A o Code 128 según el código. Paquete nuevo: `pdf`. Revisado a ojo el PDF (3 columnas × 10 renglones y el rollo).

### Devolver parte de una venta de otro día
- En el ticket de una venta de un corte ya cerrado ahora también sale "Devolver algunos productos". Ese corte no cambia: queda una **devolución** con lo que regresó; la mercancía vuelve al inventario; el efectivo sale como gasto de la caja abierta de hoy (primero del efectivo, si pagó en partes; lo de tarjeta o transferencia la app solo lo anota) y, si fue fiada, se le quita de la deuda. Lo devuelto vale lo que se cobró (con su parte del descuento).
- Se puede devolver varias veces hasta lo que compró; la hoja dice "ya devolvió 1". Regresar todo de una vez es cancelar la venta. Si después se cancela, solo se regresa lo que quedaba (inventario, efectivo y deuda).
- El ticket (pantalla, impreso y texto) muestra "DEVOLUCIÓN <día>" con lo devuelto.
- Migración **0027**: tabla `sale_returns` (renglones en JSON). La suben solo el dueño y el administrador (como cancelar de otro día); el cajero la ve; la venta tiene que ser del mismo negocio. Probado en la base con dueño, cajero y mesero simulados.
- Base local **v16**: tabla `sale_returns`. Se baja con las demás (`pullTables`).

### Verificación
- `flutter analyze` sin avisos y 145 pruebas pasan. Nuevas: `labels_test.dart` (cifra de control, código interno, tipo de barras, crear códigos, PDF), `late_return_test.dart` (efectivo, descuento y pagos en partes, fiada, regresar todo, cancelar después, guardar al reabrir) y en `sync_test.dart` (el cajero aparta con foto y el dueño la ve; el mesero y el cajero no suben lo que no les toca; una devolución pasa a otro celular).
- Revisado a ojo: pantalla de etiquetas, apartado con foto, ticket con devolución y la hoja de devolver.

### Tarjeta para Estados de WhatsApp
- En la ficha de un producto: "Tarjeta para Estados de WhatsApp". Arma una imagen vertical (1080×1920) con la foto del producto (o su icono), el nombre, el precio (se puede quitar), un sello a elegir (Disponible, Recién llegado, Últimas piezas, Oferta), el nombre del negocio y su logo (planes de pago). Tres fondos: achiote, cenote y crema. En el plan gratis lleva "Hecho con Gavilán".
- Se arma en el celular y se comparte con el menú del teléfono (en WhatsApp: "Mi estado"); no pasa por ningún servidor. `ui/inventario/status_card_screen.dart`, prueba en `status_card_test.dart`. Revisada a ojo en los tres colores.

### Reportes del panel web
- **Elegir fechas:** rango libre (desde, hasta), además de los periodos de siempre.
- **Ganancia por producto:** tabla con cantidad, vendido, costo, ganancia y margen; avisa cuántos productos no tienen costo.
- **Por quien atendió** (con PIN) y **por caja** (nombre de la caja o "Caja K7"): solo aparecen si hay más de uno.
- **Devoluciones de otros días** (`sale_returns`): lista con la venta, lo devuelto y cuánto salió en efectivo.
- **Descargas:** ventas y productos en CSV que abre Excel (con acentos, fechas "2026-11-18 14:05" y protección contra fórmulas), e "Imprimir o guardar PDF" (al imprimir se ocultan los botones).
- Las ventas ahora traen folio, quien atendió y la caja (`cash_sessions(register_name, device_id)`). La tiendita de ejemplo también trae cajeros, dos cajas y devoluciones.
- Probado en el navegador con los datos de ejemplo: rango de fechas, tablas nuevas, archivos descargados (BOM, orden y formato), sin errores en consola y sin desbordarse en el celular. `tsc` y `eslint` sin avisos. **Falta probarlo con una cuenta real** (las consultas nuevas a `sale_returns` y a la caja de cada venta).

### Verificación
- App: `flutter analyze` sin avisos y 147 pruebas pasan.

### Revisión del diseño: tienda y restaurante
Se tomaron capturas de Cobrar, Mesas y Caja de una tienda y de un restaurante, en celular y computadora. Lo que se encontró: en un restaurante "Cobrar" era igual al de la tienda (buscar "o escribir código" y lector de códigos, que ahí no sirven) y las cuentas de las mesas solo se cobraban desde Mesas; en Mesas, "Sin zona", "0 min" y nada de lo que pasa en cocina; en Caja, renglones de fiados (que el restaurante no usa) y ningún aviso de mesas sin cobrar al cerrar.

**Cobrar en un restaurante** (`ui/cobrar/open_bills.dart`, decidido con el usuario):
- Arriba, **Cuentas por cobrar**: mesas y para llevar con algo por cobrar, la más vieja primero, con platillos, tiempo, total y "listo" si la cocina ya tiene algo. Un toque abre el cobro (abre la caja si hace falta).
- Celular: las cuentas en una fila que se desliza. Computadora: columna a la izquierda, menú en medio y la cuenta a la derecha.
- Menú por grupos según el icono: Platillos, Bebidas, Postres y Otros. Sin botón de escanear; el buscador dice "Buscar platillo o bebida".
- La tienda queda igual.

**Mesas:** "Salón" en lugar de "Sin zona"; cada mesa ocupada muestra platillos y tiempo con iconos (cabe en el celular), y "En cocina" o "Sin mandar" (además de "listos"). "recién" en lugar de "0 min".

**Caja del restaurante:** "Abonos de fiados" y "Vendido fiado" solo si hubo; renglón "En mesas, sin cobrar todavía"; aviso antes de cerrar si quedan cuentas abiertas (también en la confirmación).

### Mapa de mesas en el panel web
- Tarjeta **Mesas ahora** arriba de los reportes: cada mesa dibujada desde arriba con sus sillas, agrupadas por zona sobre un piso de mosaico. Ocupada en achiote con su total y tiempo; libre en blanco; "2 listos" (cocina) o "en cocina". Abajo, los pedidos para llevar. Resumen: "4 de 9 ocupadas · $920 por cobrar".
- Se acomodan solas por zona (decidido con el usuario; no hace falta configurar) y se vuelven a leer cada 20 segundos. Solo sale si el negocio tiene mesas o cuentas abiertas; no se imprime.
- `src/lib/floor.ts` (lectura de `restaurant_tables`, `orders` abiertas y sus `order_items`; lo que falta por cobrar con extras y lo ya pagado por platillos) y `src/components/FloorMap.tsx`. La tiendita de ejemplo trae un salón de ejemplo.
- Probado en el navegador con el ejemplo (computadora y celular, sin errores). **Falta probarlo con una cuenta real de restaurante.**

### Verificación
- App: `flutter analyze` sin avisos y 150 pruebas pasan (nuevas en `restaurant_cobrar_test.dart`). Panel: `tsc` y `eslint` sin avisos.

### El panel entra a la app: Reportes
El usuario no quiere que sus clientes busquen otro link y vuelvan a entrar: "separar algo fuera de lo principal quitaría la forma rápida". Lo del panel web pasa a la app, que corre igual en el celular y en la computadora.
- **Reportes** (`ui/caja/reports_screen.dart`, cálculos en `domain/reports.dart`): Hoy, Ayer, 7 días, Este mes, Mes pasado o un rango de fechas. Vendido (ventas, promedio y cambio contra el periodo anterior), ganancia (de lo que tiene costo), ventas por día o por hora, formas de pago, por persona, por caja, ganancia por producto (o por platillo en un restaurante), devoluciones y descargas para Excel (CSV con BOM y celdas seguras, como el panel).
- Se calcula con lo guardado en el aparato (todas las cajas que ya se respaldaron), así que **funciona sin internet**.
- Se entra desde **Caja** ("Reportes del negocio", también con la caja cerrada) y desde **Más → Módulos → Reportes**. Solo para quien ve la ganancia (dueño o encargado).
- **Solo planes de pago:** el candado `webPanel` del plan se llama ahora `reports`. En Semilla el botón sale con candado y explica el plan Emprendedor. "Mi plan" dice "Reportes completos en el celular y la computadora".
- **Plano de mesas en la app:** en Mesas, botón **Tarjetas / Plano**. El plano dibuja cada zona sobre piso de mosaico, con la mesa y sus sillas (ocupada en achiote con total y tiempo; libre en blanco; "listos" o "en cocina"). Un toque abre la cuenta. En la computadora empieza en Plano; en el celular, en Tarjetas.
- El panel web (`panel-web/`) se queda en el repositorio, pero ya no es el camino: no hace falta publicarlo.

### La caja de computadora abre sin internet (con permiso)
- Los datos ya vivían en el navegador; faltaba que **la página** abriera sin conexión (por ejemplo, cuando regresa la luz y el módem todavía no).
- **Más → Esta computadora → "Usar sin internet en esta computadora"** (solo en el navegador y para el dueño). Antes de guardar nada explica qué pasa ("no se instala ningún programa") y pide "Sí, guardar". Se puede quitar desde ahí mismo; las ventas no se borran.
- `web/gavilan_sw.js`: guarda los archivos de la app. Con internet pide siempre lo nuevo (y lo guarda); si no contesta en 4 segundos, usa lo guardado. Solo atiende archivos del mismo sitio: Supabase va directo.
- `web/offline.js` (puente) y `lib/core/offline/` (llamadas desde Dart). La app manda la lista de sus imágenes para guardarlas aunque no se hayan visto.
- Ya activado, ofrece **"Poner ícono en el escritorio"**: la ventana "¿Instalar Gavilán?" es la del navegador. `manifest.json` ya dice Gavilán, con los colores de la marca.
- `web/flutter_bootstrap.js` propio: el motor de dibujo se carga de la misma página y ya no se registra el service worker de Flutter (obsoleto). **Compilar con** `flutter build web --release --no-web-resources-cdn`.
- Probado en el navegador: se activó (32 archivos, 0 fallas), se apagó el servidor y la app abrió igual, sin errores. Después se quitó y no quedó nada guardado.

### Verificación
- `flutter analyze` sin avisos y 157 pruebas pasan (nuevas en `reports_test.dart`, y el plano en `restaurant_cobrar_test.dart`). Capturas revisadas a ojo: Reportes en celular y computadora, y el plano con dos zonas.

### Plano de mesas acomodado como el local
- En Mesas → Plano, el dueño o el encargado tocan **Acomodar**: arrastran cada mesa a donde está en su local (se pega a una cuadrícula de 10 puntos para que queden alineadas) y con un toque eligen **cuadrada o redonda** y **cuántas sillas** (2 a 12). Una cuadrada con muchas sillas se dibuja más larga, para familias. "Acomodar solas" regresa la zona a filas.
- Se guarda solo y llega a todos los celulares (y a la computadora). Las mesas que nadie ha movido se siguen acomodando solas; si ya hay mesas puestas, las nuevas van en una fila abajo.
- Servidor: migración `0028_table_layout` (`pos_x`, `pos_y`, `shape`, `seats` en `restaurant_tables`, todo opcional). Celular: base local versión 17. Una app vieja que guarde una mesa no borra su lugar (solo manda las columnas que conoce).
- Cambiar una mesa de zona la suelta del plano: en la otra zona se acomoda sola.
- Cálculos en `domain/floor_layout.dart` (tamaño según forma y sillas, acomodo, dónde van las sillas) y pantalla en `ui/restaurant/floor_plan.dart` (salió de `restaurant_screen`, que ya era muy grande).
- En el celular las mesas no se encogen de más: si el plano no cabe, se desliza de lado. Acomodar en el celular se puede, pero se ve chico: el aviso sugiere la computadora o el celular de lado.
- Verificación: `flutter analyze` sin avisos y 164 pruebas pasan (nuevas: `floor_layout_test.dart`, arrastrar una mesa en `restaurant_cobrar_test.dart` y el plano entre dos celulares en `sync_test.dart`). Capturas revisadas a ojo en computadora y celular. Avisos de Supabase: solo los de siempre.

### Propinas en el restaurante
- Al cobrar una mesa o un para llevar: **Sin, 10%, 15% u Otra** (monto libre). El total grande ya la incluye y abajo dice "Cuenta $180 + propina $18"; los billetes sugeridos, el cambio y dividir la cuenta usan cuenta + propina. Por porcentaje se recalcula si se pone descuento. En el mostrador de una tienda no sale. Lo fiado no lleva propina.
- **No es venta:** va en `sales.tip` (migración `0029_sale_tips`, base local v18), aparte de `total`; no entra en lo vendido ni en la ganancia. Los pagos suman cuenta + propina.
- **Ticket:** "Propina" y "Total pagado" (en pantalla, impreso y por WhatsApp).
- **Corte:** "Propinas en efectivo" dentro de "Debe haber en caja" (el dinero sí está en el cajón) y "Propinas para el equipo" abajo; las de tarjeta van en "Tarjeta y transferencia". Si se pagó en partes, la propina sale primero del efectivo. También en "Todas las cajas".
- **Reportes:** tarjeta "Propinas" (total, en cuántas cuentas y por persona si usan PIN); las formas de pago ya no la cuentan como venta; la descarga de ventas trae la columna "Propina".

### Plano: paredes, puerta, barra y cocina
- Al acomodar, **Agregar** pone pared, puerta, ventana, barra, cocina, baños o caja en la zona. Se arrastran como las mesas; un toque cambia el largo (pared y ventana: corta, media, larga, todo el ancho) o el tamaño (chica a muy grande), el nombre ("Barra de bebidas"), **Girar** 90° o **Quitar**.
- Dibujos: pared gris oscuro, ventana azul clara, puerta con su arco, barra de madera, cocina rayada, baños y caja con su icono. En una barra parada el nombre va de lado. Van debajo de las mesas; fuera de "Acomodar" no se tocan.
- Servidor: tabla `floor_items` (migración `0030_floor_items`, con RLS como las mesas). Probado en el servidor con roles simulados: el dueño agrega y ve; alguien de fuera no ve ni agrega; un tipo raro se rechaza.
- Las mesas sin lugar se acomodan abajo de las paredes y la barra.

### Verificación
- `flutter analyze` sin avisos y 169 pruebas pasan (nuevas en `tips_test.dart`, `floor_layout_test.dart` y el plano con barra y pared entre dos celulares en `sync_test.dart`). Capturas revisadas a ojo: plano de computadora y celular con paredes, puerta, barra y cocina, y el cobro con propina. Avisos de Supabase: solo los de siempre.

### Tres opciones del restaurante (todas apagadas hasta que alguien las use)
El usuario pidió que fueran opcionales: no todos reparten propinas, no todos quieren ticket y casi todo se vende en los dos lados.

**Repartir propinas.** Si el turno tuvo propinas, en Caja sale "Propinas del turno $X" con **Repartir**. Si nadie lo toca no pasa nada (por ejemplo, donde el mesero se queda con la suya). Al repartir: a quién (quien cobró, los del PIN o un nombre nuevo), **partes iguales** (los centavos que sobran van a los primeros) o **a mano**, y "Entregar". Cada entrega queda en la caja como movimiento `propina` ("Propina para Ana"): sale del efectivo ("Propinas entregadas" en el corte) pero no es gasto del negocio. La tarjeta dice cuánto falta entregar. En el servidor es `kind = 'tip'` (migración 0031); una app vieja lo lee como gasto y el efectivo cuadra igual.

**Imprimir el ticket al cobrar.** En la computadora, Más → Esta computadora → interruptor, **apagado de fábrica**. Prendido, el ticket sale solo al terminar cada venta (una vez; no al abrirlo desde la lista de ventas). Apagado, se imprime cuando el cliente lo pide (botón Imprimir o la tecla P). Se guarda en ese aparato.

**Dónde se vende cada producto.** En el formulario del producto, solo si el negocio tiene mesas: "En mesas y mostrador" (como siempre), "Solo en mesas" (no sale en Cobrar) o "Solo en mostrador" (no sale en el menú de las mesas). `products.sold_at` (migración 0031, base local v19).

**Verificación:** `flutter analyze` sin avisos y 173 pruebas pasan (nuevas en `tips_test.dart`, en `restaurant_cobrar_test.dart` lo marcado "solo en mesas" no sale en Cobrar, y en `sync_test.dart` el interruptor de imprimir se recuerda). Capturas revisadas a ojo: Caja con la tarjeta de propinas, la hoja de repartir y "Dónde se vende". Avisos de Supabase: solo los de siempre.

### Candado del plan en el servidor
Hasta hoy los límites de cada plan solo los cuidaba la app (decisión 65: se dejaba para cuando hubiera cobro, porque la vista previa trabaría el respaldo). El usuario pidió ponerlo ya.
- **En la base** (migración `0032_plan_limits`): lo mismo que `PlanLimits` en la app.
  - Semilla: hasta 30 productos y 1 paca o lote abierto; sin fotos, logo, apartados, tandas, mesas ni equipo.
  - Emprendedor: hasta 300 productos; fotos, logo, apartados y tandas; sin mesas ni equipo.
  - Negocio: todo.
- **Solo se revisa lo nuevo.** Si un negocio baja de plan, lo que ya tenía se queda y se sigue usando (cerrar cuentas, cobrar apartados); lo que no se puede es agregar más. Volver a subir algo que ya existe (la app reintenta) siempre pasa.
- El rechazo dice "Tu plan Semilla no incluye mesas y cocina"; la app lo muestra así en "Cambios que no se pudieron subir".
- **Con cuenta, el plan es el de la nube**: llega con la fila del negocio y la app lo toma (también si cambia después). "Probar este plan" (vista previa) solo sale sin cuenta; con cuenta, "Mi plan" dice que el plan está en la cuenta.
- El plan lo cambia solo el sistema de cobro o el dueño del proyecto desde Supabase (Table editor → `businesses` → `plan`: `free`, `entrepreneur` o `business`); el candado de 0003 no deja cambiarlo desde la app.
- El negocio de prueba del usuario (el único en la nube) quedó en `business` para que siga probando todo.
- No se revisan en la base: cuántos clientes con fiado (depende de saldos) ni cuántos aparatos; los cuida la app. Los reportes se calculan en el teléfono.
- Probado en el servidor con el dueño simulado: Semilla no agrega mesa, el producto 31, foto ni invitación; Emprendedor sí apartados pero no mesas; Negocio todo; volver a subir un producto que ya existe pasa. Todo se deshizo al terminar.
- `0033_plan_functions_private`: las funciones del candado no se pueden llamar desde fuera (Supabase las marcaba). Los triggers siguen funcionando (probado).

### Prueba de actualizar una base vieja
- `drift_schemas/` guarda el esquema de la base de cada versión que salió en APK (7, 10, 14, 15 y 16, sacados del historial de git) y el de hoy (19). `test/generated_migrations/` se genera de ahí.
- `test/migration_test.dart`: para cada versión vieja, (1) la base sube a la de hoy y queda igual que una nueva, y (2) con datos de un negocio (producto, cliente, venta pagada y fiada, abono, gasto, mesa con cuenta abierta y un pendiente por subir) no se pierde nada: corte, saldo del fiado, mesa y lo pendiente quedan igual.
- Al cambiar la base de ahora en adelante: subir `schemaVersion`, agregar el paso en `onUpgrade`, guardar el esquema (`dart run drift_dev schema dump lib/data/database.dart drift_schemas/drift_schema_vN.json`), regenerar (`dart run drift_dev schema generate --data-classes --companions drift_schemas/ test/generated_migrations/`) y poner N en la prueba.

### Verificación
- `flutter analyze` sin avisos y 185 pruebas pasan (11 nuevas de migración; el plan que llega de la nube y el mensaje de rechazo en `sync_test.dart`). Avisos de Supabase: solo los de siempre.

## 20/11/2026 — Apartados para zapaterías y tiendas de ropa

El usuario preguntó por los apartados de una zapatería o tienda de ropa (distintos del fiado de la tiendita). Ya había apartados (anticipo, abonos, fecha, comprobante); se agregó lo que les faltaba. Todo viene apagado o igual que antes hasta que alguien lo usa.

### Tallas y colores
- En la ficha del producto, "Tiene tallas o colores" (apagado; no sale en restaurante ni comida por encargo). Se escriben las tallas con comas o con un toque (Zapato dama, caballero, niño, Ropa, Ropa niño, Pantalón) y, si se quiere, los colores. Sale una fila por combinación para escribir cuántas hay (o cuántas llegaron, si ya existía).
- Cada talla es un producto con su existencia, código y ventas, que apunta a su modelo (`parent_id`). Se llama "Tenis Runner · 26 · Negro" en la cuenta, el ticket y los reportes. Precio, costo, icono y foto son los del modelo.
- El modelo no se vende solo: en Cobrar sale una vez con todas sus piezas y al tocarlo se escoge la talla (agotadas en rojo). En Inventario sale con el total y las tallas que se acaban. En Etiquetas sale cada talla para ponerle su código.
- Quitar una talla de la lista la oculta (sus ventas siguen). Un producto suelto que pasa a tener tallas reparte su existencia en ellas.
- Para el límite del plan cuenta el modelo, no cada talla (en la app y en el servidor). Hasta 80 combinaciones por modelo.

### Apartar del inventario
- "Nuevo apartado" → "Del inventario": se busca el producto y la talla. La pieza sale de la existencia (queda guardada para el cliente) y en Inventario se ve "1 apartada". El precio se llena solo (se puede bajar: dice el descuento). Se puede seguir escribiendo a mano lo que no está en inventario.
- Si se cancela, las piezas regresan. En el servidor es `inventory_movements` con razón `layaway` (sale y regresa sin pisar a otros celulares).

### Reglas del apartado (las pone el dueño)
- Apartados → "Reglas": plazo para liquidar (15 a 90 días o sin fecha), anticipo mínimo (10% a 50%), qué pasa si cancela y condiciones para el comprobante. Sin configurar es como siempre (30 días, decidir cada vez).
- Al cancelar: se devuelve todo, se devuelve menos un porcentaje, se queda el anticipo, no se devuelve nada, o queda como saldo a favor. Con "decidirlo cada vez" se escoge al cancelar.
- Lo que se devuelve en efectivo sale de la caja abierta como gasto ("Devolución de apartado · cliente"); sin caja abierta se puede devolver por transferencia. El apartado guarda cuánto se devolvió y cuánto quedó a favor.
- Saldo a favor: se usa como anticipo de otro apartado del mismo cliente; no vuelve a entrar a la caja (ese dinero ya había entrado). Si alcanza para todo, queda liquidado en el momento y se entrega.
- Las reglas salen en el comprobante y van en `businesses.layaway_rules`; las ve todo el equipo, las cambian dueño y administradores.

### Entregado y recordatorios
- Liquidado ya no es el final: queda "Por entregar" hasta que se toca "Ya se lo llevó". Pestañas: Activos, Por entregar, Entregados y Cancelados.
- Al apartar se puede decir cada cuánto abona (semana, quincena, mes). Arriba de la lista sale "Por avisar hoy": se acerca la fecha (3 días), ya pasó, le toca abonar o ya puede recogerlo. "Avisar" abre WhatsApp con el mensaje listo y no se vuelve a sugerir en dos días.

### Base y pruebas
- Base del teléfono v20 (columnas nuevas en productos, apartados y abonos; tabla `layaway_items`). La 1.12.0 salió con la v19: se agregó a la prueba de actualizar bases viejas, con un apartado de antes.
- Migración `0034_variants_layaway_items` en la nube. Probado en el servidor (y deshecho): apartar descuenta la pieza, Semilla no deja apartar, una talla nueva no cuenta como producto, reglas mal formadas se rechazan. Avisos de Supabase: los de siempre.
- `flutter analyze` sin avisos y 204 pruebas pasan (16 nuevas en `apartados_tallas_test.dart`, una de sincronización con dos celulares y la de migración).

## 20/11/2026 — Cambio de talla, compras a proveedores y conteo de inventario

### Cambio de talla (o de producto)
- En el ticket de una venta pagada: "Cambiar por otra talla o producto". Se marca lo que regresa y lo que se lleva; si lo que regresa es una talla, sale "Otra talla de Tenis Runner" para escoger con un toque (las agotadas no se pueden).
- Lo que regresa vuelve al inventario y paga parte de lo nuevo: solo se cobra la diferencia (en efectivo, tarjeta o transferencia) o, si lo nuevo vale menos, se le devuelve del efectivo de la caja.
- Se guarda como una devolución ligada a la venta nueva (`exchange_sale_id`). La venta nueva tiene su folio y su ticket dice "Regresó (venta X) / Pagó la diferencia"; también al imprimir y por WhatsApp.
- En la caja sale el renglón "Cambios de mercancía": lo que regresó entra como efectivo a la venta nueva y sale igual, así el cajón solo cambia por la diferencia. "Total vendido" no cuenta dos veces. En Reportes, "Formas de pago" lo muestra como "Cambio de mercancía", no como efectivo.
- El cajero puede hacer cambios; devolver dinero lo autoriza el dueño (o con su PIN). El servidor solo acepta del cajero un cambio donde lo devuelto no vale más que la venta nueva.
- Una venta del turno abierto que ya tuvo un cambio no se cancela ni se devuelve (se corrige la venta nueva): si no, el dinero contaría dos veces.
- Solo ventas pagadas (no fiadas) y con la caja abierta.

### Compras a proveedores (módulo nuevo, apagado; plan Emprendedor en adelante)
- Más → Lo que uso → "Compras a proveedores". Pantalla con lo que se debe a proveedores, la lista de proveedores y las últimas compras.
- "Llegó mercancía": proveedor (opcional), productos (con talla), cuántos y a cómo. Entra al inventario y, si se deja marcado, el costo de cada producto queda como el de esta compra (en un modelo con tallas, el de todas). Se dice cuánto se pagó (todo, una parte o nada) y cómo; en efectivo puede salir de la caja.
- Cada proveedor: lo que se le debe, sus compras y pagos, "Registrar pago" y mandar su cuenta por WhatsApp.
- En la caja: "Pagos a proveedores" (lo que salió del cajón). No es gasto: es mercancía.
- Solo dueño y administradores (el cajero ni lo ve; en el servidor tampoco).

### Conteo de inventario
- Inventario → "Contar": lista de lo que lleva existencia (las tallas, no los modelos). Se cuenta con el lector (cada código suma uno), con la cámara (modo "Contar inventario"), con el botón +1 o escribiendo cuántos hay.
- Lo contado se guarda en el aparato mientras tanto (se puede cerrar la app y seguir). Filtros: Todos, Contados y Distintos.
- "Ajustar": lo contado queda como existencia; lo que no se contó no cambia. Sale qué faltó y qué sobró, a costo, y se puede mandar por WhatsApp. Los conteos quedan en "Conteos anteriores".
- En la nube: `stock_counts` y movimientos `adjustment`.

### Base y pruebas
- Base del teléfono v21 (devoluciones con cambio; proveedores, compras, pagos y conteos). Migración `0035_exchanges_purchases_counts` en la nube.
- Probado en el servidor (y deshecho): el dueño registra compras y conteos; el cajero hace un cambio sin devolver dinero, pero no uno con devolución, ni devoluciones normales, ni ve o crea proveedores; Semilla no tiene compras. Avisos de Supabase: los de siempre.
- `flutter analyze` sin avisos y 217 pruebas pasan (12 nuevas en `cambios_compras_conteo_test.dart` y una de sincronización con dueño y cajero).

## 21/11/2026 — Listas de inicio para otros giros

- "Elegir de una lista" (Agrega tus primeros productos) ya no es solo de tiendita: arriba se escoge Tiendita, Fonda, Papelería, Ferretería o Farmacia. Abre en la del tipo de negocio (restaurante y comida por encargo: Fonda; lo demás: Tiendita).
- Fonda con platillos de la región (cochinita, panuchos, salbutes, poc chuc, relleno negro, sopa de lima), bebidas y extras; papelería con útiles, papel y servicios (copias, impresiones, enmicado); ferretería con tornillería, construcción, electricidad, plomería y herramienta; farmacia con medicinas sin receta, curación y cuidado personal (repelente, bloqueador).
- Lo marcado en una lista no se pierde al cambiar a otra (el botón dice cuántos lleva cada una) y se agregan todos juntos, sin repetir nombres. El precio gris sigue siendo solo ejemplo.
- Pruebas: cada lista tiene más de 20 productos, iconos que existen y nombres sin repetir; una fonda abre en su lista y se agregan productos de dos listas a la vez. 220 pruebas pasan.

## 21/11/2026 — Saldo a favor en Cobrar, precio por talla, cambio fiado y pedido al proveedor

### Saldo a favor en Cobrar
- En la hoja de cobro, si algún cliente tiene saldo a favor (de un apartado cancelado), sale "Usar saldo a favor": se escoge al cliente, se descuenta del total y se cobra solo lo que falta (o "Pagar con saldo a favor" si alcanza).
- Se guarda en `credit_uses` (de qué apartado salió y qué venta pagó). En la venta entra como efectivo y en el corte se descuenta igual ("Pagado con saldo a favor"), porque ese dinero ya había entrado como abono del apartado. En Reportes sale como "Saldo a favor".
- El ticket dice "Saldo a favor -$X / Pagó $Y con …". Mientras se usa, "Pagar en partes" se apaga.

### Precio por talla
- En la ficha del modelo, cada talla tiene un campo de precio: vacío = el del modelo; con algo, esa talla cuesta eso (por ejemplo, las tallas grandes). Al escoger la talla sale su precio si es distinto.

### Cambio de una venta fiada
- El cambio ya funciona con ventas fiadas: lo que regresa se quita de su deuda y lo nuevo se le fía; la pantalla dice cuánto se suma o se quita y cuánto debe ahora. No se mueve dinero de la caja.
- Quitarle de la deuda (lo nuevo vale menos) lo autoriza el dueño, igual que devolver dinero. El ticket dice "Regresó (venta X) / Se sumó a su cuenta".

### Pedido al proveedor
- Compras → "Armar pedido": con lo vendido en las últimas 4 semanas y el aviso de mínimo, cuánto pedir para 1 semana, 2 semanas o 1 mes. Agrupado por el proveedor de la última compra de cada producto ("Sin proveedor todavía" si nunca se registró).
- Se pueden cambiar las piezas o quitar productos; "WhatsApp" manda el pedido y "Ya llegó" abre la compra con el proveedor y lo pedido ya escrito.

### Base y pruebas
- Base del teléfono v22 (`credit_uses`); migración `0036_credit_uses` en la nube. Probado en el servidor (y deshecho): el cajero registra y ve el saldo usado.
- `flutter analyze` sin avisos y 226 pruebas pasan (`saldo_precio_pedido_test.dart`, el cambio fiado y una de sincronización del saldo usado).

## 21/11/2026 — Listos para la prueba cerrada de Google Play

### Prueba rápida
- `flutter analyze` sin avisos y 229 pruebas pasan. En la versión web (compilada) se abrió la tiendita de ejemplo, se cobró, se vio el ticket, se hizo un cambio y se revisó la caja: todo bien. En la consola solo sale el error conocido de Flutter 3.47 al cargar un efecto visual (no es de la app).
- Detalle corregido: en el cambio, "Regresa" decía "-$0.00" antes de marcar algo.

### Lo que pide Google y ya quedó
- **Borrar la cuenta** (obligatorio si la app crea cuentas): Más → Cuenta y respaldo → "Borrar mi cuenta" (se confirma escribiendo BORRAR). Borra las fotos de sus negocios, sus negocios completos si es dueño, y su usuario; lo que registró en negocios ajenos se queda sin autor. Migración `0037_delete_account`, probada en el servidor con usuarios de prueba (y deshecha).
- **Aviso de privacidad** y **página para borrar la cuenta** en `play-store/web/` (falta el correo de contacto y publicarlas).
- **Ficha**: nombre, descripciones, notas de versión (`play-store/ficha.md`); **formularios** de contenido y seguridad de datos (`play-store/formularios.md`); **gráficos** en `play-store/graficos/` (ícono 512, destacada 1024×500, 5 capturas 1080×1920 sacadas de la app con `test/store_assets_test.dart`).
- **App Bundle** `play-store/Gavilan-1.14.0.aab` (versión 1.14.0, código 17), firmado con la llave de siempre (SHA-256 7D:2C:87…:B0:8B). La app ya apunta a Android 16 (API 36), lo que pide Google desde el 31/08/2026.
- **Guía paso a paso** en `play-store/GUIA-PRUEBA-CERRADA.md`: 12 probadores 14 días seguidos (cuentas personales nuevas), usar la propia llave en Play para que quien ya tiene el APK actualice sin desinstalar, y lo que falta del lado del usuario (cuenta de Play, Supabase Pro, correo propio, correo de contacto, plan de los probadores).

## 08/12/2026 — Plan Negocio durante la beta

- Revisión antes de la beta: 229 pruebas pasan y el proyecto de Supabase está activo. Durante la revisión Supabase actualizó la base del proyecto (17.11 → 17.12) y por unos minutos la API respondió 526 y la base rechazó conexiones; volvió sola.
- Para que los probadores vean todo, mientras dure la beta (hasta el 31/03/2027) los negocios nuevos empiezan en plan Negocio: en la nube con la migración `0038_beta_plan` (`beta_open()` y `create_business`) y en la app con `betaUntil` (al dar de alta un negocio). Después vuelven a empezar en Semilla sin tocar nada. El plan sigue sin poderse cambiar desde la app. Probado en el servidor con una usuaria de prueba (y deshecho).
- Se confirmó que el correo de Supabase sin servidor propio solo llega a los miembros del equipo de Supabase: para la beta el correo propio (Resend o Brevo, con dominio) es obligatorio.
- App Bundle 1.14.0 reconstruido con este cambio. 231 pruebas pasan.

## 09-10/12/2026 — Cuenta de Google Play, dominio y correo

### Google Play
- El usuario creó la cuenta de desarrollador **personal** (25 USD) y Google la verificó: identidad (INE), condición de comerciante (**no comerciante**, para no publicar su dirección en la Unión Europea), acceso a un celular Android y teléfono. Ya puede "Crear app".
- Pendiente: cambiar el nombre de desarrollador "Almeida-crypto", que sale debajo de la app (su nombre por ahora; ARGON cuando lo decidan).

### Marca madre y dominio
- Con un amigo planean una marca madre, **ARGON**, para varios negocios: Gavilán, Lithium (piezas de impresora 3D del amigo) y los que vengan. Pagan a medias.
- Se compró **`argonscy.com`** en Cloudflare Registrar (11.17 USD al año, renovación automática, datos del dueño ocultos). En el buscador del IMPI (MARCia) no hay ninguna marca "argonscy"; lo más cercano ("Argon Ingeniería y Sustentabilidad") es de otro giro.
- Se descartó Hostinger: el precio de entrada sube mucho al renovar y no aporta nada a Gavilán. Cloudflare Pages es gratis con subdominios ilimitados.
- La cuenta de Cloudflare tiene verificación en dos pasos (app de autenticación) y códigos de respaldo guardados por el usuario.

### Correo
- **Recibir:** Cloudflare Email Routing. `contacto@argonscy.com` reenvía al Gmail del usuario (probado). El "catch-all" está apagado para no recibir spam.
- **Enviar:** Resend (plan gratis: 3,000 al mes, 100 al día). Dominio verificado en North Virginia con la configuración automática de Cloudflare; return-path `send.argonscy.com`; sin rastreo. La clave es solo de envío y solo para `argonscy.com`, y el usuario la pegó directo en Supabase (no pasó por el chat).
- **Supabase → SMTP:** `contacto@argonscy.com`, nombre "Gavilan", `smtp.resend.com:465`, usuario `resend`. Probado con un enlace mandado desde el panel: llegó a Recibidos y Resend lo marca "Delivered". Con SMTP propio el límite de Supabase queda en 30 correos por hora (se sube en Rate Limits si hace falta).
- Plantillas de los correos de la cuenta en español en `docs/CORREOS_SUPABASE.md` (confirmar cuenta, cambiar contraseña, enlace para entrar, cambio de correo y código). El usuario las pegó en Supabase.
- `contacto@argonscy.com` quedó en el aviso de privacidad, la página de borrar cuenta, la ficha y los formularios; las direcciones planeadas son `https://gavilan.argonscy.com/privacidad.html` y `/borrar-cuenta.html` (falta publicarlas).

### Ideas para después de la beta (no se construyen todavía)
- **Catálogo web** alimentado por Gavilán: el dueño marca qué productos se ven, con descripción y "sobre pedido", y el cliente arma un carrito que se manda por WhatsApp. Un diseño general para todos y páginas a la medida como servicio de ARGON; Lithium sería el primero. Riesgos anotados: tráfico de Supabase y fotos (usar fotos ligeras y R2), visitas que compiten con las ventas (copia en Cloudflare por unos minutos), datos públicos solo de lectura, reglas de uso y botón para apagar catálogos.
- **Menú digital** para pantallas del local (plan Negocio): productos, precios y promos que cambian solos desde Gavilán.
- Decisión del usuario: primero la beta con lo que hay y, con las opiniones de negocios reales, decidir qué se agrega.

### Páginas publicadas
- Con permiso del usuario se instaló `wrangler` solo dentro del proyecto (`cloudflare/`, con `package.json` propio) y el usuario inició sesión él mismo (`npm run login`, autorización en el navegador).
- **https://gavilan.argonscy.com** ya está en línea: inicio nuevo (`play-store/web/index.html`: qué hace Gavilán y aviso de beta cerrada), `/privacidad`, `/borrar-cuenta` y una página 404. Se publica como Worker de archivos estáticos (sin código de servidor) con el dominio propio, sin dirección `workers.dev` ni vistas previas (`cloudflare/wrangler.gavilan.jsonc`). Las direcciones con `.html` redirigen a las cortas; en la ficha y los formularios van las cortas.
- Revisado: las páginas responden 200, lo que no existe da 404 y el correo de contacto aparece en el aviso de privacidad.

## 11/12/2026 — Páginas de ARGON y de Gavilán publicadas

- **ARGON** vive en su propio repositorio privado (`almeida-crypto/argonscy`, carpeta `C:\Users\mende\ARGONSCY`), separado de Gavilán (decisión 148). Antigravity hizo el diseño con tres tareas escritas aquí (`PROMPT-ANTIGRAVITY*.md`): primera versión con la "tabla de elementos", luego qué hacemos, WhatsApp, redes y calor local, y al final el logo de cada negocio en su tarjeta. Publicada en https://argonscy.com y https://www.argonscy.com.
- En la revisión se encontró que el video del logo de ARGON se descargaba también en celular (200 KB): ahora solo carga en computadora y usa el MP4 (92 KB), que pesa la mitad que el WebM.
- **Gavilán**: página nueva hecha con Antigravity con capturas **reales** de la app. Para sacarlas se agregó `test/web_assets_test.dart` (tiendita de ejemplo, celular 360×740 y computadora 1280×800) y `play-store/capturas_a_webp.py` (las pasa a WebP de 21 a 50 KB). Se comprobó que el texto de privacidad y de borrar cuenta no cambió (comparación palabra por palabra). Publicada en https://gavilan.argonscy.com.
- `.claude/launch.json` tiene `gavilan-pagina` (4190) y `argon-pagina` (4191) para verlas como en Cloudflare antes de publicar.
- Revisado en línea: las páginas responden 200, lo que no existe da 404 y no hay errores en la consola.

## 11/12/2026 — Vista previa de LithiumLab 3D publicada

- Repositorio privado `almeida-crypto/lithium` (carpeta `C:\Users\mende\LITHIUM`), publicado en https://lithium.argonscy.com con el mismo esquema que ARGON (Worker de archivos estáticos, sin servidor).
- Del PDF del catálogo del taller salieron 36 productos con código, categoría, precio y foto (`sitio/productos.json`, fotos WebP). El PDF no se guarda en ningún repositorio.
- Antigravity hizo la página con `PROMPT-ANTIGRAVITY.md`: inicio "capa por capa", catálogo con filtros y buscador, tarjetas que se inclinan en 3D, ficha con medidas (por ahora "pregúntanos"), "Mi lista" guardada en el celular que manda un solo mensaje de WhatsApp con el total, piezas a medida, materiales y cómo pedir.
- El logo lo eligió el usuario en Google Flow (versión limpia del logo original del amigo, con "LITHIUMLAB 3D" abajo). Se le quitó el fondo y se usa en encabezado, pie, ícono, la animación del inicio y la imagen para compartir. La intro en video (2.8 MB) solo se carga en computadora.
- En la revisión se encontró que en celular se descargaban las 36 fotos de golpe (~760 KB): ahora cada foto se descarga cuando su tarjeta está por verse (unos 66 KB al abrir).
- En ARGON, Lithium pasó a activa con su emblema; además las tarjetas ya no se salen de su columna en pantallas medianas.
- `.claude/launch.json` tiene `lithium-pagina` (4192).
- Revisado en línea: las páginas responden 200, lo que no existe da 404, sin errores en la consola.

## 11/12/2026 — App web publicada en app.argonscy.com

- La caja para computadora ya está en internet: **https://app.argonscy.com**. Son los archivos de `flutter build web --release --no-web-resources-cdn`; Cloudflare solo los entrega y la app habla directo con Supabase, igual que el celular (no hay servidor propio).
- Configuración: `cloudflare/wrangler.app.jsonc` (Worker `gavilan-app`, carpeta `gavilan_app/build/web`, cualquier ruta abre la app). Scripts nuevos en `cloudflare/package.json`: `compilar-app` y `publicar-app`. `gavilan_app/web/_headers` agrega cabeceras de seguridad (no meter la app en marcos, sin rastreo del tipo de archivo, sin ubicación/micrófono/pagos/USB; la cámara sí, por el lector).
- Probado en local (wrangler, puerto 4193, `gavilan-app-web` en `.claude/launch.json`) y en línea: abre sin errores, la tiendita de ejemplo cobra y saca ticket, los datos siguen ahí al recargar, y Supabase responde desde la página. Sin archivos del CDN de Google: todo sale de `app.argonscy.com`.
- Cloudflare mete su script de estadísticas (Web Analytics) en las páginas; en la app lo bloquean las reglas de seguridad, sin afectar nada.
- Cómo dársela a un negocio: en su computadora, Chrome → `app.argonscy.com`, entrar con la misma cuenta del celular, y en Más → Esta computadora activar que abra sin internet (pone el ícono en el escritorio).

## 11/12/2026 — Versión 1.15.0 (18): avisos del restaurante

- Se revisó antes de subir a Play Console: la app no tiene notificaciones push ni "Entrar con Google" (quedan en pendientes). La cocina "sonaba" con `SystemSound.alert`, que en Android no suena: solo vibraba.
- Nuevo `lib/core/avisos.dart` con dos paquetes nuevos: `audioplayers` (sonidos propios en `assets/sonidos/`, hechos con Python, sin derechos de nadie) y `wakelock_plus` (pantalla encendida). Si hay música, solo le baja el volumen un momento.
- Cocina: cada platillo nuevo (también lo que se agrega después a la misma mesa) suena la campanita y vibra; se repite cada 12 s hasta que alguien toca la pantalla de cocina (máximo 5 min) y deja de contar lo que otro ya empezó. La pantalla de cocina no se apaga sola.
- Mesero: dos notas y vibración cuando un platillo queda listo (con la app abierta).
- Diseño: tarjeta de mesa sin desbordarse en celulares de 360 de ancho ("Sin mandar" en un renglón, "recién" completo) y cocina en columnas (hasta 4) en pantallas anchas.
- Pruebas: `test/restaurant_avisos_test.dart` (suena con cada envío, se repite y se calla al tocar) y `test/restaurante_capturas_test.dart` (capturas de mesas y cocina, etiqueta golden). Todas pasan (232).
- `play-store/Gavilan-1.15.0.aab` (79 MB, firmado) reemplaza al 1.14.0; la app web en app.argonscy.com ya es la 1.15.0.
- En el navegador el sonido suena después de que la persona toca la página una vez (regla de Chrome); en la cocina siempre se toca algo al empezar.
- Diseño nuevo de cocina (a petición: "se ve apagado"): resumen arriba (nuevas / en fuego / listas), cada comanda con franja de color según cómo va (naranja nueva, amarillo en fuego, verde lista), reloj en blanco que se pone rojo con flamita a los 15 min, foto o icono de cada platillo, cantidad en naranja, notas en etiqueta roja con alerta, botón "Empezar" para lo nuevo y "Todo listo" para lo que va en fuego, y dibujo de cocina cuando no hay pedidos.
- Vista del mesero: aviso verde arriba cuando hay platillos listos con botón "Ya lo llevé" (los marca servidos), foto o icono por platillo, barrita de avance de 3 pasos (en cola, preparando, listo) y lo servido se ve clarito.
- No se puso el nombre del mesero en la comanda: la cuenta todavía no guarda quién la abrió (haría falta un campo nuevo en Supabase). Queda en pendientes.

## 11/12/2026 — Gavilán enviada a revisión en Google Play

- App creada en Play Console: "Gavilán · Punto de venta", paquete `mx.gavilan.gavilan`, español (Latinoamérica), gratis. Firma de apps de Google (nuestra llave queda como llave de subida); protección automática apagada.
- Contenido de la app: privacidad, detalles de acceso (cuenta `revisor@argonscy.com` con instrucciones en español e inglés), sin anuncios, clasificación para todos, público 18+ sin restringir (los jóvenes del tianguis la pueden bajar), seguridad de datos (nombre, correo, ID de usuario, teléfono, otra información financiera y fotos; recopilados, opcionales, no compartidos, cifrados), borrar cuenta, sin funciones financieras, de salud ni gobierno, sin ID de publicidad (la versión solo pide cámara, internet y estado de la red).
- Categoría Negocios (no existe "Empresa"); etiquetas opcionales, solo de la lista de Google. Ficha con los textos de `ficha.md` y los gráficos de `graficos/`; el logo del gavilán se declaró como hecho con IA.
- Prueba cerrada "Alpha": solo México, lista "Testers Gavilán", comentarios a `contacto@argonscy.com`. Versión 18 (1.15.0): descarga de 16.9 MB por celular. Enviados 14 cambios a revisión con la publicación administrada apagada.
- El correo de confirmación de `revisor@` llegó a Spam (reenvío de Cloudflare y sin DMARC). Se agregó `_dmarc.argonscy.com` = `v=DMARC1; p=none; rua=mailto:contacto@argonscy.com`, comprobado en línea.
- Aprobada y publicada el mismo 11/12/2026 (~5 horas). El panel ya marca "Publica una versión de prueba cerrada"; faltan 12 verificadores que acepten y 14 días seguidos.

## 11/12/2026 — Primer error de los testers: barra de tres botones

- Reportado por un tester: en celulares con los **tres botones de Android** abajo (sin gestos), la hoja de cobrar quedaba debajo de la barra y tapaba "Fiar" y "Cobrar en efectivo". En el pueblo la mayoría usa botones.
- Causa: `showGSheet` (`lib/ui/widgets/common.dart`) usaba `useSafeArea`, que solo cuida arriba y los lados; abajo solo sumaba el teclado. Ahora suma también la barra del sistema (`MediaQuery.paddingOf(ctx).bottom`). Arregla las 51 hojas que usan `showGSheet`.
- Revisadas las demás partes de abajo: la barra de pestañas, el catálogo para empezar, el lector y las pantallas de mesa y ticket ya respetaban la barra.
- Prueba nueva `test/barra_botones_test.dart` (pantalla de 360×720 con barra de 48): sin el arreglo falla (el botón quedaba en 684, debajo de 672) y con el arreglo pasa. Todas pasan (233).
- Sale como **1.15.1 (19)** de una vez (le pasa a la mayoría de los testers): `play-store/Gavilan-1.15.1.aab` (firmado con la misma llave de subida) y app.argonscy.com ya en 1.15.1.

## 12/12/2026 — Página de Gavilán: sección de restaurantes

- Nueva sección "Del mesero a la cocina, sin papelitos" (`#restaurante`, enlace "Restaurantes" en el menú) en `play-store/web/index.html`: tres celulares (mesas, cocina, aviso al mesero) que en celular se deslizan de lado, y la cocina en columnas en una pantalla grande.
- Debajo de los giros, "Y además, según tu giro": apartados, compras a proveedores, pacas y lotes, pedidos por tanda, etiquetas y Excel. La ficha de fondas ahora habla de mesas y comandas.
- Capturas nuevas con una fonda de ejemplo ("Cocina Económica La Ceiba": panuchos, salbutes, cochinita, torta de lechón, horchata, agua de chaya) en vez de la tiendita: `test/restaurante_capturas_test.dart` ya siembra esos platillos. WebP de 23-42 KB en `img/app/resto-*.webp`.
- Revisada en local a 1280, 800 y 375 de ancho: sin desbordes ni errores en la consola.
- Después, a petición del usuario:
  - **Plano del local** con su propio bloque ("Dibuja tu local tal como es"): captura real del plano de mesas (`resto-plano.webp`), leyenda de colores y un aro que late sobre la mesa con platillo listo. La prueba de capturas ahora también saca `resto-*-plano.png` (cambia la vista con `onSelectionChanged` porque el toque del botón pide un shader que la prueba no carga).
  - **Más animaciones**, todas apagadas con "reducir movimiento": barra de avance de lectura arriba, burbujas flotantes junto al celular del inicio ("Venta guardada", "Mesa 4 · platillo listo"), rayita de colores que crece bajo cada título, íconos de los giros que brincan, chips que aparecen uno tras otro, números 1-2-3 que laten en orden, campanita sobre la cocina, celular del mesero que vibra, aviso "Nueva comanda" que entra sobre el monitor de cocina e inclinación de los dispositivos con el mouse (solo computadora).

## 21/12/2026 — Que se entienda: recorrido, figuras, Google y avisos

Lo que dijeron los amigos que la probaron: tiene muchas funciones y no se sabe para qué es cada una; las figuras se repiten o no se entienden; falta Google y avisos.

- **Recorrido de la primera vez** (`lib/ui/recorrido/`): oscurece la pantalla e ilumina cada parte con un globo. Con Omitir, regresar y "atrás" del celular. Pasos distintos para tienda, restaurante, mesero y cocina. Sale una vez por celular; a quien ya usa la app también le sale una vez al actualizar.
- **"¿Para qué sirve cada cosa?"** en Más: cada función con un ejemplo, y el recorrido otra vez. La primera vez que se abre algo de Más se explica antes.
- **43 figuras propias** a color, cada una con su nombre, por grupos y con buscador (`lib/domain/figuras.dart`, dibujos con `tool/figuras.py`). Al escribir el nombre del producto se pone sola. Los 18 ids de antes siguen sirviendo. Se corrigieron 55 figuras de las listas para empezar.
- **Entrar con Google**: programado en Android y web, ya con ID de cliente, Google en producción y Supabase encendido ([GUIA-GOOGLE.md](GUIA-GOOGLE.md)).
- **Avisos del celular** (solo Android): resumen en la mañana, recordatorio del corte en la noche, y comandas o platillos listos mientras la app sigue abierta en segundo plano. Salen del propio teléfono, sin nombres de clientes.
- De paso: con letra grande se desbordaban las tarjetas de Cobrar, la barra de abajo y el encabezado de Más.
- Pruebas nuevas: recorrido, figuras, avisos y Google. Probado en pruebas y compilado para Android y web; **falta probar los avisos en un celular real**.
- **APK de prueba 1.16.0** (`play-store/Gavilan-1.16.0-prueba.apk`, arm64, firmado con la clave de subida). En un emulador Android vacío: recorrido, permiso de avisos, recordatorio del corte con la app cerrada, y el botón de Google abre la entrada de Google y se puede cancelar. Falta entrar con una cuenta real.
- `android/app/proguard-rules.pro`: conserva las clases del paquete de avisos en la versión final.
- Se quitaron dos efectos visuales cuyos shaders no cargaban (onda con brillos y estirado de listas).

## 22/12/2026 — Versión 1.16.0 a revisión

- El usuario la probó en su celular con el APK: entró con Google con una cuenta nueva y le gustaron el recorrido y las figuras.
- Aviso de privacidad actualizado y publicado (qué se recibe de Google). Seguridad de los datos: OAuth como método de cuenta.
- `Gavilan-1.16.0.aab` (20) enviada a la prueba cerrada. App web 1.16.0 publicada en app.argonscy.com.
