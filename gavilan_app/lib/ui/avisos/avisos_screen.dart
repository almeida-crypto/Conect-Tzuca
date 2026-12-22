import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/avisos.dart';
import '../../state/store.dart';
import '../../state/sync.dart';
import '../../domain/business.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';

/// "9:00 a. m."
String horaLabel(int hora) => '${hora % 12 == 0 ? 12 : hora % 12}:00 ${hora < 12 ? 'a. m.' : 'p. m.'}';

/// Al terminar el recorrido se pregunta una sola vez si quiere avisos, diciendo para qué son.
Future<void> ofrecerAvisos(BuildContext context, WidgetRef ref) async {
  final avisos = ref.read(avisosProvider.notifier);
  if (ref.read(notificadorProvider) == null || avisos.yaContesto) return;
  final soloRestaurante = ref.read(permissionsProvider).restaurantOnly;
  final si = await showGSheet<bool>(
    context,
    (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetHeader('¿Quieres que te avisemos?'),
        const SizedBox(height: 6),
        if (soloRestaurante)
          const _Punto(Icons.room_service_outlined, 'Cuando haya un pedido para ti, aunque estés en otra app')
        else ...[
          const _Punto(Icons.wb_sunny_outlined, 'En la mañana, lo que se está acabando y a quién cobrarle'),
          const _Punto(Icons.nightlight_outlined, 'En la noche, si se te olvidó hacer el corte'),
        ],
        const SizedBox(height: 4),
        Text('Sin anuncios. Lo cambias cuando quieras en Avisos.', style: GText.muted(size: 13)),
        const SizedBox(height: 16),
        GButton(
          label: 'Sí, avísame',
          icon: Icons.notifications_active_outlined,
          expand: true,
          big: true,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('Ahora no', style: GText.sans(size: 14, weight: FontWeight.w700, color: GColors.tintaSuave)),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  if (si == true) {
    await avisos.encender();
  } else if (si == false) {
    avisos.apagar();
  }
}

class _Punto extends StatelessWidget {
  const _Punto(this.icono, this.texto);

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Icon(icono, size: 22, color: GColors.marca),
        const SizedBox(width: 12),
        Expanded(child: Text(texto, style: GText.sans(size: 14.5).copyWith(height: 1.35))),
      ],
    ),
  );
}

/// Qué avisos llegan a este celular y a qué hora.
class AvisosScreen extends ConsumerStatefulWidget {
  const AvisosScreen({super.key});

  @override
  ConsumerState<AvisosScreen> createState() => _AvisosScreenState();
}

class _AvisosScreenState extends ConsumerState<AvisosScreen> {
  /// Android no deja avisar (se dijo que no, o se apagó en los ajustes del celular).
  bool _bloqueado = false;
  late final AppLifecycleListener _vida;

  @override
  void initState() {
    super.initState();
    _vida = AppLifecycleListener(onResume: _revisar);
    _revisar();
  }

  @override
  void dispose() {
    _vida.dispose();
    super.dispose();
  }

  Future<void> _revisar() async {
    final n = ref.read(notificadorProvider);
    if (n == null || !ref.read(avisosProvider).encendidos) return;
    final ok = await n.permitido();
    if (mounted) setState(() => _bloqueado = !ok);
  }

  Future<void> _prender(bool si) async {
    final avisos = ref.read(avisosProvider.notifier);
    if (!si) {
      avisos.apagar();
      return setState(() => _bloqueado = false);
    }
    final ok = await avisos.encender();
    if (mounted) setState(() => _bloqueado = !ok);
  }

