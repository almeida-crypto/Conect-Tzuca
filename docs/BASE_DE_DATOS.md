# Base de datos

Proyecto de Supabase **proyecto-Gavilan** (`jveklinfbptnxmtavnez`, región us-east-1). Está separado del Directorio.

## Migraciones aplicadas

| Archivo | Nombre en Supabase | Qué hace |
|---|---|---|
| [0001_init.sql](../pos-backend/supabase/migrations/0001_init.sql) | `pos_init` | Tipos, 21 tablas, vista de saldos, funciones, triggers, RLS y Realtime |
| [0002_lock_down_functions.sql](../pos-backend/supabase/migrations/0002_lock_down_functions.sql) | `pos_lock_down_functions` | Quita permisos de ejecución sin sesión a las funciones auxiliares |
| [0003_sync.sql](../pos-backend/supabase/migrations/0003_sync.sql) | `pos_sync` | Columnas para la app, `synced_at` con la hora del servidor, `create_business` con id y candado del plan |
| [0004_modules_sync.sql](../pos-backend/supabase/migrations/0004_modules_sync.sql) | `pos_modules_sync` | `synced_at` en pacas, apartados y tandas, y turno de caja en ventas de paca y abonos de apartado |
| [0005_team.sql](../pos-backend/supabase/migrations/0005_team.sql) | `pos_team` | Invitaciones con código (`business_invites`), funciones del equipo y sin altas ni cambios directos en `business_members` |
| [0006_restaurant_sync.sql](../pos-backend/supabase/migrations/0006_restaurant_sync.sql) | `pos_restaurant_sync` | `synced_at` en mesas, comandas y platillos; orden de las mesas, nombre de la comanda para llevar, hora de cierre y hora en que se sirvió |
| [0007_table_zones.sql](../pos-backend/supabase/migrations/0007_table_zones.sql) | `pos_table_zones` | Zona de cada mesa (`restaurant_tables.zone`) |
| [0027_sale_returns.sql](../pos-backend/supabase/migrations/0027_sale_returns.sql) | `0027_sale_returns` | Devoluciones de ventas de cortes ya cerrados: tabla `sale_returns` (renglones en JSON, monto y efectivo). La suben dueño y administrador, la ve también el cajero; la venta tiene que ser del mismo negocio |
| [0028_table_layout.sql](../pos-backend/supabase/migrations/0028_table_layout.sql) | `0028_table_layout` | Plano de mesas: `restaurant_tables.pos_x`, `pos_y` (lugar en el plano de su zona), `shape` (`square` o `round`) y `seats`. Todo opcional; las reglas de siempre (solo dueño o administrador cambian mesas) |
| [0029_sale_tips.sql](../pos-backend/supabase/migrations/0029_sale_tips.sql) | `0029_sale_tips` | Propinas: `sales.tip` (aparte de `total`; los pagos suman total + propina) |
| [0030_floor_items.sql](../pos-backend/supabase/migrations/0030_floor_items.sql) | `0030_floor_items` | Paredes, puertas, ventanas, barra, cocina, baños y caja del plano (`floor_items`). La ve todo el equipo; la cambian dueño y administrador. Se quita con `is_active = false` |
| [0031_product_place_tip_payouts.sql](../pos-backend/supabase/migrations/0031_product_place_tip_payouts.sql) | `0031_product_place_tip_payouts` | `products.sold_at` (null en todos lados, `tables` o `counter`) y `cash_movements.kind = 'tip'` (propina entregada; una app vieja la lee como gasto) |
| [0032_plan_limits.sql](../pos-backend/supabase/migrations/0032_plan_limits.sql) | `0032_plan_limits` | Candado del plan en la base: `plan_of`, `plan_limit`, `plan_has` y triggers `trg_plan` (productos, pacas, mesas, comandas, plano, apartados, tandas, logo), fotos en Storage y `create_invite` (equipo). Solo revisa lo nuevo |
| [0033_plan_functions_private.sql](../pos-backend/supabase/migrations/0033_plan_functions_private.sql) | `0033_plan_functions_private` | Las funciones del candado no se llaman desde fuera (solo `plan_has`, que usan las reglas de Storage) |
| [0034_variants_layaway_items.sql](../pos-backend/supabase/migrations/0034_variants_layaway_items.sql) | `0034_variants_layaway_items` | Tallas y colores (`products.parent_id`, `size`, `color`; para el plan cuenta el modelo), `layaway_items` (piezas apartadas, con RLS como los apartados), `stock_reason` `layaway`, en `layaways`: `delivered_at`, `refunded`, `store_credit`, `pay_every_days`, `reminded_at`; `layaway_payments.from_layaway_id` (pagado con saldo a favor) y `businesses.layaway_rules` (jsonb) |
| [0035_exchanges_purchases_counts.sql](../pos-backend/supabase/migrations/0035_exchanges_purchases_counts.sql) | `0035_exchanges_purchases_counts` | Cambio de talla: `sale_returns.exchange_sale_id` y el cajero puede subir cambios sin devolver dinero (lo devuelto no vale más que la venta nueva). Compras: `suppliers`, `purchases` (renglones en jsonb), `supplier_payments` y `stock_counts`, solo dueño y administradores; `plan_has` 'purchases' desde Emprendedor |
| [0036_credit_uses.sql](../pos-backend/supabase/migrations/0036_credit_uses.sql) | `0036_credit_uses` | `credit_uses`: saldo a favor de un apartado cancelado que pagó una venta de Cobrar (de qué apartado salió, qué venta y en qué caja). Lo registran dueño, administrador y cajero |
| [0037_delete_account.sql](../pos-backend/supabase/migrations/0037_delete_account.sql) | `0037_delete_account` | Borrar la cuenta (Google Play): `delete_my_account()` borra los negocios donde es dueño (en cascada) y su usuario; las llaves a `auth.users` pasan a ON DELETE SET NULL y `only_bosses_change` deja pasar ese único cambio (lo registrado en negocios ajenos queda sin autor). Las fotos las borra la app antes |
| [0038_beta_plan.sql](../pos-backend/supabase/migrations/0038_beta_plan.sql) | `0038_beta_plan` | Beta cerrada: `beta_open()` (hasta el 31/03/2027) y `create_business` da de alta los negocios nuevos en plan Negocio mientras dure. Después vuelven a empezar en Semilla |
| [0026_layaway_photos.sql](../pos-backend/supabase/migrations/0026_layaway_photos.sql) | `0026_layaway_photos` | El cajero puede subir fotos de apartado (`layaway-…`) al bucket `product-photos`; las de producto y el logo siguen siendo de dueño y administrador |
| [0025_logo_png.sql](../pos-backend/supabase/migrations/0025_logo_png.sql) | `0025_logo_png` | El bucket `product-photos` acepta también PNG, para el logo del negocio (`businesses.logo_path`, que ya existía) |
| [0024_invite_attempts.sql](../pos-backend/supabase/migrations/0024_invite_attempts.sql) | `0024_invite_attempts` | Tope de intentos: tabla `invite_attempts` (sin acceso por la API) y `accept_invite` que anota los fallos, regresa null con un código equivocado y bloquea tras 10 en 15 minutos |
| [0023_product_photos.sql](../pos-backend/supabase/migrations/0023_product_photos.sql) | `0023_product_photos` | Bucket privado `product-photos` (512 KB, JPEG) con carpeta por negocio; las ven los miembros y las cambian dueño y admin. Función `photo_business` (id del negocio de la ruta) |
| [0022_sale_payments_synced_at.sql](../pos-backend/supabase/migrations/0022_sale_payments_synced_at.sql) | `0022_sale_payments_synced_at` | `sale_payments.synced_at` con su trigger e índice: faltaba y el respaldo fallaba al bajar los pagos en partes |
| [0021_register_name_late_cancel.sql](../pos-backend/supabase/migrations/0021_register_name_late_cancel.sql) | `0021_register_name_late_cancel` | `cash_sessions.register_name` (nombre de la caja) y `sales.cancelled_session_id` (turno donde se canceló una venta de un corte cerrado) |
| [0020_session_device.sql](../pos-backend/supabase/migrations/0020_session_device.sql) | `0020_session_device` | `cash_sessions.device_id`: de qué celular es cada turno de caja (la clave de los folios) |
| [0019_pay_methods.sql](../pos-backend/supabase/migrations/0019_pay_methods.sql) | `0019_pay_methods` | `businesses.pay_methods`: formas de pago que acepta el negocio (null = las tres; siempre incluye efectivo) |
| [0018_split_bill.sql](../pos-backend/supabase/migrations/0018_split_bill.sql) | `0018_split_bill` | Dividir la cuenta: `order_items.paid_qty` (piezas ya cobradas por platillos; trigger `order_item_paid_qty`: solo dueño, admin y cajero, nunca baja) y la cocina tampoco lo cambia. Los pagos en partes van en `sale_payments` |
| [0017_credit_limits.sql](../pos-backend/supabase/migrations/0017_credit_limits.sql) | `0017_credit_limits` | Tope de fiado: `businesses.credit_limit` (general) y rango para `customers.credit_limit` (por cliente, ya existía). Trigger `credit_limit_bosses_only`: solo dueño y admin ponen o cambian topes |
| [0016_revoke_anon.sql](../pos-backend/supabase/migrations/0016_revoke_anon.sql) | `0016_revoke_anon` | Quita a `anon` todos los permisos de tablas y secuencias, también para las que se creen después. Segunda cerradura además de RLS |
| [0015_tighten_roles.sql](../pos-backend/supabase/migrations/0015_tighten_roles.sql) | `0015_tighten_roles` | Triggers `only_bosses_change` (ventas, renglones, pagos, fiados, movimientos de caja e inventario: ya guardados, solo los cambian dueño y admin; subir el mismo renglón sí pasa) y `closed_cut_locked` (corte cerrado). Lectura de ventas, pagos, cortes, movimientos, fiados, clientes y movimientos de inventario solo para dueño, admin y cajero |
| [0014_clerks.sql](../pos-backend/supabase/migrations/0014_clerks.sql) | `0014_clerks` | Cambio de cajero con PIN: `clerk_name` (quién atendió, hasta 50 letras) en `sales`, `cash_movements` y `credit_entries`; `cash_movements.kind` acepta `count` ("Entregar caja", monto = lo contado, puede ser 0). Los PIN no se guardan en la nube |
| [0013_multi_business.sql](../pos-backend/supabase/migrations/0013_multi_business.sql) | `0013_multi_business` | `accept_invite` ya no rechaza a quien pertenece a otro negocio: una cuenta puede estar en varios, con un puesto en cada uno |
| [0012_extras.sql](../pos-backend/supabase/migrations/0012_extras.sql) | `0012_extras` | Tabla `extras` (nombre y precio, la ven todos, la cambian dueño y admin) y `order_items.extras` (jsonb con los extras de cada platillo). La cocina tampoco puede cambiar los extras |
| [0011_sane_numbers.sql](../pos-backend/supabase/migrations/0011_sane_numbers.sql) | `0011_sane_numbers` | Rechaza números irreales: precio y costo de 0 a 999,999.99; mínimo de 0 a 99,999; existencia entre -999,999 y 999,999; nombre de 1 a 120 letras; gastos y fondo de caja hasta 999,999.99 |
| [0010_cancel_sales.sql](../pos-backend/supabase/migrations/0010_cancel_sales.sql) | `0010_cancel_sales` | Ventas canceladas: `sales.status = 'cancelled'` con el motivo en `notes`, lo vendido regresa con un movimiento `return` y la deuda de una venta fiada se quita con `credit_entries.type = 'reversal'` (nuevo valor de `ledger_type`) |
| [0009_kitchen_status_only.sql](../pos-backend/supabase/migrations/0009_kitchen_status_only.sql) | `0009_kitchen_status_only` | La cocina no abre ni cambia cuentas, no agrega platillos y en los que existen solo cambia el estado (trigger `kitchen_status_only`) |
| [0008_hide_cost.sql](../pos-backend/supabase/migrations/0008_hide_cost.sql) | `0008_hide_cost` | El costo de compra solo lo ven dueño, admin y cajero: `products` y `sale_items` se leen solo con esos roles, y todos bajan los productos con `pull_products` |

