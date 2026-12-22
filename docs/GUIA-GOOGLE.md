# Encender "Entrar con Google"

El botón ya está programado (Android y web), pero no aparece hasta que exista el ID de cliente.
Estos pasos los hace el dueño de la cuenta. **El secreto de Google nunca va en el código ni en un chat.**

## 1. Google Cloud (console.cloud.google.com)
0. Todo se hace con una **cuenta de Google creada con `contacto@argonscy.com`** (sin Gmail nuevo; el código llega por el
   reenvío de Cloudflare). Así el correo que ve la gente es el de ARGON y no uno personal.
1. Crear un proyecto: `Gavilan`.
2. **Google Auth Platform → Comenzar:** nombre `Gavilán`; correo de asistencia `contacto@argonscy.com` (Google solo deja
   elegir el de la cuenta con la que se entró, y es público); público **Externo**; contacto `contacto@argonscy.com`.
   Luego, en **Branding:** página `https://gavilan.argonscy.com`, privacidad `https://gavilan.argonscy.com/privacidad`,
   dominio `argonscy.com` (el de Supabase lo agrega Google al crear el cliente web).
   Sin logo por ahora: con logo, Google pide una verificación.
3. **Público:** Externo, y después **Publicar app** (si se queda en "Prueba" solo entran los correos de una lista).

## 2. Clientes (Google Auth Platform → Clientes → Crear)
| Tipo | Datos |
|---|---|
| **Aplicación web**, `Gavilán web` | Orígenes: `https://app.argonscy.com`. Redirección: `https://jveklinfbptnxmtavnez.supabase.co/auth/v1/callback` |
| **Android**, `Gavilán Play 1` | `mx.gavilan.gavilan` · `AA:53:82:CA:6E:CA:E6:8C:AC:D8:C4:27:34:13:CE:58:7F:A4:34:70` |
| **Android**, `Gavilán Play 2` | `mx.gavilan.gavilan` · `DF:D5:04:D0:32:42:08:80:73:AE:B4:8D:9F:66:86:60:3A:F6:B4:69` |
| **Android**, `Gavilán Play 3` | `mx.gavilan.gavilan` · `6E:74:59:80:B0:E8:A4:9D:FA:BD:0C:15:A9:7C:23:DB:EA:A7:15:21` |
| **Android**, `Gavilán APK` | `mx.gavilan.gavilan` · `C3:62:3E:D4:4D:C7:E6:23:88:39:08:51:E4:A1:48:8B:87:CE:47:9F` (clave de subida: los APK por WhatsApp) |

Play tiene tres claves de firma (clásica, poscuántica y la anterior del 11/12/2026) y no todos los celulares usan la misma:
por eso van las tres. Están en Play Console → Protegido con Play → Firma de apps. Las huellas son públicas, no secretas.

## 3. Supabase (proyecto-Gavilan)
1. **Authentication → Sign In / Providers → Google:** encender, pegar el ID y el secreto del cliente **web**.
2. **Authentication → URL Configuration → Redirect URLs:** agregar `https://app.argonscy.com/**`; en Site URL, `https://app.argonscy.com`.

## 4. En el código
Poner el ID del cliente **web** (termina en `.apps.googleusercontent.com`, no es secreto) en
`gavilan_app/lib/config.dart` → `GoogleAcceso.webClientId`, y sacar versión nueva.

## 5. Antes de publicarlo
- Probar en un celular real: cuenta nueva, cuenta que ya existía con ese correo (Supabase las une) y cancelar.
- Play Console → Seguridad de los datos: agregar **OAuth** como forma de crear cuenta.
- Revisar el aviso de privacidad: Google también entrega nombre y foto de perfil a Supabase.
