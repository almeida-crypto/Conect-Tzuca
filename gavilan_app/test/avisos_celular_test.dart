import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gavilan/core/avisos.dart';
import 'package:gavilan/core/notificaciones.dart';
import 'package:gavilan/data/memoria.dart';
import 'package:gavilan/data/repository.dart';
import 'package:gavilan/domain/models.dart';
import 'package:gavilan/domain/plan.dart';
import 'package:gavilan/domain/restaurant.dart';
import 'package:gavilan/state/avisos.dart';
import 'package:gavilan/state/avisos_del_dia.dart';
import 'package:gavilan/state/memoria.dart';
import 'package:gavilan/state/seed.dart';
import 'package:gavilan/state/store.dart';
import 'package:gavilan/theme/theme.dart';
import 'package:gavilan/ui/avisos/avisos_del_celular.dart';
import 'package:gavilan/ui/avisos/avisos_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificadorFalso implements Notificador {
  bool deja = true;
  int ajustes = 0;
  final programados = <int, ({String titulo, String texto, DateTime cuando})>{};
  final mostrados = <({int id, String titulo, String texto})>[];

  @override
  Future<bool> pedirPermiso() async => deja;
  @override
  Future<bool> permitido() async => deja;
  @override
  Future<void> abrirAjustes() async => ajustes++;
  @override
  Future<void> cancelar(int id) async => programados.remove(id);
  @override
  Future<void> mostrar(int id, CanalAviso canal, String titulo, String texto) async =>
      mostrados.add((id: id, titulo: titulo, texto: texto));
  @override
  Future<void> programar(int id, CanalAviso canal, String titulo, String texto, DateTime cuando) async =>
      programados[id] = (titulo: titulo, texto: texto, cuando: cuando);
}

/// Avisos del celular: resumen de la mañana, recordatorio del corte y platillos con la app en segundo plano.
void main() {
  Avisos.sinBocina = true;
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final ahora = DateTime(2026, 12, 21, 13);

  Future<(ProviderContainer, NotificadorFalso)> abrir(
    WidgetTester tester,
    StoreState store, {
    bool prendidos = true,
    Widget child = const SizedBox(),
  }) async {
    SharedPreferences.setMockInitialValues({'gavilan.avisos': prendidos});
    final n = NotificadorFalso();
    final app = ProviderContainer(
      overrides: [
        initialDataProvider.overrideWithValue(LoadedData(store: store, plan: Plan.negocio)),
        memoriaProvider.overrideWithValue(await Memoria.open()),
        notificadorProvider.overrideWithValue(n),
      ],
    );
    addTearDown(app.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app,
        child: MaterialApp(
          theme: buildGavilanTheme().copyWith(splashFactory: InkRipple.splashFactory),
          home: AvisosDelCelular(clock: () => ahora, child: child),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    return (app, n);
  }

  StoreState negocio() => seedStore(ahora).copyWith(
    businessName: 'La Esperanza',
    isDemo: false,
    products: const [
      Product(id: 'a', name: 'Coca', priceCents: 2000, trackStock: true, stock: 1, minStock: 5),
      Product(id: 'b', name: 'Pan', priceCents: 800, trackStock: true, stock: 50, minStock: 5),
    ],
    layaways: const [],
  );

  test('la próxima hora: hoy si falta, mañana si ya pasó', () {
    expect(proximaHora(ahora, 21), DateTime(2026, 12, 21, 21));
    expect(proximaHora(ahora, 9), DateTime(2026, 12, 22, 9));
    expect(proximaHora(ahora, 13), DateTime(2026, 12, 22, 13));
    expect(proximaHora(DateTime(2026, 12, 31, 22), 9), DateTime(2027, 1, 1, 9));
  });

  test('el resumen junta lo pendiente, sin nombres de clientes', () {
    final s = negocio();
    final lista = pendientesDelDia(s, ahora);
    expect(lista.first, '1 producto por acabarse');
    for (final d in s.debtors) {
      expect(lista.join(' '), isNot(contains(d.customer.name)));
    }
  });

  testWidgets('con la caja abierta programa el corte en la noche y el resumen en la mañana', (tester) async {
    final s = negocio();
    expect(s.openSession, isNotNull);
    final (app, n) = await abrir(tester, s);
    expect(n.programados[IdAviso.corte]!.cuando, DateTime(2026, 12, 21, 21));
    expect(n.programados[IdAviso.resumen]!.cuando, DateTime(2026, 12, 22, 9));
    expect(n.programados[IdAviso.resumen]!.titulo, 'Buenos días, La Esperanza');
    expect(n.programados[IdAviso.resumen]!.texto, contains('1 producto por acabarse'));

    // Al cerrar la caja ya no hay nada que recordar.
    app.read(storeProvider.notifier).closeCash(0);
    await tester.pump(const Duration(seconds: 4));
    expect(n.programados.containsKey(IdAviso.corte), isFalse);

    // Al apagarlos se quitan todos.
    app.read(avisosProvider.notifier).apagar();
    await tester.pump(const Duration(seconds: 4));
    expect(n.programados, isEmpty);
  });

  testWidgets('apagados o en la tiendita de ejemplo no llega nada', (tester) async {
    final (_, n) = await abrir(tester, negocio(), prendidos: false);
    expect(n.programados, isEmpty);
    final (_, n2) = await abrir(tester, seedStore(ahora));
    expect(n2.programados, isEmpty);
  });

  testWidgets('platillo listo: avisa en segundo plano y no cuando la app está a la vista', (tester) async {
    final orden = RestaurantOrder(id: 'o', createdAt: ahora, label: 'Juan');
    OrderItem item(String id) => OrderItem(
      id: id,
      orderId: 'o',
      name: 'Panuchos',
      unitCents: 4500,
      qty: 1,
      createdAt: ahora,
      sentAt: ahora,
      status: KitchenStatus.preparando,
    );
    final (app, n) = await abrir(tester, negocio().copyWith(orders: [orden], orderItems: [item('1'), item('2')]));
    app.read(storeProvider.notifier).setItemStatus('1', KitchenStatus.listo);
    await tester.pump();
    expect(n.mostrados, isEmpty);

    for (final e in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(e);
    }
    app.read(storeProvider.notifier).setItemStatus('2', KitchenStatus.listo);
    await tester.pump();
    for (final e in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(e);
    }
    await tester.pump(const Duration(seconds: 4));
    expect(n.mostrados.single.texto, '1 platillo espera en la cocina.');
  });

  testWidgets('si Android no deja, se dice y se abren sus ajustes', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (app, n) = await abrir(tester, negocio(), prendidos: false, child: const AvisosScreen());
    n.deja = false;
    tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).onChanged!(true);
    await tester.pumpAndSettle();
    expect(app.read(avisosProvider).encendidos, isFalse);
    await tester.tap(find.text('Abrir ajustes'));
    expect(n.ajustes, 1);
    n.deja = true;
    tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).onChanged!(true);
    await tester.pumpAndSettle();
    expect(find.text('Abrir ajustes'), findsNothing);
    expect(find.text('A las 9:00 a. m.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
