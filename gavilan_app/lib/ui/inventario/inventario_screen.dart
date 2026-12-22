import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../domain/models.dart';
import '../../domain/plan.dart';
import '../../state/app_state.dart';
import '../../state/store.dart';
import '../../state/sync.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../recorrido/pasos.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/product_icons.dart';
import 'catalog_table_screen.dart';
import 'first_products.dart';
import 'labels_screen.dart';
import 'product_form.dart';
import 'stock_count_screen.dart';

class InventarioScreen extends ConsumerStatefulWidget {
  const InventarioScreen({super.key});

  @override
  ConsumerState<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends ConsumerState<InventarioScreen> {
  String _q = '';
  bool _onlyLow = false;

  Future<void> _add() async {
    if (!await ensureRoomForProduct(context, ref) || !mounted) return;
    await showProductForm(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final plan = ref.watch(planProvider);
    final q = _q.trim().toLowerCase();
    final all = store.activeProducts;
    // Con tallas: cuenta cada talla por acabarse, y el modelo sale si alguna lo está.
    final low = store.sellableProducts.where((p) => p.isLow).length;
    bool isLow(Product p) => store.isModel(p) ? store.variantsOf(p.id).any((v) => v.isLow) : p.isLow;
    bool matches(Product p) =>
        q.isEmpty ||
        p.name.toLowerCase().contains(q) ||
        (p.barcode?.contains(q) ?? false) ||
        store.variantsOf(p.id).any((v) => v.barcode?.contains(q) ?? false);
    final list = all.where((p) => !_onlyLow || isLow(p)).where(matches).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final max = plan.limits.maxProducts;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ScreenTitle(
          'Inventario',
          subtitle: [
            low == 0 ? 'Nada por acabarse' : '$low ${low == 1 ? 'producto' : 'productos'} por acabarse',
            if (max != null) '${all.length} de $max productos',
          ].join(' · '),
          trailing: ref.watch(permissionsProvider).editCatalog
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // En la computadora: cambiar muchos productos a la vez, como en Excel.
                    if (MediaQuery.sizeOf(context).width >= 900) ...[
                      GButton(
                        label: 'Editar en tabla',
                        icon: Icons.table_chart_outlined,
                        kind: GButtonKind.outline,
                        onPressed: () =>
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CatalogTableScreen())),
                      ),
                      const SizedBox(width: 8),
                    ],
                    GButton(key: Blancos.agregar, label: 'Agregar', icon: Icons.add, onPressed: _add),
                  ],
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: const InputDecoration(
              hintText: 'Buscar por nombre o código',
              prefixIcon: Icon(Icons.search_rounded, size: 22),
            ),
          ),
        ),
        // Los botones se recorren de lado si no caben en un celular angosto.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              SoftButton(
                label: _onlyLow ? 'Ver todos' : 'Solo por acabarse ($low)',
                icon: _onlyLow ? Icons.close_rounded : Icons.warning_amber_rounded,
                color: _onlyLow ? GColors.tinta : const Color(0xFFB27C00),
                onTap: () => setState(() => _onlyLow = !_onlyLow),
              ),
              if (ref.watch(permissionsProvider).editCatalog && all.isNotEmpty) ...[
                const SizedBox(width: 8),
                SoftButton(
                  label: store.countDraft.isEmpty ? 'Contar' : 'Contar (${store.countDraft.length})',
                  icon: Icons.fact_check_outlined,
                  onTap: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const StockCountScreen())),
                ),
                const SizedBox(width: 8),
                SoftButton(
                  label: 'Etiquetas',
                  icon: Icons.qr_code_2_rounded,
                  onTap: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LabelsScreen())),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (list.isNotEmpty)
          GCard(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, p) in list.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 70, color: GColors.linea),
                  _StockRow(product: p),
                ],
              ],
            ),
          ),
        if (all.isEmpty) const FirstProductsCard(),
        if (list.isEmpty && all.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text('No hay productos que coincidan.', textAlign: TextAlign.center, style: GText.muted(size: 14)),
          ),
      ],
    );
  }
}

class _StockRow extends ConsumerWidget {
  const _StockRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    if (store.isModel(product)) return _ModelRow(model: product);
    final p = product;
    final reserved = store.reservedOf(p.id);
    // La barra se llena respecto a 4 veces el mínimo (o 20 piezas si no hay mínimo).
    final full = (p.minStock ?? 5) * 4;
    final fill = p.trackStock ? (p.stock / full).clamp(0.0, 1.0) : 0.0;
    final barColor = p.isLow ? GColors.rojo : (fill < 0.5 ? GColors.izamal : GColors.cenote);
    return InkWell(
      onTap: () => showProductForm(context, product: p),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        child: Row(
          children: [
            ProductThumb(p, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          p.name,
                          overflow: TextOverflow.ellipsis,
                          style: GText.sans(size: 14.5, weight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        money(p.priceCents, hideZeroCents: true),
                        maxLines: 1,
                        style: GText.figures(size: 12, color: GColors.tintaTenue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  if (p.trackStock)
                    // La barra se llena al aparecer.
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        height: 6,
                        color: GColors.hundido,
                        alignment: Alignment.centerLeft,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: fill),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => FractionallySizedBox(
                            widthFactor: v,
                            child: Container(
                              decoration: BoxDecoration(color: barColor, borderRadius: BorderRadius.circular(99)),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Text('Sin control de existencia', style: GText.muted(size: 12)),
                  if (reserved > 0) ...[
                    const SizedBox(height: 3),
                    Text(
                      '${qtyLabel(reserved)} ${reserved == 1 ? 'apartada' : 'apartadas'} (ya no está a la venta)',
                      style: GText.muted(size: 11.5),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 64,
              // Una cifra larga se encoge en lugar de partirse en varias líneas.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  p.trackStock ? qtyLabel(p.stock) : '—',
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: GText.amount(size: 17, color: p.isLow ? GColors.rojo : GColors.tinta),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un modelo con tallas: cuántas piezas hay en total y qué tallas se están acabando.
class _ModelRow extends ConsumerWidget {
  const _ModelRow({required this.model});

  final Product model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    final variants = store.variantsOf(model.id);
    final total = store.stockOfModel(model.id);
    final low = variants.where((v) => v.isLow || (v.trackStock && v.stock <= 0)).toList();
    return InkWell(
      onTap: () => showProductForm(context, product: model),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        child: Row(
          children: [
            ProductThumb(model, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          model.name,
                          overflow: TextOverflow.ellipsis,
                          style: GText.sans(size: 14.5, weight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        money(model.priceCents, hideZeroCents: true),
                        maxLines: 1,
                        style: GText.figures(size: 12, color: GColors.tintaTenue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      '${variants.length} ${variants.length == 1 ? 'talla' : 'tallas'}',
                      if (low.isNotEmpty)
                        'se acaba: ${low.take(4).map((v) => v.variantLabel).join(', ')}${low.length > 4 ? '…' : ''}',
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GText.sans(size: 12, color: low.isEmpty ? GColors.tintaSuave : GColors.rojo),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 64,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(qtyLabel(total), maxLines: 1, textAlign: TextAlign.right, style: GText.amount(size: 17)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
