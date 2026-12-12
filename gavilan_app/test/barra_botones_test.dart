import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/app.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/state/app_state.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/ui/cobrar/pay_sheet.dart';
import 'package:gavilan/ui/shell/home_shell.dart';
import 'package:google_fonts/google_fonts.dart';

/// Celulares con los tres botones de Android abajo (no gestos): la hoja de cobrar no debe quedar tapada.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('con barra de tres botones, "Cobrar en efectivo" queda arriba de la barra', (tester) async {
    const barra = 48.0; // alto típico de la barra de botones de Android
    tester.view.physicalSize = const Size(360 * 3, 720 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(bottom: barra * 3);
    tester.view.viewPadding = const FakeViewPadding(bottom: barra * 3);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialDataProvider.overrideWithValue(LoadedData(store: seedStore(DateTime.now()), plan: Plan.negocio)),
        ],
        child: const GavilanApp(showSplash: false),
      ),
    );
    await tester.pumpAndSettle();
    final app = ProviderScope.containerOf(tester.element(find.byType(GavilanApp)));
    app.read(cartProvider.notifier).addProduct(app.read(storeProvider).products.first);
    showPaySheet(tester.element(find.byType(HomeShell)));
    await tester.pumpAndSettle();

    final boton = find.text('Cobrar en efectivo');
    expect(boton, findsOneWidget);
    final abajo = tester.getRect(boton).bottom;
    expect(abajo, lessThanOrEqualTo(720 - barra), reason: 'el botón queda debajo de la barra del sistema');
    expect(tester.takeException(), isNull);
  });
}