Toda migración nueva va en `pos-backend/supabase/migrations/` con número consecutivo y se registra aquí.

## Tablas

| Grupo | Tablas |
|---|---|
| Núcleo | `businesses`, `business_members`, `business_invites` |
| Catálogo | `categories`, `products`, `inventory_movements` |
| Clientes y fiados | `customers`, `credit_entries` (+ vista `customer_balances`) |
| Ventas | `sales`, `sale_items`, `sale_payments` |
| Caja | `cash_sessions` (corte), `cash_movements` (gastos, entradas y conteos al entregar caja) |
| Restaurante | `restaurant_tables`, `orders`, `order_items` |
| Apartados | `layaways`, `layaway_payments` |
| Pacas y lotes | `lots`, `lot_sales` |
| Ventas por tanda | `batches`, `batch_orders` |

Características comunes:
- Llave primaria `uuid`, que se puede generar en el teléfono para trabajar sin internet.
- `business_id` en todas las tablas.
- `updated_at` automático en las tablas que se editan.
- `deleted_at` para borrado lógico.

Las existencias se calculan desde `inventory_movements`: un trigger actualiza `products.stock_qty`. Los saldos de fiado salen de la suma de `credit_entries`.

## Funciones

| Función | Uso |
|---|---|
| `create_business(nombre, giro, id)` | Crea el negocio y deja al usuario como dueño. Es la única forma de crear negocios. El id es opcional: la app manda el que ya tiene en el teléfono |
| `set_synced_at()` | Trigger: pone la hora del servidor en `synced_at` en cada alta o cambio |
| `protect_business_plan()` | Trigger: impide cambiar `businesses.plan` desde la app; solo el sistema de cobro puede |
| `is_member(negocio)` | Usada por RLS: ¿el usuario pertenece al negocio? |
| `has_role(negocio, roles)` | Usada por RLS: ¿tiene alguno de estos roles? |
| `create_invite(negocio, rol, nombre)` | Dueño o administrador crean un código de 8 letras que vence en 7 días. Solo el dueño invita administradores |
| `accept_invite(código)` | Quien entra con su cuenta se une al negocio con el rol del código y devuelve su id. Una cuenta puede estar en varios negocios (desde 0013) |
| `revoke_invite(id)` | Cancela un código sin usar |
| `remove_member(id)` | Quita a alguien del equipo (nunca al dueño; a un administrador, solo el dueño) |
| `new_invite_code()` | Interna: genera el código con `gen_random_bytes`. Nadie la puede llamar por la API |
| `apply_stock_movement()` | Trigger que actualiza existencias. No se puede llamar por la API |
| `set_updated_at()` | Trigger de `updated_at` |
| `kitchen_status_only()` | Trigger en `order_items`: si quien escribe es cocina, rechaza platillos nuevos y deja todo igual salvo el estado y sus horas. No se puede llamar por la API |
| `pull_products(negocio, desde, salto, cuántos)` | Baja los productos que cambiaron. A meseros y cocina les llegan con `cost` vacío; a dueño, admin y cajero, completos. La app la usa en lugar de leer `products` directo |

