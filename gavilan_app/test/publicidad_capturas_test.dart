// Pantallas reales para los videos y las imágenes de publicidad: una venta toque por toque, los fiados con un abono,
// el corte y la cocina. Para regenerarlas:
//   flutter test test/publicidad_capturas_test.dart --run-skipped -t golden
// Quedan en ../play-store/publicidad/pantallas/ (PNG); luego: py -I play-store/publicidad/pantallas_a_webp.py
@Tags(['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/app.dart';
import 'package:gavilan/core/avisos.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/business.dart';
import 'package:gavilan/domain/models.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/domain/restaurant.dart';
import 'package:gavilan/state/app_state.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:google_fonts/google_fonts.dart';

const _out = '../play-store/publicidad/pantallas';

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

  Future<void> settle(WidgetTester tester, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  final key = GlobalKey();

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File('$_out/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<ProviderContainer> abrir(WidgetTester tester, StoreState seed) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [initialDataProvider.overrideWithValue(LoadedData(store: seed, plan: Plan.negocio))],
        child: RepaintBoundary(key: key, child: const GavilanApp(showSplash: false)),
      ),
    );
    await settle(tester);
    final app = ProviderScope.containerOf(tester.element(find.byType(GavilanApp)));
    app.read(planProvider.notifier).set(Plan.negocio);
    await settle(tester);
    return app;
  }

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.tap(f, warnIfMissed: false);
    await settle(tester);
  }

  testWidgets('tiendita', (tester) async {
    final seed = seedStore(DateTime.now()).copyWith(businessType: BusinessType.otro, isDemo: false);
    final app = await abrir(tester, seed);
    final cart = app.read(cartProvider.notifier);
    final productos = app.read(storeProvider).activeProducts.toList();

    await shot(tester, 'venta-0');
    for (final (i, p) in [productos[0], productos[0], productos[1], productos[2]].indexed) {
      cart.addProduct(p);
      await settle(tester);
      await shot(tester, 'venta-${i + 1}');
    }

    // El botón grande de Cobrar (el mismo texto sale en la barra de abajo).
    for (var i = 0; i < find.text('Cobrar').evaluate().length && find.text('Justo').evaluate().isEmpty; i++) {
      await tocar(tester, find.text('Cobrar').at(i));
    }
    expect(find.text('Justo'), findsOneWidget);
    await shot(tester, 'venta-5-pago');
    await tocar(tester, find.text(r'$100').last);
    await shot(tester, 'venta-6-cambio');
    await tocar(tester, find.text('Cobrar en efectivo'));
    await settle(tester, 8);
    await shot(tester, 'venta-7-lista');
  });

  testWidgets('fiados y caja', (tester) async {
    final seed = seedStore(DateTime.now()).copyWith(businessType: BusinessType.otro, isDemo: false);
    await abrir(tester, seed);
    await tocar(tester, find.text('Fiados').last);
    await shot(tester, 'fiados');
    await tocar(tester, find.text('Don Beto'));
    await shot(tester, 'fiados-cuenta');
    await tester.tapAt(const Offset(180, 20));
    await settle(tester);
    await tocar(tester, find.text('Caja').last);
    await shot(tester, 'caja');
  });

  testWidgets('cocina', (tester) async {
    const fonda = [
      Product(id: 'f1', name: 'Panuchos', priceCents: 4500, iconId: 'taco'),
      Product(id: 'f2', name: 'Salbutes', priceCents: 4500, iconId: 'taco'),
      Product(id: 'f3', name: 'Cochinita pibil', priceCents: 9000, iconId: 'carne'),
      Product(id: 'f4', name: 'Torta de lechón', priceCents: 4000, iconId: 'pan'),
      Product(id: 'f5', name: 'Horchata', priceCents: 2500, iconId: 'agua'),
    ];
    final seed = seedStore(DateTime.now()).copyWith(
      businessName: 'Cocina Económica La Ceiba',
      products: fonda,
      businessType: BusinessType.restaurante,
      modules: {Module.restaurante},
      isDemo: false,
    );
    final app = await abrir(tester, seed);
    final store = app.read(storeProvider.notifier);
    store.addTables(6);
    final mesas = app.read(storeProvider).activeTables.toList();
    // La comanda que nadie entendía en papel.
    final a = store.openOrder(tableId: mesas[3].id);
    store.addOrderItem(a.id, fonda[3], notes: 'SIN cebolla');
    store.addOrderItem(a.id, fonda[0]);
    store.addOrderItem(a.id, fonda[0]);
    store.addOrderItem(a.id, fonda[4]);
    store.sendToKitchen(a.id);
    await settle(tester);
    await tocar(tester, find.textContaining('Cocina (').last);
    await settle(tester, 12);
    await shot(tester, 'cocina-1-nueva');
    for (final item in app.read(storeProvider).kitchenItemsOf(a.id)) {
      store.setItemStatus(item.id, KitchenStatus.preparando);
    }
    await settle(tester);
    await shot(tester, 'cocina-2-preparando');
    store.markOrderReady(a.id);
    await settle(tester);
    await shot(tester, 'cocina-3-lista');
  });
}
