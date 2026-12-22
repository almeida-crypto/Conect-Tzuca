import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notificaciones.dart';
import '../../domain/team.dart';
import '../../state/avisos.dart';
import '../../state/avisos_del_dia.dart';
import '../../state/store.dart';
import '../../state/sync.dart';

/// Números de los avisos: el mismo número reemplaza al anterior en vez de juntarse.
abstract final class IdAviso {
  static const resumen = 1;
  static const corte = 2;
  static const comanda = 3;
  static const listo = 4;
}

/// Mantiene al día los avisos del celular: programa el resumen de la mañana y el recordatorio del corte con lo
/// que hay en el negocio, y avisa de comandas y platillos si la app está abierta pero en segundo plano.
class AvisosDelCelular extends ConsumerStatefulWidget {
  const AvisosDelCelular({super.key, required this.child, DateTime Function()? clock}) : clock = clock ?? DateTime.now;

  final Widget child;
  final DateTime Function() clock;

  @override
  ConsumerState<AvisosDelCelular> createState() => _AvisosDelCelularState();
}

class _AvisosDelCelularState extends ConsumerState<AvisosDelCelular> {
  late final AppLifecycleListener _vida;
  Timer? _espera;
  bool _enPantalla = true;

  @override
  void initState() {
    super.initState();
    _vida = AppLifecycleListener(
      onStateChange: (s) {
        _enPantalla = s == AppLifecycleState.resumed || s == AppLifecycleState.inactive;
        // Al salir de la app se deja todo programado con lo último.
        if (s == AppLifecycleState.paused) _programar();
        if (s == AppLifecycleState.resumed) {
          final n = ref.read(notificadorProvider);
          n?.cancelar(IdAviso.comanda);
          n?.cancelar(IdAviso.listo);
        }
      },
    );
    if (ref.read(notificadorProvider) != null) _pronto();
  }

  @override
  void dispose() {
    _vida.dispose();
    _espera?.cancel();
    super.dispose();
  }

  /// Junta los cambios seguidos (una venta mueve varias cosas) y programa una sola vez.
  void _pronto() {
    if (ref.read(notificadorProvider) == null) return;
    _espera?.cancel();
    _espera = Timer(const Duration(seconds: 3), _programar);
  }

  Future<void> _programar() async {
    _espera?.cancel();
    final n = ref.read(notificadorProvider);
    if (n == null || !mounted) return;
    final a = ref.read(avisosProvider);
    final s = ref.read(storeProvider);
    final puede = ref.read(permissionsProvider);
    final negocio = a.encendidos && s.hasBusiness && !s.isDemo;
    final ahora = widget.clock();

    final manana = proximaHora(ahora, a.horaResumen);
    final pendientes = negocio && a.resumen && puede.editCatalog ? pendientesDelDia(s, manana) : const <String>[];
    final corte = negocio && a.corte && puede.charge && s.openSession != null;

    if (pendientes.isEmpty) {
      await n.cancelar(IdAviso.resumen);
    } else {
      await n.programar(
        IdAviso.resumen,
        CanalAviso.negocio,
        'Buenos días, ${s.businessName}',
        'Para hoy: ${pendientes.join(' · ')}.',
        manana,
      );
    }
    if (!corte) {
      await n.cancelar(IdAviso.corte);
    } else {
      await n.programar(
        IdAviso.corte,
        CanalAviso.negocio,
        'Tu caja sigue abierta',
        '¿Ya terminaste por hoy? Cuenta el dinero y haz tu corte en Gavilán.',
        proximaHora(ahora, a.horaCorte),
      );
    }
  }

  void _platillos(int id, Set<String>? antes, Set<String> ahora, String titulo, String Function(int) texto) {
    if (antes == null || _enPantalla) return;
    final a = ref.read(avisosProvider);
    final nuevos = ahora.difference(antes).length;
    if (nuevos == 0 || !a.encendidos || !a.restaurante) return;
    ref.read(notificadorProvider)?.mostrar(id, CanalAviso.restaurante, titulo, texto(nuevos));
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(notificadorProvider) != null) {
      ref.listen(storeProvider, (_, _) => _pronto());
      ref.listen(avisosProvider, (_, _) => _pronto());
      ref.listen(permissionsProvider, (_, _) => _pronto());
      final cocina = ref.watch(syncProvider.select((s) => s.role)) == MemberRole.kitchen;
      // Los conjuntos se comparan por lo que traen, no por si son el mismo objeto.
      ref.listen(storeProvider.select((s) => _Ids(platillosPendientes(s))), (antes, ahora) {
        if (!cocina) return;
        _platillos(IdAviso.comanda, antes?.ids, ahora.ids, 'Comanda nueva', (n) {
          return n == 1 ? 'Hay 1 platillo por preparar.' : 'Hay $n platillos por preparar.';
        });
      });
      ref.listen(storeProvider.select((s) => _Ids(platillosListos(s))), (antes, ahora) {
        if (cocina) return;
        _platillos(IdAviso.listo, antes?.ids, ahora.ids, '¡Ya está listo!', (n) {
          return n == 1 ? '1 platillo espera en la cocina.' : '$n platillos esperan en la cocina.';
        });
      });
    }
    return widget.child;
  }
}

class _Ids {
  const _Ids(this.ids);
  final Set<String> ids;

  @override
  bool operator ==(Object other) =>
      other is _Ids && other.ids.length == ids.length && other.ids.containsAll(ids);

  @override
  int get hashCode => Object.hashAllUnordered(ids);
}