## Roles y permisos (RLS)

Roles: `owner` (dueño), `admin`, `cashier` (cajero), `waiter` (mesero) y `kitchen` (cocina).

| Qué | Leer | Escribir |
|---|---|---|
| Negocio | Miembros | Dueño y admin (no se crea ni borra directo) |
| Equipo | Miembros | Solo por funciones (`accept_invite`, `remove_member`) |
| Invitaciones | Dueño y admin | Solo por funciones (`create_invite`, `revoke_invite`) |
| Catálogo | Dueño, admin y cajero (meseros y cocina, por `pull_products` sin costo) | Dueño y admin |
| Mesas | Miembros | Dueño y admin |
| Renglones de venta (`sale_items`, traen el costo) | Dueño, admin y cajero | Dueño, admin y cajero |
| Ventas, caja, fiados, apartados, lotes y tandas | Miembros | Dueño, admin y cajero |
| Cuentas de mesa (`orders`) | Miembros | Dueño, admin, cajero y mesero |
| Platillos (`order_items`) | Miembros | Dueño, admin, cajero y mesero; cocina solo cambia el estado |

No hay permiso de `DELETE` en ninguna tabla: todo se borra con `deleted_at`.

Realtime está activo en `orders` y `order_items`, para la pantalla de cocina.

