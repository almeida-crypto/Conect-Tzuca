// La cocina avisa una comanda nueva (y lo que se agrega después a la misma mesa) sin tronar,
// aunque en la prueba no haya bocina ni pantalla de verdad.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/core/avisos.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/business.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/domain/restaurant.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/ui/restaurant/restaurant_screen.dart';

void main() {
  Avisos.sinBocina = true;

  testWidgets('cocina: suena con cada envío nuevo y deja de repetir al tocar la pantalla', (tester) async {
    final vibraciones = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') vibraciones.add('${call.arguments}');
      return null;
    });
    final seed = seedStore(DateTime.now())
        .copyWith(businessType: BusinessType.restaurante, modules: {Module.restaurante});
    final app = ProviderContainer(
      overrides: [initialDataProvider.overrideWithValue(LoadedData(store: seed, plan: Plan.negocio))],
    );
    addTearDown(app.dispose);
    final store = app.read(storeProvider.notifier);
    store.addTables(2);
    final mesa = app.read(storeProvider).activeTables.first;
    final products = app.read(storeProvider).activeProducts.toList();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app,
        child: const MaterialApp(home: RestaurantScreen(kitchen: true)),
      ),
    );
    await tester.pump();

    final order = store.openOrder(tableId: mesa.id);
    store.addOrderItem(order.id, products[0]);
    store.sendToKitchen(order.id);
    await tester.pump();
    expect(vibraciones, hasLength(1), reason: 'comanda nueva');

    // Nadie tocó la pantalla: a los 12 s vuelve a sonar.
    await tester.pump(const Duration(seconds: 12));
    expect(vibraciones, hasLength(2));

    // Lo que se agrega después a la misma mesa también avisa.
    store.addOrderItem(order.id, products[1]);
    store.sendToKitchen(order.id);
    await tester.pump();
    expect(vibraciones, hasLength(3));

    // Al tocar la pantalla de cocina deja de repetirse.
    await tester.tap(find.text('Mesa 1').first); // el título de la comanda (no avanza ningún platillo)
    await tester.pump(const Duration(seconds: 30));
    expect(vibraciones, hasLength(3));
    expect(app.read(storeProvider).kitchenItemsOf(order.id).every((i) => i.status == KitchenStatus.pendiente), isTrue);

    await tester.pumpWidget(const SizedBox());
  });
}
