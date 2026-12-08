import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/state/app_state.dart';
import 'package:gavilan/state/store.dart';

/// Beta cerrada: los negocios nuevos empiezan en plan Negocio hasta [betaUntil]; después, en Semilla.
void main() {
  ProviderContainer appAt(DateTime now) =>
      ProviderContainer(overrides: [storeProvider.overrideWith(() => StoreNotifier(clock: () => now))]);

  test('durante la beta, un negocio nuevo empieza con todo', () {
    final app = appAt(DateTime(2026, 12, 8));
    addTearDown(app.dispose);
    app.read(storeProvider.notifier).startBusiness('Zapatería Lupita');
    expect(app.read(planProvider), Plan.negocio);
  });

  test('después de la beta, un negocio nuevo empieza en Semilla', () {
    final app = appAt(betaUntil.add(const Duration(days: 1)));
    addTearDown(app.dispose);
    app.read(storeProvider.notifier).startBusiness('Zapatería Lupita');
    expect(app.read(planProvider), Plan.semilla);
  });
}