## Avisos de seguridad de Supabase

Quedan 8 avisos "WARN" de funciones que pueden llamar los usuarios con sesión. Son **intencionales**:
- `is_member` y `has_role`: RLS las necesita, y solo responden sobre el propio usuario.
- `create_business`: es la forma prevista de crear un negocio.
- `create_invite`, `accept_invite`, `revoke_invite` y `remove_member`: son la única forma de manejar el equipo, y revisan el rol por dentro.
- `pull_products`: es la forma de bajar el catálogo; solo responde a miembros del negocio y quita el costo a meseros y cocina.

Aparte queda el aviso de "protección contra contraseñas filtradas". Es un ajuste del panel que activa el dueño del proyecto.

## Pendientes de la base

- Validar los límites de cada plan con triggers.
- Políticas de Storage para fotos.
- Reglas de sincronización de PowerSync.
- Pasar a plan Pro antes de tener clientes: el plan gratis se pausa tras 7 días sin uso.

Todo esto está en [PENDIENTES.md](PENDIENTES.md).

## Base local en el teléfono (Drift)

La app guarda todo en SQLite dentro del teléfono (`gavilan_app/lib/data/database.dart`). Usa los mismos nombres de tabla que Supabase para que la sincronización sea directa:

| Tabla local | Contenido |
|---|---|
| `products` | Productos con existencia, precio, costo, icono y código |
| `customers` | Clientes |
| `sales` y `sale_items` | Ventas y sus renglones (incluye la forma de pago y la clave del teléfono, `device`, versión 4) |
| `credit_entries` | Cargos y abonos de fiado |
| `cash_sessions` y `cash_movements` | Cortes, gastos y entradas |
| `meta` | Nombre del negocio, siguiente folio, plan, clave del teléfono (`device_code`) y rol de la cuenta (`member_role`) |
| `lots` y `lot_sales` | Pacas y lotes, y lo cobrado de cada una (versión 3) |
| `layaways` y `layaway_payments` | Apartados, anticipos y abonos (versión 3) |
| `batches` y `batch_orders` | Tandas y sus pedidos (versión 3) |
| `restaurant_tables`, `orders` y `order_items` | Mesas (con zona desde la versión 6 y lugar, forma y sillas en el plano desde la 17), comandas y platillos con su estado en cocina (versión 5). `sales.order_id` dice qué comanda se cobró |
| `outbox` | Fila de pendientes por subir (versión 2) |