  Future<void> _hora(int actual, void Function(int) guardar) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: actual, minute: 0),
      helpText: '¿A qué hora? (se avisa a la hora en punto)',
    );
    if (t != null) guardar(t.hour);
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(avisosProvider);
    final cambiar = ref.read(avisosProvider.notifier).cambiar;
    final puede = ref.watch(permissionsProvider);
    final restaurante = ref.watch(storeProvider.select((s) => s.uses(Module.restaurante)));
    final hay = ref.watch(notificadorProvider) != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Avisos')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (!hay)
              GCard(
                child: Text(
                  'Los avisos llegan en la app del celular. Aquí, en el navegador, no.',
                  style: GText.sans(size: 14.5).copyWith(height: 1.4),
                ),
              )
            else ...[
              GCard(
                padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: GColors.marca,
                  value: a.encendidos,
                  onChanged: _prender,
                  title: Text('Avisarme en este celular', style: GText.sans(size: 16, weight: FontWeight.w800)),
                  subtitle: Text('Sin anuncios: solo cosas de tu negocio', style: GText.muted(size: 13)),
                ),
              ),
              if (_bloqueado) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  decoration: BoxDecoration(
                    color: GColors.izamalSuave,
                    borderRadius: BorderRadius.circular(GShape.radius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tu celular no deja que Gavilán te avise. Actívalo en sus ajustes y vuelve.',
                        style: GText.sans(size: 14).copyWith(height: 1.35),
                      ),
                      const SizedBox(height: 10),
                      GButton(
                        label: 'Abrir ajustes',
                        icon: Icons.settings_outlined,
                        kind: GButtonKind.dark,
                        onPressed: () => ref.read(notificadorProvider)?.abrirAjustes(),
                      ),
                    ],
                  ),
                ),
              ],
              if (a.encendidos) ...[
                const SizedBox(height: 14),
                GCard(
                  padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
                  child: Column(
                    children: [
                      if (puede.editCatalog)
                        _Aviso(
                          titulo: 'Resumen de la mañana',
                          texto: 'Lo que se está acabando, apartados por avisar y quién lleva mucho sin abonar. '
                              'Si no hay nada, no llega.',
                          valor: a.resumen,
                          alCambiar: (v) => cambiar(a.copyWith(resumen: v)),
                          hora: a.horaResumen,
                          alTocarHora: () =>
                              _hora(a.horaResumen, (h) => cambiar(ref.read(avisosProvider).copyWith(horaResumen: h))),
                        ),
                      if (puede.charge) ...[
                        if (puede.editCatalog) const Divider(height: 1, color: GColors.linea),
                        _Aviso(
                          titulo: 'Recordarme el corte',
                          texto: 'Si llega la hora y la caja sigue abierta.',
                          valor: a.corte,
                          alCambiar: (v) => cambiar(a.copyWith(corte: v)),
                          hora: a.horaCorte,
                          alTocarHora: () =>
                              _hora(a.horaCorte, (h) => cambiar(ref.read(avisosProvider).copyWith(horaCorte: h))),
                        ),
                      ],
                      if (restaurante) ...[
                        if (puede.charge) const Divider(height: 1, color: GColors.linea),
                        _Aviso(
                          titulo: 'Comandas y platillos listos',
                          texto:
                              'Mientras usas otra app. Si cierras Gavilán por completo, no llega: '
                              'en la cocina déjalo abierto.',
                          valor: a.restaurante,
                          alCambiar: (v) => cambiar(a.copyWith(restaurante: v)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.titulo,
    required this.texto,
    required this.valor,
    required this.alCambiar,
    this.hora,
    this.alTocarHora,
  });

  final String titulo;
  final String texto;
  final bool valor;
  final ValueChanged<bool> alCambiar;
  final int? hora;
  final VoidCallback? alTocarHora;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: GColors.marca,
          value: valor,
          onChanged: alCambiar,
          title: Text(titulo, style: GText.sans(size: 15, weight: FontWeight.w700)),
          subtitle: Text(texto, style: GText.muted(size: 13).copyWith(height: 1.35)),
        ),
        if (valor && hora != null)
          SoftButton(label: 'A las ${horaLabel(hora!)}', icon: Icons.schedule_rounded, onTap: alTocarHora!),
      ],
    ),
  );
}
