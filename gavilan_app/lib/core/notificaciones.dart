import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Tipos de aviso. En los ajustes de Android cada uno sale con su nombre y se puede apagar por separado.
enum CanalAviso {
  negocio('negocio', 'Resumen y corte', 'El resumen de la mañana y el recordatorio de hacer el corte'),
  restaurante('restaurante', 'Comandas y platillos', 'Cuando cae una comanda o un platillo está listo');

  const CanalAviso(this.id, this.nombre, this.descripcion);
  final String id;
  final String nombre;
  final String descripcion;
}

/// Avisos en la barra del celular. Hay una versión real (Android) y una simulada para las pruebas.
abstract class Notificador {
  /// Pregunta si se puede avisar (Android 13 o más). true si se puede.
  Future<bool> pedirPermiso();
  Future<bool> permitido();

  /// Los ajustes de avisos de Gavilán en Android, para cuando se dijo que no.
  Future<void> abrirAjustes();

  Future<void> mostrar(int id, CanalAviso canal, String titulo, String texto);
  Future<void> programar(int id, CanalAviso canal, String titulo, String texto, DateTime cuando);
  Future<void> cancelar(int id);
}

/// Los avisos salen del mismo celular: funcionan sin internet y los programados, con la app cerrada.
class NotificadorAndroid implements Notificador {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _listo;

  /// null donde no hay avisos (navegador, computadora).
  static Notificador? siHay() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? NotificadorAndroid() : null;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> _preparar() => _listo ??= _plugin.initialize(
    settings: const InitializationSettings(android: AndroidInitializationSettings('ic_aviso')),
  );

  /// Un aviso que falla nunca debe tumbar la app ni estorbar una venta.
  Future<T> _seguro<T>(T siFalla, Future<T> Function() hacer) async {
    try {
      await _preparar();
      return await hacer();
    } on PlatformException catch (e) {
      debugPrint('Aviso: $e');
      return siFalla;
    }
  }

  @override
  Future<bool> pedirPermiso() =>
      _seguro(false, () async => await _android?.requestNotificationsPermission() ?? false);

  @override
  Future<bool> permitido() => _seguro(false, () async => await _android?.areNotificationsEnabled() ?? false);

  @override
  Future<void> abrirAjustes() => _seguro(null, () async => await _plugin.openAppNotificationSettings());

  NotificationDetails _detalles(CanalAviso canal, String texto) => NotificationDetails(
    android: AndroidNotificationDetails(
      canal.id,
      canal.nombre,
      channelDescription: canal.descripcion,
      color: const Color(0xFFE2582B),
      importance: canal == CanalAviso.restaurante ? Importance.high : Importance.defaultImportance,
      priority: canal == CanalAviso.restaurante ? Priority.high : Priority.defaultPriority,
      styleInformation: BigTextStyleInformation(texto),
    ),
  );

  @override
  Future<void> mostrar(int id, CanalAviso canal, String titulo, String texto) => _seguro(
    null,
    () => _plugin.show(id: id, title: titulo, body: texto, notificationDetails: _detalles(canal, texto)),
  );

  @override
  Future<void> programar(int id, CanalAviso canal, String titulo, String texto, DateTime cuando) => _seguro(
    null,
    () => _plugin.zonedSchedule(
      id: id,
      title: titulo,
      body: texto,
      // Es un momento exacto (no se repite), así que en hora universal da lo mismo.
      scheduledDate: tz.TZDateTime.from(cuando, tz.UTC),
      notificationDetails: _detalles(canal, texto),
      // Puede llegar unos minutos después: así no hace falta el permiso de alarmas exactas.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    ),
  );

  @override
  Future<void> cancelar(int id) => _seguro(null, () => _plugin.cancel(id: id));
}
