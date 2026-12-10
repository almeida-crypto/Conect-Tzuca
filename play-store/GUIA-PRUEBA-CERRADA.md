# Guía: de aquí a Google Play con la prueba cerrada

Google pide a las cuentas de desarrollador **personales** nuevas una **prueba cerrada con al menos 12 personas que
se queden inscritas 14 días seguidos** antes de dejar publicar en producción. Invita a **15 o 20** por si alguien se
sale. (Una cuenta de **organización**, con número D-U-N-S, no tiene este requisito.)

---

## Antes de invitar a nadie (estado al 10/12/2026)

- [x] **Cuenta de desarrollador** personal, pagada y verificada (identidad, comerciante, celular Android y teléfono).
  Falta cambiar el nombre de desarrollador "Almeida-crypto" (sale debajo de la app): tu nombre ahora, ARGON después.
- [x] **Dominio** `argonscy.com` (Cloudflare, renovación automática, verificación en dos pasos en la cuenta).
- [x] **Correo de contacto** `contacto@argonscy.com`: llega a tu Gmail (Cloudflare Email Routing) y ya está en
  `web/privacidad.html` y `web/borrar-cuenta.html`.
- [x] **Correo propio para las confirmaciones:** Resend con el dominio verificado, conectado en Supabase (SMTP).
  Probado: llega a Recibidos. Plantillas en español en `docs/CORREOS_SUPABASE.md`, ya pegadas en Supabase.
- [x] **Plan de los probadores:** hasta el 31 de marzo de 2027 todo negocio nuevo empieza en plan Negocio.
- [x] **Páginas publicadas** (10/12/2026): https://gavilan.argonscy.com (inicio), `/privacidad` y `/borrar-cuenta`.
  Para volver a publicar después de un cambio: `npm run publicar-gavilan` en la carpeta `cloudflare/`.
- [ ] **Probar el correo de confirmación** con una cuenta nueva de prueba (y borrarla después).
- [ ] **Supabase Pro** (25 USD al mes): opcional en la beta, obligatorio antes de abrir a todos. El gratis solo se
  pausa tras 7 días **sin ningún uso** (con probadores no pasa) y no tiene respaldos automáticos.
- [ ] **Juntar a los probadores:** el Gmail con el que cada uno entra a la Play Store (12 mínimo, mejor 15-20).
- [ ] **Cuenta de prueba para los revisores de Google** (la creas tú) con su negocio en plan Negocio.

## 1. Cuenta de desarrollador (hecho)
- Cuenta personal en https://play.google.com/console, 25 USD pagados, identidad verificada el 09/12/2026.
- Se declaró **no comerciante** (ley de la Unión Europea): no se publica tu dirección. Al cobrar suscripciones
  probablemente haya que cambiarlo.

## 2. Crear la app
- **Crear app** → Nombre "Gavilán · Punto de venta", idioma **Español (Latinoamérica)**, **App**, **Gratis**.
- **Firma de la app (importante):** cuando te pregunte por la clave de firma, elige **usar tu propia clave**
  ("Exportar y subir una clave desde un almacén de claves Java") y sigue sus pasos con `gavilan-upload.jks`.
  Así los amigos que ya instalaron los APK que te he mandado podrán actualizar desde Play sin desinstalar.
  Si dejas que Google genere una clave nueva, ellos tendrán que **desinstalar** primero; antes de hacerlo deben
  iniciar sesión y respaldar, o perderán lo que tengan solo en el celular.
- La contraseña del almacén de claves la escribes tú; no la pongas en ningún archivo del repositorio.

## 3. Contenido de la app y ficha
- Llena todo con lo que está en `formularios.md` (privacidad, acceso, anuncios, clasificación, público, seguridad
  de datos, eliminación de cuentas).
- **Ficha principal de Play Store:** textos de `ficha.md` y gráficos de `graficos/`.
- **Detalles de la app:** categoría Empresa y correo de contacto `contacto@argonscy.com`.

## 4. Prueba cerrada
1. **Pruebas → Prueba cerrada → Crear pista** (puede llamarse "Beta").
2. **Probadores:** crea una lista de correos (los correos de Gmail con los que tus probadores usan Play) o un Grupo
   de Google y agrégalo.
3. **Crear versión** → sube `Gavilan-1.14.0.aab` (está en esta carpeta) → notas de `ficha.md` → **Revisar y
   lanzar**. La primera revisión puede tardar de horas a unos días.
4. Cuando esté aprobada, copia el **enlace para unirse** y mándalo a tus probadores. Cada uno debe:
   - abrir el enlace con su cuenta de Gmail y tocar **"Quiero participar"**,
   - instalar Gavilán desde Play con ese enlace,
   - **no salirse** de la prueba durante los 14 días, y usarla de verdad (Google pregunta cómo la usaron).
5. Pídeles comentarios por un grupo de WhatsApp o en Play (sección de comentarios privados para probadores).

## 5. Durante los 14 días
- Si arreglamos algo, yo subo la versión (`versionCode` siempre mayor) y tú la subes a la misma pista; no se
  reinician los 14 días.
- Cuenta cuántos siguen inscritos en **Prueba cerrada → Probadores**; deben ser al menos 12 todo el tiempo.

## 6. Pedir producción
- Después de 14 días con 12 o más, aparece **"Solicitar acceso a producción"**. Contesta las preguntas (quiénes
  probaron, qué comentaron, qué cambiaste). Con la aprobación ya puedes publicar para todos.

## Para después (antes de cobrar los planes)
- Si los planes se van a pagar **dentro de la app**, Google exige su sistema de cobro (Google Play Billing), con su
  comisión. Hay que decidir cómo cobrar antes de activar pagos; mientras la app no tenga botón de pago, no aplica.
