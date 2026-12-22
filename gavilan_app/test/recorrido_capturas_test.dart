@Tags(['golden'])
@Skip('Solo para sacar imágenes: flutter test test/recorrido_capturas_test.dart --run-skipped -t golden')
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/app.dart';
import 'package:gavilan/core/avisos.dart';
import 'package:gavilan/data/memoria.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/state/avisos.dart';
import 'package:gavilan/state/memoria.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/ui/account/google_button.dart';
import 'package:gavilan/ui/avisos/avisos_screen.dart';
import 'package:gavilan/ui/inventario/figura_picker.dart';
import 'package:gavilan/ui/inventario/product_form.dart';
import 'package:gavilan/ui/mas/guia_screen.dart';
import 'package:gavilan/ui/recorrido/recorrido.dart';
import 'package:gavilan/ui/widgets/buttons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'avisos_celular_test.dart' show NotificadorFalso;

const _out = String.fromEnvironment('CAPTURAS', defaultValue: '../play-store/web-capturas');

/// Imágenes del recorrido, las figuras, la guía y los avisos, para revisarlas antes de publicar.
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

  for (final (prefix, size, ratio) in [('celular', const Size(360, 740), 2.0), ('compu', const Size(1280, 800), 1.0)]) {
    testWidgets('capturas $prefix', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final m = (await tester.runAsync(Memoria.open))!;
      final key = GlobalKey();
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      Future<void> shot(String name) => tester.runAsync(() async {
        final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: ratio);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_out/$prefix-$name.png').writeAsBytesSync(data!.buffer.asUint8List());
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialDataProvider.overrideWithValue(
              LoadedData(store: seedStore(DateTime.now()).copyWith(isDemo: false), plan: Plan.negocio),
            ),
            memoriaProvider.overrideWithValue(m),
            notificadorProvider.overrideWithValue(NotificadorFalso()),
          ],
          child: RepaintBoundary(key: key, child: const GavilanApp(showSplash: false)),
        ),
      );
      await settle();
      for (var i = 1; find.byType(Recorrido).evaluate().isNotEmpty; i++) {
        await shot('recorrido-$i');
        tester.widget<GButton>(find.descendant(of: find.byType(Recorrido), matching: find.byType(GButton))).onPressed!();
        await settle();
      }
      await shot('al-terminar');
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      while (nav.canPop()) {
        nav.pop();
        await settle();
      }
      await shot('cobrar');

      showProductForm(nav.context);
      await settle();
      await tester.enterText(find.widgetWithText(TextField, 'Nombre'), 'Jabón Roma 500 g');
      await settle();
      await shot('producto');
      elegirFigura(nav.context, actual: 'limpieza');
      await settle();
      await shot('figuras');
      nav.pop();
      nav.pop();
      for (final (nombre, pantalla) in <(String, Widget)>[
        ('guia', const GuiaScreen()),
        ('avisos', const AvisosScreen()),
        ('google', Scaffold(body: Center(child: SizedBox(width: 312, child: GoogleButton(onPressed: () {}))))),
      ]) {
        nav.push(MaterialPageRoute<void>(builder: (_) => pantalla));
        await settle();
        await shot(nombre);
        nav.pop();
        await settle();
      }
    });
  }
}
