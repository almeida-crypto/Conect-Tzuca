import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Avisos del restaurante: sonido, vibración y pantalla encendida.
///
/// Los sonidos van dentro de la app (assets/sonidos/), así que suenan sin internet, en el celular y en la
/// computadora. Si hay música puesta, solo le bajan el volumen un momento (no la cortan).
abstract final class Avisos {
  static AudioPlayer? _comanda;
  static AudioPlayer? _listo;
  static bool _pantalla = false;

  /// En las pruebas no hay bocina ni pantalla: solo se vibra (que sí se puede revisar).
  @visibleForTesting
  static bool sinBocina = false;

  static AudioPlayer _player() {
    final p = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    if (!kIsWeb) {
      p.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.duckOthers).build()).ignore();
    }
    return p;
  }

  /// Comanda nueva en cocina: campanita de dos golpes y vibración fuerte.
  static Future<void> comandaNueva() async {
    HapticFeedback.heavyImpact();
    await _play(() => _comanda ??= _player(), 'sonidos/comanda.wav');
  }

  /// Un platillo quedó listo: dos notas que suben, para el mesero.
  static Future<void> platilloListo() async {
    HapticFeedback.mediumImpact();
    await _play(() => _listo ??= _player(), 'sonidos/listo.wav');
  }

  static Future<void> _play(AudioPlayer Function() player, String asset) async {
    if (sinBocina) return;
    final p = player();
    try {
      await p.stop();
      await p.play(AssetSource(asset));
    } catch (_) {
      // Sin sonido (por ejemplo, el navegador no deja sonar hasta que se toque la página): queda la vibración y lo visual.
    }
  }

  /// Mantiene la pantalla prendida (en la cocina, para que las comandas siempre se vean).
  static void pantallaEncendida(bool on) {
    if (on == _pantalla) return;
    _pantalla = on;
    if (sinBocina) return;
    WakelockPlus.toggle(enable: on).catchError((Object _) {});
  }
}
