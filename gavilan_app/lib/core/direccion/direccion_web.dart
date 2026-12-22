import 'package:web/web.dart' as web;

/// Quita de la barra del navegador el código con el que regresó Google: sirve una sola vez.
void limpiarDireccion() => web.window.history.replaceState(null, '', web.window.location.pathname);
