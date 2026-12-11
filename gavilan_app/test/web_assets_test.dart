// Capturas reales de la app para la página web (gavilan.argonscy.com), con la tiendita de ejemplo.
// Celular (360×740) y computadora (1280×800). Para regenerarlas:
//   flutter test test/web_assets_test.dart --run-skipped -t golden
// Quedan en ../play-store/web-capturas/ (PNG); se pasan a WebP para la página con py -I play-store/capturas_a_webp.py.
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
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/business.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/state/app_state.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:google_fonts/google_fonts.dart';

const _out = '../play-store/web-capturas';

void main() {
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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  LoadedData demo() {
    final seed = seedStore(DateTime.now()).copyWith(businessType: BusinessType.otro, isDemo: false);
    return LoadedData(store: seed, plan: Plan.negocio);
  }

  Future<ProviderContainer> openApp(WidgetTester tester, GlobalKey key, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [initialDataProvider.overrideWithValue(demo())],
        child: RepaintBoundary(key: key, child: const GavilanApp(showSplash: false)),
      ),
    );
    await settle(tester);
    final app = ProviderScope.containerOf(tester.element(find.byType(GavilanApp)));
    app.read(planProvider.notifier).set(Plan.negocio);
    await settle(tester);
    return app;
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

  /// Toca una pestaña o botón por su texto; si no existe en ese tamaño, no hace nada.
  Future<bool> tap(WidgetTester tester, String label) async {
    final f = find.text(label);
    if (f.evaluate().isEmpty) return false;
    await tester.tap(f.last, warnIfMissed: false);
    await settle(tester);
    return true;
  }

  Future<void> fillCart(ProviderContainer app, WidgetTester tester) async {
    final store = app.read(storeProvider);
    final cart = app.read(cartProvider.notifier);
    for (final p in store.activeProducts.take(3)) {
      cart.addProduct(p);
    }
    cart.addProduct(store.activeProducts.first);
    await settle(tester);
  }

  for (final (prefix, size, ratio) in [
    ('celular', const Size(360, 740), 2.0),
    ('compu', const Size(1280, 800), 1.25),
  ]) {
    testWidgets('capturas web $prefix', (tester) async {
      final key = GlobalKey();
      final app = await openApp(tester, key, size);
      await fillCart(app, tester);
      await shot(tester, key, '$prefix-cobrar', ratio);
      app.read(cartProvider.notifier).clear();
      await settle(tester);

      if (await tap(tester, 'Inventario')) await shot(tester, key, '$prefix-inventario', ratio);
      if (await tap(tester, 'Fiados')) await shot(tester, key, '$prefix-fiados', ratio);
      if (await tap(tester, 'Caja')) {
        await shot(tester, key, '$prefix-caja', ratio);
        if (await tap(tester, 'Reportes')) await shot(tester, key, '$prefix-reportes', ratio);
      }
    });
  }
}
