import 'package:flutter/material.dart';

import '../../domain/team.dart';

/// Lugares de la app que el recorrido señala. Cada uno se pone en su botón o pestaña.
abstract final class Blancos {
  static final cobrar = GlobalKey(debugLabel: 'pestaña Cobrar');
  static final mesas = GlobalKey(debugLabel: 'pestaña Mesas');
  static final fiados = GlobalKey(debugLabel: 'pestaña Fiados');
  static final inventario = GlobalKey(debugLabel: 'pestaña Inventario');
  static final caja = GlobalKey(debugLabel: 'pestaña Caja');
  static final mas = GlobalKey(debugLabel: 'pestaña Más');

  static final cuenta = GlobalKey(debugLabel: 'cuenta');
  static final ventaRapida = GlobalKey(debugLabel: 'venta rápida');
  static final agregar = GlobalKey(debugLabel: 'agregar producto');
  static final verMesas = GlobalKey(debugLabel: 'botón Mesas');
  static final verCocina = GlobalKey(debugLabel: 'botón Cocina');

  /// La llave de cada pestaña, por su nombre.
  static GlobalKey? pestana(String nombre) => switch (nombre) {
    'Cobrar' => cobrar,
    'Mesas' => mesas,
    'Fiados' => fiados,
    'Inventario' => inventario,
    'Caja' => caja,
    'Más' => mas,
    _ => null,
  };
}

/// Un paso del recorrido: qué se señala y para qué sirve, en palabras de todos los días.
class Paso {
  const Paso({required this.icono, required this.titulo, required this.texto, this.blanco, this.pestana, this.boton});

  final IconData icono;
  final String titulo;
  final String texto;

  /// Lo que se ilumina. null = el globo va al centro.
  final GlobalKey? blanco;

  /// La pestaña que se abre para que se vea de lo que se habla.
  final String? pestana;

  /// Texto del botón, si no es "Siguiente".
  final String? boton;
}

/// Quién hace el recorrido: cada puesto ve solo lo suyo.
enum TipoRecorrido {
  tienda,
  restaurante,
  mesero,
  cocina;

  /// Con qué nombre se recuerda que ya se vio.
  String get clave => 'recorrido-$name';

  static TipoRecorrido de({required MemberRole? role, required bool restaurante}) => switch (role) {
    MemberRole.waiter => mesero,
    MemberRole.kitchen => cocina,
    _ => restaurante ? TipoRecorrido.restaurante : tienda,
  };
}

