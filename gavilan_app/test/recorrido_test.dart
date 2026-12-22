import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/app.dart';
import 'package:gavilan/core/avisos.dart';
import 'package:gavilan/data/memoria.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/business.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/domain/team.dart';
import 'package:gavilan/state/memoria.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/state/sync.dart';
import 'package:gavilan/ui/mas/guia_screen.dart';
import 'package:gavilan/ui/recorrido/pasos.dart';
import 'package:gavilan/ui/recorrido/recorrido.dart';
import 'package:gavilan/ui/widgets/buttons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder enGlobo(Finder f) => find.descendant(of: find.byType(Recorrido), matching: f);

/// Recorrido de la primera vez: sale solo, explica cada parte, se puede omitir y no vuelve a salir.
void main() {
  Avisos.sinBocina = true;
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<Memoria> abrir(
    WidgetTester tester, {
    Size size = const Size(360, 740),
    bool restaurante = false,
    MemberRole? role,
    double texto = 1,
    EdgeInsets barra = EdgeInsets.zero,
    Memoria? memoria,
  }) async {
    if (memoria == null) SharedPreferences.setMockInitialValues({});
    final m = memoria ?? await Memoria.open();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(top: barra.top, bottom: barra.bottom);
    tester.platformDispatcher.textScaleFactorTestValue = texto;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final seed = seedStore(DateTime.now());
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          initialDataProvider.overrideWithValue(
            LoadedData(
              store: restaurante
                  ? seed.copyWith(businessType: BusinessType.restaurante, modules: {Module.restaurante})
                  : seed,
              plan: Plan.negocio,
            ),
          ),
          memoriaProvider.overrideWithValue(m),
          if (role != null) permissionsProvider.overrideWithValue(Permissions(role)),
        ],
        child: const GavilanApp(showSplash: false),
      ),
    );
    await tester.pumpAndSettle();
    return m;
  }

  // Sin la onda del botón: su shader no carga en las pruebas.
  Future<void> omitir(WidgetTester tester) async =>
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Omitir')).onPressed!();

  /// El globo, el botón y lo señalado caben en la pantalla y no se tapan.
  void cabe(WidgetTester tester, Size size, Paso paso, {double abajo = 0}) {
    final boton = tester.getRect(enGlobo(find.widgetWithText(GButton, paso.boton ?? 'Siguiente')));
    final titulo = tester.getRect(enGlobo(find.text(paso.titulo)));
    final pantalla = Rect.fromLTWH(0, 0, size.width, size.height - abajo);
    expect(pantalla.contains(boton.topLeft) && pantalla.contains(boton.bottomRight), isTrue, reason: '${paso.titulo} $boton');
    expect(pantalla.contains(titulo.topLeft), isTrue, reason: paso.titulo);
    if (paso.blanco != null) {
      final meta = tester.getRect(find.byKey(paso.blanco!));
      expect(pantalla.overlaps(meta), isTrue, reason: paso.titulo);
      expect(meta.overlaps(boton), isFalse, reason: 'el botón tapa ${paso.titulo}');
      expect(meta.overlaps(titulo), isFalse, reason: 'el globo tapa ${paso.titulo}');
    }
    expect(tester.takeException(), isNull);
  }

  for (final (nombre, size, texto, barra) in [
    ('celular', const Size(360, 740), 1.0, EdgeInsets.zero),
    ('celular chico con tres botones', const Size(320, 568), 1.0, const EdgeInsets.only(top: 24, bottom: 48)),
    ('letra grande', const Size(360, 740), 1.5, const EdgeInsets.only(top: 24, bottom: 48)),
    ('computadora', const Size(1280, 800), 1.0, EdgeInsets.zero),
  ]) {
    for (final restaurante in [false, true]) {
      testWidgets('todos los pasos caben: $nombre, ${restaurante ? 'restaurante' : 'tienda'}', (tester) async {
        final m = await abrir(tester, size: size, restaurante: restaurante, texto: texto, barra: barra);
        final tipo = restaurante ? TipoRecorrido.restaurante : TipoRecorrido.tienda;
        final pasos = pasosDe(tipo, puedeAgregar: true);
        for (final paso in pasos) {
          expect(enGlobo(find.text(paso.titulo)), findsOneWidget);
          cabe(tester, size, paso, abajo: barra.bottom);
          await tester.tap(enGlobo(find.widgetWithText(GButton, paso.boton ?? 'Siguiente')));
          await tester.pumpAndSettle();
        }
        expect(find.byType(Recorrido), findsNothing);
        expect(m.visto(tipo.clave), isTrue);
      });
    }
  }

  testWidgets('Omitir lo cierra y no vuelve a salir al abrir otra vez', (tester) async {
    final m = await abrir(tester);
    expect(find.byType(Recorrido), findsOneWidget);
    await omitir(tester);
    await tester.pumpAndSettle();
    expect(find.byType(Recorrido), findsNothing);
    await abrir(tester, memoria: m);
    expect(find.byType(Recorrido), findsNothing);
  });

  testWidgets('"atrás" del celular lo omite en vez de cerrar la app; con el teclado también se avanza', (tester) async {
    await abrir(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Cobrar: aquí vendes'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Recorrido), findsNothing);
    expect(find.text('Coca 600 ml'), findsOneWidget);
  });

  testWidgets('se puede repetir desde Más, en la guía', (tester) async {
    await abrir(tester);
    await omitir(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    final fila = find.ancestor(of: find.text('¿Para qué sirve cada cosa?'), matching: find.byType(InkWell)).first;
    tester.widget<InkWell>(fila).onTap!();
    await tester.pumpAndSettle();
    expect(find.byType(GuiaScreen), findsOneWidget);
    await tester.tap(find.text('Ver el recorrido otra vez'));
    await tester.pumpAndSettle();
    expect(find.byType(Recorrido), findsOneWidget);
    expect(find.text('¡Te damos la bienvenida!'), findsOneWidget);
  });

  testWidgets('meseros y cocina ven solo lo suyo', (tester) async {
    await abrir(tester, restaurante: true, role: MemberRole.waiter);
    expect(find.byType(Recorrido), findsOneWidget);
    // El puesto real sale de la cuenta; aquí basta con que no se rompa sin las pestañas de abajo.
    expect(tester.takeException(), isNull);
    for (final t in [TipoRecorrido.mesero, TipoRecorrido.cocina]) {
      expect(pasosDe(t, puedeAgregar: false).every((p) => p.pestana == null), isTrue);
    }
    expect(TipoRecorrido.de(role: MemberRole.waiter, restaurante: true), TipoRecorrido.mesero);
    expect(TipoRecorrido.de(role: MemberRole.kitchen, restaurante: true), TipoRecorrido.cocina);
    expect(TipoRecorrido.de(role: MemberRole.cashier, restaurante: false), TipoRecorrido.tienda);
  });

  testWidgets('la primera vez que se abre algo de Más, se explica para qué es', (tester) async {
    await abrir(tester);
    await omitir(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    Future<void> tocar() async {
      await tester.scrollUntilVisible(find.text('Reportes'), 200, scrollable: find.byType(Scrollable).last);
      final fila = find.ancestor(of: find.text('Reportes'), matching: find.byType(InkWell)).first;
      tester.widget<InkWell>(fila).onTap!();
      await tester.pumpAndSettle();
    }

    await tocar();
    expect(find.text(temaDe('Reportes')!.para), findsOneWidget);
    await tester.tap(find.widgetWithText(GButton, 'Abrir'));
    await tester.pumpAndSettle();
    expect(find.text(temaDe('Reportes')!.para), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tocar();
    expect(find.text(temaDe('Reportes')!.para), findsNothing);
  });

  test('cada módulo de Más tiene su explicación', () {
    for (final m in Module.values) {
      expect(temaDe(m.label), isNotNull, reason: m.label);
    }
  });
}
