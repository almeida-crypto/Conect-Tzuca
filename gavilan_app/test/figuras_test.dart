import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/figuras.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/theme/theme.dart';
import 'package:gavilan/ui/inventario/product_form.dart';
import 'package:google_fonts/google_fonts.dart';

/// Figuras de los productos: sin repetidas, con nombre, y la app escoge la que toca por el nombre.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('todas tienen dibujo, ninguno repetido, y nombres distintos', () {
    final dibujos = <String>{};
    for (final id in figuras.keys) {
      final f = File('assets/figuras/$id.png');
      expect(f.existsSync(), isTrue, reason: id);
      expect(dibujos.add(f.readAsBytesSync().join(',')), isTrue, reason: 'repetida: $id');
    }
    expect(figuras.values.map((f) => f.nombre).toSet(), hasLength(figuras.length));
    expect(Directory('assets/figuras').listSync(), hasLength(figuras.length));
  });

  test('las que ya estaban guardadas en los negocios siguen existiendo', () {
    const deAntes = [
      'refresco', 'agua', 'botana', 'dulce', 'pan', 'tortilla', 'huevo', 'carne', 'fruta', 'cafe', 'helado', 'taco', //
      'limpieza', 'farmacia', 'ropa', 'herramienta', 'papeleria', 'otro',
    ];
    expect(figuras.keys, containsAll(deAntes));
  });

  test('por el nombre del producto', () {
    const casos = {
      'Coca 600 ml': 'refresco',
      'Jugo de naranja': 'jugo',
      'Agua de jamaica': 'jugo',
      'Agua 1.5 L': 'agua',
      'Bolsa de hielo': 'agua',
      'Bolsa de basura': 'limpieza',
      'Bolsa de mano': 'accesorio',
      'Pasta de dientes': 'higiene',
      'Sopa de pasta': 'grano',
      'Papas chicas': 'botana',
      'Papa por kilo': 'verdura',
      'Papel higiénico (rollo)': 'papel',
      'Papel china': 'papeleria',
      'Jabón de barra': 'limpieza',
      'Orden de panuchos': 'taco',
      'Salsa roja': 'aceite',
      'Sal 1 kg': 'grano',
      'Pantalón de mezclilla': 'ropa',
      'Tenis blancos #26': 'zapato',
      'Piñata': 'regalo',
      'Zzz': null,
      '': null,
    };
    for (final MapEntry(key: nombre, value: id) in casos.entries) {
      expect(figuraPara(nombre), id, reason: nombre);
    }
  });

  testWidgets('al escribir el nombre se pone sola; si la persona elige otra, ya no se cambia', (tester) async {
    tester.view.physicalSize = const Size(360, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = ProviderContainer(
      overrides: [
        initialDataProvider.overrideWithValue(LoadedData(store: seedStore(DateTime.now()), plan: Plan.negocio)),
      ],
    );
    addTearDown(app.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app,
        child: MaterialApp(
          theme: buildGavilanTheme().copyWith(splashFactory: InkRipple.splashFactory),
          home: Scaffold(
            body: Builder(
              builder: (c) => TextButton(onPressed: () => showProductForm(c), child: const Text('abrir')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Sin figura todavía'), findsOneWidget);

    final nombre = find.widgetWithText(TextField, 'Nombre');
    await tester.enterText(nombre, 'Atún en agua');
    await tester.pumpAndSettle();
    expect(find.text('Latas y conservas'), findsOneWidget);
    expect(find.text('La pusimos por el nombre'), findsOneWidget);

    await tester.tap(find.text('Cambiar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, '¿Qué vendes? Ej. jabón'), 'camar');
    await tester.pumpAndSettle();
    expect(find.text('Pizza'), findsNothing);
    await tester.tap(find.text('Pescado y mariscos'));
    await tester.pumpAndSettle();
    expect(find.text('Pescado y mariscos'), findsOneWidget);

    await tester.enterText(nombre, 'Coca');
    await tester.pumpAndSettle();
    expect(find.text('Pescado y mariscos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
