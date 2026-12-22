# Pendientes

Lista de control. Marca con `[x]` lo que se termine y agrega la fecha. Lo ya hecho está en [BITACORA.md](BITACORA.md).

Prioridad: **Alta** = sin esto no se puede usar con un negocio real · **Media** = necesario antes de cobrar suscripciones · **Baja** = mejora.

---

## Etapa 0 · Orden del proyecto
- [x] **Alta** · Poner la carpeta bajo control de versiones y subirla a GitHub: [almeida-crypto/Conect-Tzuca](https://github.com/almeida-crypto/Conect-Tzuca) (público). *26/10/2026*
- [x] **Media** · Agregar `.gitignore` para `gavilan_app/build/`, archivos locales, llaves y el PDF maestro. *26/10/2026*
- [ ] **Media** · Cuando haya llaves reales (Supabase, PowerSync, firma de Android), guardarlas fuera del repositorio: es público.

## Etapa 1 · Que la app guarde y sincronice
- [x] **Alta** · Guardar los datos en el teléfono con Drift (SQLite): cada venta, abono, gasto y producto se guarda al momento y se carga al abrir. *26/10/2026*
- [x] **Alta** · Sincronizar con Supabase sin servicios externos: fila de pendientes que sube sola y descarga de cambios por `synced_at`. *26/10/2026*
- [x] **Alta** · Inicio de sesión con correo y contraseña (Supabase Auth) y enlace del negocio con `create_business`. *26/10/2026*
- [x] **Alta** · Primera prueba real: cuenta creada y confirmada desde el celular; negocio, producto, venta, corte y existencia llegaron a Supabase. *31/10/2026*
- [ ] **Alta** · Correo propio (SMTP con Resend o Brevo) para los correos de confirmación: el de Supabase solo manda unos cuantos por hora y puede caer en spam.
- [x] **Media** · El enlace del correo de confirmación abre la app con la cuenta lista y enlaza el teléfono (`mx.gavilan.gavilan://auth/confirmado`). *01/11/2026*
- [x] **Media** · "Olvidé mi contraseña": correo con enlace que abre la app para elegir la contraseña nueva. *01/11/2026*
- [x] **Alta** · `mx.gavilan.gavilan://**` agregado en Supabase → Authentication → URL Configuration → Redirect URLs. El usuario probó "Olvidé mi contraseña" en su celular y funcionó. *09/11/2026*
- [ ] **Baja** · Traducir al español las plantillas de correo de Supabase (Authentication → Emails).
- [ ] **Media** · Decidir si el respaldo en la nube es solo de los planes de pago: el PDF lo pone en Emprendedor. Hoy está abierto para todos.
- [x] **Baja** · Pagos mixtos (`sale_payments`) en la app, la sincronización y el panel. *18/11/2026*
- [x] **Media** · Formas de pago que acepta cada negocio (transferencia y tarjeta se prenden o apagan). *18/11/2026*
- [x] **Alta** · Primer arranque: bienvenida con el nombre del negocio, o probar con la tiendita de ejemplo. En Más se puede borrar todo y empezar de nuevo. *26/10/2026*
- [x] **Media** · Primer uso: con el negocio vacío, Cobrar e Inventario muestran "Agrega tus primeros productos": elegir de una lista de ~65 productos comunes de tiendita (se marca y se pone precio), agregar uno por uno o pegar desde Excel (computadora). *12/11/2026*
- [x] **Media** · Un código de barras desconocido (lector USB o tecleado) ofrece "Darlo de alta" y lo agrega a la cuenta al guardarlo. *12/11/2026*
- [x] **Media** · Tipo de negocio al crearlo (tienda, restaurante, ropa/pacas, comida por encargo, otro) y "Lo que uso" en Más para prender o apagar módulos. En restaurante, Mesas es la primera pestaña. *15/11/2026*
- [x] **Media** · Varios negocios en una cuenta y en un teléfono, cada uno en su propio archivo, con "Mis negocios" para cambiar, crear otro o unirse con un código. *15/11/2026*
- [ ] **Media** · Probar "Mis negocios" con cuentas reales: unirse con código teniendo ya un negocio y abrir uno de la cuenta que no está en el teléfono.
- [ ] **Media** · Cambiar de cajero con PIN en un celular compartido, sin cerrar sesión.
- [x] **Media** · Al quitar a alguien del equipo, su celular borra los datos del negocio (al abrir o en los siguientes 5 minutos con internet). *18/11/2026*
- [ ] **Media** · Probar "Quitar del equipo" con dos celulares y cuentas reales.
- [x] **Baja** · Corte del dueño que junte las cajas de todos los celulares del día ("Todas las cajas"). *18/11/2026*
- [x] **Alta** · Cada celular con su propia caja (antes uno podía tomar la caja abierta de otro). *18/11/2026*
- [x] **Baja** · Ponerle nombre a cada caja ("Mostrador", "Barra") en lugar de la clave del celular. *18/11/2026*
- [x] **Baja** · Listas de inicio para otros giros (fonda, papelería, ferretería, farmacia). *21/11/2026*
- [x] **Media** · En el navegador los datos se guardan (`sqlite3.wasm` y `drift_worker.js` en `web/`) y se respaldan en Supabase igual que en el celular. *11/11/2026*
- [x] **Alta** · Indicador real en el encabezado: Sin internet, Sin respaldo, Por subir, Respaldado o Revisar respaldo. *26/10/2026*
- [x] **Media** · Folios que no chocan entre teléfonos: cada uno tiene su clave ("K7-0043") y su propia numeración. *09/11/2026*
- [ ] **Media** · Probar que un cajero del negocio A no vea nada del negocio B (RLS con usuarios reales). Las funciones del equipo ya se probaron en el servidor con un usuario simulado.

## Etapa 2 · Completar el mostrador
- [x] **Alta** · Cámara como escáner de códigos (`mobile_scanner`), modo "¿Cuánto cuesta?", alta de producto desde un código desconocido y lector en la ficha de producto. *31/10/2026*
- [x] **Alta** · Escáner probado en el celular del usuario con un código real: alta, cobro y "¿Cuánto cuesta?" funcionan. *31/10/2026*
- [x] **Media** · Error al cargar los efectos de Flutter (`stretch_effect.frag`, `ink_sparkle.frag`). *21/12/2026* Causa: el Flutter de esta computadora (`C:\flutter`) tiene modificado `packages/flutter_tools/lib/src/build_system/tools/shader_compiler.dart` y mete los shaders sin compilar; también van así en las 1.15.x. La 1.16 ya no usa esos dos efectos (`GavilanScroll`, `InkRipple`).
- [ ] **Baja** · Decidir si se restaura ese archivo de Flutter (no se tocó: no se sabe por qué se cambió).
- [x] **Alta** · Permiso de internet en la versión final de Android: faltaba y la app compilada para entregar no habría podido respaldar. *31/10/2026*
- [x] **Alta** · Probar la app en Android: probada en el emulador; guarda, cierra a la fuerza, reabre y actualiza sin perder datos. *26/10/2026*
- [x] **Alta** · Probada en el celular Android del usuario: fluida, conserva los datos al salir y el ticket llega bien por WhatsApp. *31/10/2026*
- [ ] **Media** · Probarla en un celular de gama baja (2 o 3 GB de RAM), como los de muchos comerciantes.
- [x] **Media** · Pantalla de carga en color papel en Android e iPhone; en Android 12 o más sale el icono de Gavilán. *01/11/2026*
- [x] **Media** · Ticket como imagen PNG para WhatsApp (`RepaintBoundary` + `share_plus`), con la opción de mandarlo como texto. *31/10/2026*
- [x] **Media** · Logo del negocio en el ticket para los planes de pago. *18/11/2026*
- [ ] **Media** · Probar el logo en un celular real: elegirlo de la galería (PNG transparente y JPG), verlo en otro celular e imprimirlo en una térmica.
- [x] **Media** · Tarjeta para Estados de WhatsApp: foto del producto, precio y sello "Disponible". *18/11/2026*
- [x] **Media** · Fotos de producto en planes de pago: 600×600 JPEG en el teléfono, guardadas sin internet y respaldadas en Supabase Storage. *18/11/2026*
- [x] **Media** · Políticas de Supabase Storage para fotos de productos (migración 0023). *18/11/2026*
- [x] **Baja** · Fotos de apartados (mismo bucket). *18/11/2026*
- [x] **Media** · Fuentes Archivo y Space Mono dentro de la app (`assets/google_fonts/`, licencia OFL): se ven bien sin internet desde el primer arranque. *01/11/2026*
- [ ] **Baja** · Celular como escáner inalámbrico de la laptop (Supabase Realtime).
- [x] **Baja** · Generador de etiquetas con código de barras en PDF. *18/11/2026*
- [ ] **Media** · Probar las etiquetas impresas: que el lector del celular y uno USB lean las barras, en hoja carta y en rollo.
- [x] **Alta** · Ventas del turno (lista con cada ticket) y cancelar una venta del turno abierto: regresa al inventario, deja de contar en la caja y la ganancia, y si fue fiada le quita la deuda al cliente. Solo dueño y administradores. *12/11/2026*
- [x] **Media** · Devolver solo una parte de una venta: se cancela la original y queda una venta nueva con lo que se quedó el cliente. *12/11/2026*
- [x] **Media** · Descuento a la cuenta al cobrar (porcentaje o pesos), en el ticket y repartido en la ganancia. *12/11/2026*
- [x] **Baja** · Cancelar ventas de cortes ya cerrados: el corte no cambia y la devolución se anota en la caja de hoy. *18/11/2026*
- [x] **Baja** · Devolver solo una parte de una venta de un corte ya cerrado. *18/11/2026*
- [x] **Baja** · Panel web: mostrar las devoluciones de otro día (`sale_returns`) en los reportes. *18/11/2026*
- [x] **Alta** · Cambio de cajero con PIN en un aparato compartido: "¿Quién atiende?", "Atiende: X" con F4, bloqueo por tiempo, ventas, gastos y abonos a nombre de quien atiende, "Ventas por persona" en el corte y "Entregar caja". *16/11/2026*
- [ ] **Media** · Probar el cambio de cajero en un celular real y en la computadora del mostrador con dos personas.

## Etapa 3 · Módulos por giro
- [x] **Media** · Apartados: anticipo, abonos, fecha límite con aviso de vencido, liquidación automática, cancelación y comprobante por WhatsApp. *31/10/2026*
- [x] **Media** · Foto del artículo apartado (cámara + Supabase Storage). *18/11/2026*
- [x] **Media** · Tallas y colores en productos (cada talla con su existencia y código). *20/11/2026*
- [x] **Media** · Apartar piezas del inventario, reglas del dueño al cancelar (devolver, porcentaje, anticipo, nada o saldo a favor), entregado y recordatorios por WhatsApp. *20/11/2026*
- [x] **Baja** · Usar el saldo a favor también en una venta normal de Cobrar. *21/11/2026*
- [x] **Baja** · Precio distinto por talla. *21/11/2026*
- [x] **Media** · Cambio de talla o de producto desde el ticket: solo se cobra o devuelve la diferencia. *20/11/2026*
- [x] **Media** · Compras a proveedores: lo que llega entra al inventario con su costo, lo que se debe y los pagos. *20/11/2026*
- [x] **Media** · Conteo de inventario con lector, cámara o a mano, con faltantes a costo. *20/11/2026*
- [x] **Baja** · Cambio de una venta fiada (la diferencia va a su cuenta). *21/11/2026*
- [x] **Baja** · Compras: pedido sugerido al proveedor según lo que se vende y se acaba. *21/11/2026*
- [x] **Media** · Pacas y lotes: inversión, ventas rápidas, barra de recuperación y ganancia; entra al corte. El plan gratis permite 1 paca activa. *31/10/2026*
- [x] **Media** · Pedidos por tanda: entrega y pago en dos toques, insumos, ganancia y aviso por WhatsApp. *31/10/2026*
- [ ] **Baja** · Decidir si lo cobrado de las tandas entra al corte de caja (hoy no entra: muchas tandas se cobran fuera del mostrador).
- [x] **Media** · Restaurante: mesas, comandas, pantalla de cocina al instante (Realtime), para llevar y cobro por mesa. Meseros y cocina se invitan al equipo y la app les abre directo en mesas o cocina. *09/11/2026*
- [ ] **Media** · Probar el restaurante con dos celulares reales (mesero y cocina) para medir cuánto tarda en llegar la comanda.
- [x] **Alta** · Avisos del restaurante antes de la beta: la cocina suena de verdad (campanita propia, también en la computadora; antes en Android solo vibraba), se repite cada 12 s hasta que alguien toca la pantalla (máx. 5 min), avisa también lo que se agrega después a una mesa y la pantalla de cocina no se apaga sola. El mesero oye dos notas y vibra cuando un platillo queda listo. *11/12/2026*
- [x] **Media** · Cocina en columnas en computadora o tableta acostada (hasta 4) y tarjeta de mesa que ya no se desborda en celulares chicos. *11/12/2026*
- [x] **Media** · Diseño nuevo de cocina y de la cuenta del mesero (franjas de color, fotos o iconos de platillos, notas en rojo, aviso verde de "listo" y barrita de avance). *11/12/2026*
- [ ] **Baja** · Nombre del mesero en cada comanda: guardar quién abrió la cuenta (campo nuevo en `restaurant_orders` y en la app).
- [ ] **Alta** · Notificaciones push (con la app cerrada o el celular bloqueado): comanda nueva, platillo listo y avisos al dueño (venta cancelada, inventario bajo, apartado por vencer, resumen al cerrar caja). Necesita Firebase Cloud Messaging + una función de Supabase. Durante la beta.
- [ ] **Alta** · Botón "Entrar con Google" (quita el paso del correo de confirmación). Después de crear la app en Play Console: hace falta la huella SHA-1 de la firma de Google Play y que el usuario cree las credenciales en Google Cloud.
- [x] **Media** · Zonas de mesas (Planta baja, Segunda planta, Terraza): cada zona con su numeración, mesas agrupadas y nombre completo en cocina. *11/11/2026*
- [x] **Baja** · Restaurante: pasar una cuenta a otra mesa libre y poner la mesa en el ticket. *12/11/2026*
- [x] **Baja** · Restaurante: dividir la cuenta (por platillos, partes iguales o varios métodos). *18/11/2026*
- [x] **Baja** · Restaurante: imprimir la comanda en cocina (en la computadora). *18/11/2026*
- [ ] **Media** · Probar la comanda con una impresora térmica real y explicar al usuario cómo abrir Chrome con `--kiosk-printing` para que no pregunte cada vez.
- [x] **Media** · Extras con precio (extra queso +\$10): el dueño los da de alta, el mesero los elige en cada platillo, salen en cocina y se cobran. *13/11/2026*
- [x] **Baja** · Productos solo en mesas o solo en mostrador (marcado en el producto; si no, en todos lados). *19/11/2026*
- [x] **Media** · Equipo y roles: el dueño invita cajeros y administradores con un código; el cajero no cambia el catálogo. *09/11/2026*
- [ ] **Media** · Probar el equipo con dos cuentas reales: el dueño invita desde su celular y alguien se une desde otro.
- [x] **Media** · Invitar meseros y cocina. *09/11/2026*
- [x] **Baja** · Validar en la base que solo el plan Negocio pueda invitar (`create_invite`, migración 0032). *19/11/2026*
- [ ] **Baja** · Impresora térmica Bluetooth o USB.
- [x] **Baja** · Tope de fiado general y por cliente, aviso al fiar de más (el cajero necesita PIN) y atraso en ámbar (30 días) y rojo (60). *18/11/2026*
- [x] **Media** · Ganancia por producto en el corte (vendido, precio, costo, ganancia y margen), para dueño y administradores. También en los cortes anteriores. *12/11/2026*
- [x] **Baja** · Ganancia por producto en el panel web y por rango de fechas. *18/11/2026*
- [ ] **Baja** · Costos por proveedor.

## Etapa 4 · Planes y cobro
- [ ] **Media** · Confirmar los límites exactos de cada plan contra el PDF (la tabla salió desordenada al leerla).
- [x] **Media** · Límites del plan también en la base (triggers): productos, pacas, mesas, apartados, tandas, fotos, logo y equipo. Con cuenta, el plan es el de la nube. *19/11/2026*
- [ ] **Baja** · Contar en la base los clientes con fiado y los aparatos por plan (hoy solo la app).
- [ ] **Media** · Cobro real de suscripciones y quitar el selector de "vista previa" de planes.
- [ ] **Alta** · Pasar proyecto-Gavilan a plan Pro de Supabase antes de tener clientes: el gratis se pausa tras 7 días sin actividad. Ya pasó una vez (09/11/2026) y se reactivó a mano; mientras está pausado, ningún teléfono respalda.

## Etapa 5 · Panel web (Next.js)
- [x] **Media** · Panel web (`panel-web/`, Next.js 16) conectado al mismo Supabase, con reportes de ventas: cifras con comparación, ventas por día y por hora, formas de pago, lo más vendido, cortes, quién debe y por acabarse. Tiene datos de ejemplo. *11/11/2026*
- [x] **Media** · Reportes dentro de la app (lo que tenía el panel, más el plano de mesas), en celular y computadora, solo en planes de pago. El panel aparte ya no se publica. *19/11/2026*
- [ ] **Media** · Revisar Reportes con los datos reales del negocio (periodos, ganancia, por persona y caja, descargas).
- [x] **Media** · Catálogo tipo Excel: "Editar en tabla" en Inventario (computadora). Cambia nombre, código, precio, costo, existencia y mínimo de muchos productos; da de alta renglones nuevos y se puede pegar desde Excel. *12/11/2026*
- [x] **Baja** · Panel: descargar los reportes en Excel o PDF, elegir un rango de fechas libre y reportes por cajero o por teléfono. *18/11/2026*
- [x] **Baja** · Plano de mesas acomodado como el local: arrastrar las mesas, cuadrada o redonda y cuántas sillas. *19/11/2026*
- [x] **Baja** · Plano: paredes, puerta, ventana, barra, cocina, baños y caja. *19/11/2026*
- [ ] **Baja** · Plano: girar las mesas largas.
- [x] **Baja** · Propinas en el restaurante: al cobrar, en el ticket, en el corte y en Reportes. *19/11/2026*
- [x] **Baja** · Repartir propinas (opcional): a quién, partes iguales o a mano; sale del efectivo. *19/11/2026*
- [x] **Media** · Mostrador en la computadora: la misma app abierta en el navegador cobra, fía, lleva inventario, caja, mesas y equipo. Menú a la izquierda, la cuenta siempre a la derecha y lector láser USB sin tocar nada. *11/11/2026*
- [x] ~~Publicar la app web~~ — en línea en **https://app.argonscy.com** (Cloudflare, gratis, con la misma cuenta que las páginas). Para actualizarla: en `cloudflare/`, `npm run compilar-app` y luego `npm run publicar-app`. *11/12/2026*
- [ ] **Media** · Los enlaces de los correos (confirmar cuenta, nueva contraseña) abren la app del celular. Si alguien se registra en la computadora, la cuenta sí queda confirmada al tocar el enlace, pero la contraseña nueva hay que ponerla desde el celular. Si estorba en la beta, hacer que en la web el enlace regrese a `app.argonscy.com` (agregarla en Supabase → Authentication → URL Configuration).
- [x] **Media** · La caja de computadora abre sin internet, solo si el dueño lo activa en Más → Esta computadora; ícono en el escritorio con la ventana del navegador. *19/11/2026*
- [ ] **Media** · Probar el modo sin internet en la computadora del negocio: activarlo, apagar el módem, reiniciar y abrir.
- [x] **Media** · Mostrador web: atajos de teclado (F2, Esc, + y −, F3, F1, escribir sin dar clic) y cobrar escribiendo el monto con Enter. *12/11/2026*
- [x] **Media** · Imprimir el ticket desde el navegador (botón, P o Ctrl+P), con la impresora de tickets o cualquiera instalada. *12/11/2026*
- [ ] **Media** · Probar la impresión con una impresora térmica real (58 y 80 mm) y ajustar márgenes si hace falta.
- [x] **Baja** · Opción "imprimir el ticket al cobrar" en la computadora, apagada de fábrica. *19/11/2026*
- [ ] **Media** · Probar "imprimir al cobrar" con una impresora térmica real (Chrome con `--kiosk-printing` para que no pregunte).
- [ ] **Baja** · Tabla del catálogo: elegir el icono y ocultar productos desde la tabla.

## Seguridad y ajustes de base de datos
- [ ] **Media** · Activar en Supabase Auth la protección contra contraseñas filtradas (Authentication → Policies). Es un ajuste de seguridad del panel; lo hace el dueño del proyecto.
- [x] **Media** · Que meseros y cocina no vean el costo de compra (migración 0008, `pull_products`). Se probó en la base con un dueño y un mesero simulados. *12/11/2026*
- [ ] **Media** · Los meseros con una versión vieja de la app (antes del 12/11/2026) ya no bajan productos: hay que actualizarles la app.
- [x] **Media** · La cocina solo cambia el estado de los platillos: no abre ni cambia cuentas ni agrega platillos (migración 0009). Probado en la base con mesero y cocina simulados. *12/11/2026*
- [x] **Alta** · Llave propia para firmar el APK; desde la 1.6.1 los APK salen firmados con ella. *18/11/2026*
- [x] **Alta** · Copia de la llave (`gavilan-upload.jks`) y su contraseña guardada en Drive por el usuario. *18/11/2026*
- [ ] **Media** · En el panel de Supabase (Authentication → Passwords): largo mínimo 8 y prender la protección de contraseñas filtradas.
- [x] **Alta** · El servidor respeta que solo dueño y administrador cancelan o cambian ventas, fiados, movimientos y cortes cerrados, y meseros y cocina ya no leen el dinero ni a los clientes (migración 0015). *17/11/2026*
- [x] **Media** · Sin cuenta no se toca ninguna tabla, ni las futuras (migración 0016). *17/11/2026*
- [x] **Media** · Si el servidor rechaza un cambio, se aparta y lo demás sigue subiendo; en Respaldo se puede reintentar o descartar. *18/11/2026*
- [x] **Media** · Pruebas automáticas en GitHub (app y panel). *18/11/2026*
- [ ] **Baja** · Partir las pantallas grandes (`restaurant_screen`, `catalog_table_screen`, `cobrar_screen`).
- [x] **Media** · Prueba de migración de la base local desde cada versión que salió en APK (7, 10, 14, 15, 16). *19/11/2026*
- [ ] **Baja** · Revisar los 3 avisos "WARN" de Supabase cuando cambie el esquema. Hoy son intencionales; ver [BASE_DE_DATOS.md](BASE_DE_DATOS.md).

## Diseño
- [x] **Baja** · Gavilán nuevo (ilustración de Flow) en el inicio, la bienvenida y el encabezado. *01/11/2026*
- [x] **Baja** · Icono de la app: la cabeza del gavilán sobre óxido, en Android (adaptable) e iPhone. *01/11/2026*
- [x] **Alta** · Límites de números reales en todos los campos (dinero hasta \$999,999.99 con 2 decimales, cantidades hasta 99,999 con 3, nombres y códigos con largo máximo) y también en la base (migración 0011). *12/11/2026*
- [x] **Media** · Letra Manrope en la app y el panel; pantalla de planes rediseñada con tarjetas redondeadas y sin prometer lo que aún no existe. *12/11/2026*
- [ ] **Baja** · Tema oscuro.
- [x] **Baja** · Diseñar comandera y pantalla de cocina. *09/11/2026*

## Proyecto 1 · Directorio (otro repositorio)
Mejoras acordadas en el PDF, pendientes en el repositorio del Directorio:
- [ ] Portada: quitar el doble buscador, tipografía sans-serif y tarjetas flotantes.
- [ ] Carrusel publicitario con arte para escritorio (1440×450) y móvil (1080×1080 o 1080×1350).
- [ ] SMTP propio (Resend o Brevo) en Supabase Auth.
- [ ] Monitor (UptimeRobot) para evitar el arranque en frío de Render.
- [ ] Reglas del piloto de repartidores: cuota $0, mensaje por WhatsApp y tope de $100 en efectivo.

## Etapa 6 · Google Play (prueba cerrada)
Guía completa en [play-store/GUIA-PRUEBA-CERRADA.md](../play-store/GUIA-PRUEBA-CERRADA.md).
- [x] **Alta** · Borrar la cuenta desde la app y página web para pedirlo (requisito de Google). *21/11/2026*
- [x] **Alta** · Aviso de privacidad, textos de la ficha, respuestas de los formularios, ícono 512, imagen destacada y capturas. *21/11/2026*
- [x] **Alta** · App Bundle 1.14.0 (17) firmado con la llave de carga. *21/11/2026*
- [x] **Alta** · Cuenta de desarrollador de Google Play (personal, 25 USD) verificada: identidad, no comerciante, celular Android y teléfono. *09/12/2026*
- [ ] **Media** · Cambiar el nombre de desarrollador "Almeida-crypto" (Administra la cuenta): el del usuario ahora, ARGON después.
- [ ] **Media** · Supabase Pro: no es obligatorio para la beta (con probadores usándola no se pausa, y los datos también están en cada celular), pero el gratis no tiene respaldos automáticos. Obligatorio antes de abrir a todos. Mientras, revisar el uso en el panel de Supabase cada semana.
- [x] **Alta** · Correo propio: Resend con `argonscy.com` conectado al SMTP de Supabase, probado (llega a Recibidos). *10/12/2026*
- [x] **Baja** · Plantillas de correo de Supabase en español (`docs/CORREOS_SUPABASE.md`), pegadas por el usuario. *10/12/2026*
- [x] **Alta** · Correo de confirmación probado con `revisor@argonscy.com` (llegó en español; cayó en Spam por el reenvío de Cloudflare). Se agregó DMARC (`_dmarc`, `p=none`). *11/12/2026*
- [x] **Alta** · Correo de contacto `contacto@argonscy.com` (reenvía al Gmail) en las dos páginas, la ficha y los formularios. *10/12/2026*
- [x] **Alta** · Publicado https://gavilan.argonscy.com (inicio, `/privacidad`, `/borrar-cuenta`) con `wrangler` en `cloudflare/` (`npm run publicar-gavilan`). *10/12/2026*
- [x] **Alta** · App creada en Play Console (`mx.gavilan.gavilan`, firma de Google, protección automática apagada), contenido y ficha llenos, 1.15.0 (18) subida a la prueba cerrada "Alpha" (México, lista "Testers Gavilán") y **enviada a revisión** (14 cambios, publicación administrada apagada). *11/12/2026*
- [x] **Alta** · Google aprobó y publicó la prueba cerrada el mismo día (unas 5 horas). *11/12/2026*
- [x] **Alta** · Probar el enlace para unirse con la cuenta del usuario e instalar desde Play. *11/12/2026*
- [x] **Alta** · Hoja de cobrar (y todas las hojas de abajo) tapada por la barra de tres botones de Android: corregido en `showGSheet`. *11/12/2026*
- [ ] **Alta** · Sacar la versión 1.15.1 con los arreglos de los testers y subirla a la prueba cerrada.
- [ ] **Alta** · Juntar los Gmail de los probadores (12 mínimo, mejor 15-20) y agregarlos a la lista "Testers Gavilán" (agregar correos no necesita otra revisión). Al aprobarse, mandarles el enlace para unirse.
- [x] **Alta** · Durante la beta (hasta el 31/03/2027) los negocios nuevos empiezan en plan Negocio, en la nube y en la app. *08/12/2026*
- [ ] **Media** · Al terminar la beta, decidir qué plan dejarles a los negocios que se crearon en ella (se quedan en Negocio hasta que se cambie).
- [ ] **Alta** · Prueba cerrada con 12+ probadores durante 14 días seguidos; luego pedir producción.
- [x] **Media** · Cuenta de prueba para los revisores: `revisor@argonscy.com` (reenvía al Gmail), con su negocio, puesta en Detalles de acceso con instrucciones en español e inglés. *11/12/2026*
- [ ] **Media** · Antes de cobrar los planes dentro de la app: Google Play Billing (o decidir otra forma permitida). Al cobrar, revisar la condición de comerciante.
- [ ] **Baja** · Supabase tendrá mantenimiento el 15/12/2026 de 08:15 a 09:15: no hacer pruebas ni lanzar en ese rato.

- [ ] **Alta** · Probar en un celular real los avisos y el recorrido, y sacar versión nueva (Play y web).
- [x] **Alta** · Google Cloud y Supabase listos para "Entrar con Google" (5 clientes, en producción). *21/12/2026*
- [x] **Alta** · 1.16.0 probada por el usuario en su celular: entró con Google con una cuenta nueva; recorrido y figuras bien. *22/12/2026* (No confirmó si le llegaron los avisos.)
- [x] **Alta** · Aviso de privacidad con lo de entrar con Google, publicado en gavilan.argonscy.com/privacidad. *22/12/2026*
- [x] **Alta** · App web 1.16.0 publicada en app.argonscy.com. *22/12/2026*
- [ ] **Alta** · Entrar con Google en la app web con una cuenta real (la entrada de Google abre bien; falta comprobar el regreso).
- [ ] **Media** · En la web, Google dice "Ir a jveklinfbptnxmtavnez.supabase.co" en vez de Gavilán. Ver si basta la verificación de marca de Google (gratis) o hace falta dominio propio en Supabase (de pago).
- [x] **Alta** · 1.16.0 (20) enviada a revisión en la prueba cerrada, junto con Seguridad de los datos (OAuth). *22/12/2026*
- [ ] **Alta** · Esperar la aprobación de la 1.16.0 y juntar testers: van 3 de 12 (los 14 días cuentan desde que estén los 12).
- [ ] **Media** · Avisos con la app cerrada (comanda nueva, cancelación desde otro celular): Firebase Cloud Messaging y una función en Supabase.

## Marca ARGON y páginas (`argonscy.com`)
Ver decisiones 142-147 y la bitácora del 09-10/12/2026.
- [x] **Alta** · Dominio `argonscy.com` en Cloudflare, con verificación en dos pasos y renovación automática. *09/12/2026*
- [x] **Media** · Página principal de ARGON publicada en https://argonscy.com (y www), repositorio privado `almeida-crypto/argonscy`, hecha con Antigravity y revisada. Se publica con `npx --prefix ../PROYEC-INVEN/cloudflare wrangler deploy` desde `C:\Users\mende\ARGONSCY`. *11/12/2026*
- [x] **Media** · Nueva página de Gavilán con capturas reales (celular y computadora) publicada en https://gavilan.argonscy.com. Capturas: `test/web_assets_test.dart` + `play-store/capturas_a_webp.py`. *11/12/2026*
- [ ] **Baja** · Volver a sacar las capturas de la página cuando la app cambie de forma visible.
- [x] ~~Página de Lithium en `lithium.argonscy.com`~~ — **vista previa publicada 11/12/2026** (repo privado `almeida-crypto/lithium`, carpeta `C:\Users\mende\LITHIUM`): catálogo de 36 piezas sacado del PDF del taller, ficha con medidas, "Mi lista" que manda el pedido por WhatsApp, logo elegido en Google Flow e intro en video solo en computadora. Ya aparece con su logo en la tabla de ARGON.
- [ ] **Media** · Lithium, para dejarla definitiva (lo que falta está en `LITHIUM/PENDIENTES-DEL-TALLER.md`): medidas de las 36 piezas, fotos propias, revisar licencias "no comercial" de los modelos y los personajes con marca registrada, archivos `.stl`/`.3mf` para el visor 3D de verdad (model-viewer + `.glb`), aligerar el video de intro (2.8 MB) y, si se quiere, redibujar el logo en vectorial. Cómo editará el amigo el catálogo: hoja de Google o que pase los cambios. Si quiere su correo, crear `lithium@argonscy.com` hacia su Gmail (él verifica el destino).
- [ ] **Baja** · Anotar por escrito el trato 50/50 (el usuario hace lo técnico; el amigo, publicidad, logos e impresión 3D). Acceso del amigo a Cloudflare solo si lo necesita.
- [ ] **Baja** · Cuando `contacto@` sea el general de ARGON, que Gavilán envíe como `gavilan@argonscy.com` (Supabase → SMTP).
- [ ] **Baja** · Registrar la marca en el IMPI (clases 9, 35 y 42) cuando haya ingresos.
- [ ] **Después de la beta** · Catálogo web alimentado por Gavilán (descripción, "sobre pedido", "mostrar en mi página", carrito por WhatsApp; diseño general y páginas a la medida). Hacerlo con copia en Cloudflare, fotos ligeras y botón para apagar catálogos.
- [ ] **Después de la beta** · Menú digital para pantallas del local (plan Negocio), con promos y horarios.
- [ ] **Nota** · Un negocio futuro con usuarios propios necesita otro proyecto de Supabase (el plan gratis da 2 activos por organización). Los 3,000 correos al mes de Resend se comparten entre todos.
