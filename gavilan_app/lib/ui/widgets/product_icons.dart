import 'package:flutter/material.dart';

import '../../state/store.dart';
import '../../domain/figuras.dart';
import '../../domain/models.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/colors.dart';

/// Color de fondo según el tipo de producto, para que el catálogo se lea de un vistazo.
Color figuraFondo(String id) => switch (figuras[id]?.grupo ?? GrupoFigura.otros) {
  GrupoFigura.bebidas => GColors.cenoteSuave,
  GrupoFigura.comida => GColors.marcaSuave,
  GrupoFigura.despensa => GColors.izamalSuave,
  GrupoFigura.casa => const Color(0xFFE4EEF9),
  GrupoFigura.ropa => const Color(0xFFEDE6F6),
  GrupoFigura.otros => GColors.hundido,
};

/// El dibujo solo, sin cuadro. Un id que esta versión no conoce se ve como caja.
class FiguraImagen extends StatelessWidget {
  const FiguraImagen(this.id, {super.key, required this.size});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/figuras/${figuras.containsKey(id) ? id : 'otro'}.png',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );
}

/// La figura del producto en un cuadro de su color.
class ProductBadge extends StatelessWidget {
  const ProductBadge(this.iconId, {super.key, this.size = 44});

  final String iconId;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: figuraFondo(iconId), borderRadius: BorderRadius.circular(size * 0.28)),
    child: FiguraImagen(iconId, size: size * 0.72),
  );
}

/// La foto del producto si ya está en este celular; si no, su figura.
class ProductThumb extends ConsumerWidget {
  const ProductThumb(this.product, {super.key, this.size = 44});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(storeProvider.select((s) => s.photoOf(product)));
    if (bytes == null) return ProductBadge(product.iconId, size: size);
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: px,
        gaplessPlayback: true,
        semanticLabel: product.name,
      ),
    );
  }
}
