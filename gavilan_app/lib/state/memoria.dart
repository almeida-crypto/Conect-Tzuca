import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/memoria.dart';

/// Lo que recuerda este aparato. null en las pruebas: ahí no salen el recorrido ni las explicaciones solas.
final memoriaProvider = Provider<Memoria?>((ref) => null);

/// Alguien pidió ver el recorrido otra vez (desde Más). Sube un número cada vez que se pide.
class PedirRecorrido extends Notifier<int> {
  @override
  int build() => 0;

  void pedir() => state++;
}

final pedirRecorridoProvider = NotifierProvider<PedirRecorrido, int>(PedirRecorrido.new);
