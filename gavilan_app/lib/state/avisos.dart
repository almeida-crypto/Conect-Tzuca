import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/notificaciones.dart';
import 'memoria.dart';

/// Avisos del celular. null en el navegador y en las pruebas.
final notificadorProvider = Provider<Notificador?>((ref) => null);

/// Qué avisos se quieren en este celular.
class AjustesAvisos {
  const AjustesAvisos({
    this.encendidos = false,
    this.resumen = true,
    this.horaResumen = 9,
    this.corte = true,
    this.horaCorte = 21,
    this.restaurante = true,
  });

  final bool encendidos;
  final bool resumen;
  final int horaResumen;
  final bool corte;
  final int horaCorte;
  final bool restaurante;

  AjustesAvisos copyWith({
    bool? encendidos,
    bool? resumen,
    int? horaResumen,
    bool? corte,
    int? horaCorte,
    bool? restaurante,
  }) => AjustesAvisos(
    encendidos: encendidos ?? this.encendidos,
    resumen: resumen ?? this.resumen,
    horaResumen: horaResumen ?? this.horaResumen,
    corte: corte ?? this.corte,
    horaCorte: horaCorte ?? this.horaCorte,
    restaurante: restaurante ?? this.restaurante,
  );
}

class AvisosController extends Notifier<AjustesAvisos> {
  @override
  AjustesAvisos build() {
    final m = ref.watch(memoriaProvider);
    const base = AjustesAvisos();
    if (m == null) return base;
    return AjustesAvisos(
      encendidos: m.encendido('avisos') ?? base.encendidos,
      resumen: m.encendido('avisos.resumen') ?? base.resumen,
      horaResumen: m.numero('avisos.hora_resumen') ?? base.horaResumen,
      corte: m.encendido('avisos.corte') ?? base.corte,
      horaCorte: m.numero('avisos.hora_corte') ?? base.horaCorte,
      restaurante: m.encendido('avisos.restaurante') ?? base.restaurante,
    );
  }

  /// Ya se le preguntó si quiere avisos en este celular.
  bool get yaContesto => ref.read(memoriaProvider)?.encendido('avisos') != null;

  void cambiar(AjustesAvisos a) {
    state = a;
    final m = ref.read(memoriaProvider);
    if (m == null) return;
    m.encender('avisos', a.encendidos);
    m.encender('avisos.resumen', a.resumen);
    m.guardarNumero('avisos.hora_resumen', a.horaResumen);
    m.encender('avisos.corte', a.corte);
    m.guardarNumero('avisos.hora_corte', a.horaCorte);
    m.encender('avisos.restaurante', a.restaurante);
  }

  /// Los prende y le pide permiso a Android. false si la persona dijo que no.
  Future<bool> encender() async {
    final ok = await ref.read(notificadorProvider)?.pedirPermiso() ?? false;
    if (ref.mounted) cambiar(state.copyWith(encendidos: ok));
    return ok;
  }

  void apagar() => cambiar(state.copyWith(encendidos: false));
}

final avisosProvider = NotifierProvider<AvisosController, AjustesAvisos>(AvisosController.new);
