import 'package:flutter/material.dart';

import '../../domain/figuras.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/product_icons.dart';

/// Renglón del formulario: la figura que tiene el producto, con su nombre, y el botón para cambiarla.
class FiguraField extends StatelessWidget {
  const FiguraField({super.key, required this.figura, required this.porNombre, required this.alCambiar});

  final String figura;

  /// La puso la app sola, por el nombre del producto.
  final bool porNombre;
  final ValueChanged<String> alCambiar;

  @override
  Widget build(BuildContext context) {
    final sin = figura == 'otro';
    return GCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      onTap: () async {
        final id = await elegirFigura(context, actual: figura);
        if (id != null) alCambiar(id);
      },
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, a) => ScaleTransition(
              scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
              child: child,
            ),
            child: ProductBadge(figura, key: ValueKey(figura), size: 56),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sin ? 'Sin figura todavía' : figuras[figura]?.nombre ?? 'Otra cosa',
                  style: GText.sans(size: 15, weight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  sin
                      ? 'Elige el dibujo que más se parezca'
                      : porNombre
                      ? 'La pusimos por el nombre'
                      : 'Así lo reconoces de un vistazo',
                  style: GText.muted(size: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            sin ? 'Elegir' : 'Cambiar',
            style: GText.sans(size: 13.5, weight: FontWeight.w800, color: GColors.marca),
          ),
          const Icon(Icons.chevron_right_rounded, color: GColors.marca, size: 20),
        ],
      ),
    );
  }
}

/// Todas las figuras con su nombre, por grupos. Regresa el id de la elegida.
Future<String?> elegirFigura(BuildContext context, {required String actual}) =>
    showGSheet<String>(context, (_) => _Figuras(actual: actual));

class _Figuras extends StatefulWidget {
  const _Figuras({required this.actual});

  final String actual;

  @override
  State<_Figuras> createState() => _FigurasState();
}

class _FigurasState extends State<_Figuras> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final grupos = [
      for (final g in GrupoFigura.values)
        (
          g,
          [
            for (final e in figuras.entries)
              if (e.value.grupo == g && figuraCoincide(e.value, _q)) e,
          ],
        ),
    ].where((x) => x.$2.isNotEmpty).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetHeader('Elige la figura'),
        const SizedBox(height: 8),
        TextField(
          onChanged: (v) => setState(() => _q = v),
          decoration: const InputDecoration(
            hintText: '¿Qué vendes? Ej. jabón',
            prefixIcon: Icon(Icons.search_rounded, size: 22),
          ),
        ),
        if (grupos.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Text(
                  'No hay una figura para eso. Usa "Otra cosa" o ponle una foto.',
                  textAlign: TextAlign.center,
                  style: GText.muted(size: 14),
                ),
                const SizedBox(height: 12),
                GButton(
                  label: 'Usar "Otra cosa"',
                  kind: GButtonKind.outline,
                  onPressed: () => Navigator.of(context).pop('otro'),
                ),
              ],
            ),
          ),
        for (final (g, lista) in grupos) ...[
          const SizedBox(height: 16),
          Text(g.label, style: GText.sans(size: 14.5, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, box) {
              const hueco = 8.0;
              final cols = (box.maxWidth / 104).floor().clamp(3, 6);
              final ancho = (box.maxWidth - hueco * (cols - 1)) / cols;
              return Wrap(
                spacing: hueco,
                runSpacing: hueco,
                children: [
                  for (final e in lista)
                    SizedBox(
                      width: ancho,
                      child: _Opcion(
                        id: e.key,
                        nombre: e.value.nombre,
                        elegida: e.key == widget.actual,
                        alTocar: () => Navigator.of(context).pop(e.key),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.id, required this.nombre, required this.elegida, required this.alTocar});

  final String id;
  final String nombre;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: elegida,
    label: nombre,
    excludeSemantics: true,
    child: Pressable(
      onTap: alTocar,
      scale: 0.94,
      child: Container(
        constraints: const BoxConstraints(minHeight: 104),
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        decoration: BoxDecoration(
          color: elegida ? GColors.marcaSuave : GColors.fondo,
          borderRadius: BorderRadius.circular(GShape.radius),
          border: Border.all(color: elegida ? GColors.marca : GColors.fondo, width: 2),
        ),
        child: Column(
          children: [
            FiguraImagen(id, size: 46),
            const SizedBox(height: 6),
            Text(
              nombre,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GText.sans(size: 11.5, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
}
