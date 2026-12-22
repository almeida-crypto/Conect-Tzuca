import 'package:shared_preferences/shared_preferences.dart';

/// Lo que este aparato recuerda y no es del negocio: qué explicaciones ya se vieron y qué avisos se quieren.
/// No se sube a la nube: cada celular tiene lo suyo.
class Memoria {
  Memoria(this._prefs);

  final SharedPreferences _prefs;

  static Future<Memoria> open() async => Memoria(await SharedPreferences.getInstance());

  static const _kVistos = 'gavilan.vistos';

  bool visto(String clave) => (_prefs.getStringList(_kVistos) ?? const []).contains(clave);

  Future<void> marcarVisto(String clave) async {
    if (visto(clave)) return;
    await _prefs.setStringList(_kVistos, [...?_prefs.getStringList(_kVistos), clave]);
  }

  bool? encendido(String clave) => _prefs.getBool('gavilan.$clave');
  Future<void> encender(String clave, bool valor) => _prefs.setBool('gavilan.$clave', valor);

  int? numero(String clave) => _prefs.getInt('gavilan.$clave');
  Future<void> guardarNumero(String clave, int valor) => _prefs.setInt('gavilan.$clave', valor);
}
