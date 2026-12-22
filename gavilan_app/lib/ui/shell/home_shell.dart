import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/team.dart';
import '../../state/app_state.dart';
import '../../state/clerk_session.dart';
import '../../state/memoria.dart';
import '../../state/store.dart';
import '../../state/sync.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../avisos/avisos_screen.dart';
import '../caja/caja_screen.dart';
import '../cobrar/cobrar_screen.dart';
import '../fiados/fiados_screen.dart';
import '../inventario/inventario_screen.dart';
import '../mas/mas_screen.dart';
import '../recorrido/pasos.dart';
import '../recorrido/recorrido.dart';
import '../restaurant/restaurant_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;

  static const _cobrar = (Icons.point_of_sale_rounded, 'Cobrar');
  static const _mesas = (Icons.table_restaurant_rounded, 'Mesas');
  static const _fiados = (Icons.menu_book_rounded, 'Fiados');
  static const _inventario = (Icons.inventory_2_rounded, 'Inventario');
  static const _caja = (Icons.account_balance_wallet_rounded, 'Caja');
  static const _mas = (Icons.grid_view_rounded, 'Más');

  void _go(int i) => setState(() => _tab = i);

  /// El recorrido que se está viendo, si hay.
  TipoRecorrido? _recorrido;

  TipoRecorrido _tipoDeRecorrido() => TipoRecorrido.de(
    role: ref.read(syncProvider).role,
    restaurante: restaurantTab(ref.read(storeProvider), ref.read(planProvider)),
  );

  /// La primera vez que se abre la app en este aparato (o con otro puesto), el recorrido sale solo.
  void _quizaRecorrido() {
    if (!mounted || _recorrido != null) return;
    final memoria = ref.read(memoriaProvider);
    if (memoria == null || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (ref.read(storeProvider).usesPins && ref.read(clerkSessionProvider).locked) return;
    // Recién unido a un equipo: se espera a saber qué puesto tiene, para no enseñarle lo que no va a usar.
    final sync = ref.read(syncProvider);
    if (sync.signedIn && sync.linked && sync.role == null) return;
    final tipo = _tipoDeRecorrido();
    if (memoria.visto(tipo.clave)) return;
    setState(() => _recorrido = tipo);
  }

  void _terminarRecorrido(bool completo) {
    final tipo = _recorrido;
    if (tipo != null) ref.read(memoriaProvider)?.marcarVisto(tipo.clave);
    setState(() {
      _recorrido = null;
      _tab = 0;
    });
    if (completo) ofrecerAvisos(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(memoriaProvider);
    ref.watch(clerkSessionProvider.select((s) => s.locked));
    ref.watch(syncProvider.select((s) => (s.role, s.linked)));
    ref.listen(pedirRecorridoProvider, (_, _) => setState(() => _recorrido = _tipoDeRecorrido()));
    // También al volver de otra pantalla (por ejemplo, después de poner el PIN).
    ModalRoute.isCurrentOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _quizaRecorrido());

    final tipo = _recorrido;
    return Stack(
      children: [
        Positioned.fill(child: _app(context)),
        if (tipo != null)
          Positioned.fill(
            child: Recorrido(
              key: ValueKey(tipo),
              pasos: pasosDe(tipo, puedeAgregar: ref.watch(permissionsProvider).editCatalog),
              alCambiar: (paso) {
                final i = _nombres.indexOf(paso.pestana ?? '');
                if (i >= 0 && i != _tab) _go(i);
              },
              alTerminar: _terminarRecorrido,
            ),
          ),
      ],
    );
  }

  /// Los nombres de las pestañas que hay ahora, en orden.
  List<String> _nombres = const [];

  Widget _app(BuildContext context) {
    // Meseros y cocina solo usan el restaurante.
    if (ref.watch(permissionsProvider).restaurantOnly) {
      return RestaurantScreen(embedded: true, kitchen: ref.watch(syncProvider).role == MemberRole.kitchen);
    }
    // En un restaurante, Mesas es la primera pestaña y Fiados pasa a "Más" (caben cinco abajo).
    final restaurant = restaurantTab(ref.watch(storeProvider), ref.watch(planProvider));
    final tabs = restaurant
        ? [_mesas, _cobrar, _inventario, _caja, _mas]
        : [_cobrar, _fiados, _inventario, _caja, _mas];
    if (_tab >= tabs.length) _tab = 0;
    _nombres = [for (final t in tabs) t.$2];
    final cobrarIndex = tabs.indexOf(_cobrar);
    final wide = MediaQuery.sizeOf(context).width >= wideLayout;
    // En la computadora, las pestañas que son listas no se estiran de lado a lado.
    Widget narrow(Widget child) => wide
        ? Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 820), child: child),
          )
        : child;
    final pages = TweenAnimationBuilder<double>(
      key: ValueKey(_tab),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: 0.35 + 0.65 * t,
        child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
      ),
      child: IndexedStack(
        index: _tab,
        children: [
          for (final t in tabs)
            switch (t) {
              _mesas => const RestaurantScreen(embedded: true),
              _cobrar => CobrarScreen(active: _tab == cobrarIndex && _recorrido == null),
              _fiados => narrow(const FiadosScreen()),
              _inventario => narrow(const InventarioScreen()),
              _caja => narrow(CajaScreen(onGoToCobrar: () => _go(cobrarIndex))),
              _ => narrow(const MasScreen()),
            },
        ],
      ),
    );

    // Computadora: menú a la izquierda, como un punto de venta de mostrador.
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            _SideNav(tabs: tabs, selected: _tab, onSelect: _go),
            Expanded(child: SafeArea(child: pages)),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(bottom: false, child: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: GColors.superficie,
          boxShadow: [BoxShadow(color: Color(0x141B1A19), blurRadius: 16, offset: Offset(0, -2))],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            // Crece con la letra grande del celular.
            height: 54 + math.max(14, MediaQuery.textScalerOf(context).scale(11.5) * 1.5),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    key: Blancos.pestana(tabs[i].$2),
                    child: Semantics(
                      button: true,
                      selected: _tab == i,
                      label: tabs[i].$2,
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (_tab != i) HapticFeedback.selectionClick();
                          _go(i);
                        },
                        child: _NavItem(icon: tabs[i].$1, label: tabs[i].$2, selected: _tab == i),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pestaña: el icono se asienta en una pastilla de color al elegirla.
class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected});

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: selected ? 58 : 40,
          height: 32,
          decoration: BoxDecoration(
            // Cenote, como el botón de cobrar y las cifras de dinero: el achiote queda para la acción principal.
            color: selected ? GColors.cenoteSuave : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedScale(
            scale: selected ? 1.08 : 1,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            child: Icon(icon, size: 23, color: selected ? GColors.cenote : GColors.tintaTenue),
          ),
        ),
        const SizedBox(height: 4),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: GText.sans(
            size: 11.5,
            weight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? GColors.tinta : GColors.tintaTenue,
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
        ),
      ],
    );
  }
}

/// Menú lateral de la computadora: el gavilán arriba y las pestañas en columna.
class _SideNav extends StatelessWidget {
  const _SideNav({required this.tabs, required this.selected, required this.onSelect});

  final List<(IconData, String)> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      decoration: const BoxDecoration(
        color: GColors.superficie,
        border: Border(right: BorderSide(color: GColors.linea)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset('assets/hawk/gavilan.png', width: 64, semanticLabel: 'Gavilán'),
            const SizedBox(height: 22),
            for (var i = 0; i < tabs.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Semantics(
                  button: true,
                  selected: selected == i,
                  label: tabs[i].$2,
                  excludeSemantics: true,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      child: SizedBox(
                        key: Blancos.pestana(tabs[i].$2),
                        width: 104,
                        height: 64,
                        child: _NavItem(icon: tabs[i].$1, label: tabs[i].$2, selected: selected == i),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