List<Paso> pasosDe(TipoRecorrido tipo, {required bool puedeAgregar}) {
  final caja = Paso(
    icono: Icons.account_balance_wallet_rounded,
    titulo: 'Caja: ¿cuadró el día?',
    texto:
        'En la mañana anotas con cuánto cambio empiezas. Al cerrar, te dice cuánto dinero debe haber '
        'y si falta o sobra.',
    blanco: Blancos.caja,
    pestana: 'Caja',
  );
  Paso mas(String lista) => Paso(
    icono: Icons.grid_view_rounded,
    titulo: 'Más: todo lo demás',
    texto:
        '$lista ¿No sabes para qué es algo? Hasta arriba está "¿Para qué sirve cada cosa?", '
        'y ahí puedes repetir este recorrido.',
    blanco: Blancos.mas,
    pestana: 'Más',
    boton: '¡Listo, a usarla!',
  );

  return switch (tipo) {
    TipoRecorrido.tienda => [
      const Paso(
        icono: Icons.waving_hand_rounded,
        titulo: '¡Te damos la bienvenida!',
        texto: 'En un minuto te enseñamos para qué sirve cada parte de Gavilán. Si ya le sabes, tócale a Omitir.',
        pestana: 'Cobrar',
        boton: 'Enséñame',
      ),
      Paso(
        icono: Icons.point_of_sale_rounded,
        titulo: 'Cobrar: aquí vendes',
        texto: 'Toca lo que se lleva tu cliente y la cuenta se suma sola.',
        blanco: Blancos.cobrar,
        pestana: 'Cobrar',
      ),
      Paso(
        icono: Icons.payments_rounded,
        titulo: 'La cuenta y el cambio',
        texto:
            'Aquí sale el total. Toca Cobrar, pon con cuánto te pagan y te dice el cambio. '
            'También puedes dejarlo fiado.',
        blanco: Blancos.cuenta,
        pestana: 'Cobrar',
      ),
      Paso(
        icono: Icons.dialpad_rounded,
        titulo: 'Venta rápida',
        texto: '¿Vendes algo que no está en tu lista? Escribe nada más cuánto cuesta y cóbralo.',
        blanco: Blancos.ventaRapida,
        pestana: 'Cobrar',
      ),
      Paso(
        icono: Icons.menu_book_rounded,
        titulo: 'Fiados: tu libreta',
        texto: 'Quién te debe, cuánto y desde cuándo. Aquí mismo anotas los abonos.',
        blanco: Blancos.fiados,
        pestana: 'Fiados',
      ),
      Paso(
        icono: Icons.inventory_2_rounded,
        titulo: 'Inventario: tus productos',
        texto: puedeAgregar
            ? 'Con Agregar das de alta lo que vendes y su precio. Cada venta lo descuenta y te avisa lo que se acaba.'
            : 'Aquí revisas precios y cuántas piezas quedan de cada producto.',
        blanco: puedeAgregar ? Blancos.agregar : Blancos.inventario,
        pestana: 'Inventario',
      ),
      caja,
      mas('Apartados, reportes, tu equipo y tu respaldo.'),
    ],
    TipoRecorrido.restaurante => [
      const Paso(
        icono: Icons.waving_hand_rounded,
        titulo: '¡Te damos la bienvenida!',
        texto:
            'En un minuto te enseñamos cómo se mueve un pedido, de la mesa a la cocina y a la caja. '
            'Si ya le sabes, tócale a Omitir.',
        pestana: 'Mesas',
        boton: 'Enséñame',
      ),
      Paso(
        icono: Icons.table_restaurant_rounded,
        titulo: 'Mesas: aquí tomas el pedido',
        texto: 'Toca una mesa, anota lo que piden y mándalo. La cocina lo ve al instante.',
        blanco: Blancos.mesas,
        pestana: 'Mesas',
      ),
      Paso(
        icono: Icons.soup_kitchen_rounded,
        titulo: 'Cocina: aquí caen las comandas',
        texto: 'Quien cocina marca cuando empieza y cuando ya está. Al mesero le suena que ya puede servir.',
        blanco: Blancos.verCocina,
        pestana: 'Mesas',
      ),
      Paso(
        icono: Icons.point_of_sale_rounded,
        titulo: 'Cobrar',
        texto: 'Aquí cobras la cuenta de cada mesa y lo que piden para llevar. Te dice cuánto dar de cambio.',
        blanco: Blancos.cobrar,
        pestana: 'Cobrar',
      ),
      Paso(
        icono: Icons.restaurant_menu_rounded,
        titulo: 'Inventario: tu menú',
        texto: puedeAgregar
            ? 'Con Agregar das de alta tus platillos y bebidas con su precio. De aquí sale el menú que ven los meseros.'
            : 'Aquí revisas los platillos, las bebidas y sus precios.',
        blanco: puedeAgregar ? Blancos.agregar : Blancos.inventario,
        pestana: 'Inventario',
      ),
      caja,
      mas('Fiados, reportes, tu equipo y tu respaldo.'),
    ],
    TipoRecorrido.mesero => [
      const Paso(
        icono: Icons.waving_hand_rounded,
        titulo: '¡Hola! Así tomas pedidos',
        texto: 'Son dos cosas nada más. Si ya le sabes, tócale a Omitir.',
        boton: 'Enséñame',
      ),
      Paso(
        icono: Icons.table_restaurant_rounded,
        titulo: 'Mesas',
        texto: 'Toca tu mesa, anota lo que piden y mándalo a la cocina. Ya no tienes que llevar el papelito.',
        blanco: Blancos.verMesas,
      ),
      Paso(
        icono: Icons.soup_kitchen_rounded,
        titulo: 'Cocina',
        texto: 'Aquí ves cómo van los pedidos. Cuando un platillo está listo, tu celular suena.',
        blanco: Blancos.verCocina,
        boton: '¡Listo, a atender!',
      ),
    ],
    TipoRecorrido.cocina => const [
      Paso(
        icono: Icons.soup_kitchen_rounded,
        titulo: 'Aquí caen las comandas',
        texto: 'Cada pedido llega solo, con su mesa y sus notas. Suena hasta que tocas la pantalla.',
        boton: 'Siguiente',
      ),
      Paso(
        icono: Icons.local_fire_department_rounded,
        titulo: 'Avisa cómo vas',
        texto: 'Toca Empezar cuando lo pongas al fuego y márcalo listo al terminar. Al mesero le suena para que lo sirva.',
        boton: '¡Listo, a cocinar!',
      ),
    ],
  };
}
