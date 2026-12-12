// Capturas reales del restaurante (mesas y cocina) con datos de ejemplo, para revisar el diseño y para la página.
//   flutter test test/restaurante_capturas_test.dart --run-skipped -t golden
// Quedan en ../play-store/web-capturas/ (carpeta ignorada por git).
@Tags(['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/core/avisos.dart';
import 'package:gavilan/app.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/business.dart';
import 'package:gavilan/domain/models.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/domain/restaurant.dart';
import 'package:gavilan/state/app_state.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/ui/restaurant/order_screen.dart';
import 'package:google_fonts/google_fonts.dart';

const _out = '../play-store/web-capturas';

void main() {
  Avisos.sinBocina = true;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    final sdk = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
    final icons = File('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
      await loader.load();
    }
    Directory(_out).createSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester, [int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> shot(WidgetTester tester, GlobalKey key, String name, double ratio) async {
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: ratio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('$_out/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<bool> tap(WidgetTester tester, String label) async {
    final f = find.text(label);
    if (f.evaluate().isEmpty) return false;
    await tester.tap(f.last, warnIfMissed: false);
    await settle(tester);
    return true;
  }

  for (final (prefix, size, ratio) in [
    ('celular', const Size(360, 740), 2.0),
    ('compu', const Size(1280, 800), 1.25),
  ]) {
    testWidgets('capturas restaurante $prefix', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Una fonda de aquí (para la página): platillos yucatecos en vez de los productos de la tiendita.
      const fonda = [
        Product(id: 'f1', name: 'Panuchos', priceCents: 4500, iconId: 'taco'),
        Product(id: 'f2', name: 'Salbutes', priceCents: 4500, iconId: 'taco'),
        Product(id: 'f3', name: 'Cochinita pibil', priceCents: 9000, iconId: 'carne'),
        Product(id: 'f4', name: 'Torta de lechón', priceCents: 4000, iconId: 'pan'),
        Product(id: 'f5', name: 'Horchata', priceCents: 2500, iconId: 'agua'),
        Product(id: 'f6', name: 'Agua de chaya', priceCents: 2500, iconId: 'agua'),
        Product(id: 'f7', name: 'Café de olla', priceCents: 2000, iconId: 'cafe'),
        Product(id: 'f8', name: 'Flan napolitano', priceCents: 3500, iconId: 'dulce'),
      ];
      final seed = seedStore(DateTime.now()).copyWith(
        businessName: 'Cocina Económica La Ceiba',
        products: fonda,
        businessType: BusinessType.restaurante,
        modules: {Module.restaurante},
        isDemo: false,
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [initialDataProvider.overrideWithValue(LoadedData(store: seed, plan: Plan.negocio))],
          child: RepaintBoundary(key: key, child: const GavilanApp(showSplash: false)),
        ),
      );
      await settle(tester);
      final app = ProviderScope.containerOf(tester.element(find.byType(GavilanApp)));
      app.read(planProvider.notifier).set(Plan.negocio);
      final store = app.read(storeProvider.notifier);
      final products = app.read(storeProvider).activeProducts.toList();

      // Seis mesas: dos con comanda en cocina, una ya lista y una con cuenta sin mandar.
      store.addTables(6);
      final mesas = app.read(storeProvider).activeTables.toList();
      final a = store.openOrder(tableId: mesas[0].id);
      store.addOrderItem(a.id, products[0]);
      store.addOrderItem(a.id, products[0]);
      store.addOrderItem(a.id, products[3], notes: 'sin cebolla');
      store.sendToKitchen(a.id);
      final b = store.openOrder(tableId: mesas[2].id);
      store.addOrderItem(b.id, products[1]);
      store.addOrderItem(b.id, products[5]);
      store.sendToKitchen(b.id);
      final first = app.read(storeProvider).kitchenItemsOf(b.id).first;
      store.setItemStatus(first.id, KitchenStatus.preparando);
      final c = store.openOrder(tableId: mesas[3].id);
      store.addOrderItem(c.id, products[2]);
      store.sendToKitchen(c.id);
      store.markOrderReady(c.id);
      final d = store.openOrder(tableId: mesas[5].id);
      store.addOrderItem(d.id, products[4]);
      await settle(tester);

      await shot(tester, key, 'resto-$prefix-mesas', ratio);
      // Plano del local. Se cambia sin tocar el botón (el efecto del toque necesita un shader que la prueba no carga).
      final vista = find.byType(SegmentedButton<bool>);
      if (vista.evaluate().isNotEmpty) {
        tester.widget<SegmentedButton<bool>>(vista).onSelectionChanged!({true});
        await settle(tester);
        await shot(tester, key, 'resto-$prefix-plano', ratio);
        tester.widget<SegmentedButton<bool>>(vista).onSelectionChanged!({false});
        await settle(tester);
      }
      if (await tap(tester, 'Cocina (2)') || await tap(tester, 'Cocina (3)') || await tap(tester, 'Cocina')) {
        await settle(tester, 2); // a media animación de "Nueva"
        await shot(tester, key, 'resto-$prefix-cocina-llega', ratio);
        await settle(tester, 10);
        await shot(tester, key, 'resto-$prefix-cocina', ratio);
      }

      // Vista del mesero: la cuenta de una mesa en cocina y la de una mesa sin mandar.
      // "Mesas" sale en la barra de navegación y en la pestaña de arriba: se toca hasta ver las mesas.
      for (final el in find.text('Mesas').evaluate().toList()) {
        if (find.textContaining('ocupadas').evaluate().isNotEmpty) break;
        await tester.tapAt(tester.getCenter(find.byElementPredicate((e) => e == el)));
        await settle(tester);
      }
      expect(find.textContaining('ocupadas'), findsOneWidget);
      for (final (mesa, nombre) in [
        ('Mesa 1', 'mesero-encocina'),
        ('Mesa 6', 'mesero-sinmandar'),
        ('Mesa 4', 'mesero-listo'),
      ]) {
        final card = find.text(mesa);
        if (card.evaluate().isNotEmpty) {
          await tester.tap(card.first, warnIfMissed: false);
          await settle(tester);
          await shot(tester, key, 'resto-$prefix-$nombre', ratio);
          Navigator.of(tester.element(find.byType(OrderScreen))).pop();
          await settle(tester);
        }
      }
    });
  }
}
