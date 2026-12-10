# Correos de la cuenta (Supabase) en español

Dónde van: Supabase → proyecto-Gavilan → **Authentication → Emails → Templates**.
En cada plantilla se pega el **Asunto** (Subject) y el **Cuerpo** (Message body, el HTML), y se guarda.

No cambies lo que está entre `{{ }}`: Supabase lo reemplaza por el enlace o el código real.

Los envía Resend desde `contacto@argonscy.com` (Authentication → Emails → SMTP Settings).

---

## 1. Confirm signup (confirmar la cuenta nueva)

**Asunto:** `Confirma tu correo para usar Gavilán`

```html
<div style="font-family:Arial,Helvetica,sans-serif;max-width:480px;margin:0 auto;padding:24px;color:#1f2a24">
  <h2 style="margin:0 0 12px">¡Bienvenido a Gavilán!</h2>
  <p style="margin:0 0 16px;line-height:1.5">Ya casi está. Abre este correo <b>en el celular donde tienes Gavilán</b> y toca el botón para confirmar tu cuenta.</p>
  <p style="margin:0 0 24px">
    <a href="{{ .ConfirmationURL }}" style="display:inline-block;background:#1f6f4a;color:#ffffff;text-decoration:none;padding:12px 20px;border-radius:8px;font-weight:bold">Confirmar mi correo</a>
  </p>
  <p style="margin:0 0 8px;font-size:13px;color:#5b6660;line-height:1.5">Si tú no creaste una cuenta en Gavilán, ignora este mensaje.</p>
  <p style="margin:0;font-size:13px;color:#5b6660">¿Dudas? Responde a este correo.</p>
</div>
```

## 2. Reset password (cambiar la contraseña)

**Asunto:** `Cambia tu contraseña de Gavilán`

```html
<div style="font-family:Arial,Helvetica,sans-serif;max-width:480px;margin:0 auto;padding:24px;color:#1f2a24">
  <h2 style="margin:0 0 12px">Cambia tu contraseña</h2>
  <p style="margin:0 0 16px;line-height:1.5">Pediste una contraseña nueva. Abre este correo <b>en el celular donde tienes Gavilán</b> y toca el botón.</p>
  <p style="margin:0 0 24px">
    <a href="{{ .ConfirmationURL }}" style="display:inline-block;background:#1f6f4a;color:#ffffff;text-decoration:none;padding:12px 20px;border-radius:8px;font-weight:bold">Elegir contraseña nueva</a>
  </p>
  <p style="margin:0 0 8px;font-size:13px;color:#5b6660;line-height:1.5">El enlace sirve una sola vez y caduca pronto. Si tú no lo pediste, ignora este mensaje: tu contraseña no cambia.</p>
  <p style="margin:0;font-size:13px;color:#5b6660">¿Dudas? Responde a este correo.</p>
</div>
```

## 3. Magic link (enlace para entrar)

La app no lo usa; solo sale si se manda desde el panel. Igual conviene que esté en español.

**Asunto:** `Tu enlace para entrar a Gavilán`

```html
<div style="font-family:Arial,Helvetica,sans-serif;max-width:480px;margin:0 auto;padding:24px;color:#1f2a24">
  <h2 style="margin:0 0 12px">Entra a Gavilán</h2>
  <p style="margin:0 0 24px">
    <a href="{{ .ConfirmationURL }}" style="display:inline-block;background:#1f6f4a;color:#ffffff;text-decoration:none;padding:12px 20px;border-radius:8px;font-weight:bold">Entrar</a>
  </p>
  <p style="margin:0;font-size:13px;color:#5b6660;line-height:1.5">El enlace sirve una sola vez y caduca pronto. Si tú no lo pediste, ignora este mensaje.</p>
</div>
```

## 4. Change email address (cambiar el correo de la cuenta)

**Asunto:** `Confirma tu nuevo correo en Gavilán`

```html
<div style="font-family:Arial,Helvetica,sans-serif;max-width:480px;margin:0 auto;padding:24px;color:#1f2a24">
  <h2 style="margin:0 0 12px">Confirma tu nuevo correo</h2>
  <p style="margin:0 0 16px;line-height:1.5">Pediste cambiar el correo de tu cuenta de <b>{{ .Email }}</b> a <b>{{ .NewEmail }}</b>.</p>
  <p style="margin:0 0 24px">
    <a href="{{ .ConfirmationURL }}" style="display:inline-block;background:#1f6f4a;color:#ffffff;text-decoration:none;padding:12px 20px;border-radius:8px;font-weight:bold">Confirmar el cambio</a>
  </p>
  <p style="margin:0;font-size:13px;color:#5b6660;line-height:1.5">Si tú no lo pediste, ignora este mensaje y escríbenos respondiendo a este correo.</p>
</div>
```

## 5. Reauthentication (código para confirmar que eres tú)

**Asunto:** `Tu código de Gavilán`

```html
<div style="font-family:Arial,Helvetica,sans-serif;max-width:480px;margin:0 auto;padding:24px;color:#1f2a24">
  <h2 style="margin:0 0 12px">Tu código</h2>
  <p style="margin:0 0 16px;font-size:28px;font-weight:bold;letter-spacing:4px">{{ .Token }}</p>
  <p style="margin:0;font-size:13px;color:#5b6660;line-height:1.5">Escríbelo en Gavilán. Si tú no lo pediste, ignora este mensaje.</p>
</div>
```

"Invite user" no se usa: los empleados entran con el código del negocio, no por invitación de Supabase.