- Las fechas se guardan como texto ISO, que conserva los milisegundos.
- Cada operación de la app se escribe en orden, en una sola fila de escrituras.
- Una venta se guarda completa en una transacción: la venta, sus renglones, las existencias, el cargo de fiado y el folio.
- Si se cambian las tablas, hay que subir `schemaVersion` y escribir la migración. Después se regenera el código con `dart run build_runner build`, desde `gavilan_app/`.

## Sincronización con Supabase

No hay servicios externos: la app habla directo con Supabase (`gavilan_app/lib/state/sync.dart`).

- **Fila de pendientes (`outbox`):** con sesión iniciada, cada cambio local se anota en la misma transacción, ya con la forma de las filas de Supabase. Sale de la fila solo cuando el servidor lo confirmó. Si un cambio se rechaza, la subida se detiene ahí: lo que sigue puede depender de él.
- **Subida:** upsert por `id`, con `business_id`. Repetir una subida no duplica nada.
- **Bajada:** por tabla, filas con `synced_at` mayor al último visto, menos 5 minutos de repaso. Solo se baja cuando ya no queda nada pendiente por subir.
- **Cuándo corre:** al abrir, cada minuto, unos segundos después de cada cambio y al volver la red. Lo del restaurante sale a los 0.3 segundos.
- **Realtime:** cada teléfono enlazado escucha `orders` y `order_items` de su negocio. Cuando otro teléfono los cambia, baja solo las tablas del restaurante. Así la cocina recibe la comanda en un segundo o dos.
- **Existencias:** el teléfono sube movimientos (`inventory_movements`) y el servidor suma con su trigger. Al dar de alta un producto se sube su existencia inicial; después, solo movimientos.
- **Enlace del teléfono con la cuenta:**
  - La cuenta no tiene negocio y el teléfono sí: se crea con el mismo id y se sube todo.
  - El teléfono está vacío o tiene la tiendita de ejemplo: se baja el negocio de la cuenta.
  - Hay dos negocios distintos: se pregunta antes de reemplazar.
- **La tiendita de ejemplo nunca se sube.**

### Cómo se traducen los datos

| En la app | En Supabase |
|---|---|
| Centavos (enteros) | Pesos (`numeric(12,2)`) |
| efectivo, tarjeta, transferencia | `cash`, `card`, `transfer` |
| cargo, abono | `charge`, `payment` |
| entrada, gasto | `in`, `out` |
| venta pagada o fiada | `status` `paid` o `credit` |
| renglón (venta + posición) | `sale_items.id` estable, generado de la venta y la posición |
| folio (número) | `folio` (texto) |
| clave del teléfono | `device_id`: el folio que se ve es "clave-número" (K7-0043). Ventas viejas sin clave se ven como "A-" |

Pendiente: la app guarda la forma de pago en `sales.pay_method`; `sale_payments` (pagos mixtos) todavía no se usa.

## Regla para tablas que baja la app
Toda tabla en `pullTables` (`gavilan_app/lib/data/repository.dart`) necesita `synced_at timestamptz not null default now()`, el trigger `trg_synced_at` (`set_synced_at()`) y un índice `(business_id, synced_at)`. Para revisarlo:

```sql
select table_name from information_schema.tables t
where table_schema = 'public' and table_type = 'BASE TABLE'
  and not exists (select 1 from information_schema.columns c
                  where c.table_schema = 'public' and c.table_name = t.table_name and c.column_name = 'synced_at');
```
