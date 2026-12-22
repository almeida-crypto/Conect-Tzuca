import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/app.dart';
import 'package:gavilan/data/database.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/state/sync.dart';
import 'package:gavilan/ui/account/google_button.dart';
import 'package:google_fonts/google_fonts.dart';

import 'fake_server.dart';

/// "Entrar con Google": no sale mientras no esté configurado; al entrar sigue con el nombre del negocio.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<ProviderContainer> abrir(WidgetTester tester, FakeRemote remote) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Los enlaces de los correos no existen en las pruebas.
    tester.binding.defaultBinaryMessenger.setMockStreamHandler(
      const EventChannel('com.llfbandit.app_links/events'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
    final db = GavilanDb(NativeDatabase.memory());
    final repo = DriftRepository(db);
    final loaded = await tester.runAsync(repo.load);
    final app = ProviderContainer(
      overrides: [
        repositoryProvider.overrideWithValue(repo),
        initialDataProvider.overrideWithValue(loaded),
        syncRemoteProvider.overrideWithValue(remote),
        watchConnectivityProvider.overrideWithValue(false),
      ],
    );
    addTearDown(() async {
      app.dispose();
      await db.close();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(container: app, child: const GavilanApp(showSplash: false)),
    );
    await esperar(tester);
    return app;
  }

  /// Desmonta y deja que terminen los relojes de la sincronización.
  Future<void> cerrar(WidgetTester tester, ProviderContainer app) async {
    await tester.pumpWidget(const SizedBox());
    app.dispose();
    await esperar(tester);
  }

  testWidgets('sin configurar, el botón no existe', (tester) async {
    final app = await abrir(tester, FakeRemote(FakeServer()));
    expect(find.text('¿Ya tienes cuenta? Entra y baja tu negocio'), findsOneWidget);
    expect(find.byType(GoogleButton), findsNothing);
    await cerrar(tester, app);
  });

  testWidgets('si lo cancela, se queda en la cuenta sin error y puede usar su correo', (tester) async {
    final app = await abrir(tester, FakeRemote(FakeServer())..googleAccount = '');
    await tester.tap(find.byType(GoogleButton));
    await esperar(tester);
    expect(find.text('o con tu correo'), findsOneWidget);
    expect(app.read(syncProvider).signedIn, isFalse);
    expect(tester.takeException(), isNull);
    await cerrar(tester, app);
  });

  testWidgets('cuenta nueva: entra y regresa a ponerle nombre a su negocio', (tester) async {
    final app = await abrir(tester, FakeRemote(FakeServer())..googleAccount = 'ana@x.mx');
    await tester.tap(find.byType(GoogleButton));
    await esperar(tester);
    expect(app.read(syncProvider).email, 'ana@x.mx');
    expect(find.text('¡Listo! Ahora ponle nombre a tu negocio para empezar.'), findsOneWidget);
    expect(find.text('¿Cómo se llama tu negocio?'), findsOneWidget);
    expect(find.byType(GoogleButton), findsNothing);
    await cerrar(tester, app);
  });
}
