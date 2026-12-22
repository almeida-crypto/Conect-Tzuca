import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/business.dart';
import '../../state/memoria.dart';
import '../../state/store.dart';
import '../../state/sync.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';

/// Para qué sirve una parte de la app, con un ejemplo de todos los días.
class Tema {
  const Tema(this.icono, this.titulo, this.para, this.ejemplo, {this.modulo, this.soloDueno = false});

  final IconData icono;
  final String titulo;
  final String para;
  final String ejemplo;

  /// Si es algo que se prende y apaga en "Lo que uso".
  final Module? modulo;
  final bool soloDueno;
}

const _vender = [
  Tema(
    Icons.point_of_sale_rounded,
    'Cobrar',
    'Vender y saber cuánto dar de cambio.',
    'Se llevan dos refrescos y unas papas: tocas cada cosa, tocas Cobrar, pones que te dieron \$100 y sale el cambio.',
  ),
  Tema(
    Icons.dialpad_rounded,
    'Venta rápida',
    'Cobrar algo que no está en tu lista.',
    'Vendiste una bolsa de hielo que no tienes registrada: escribes \$25 y ya.',
  ),
  Tema(
    Icons.qr_code_scanner_rounded,
    'Leer el código de barras',
    'Encontrar el producto con la cámara, sin buscarlo.',
    'Apuntas al código del jabón y se va directo a la cuenta. En la computadora sirve cualquier lector.',
  ),
  Tema(
    Icons.menu_book_rounded,
    'Fiados',
    'Saber quién te debe, cuánto y desde cuándo.',
    'Don Beto se lleva \$80 fiados: al cobrar eliges fiado y su nombre. Cuando te paga \$50, lo anotas como abono y quedan \$30.',
  ),
];

const _cuidar = [
  Tema(
    Icons.inventory_2_rounded,
    'Inventario',
    'Tener tus productos, sus precios y cuántos te quedan.',
    'Pones que tienes 24 refrescos. Cada venta los va restando y te avisa cuando quedan pocos.',
  ),
  Tema(
    Icons.fact_check_outlined,
    'Contar',
    'Ver si te falta mercancía.',
    'La app dice que hay 10 jabones y en el anaquel hay 8: lo cuentas, se corrige y ves lo que falta.',
    soloDueno: true,
  ),
  Tema(
    Icons.qr_code_2_rounded,
    'Etiquetas',
    'Ponerle código de barras a lo que no trae.',
    'Vendes blusas sin código: imprimes sus etiquetas, las pegas y ya las puedes cobrar con el lector.',
    soloDueno: true,
  ),
  Tema(
    Icons.account_balance_wallet_rounded,
    'Caja y corte',
    'Saber si el dinero del día está completo.',
    'Empiezas con \$200 de cambio. En la noche te dice que debe haber \$1,450: cuentas y ves si falta o sobra.',
  ),
  Tema(
    Icons.insights_rounded,
    'Reportes',
    'Ver cuánto vendiste y cuánto ganaste de verdad.',
    'Vendiste \$2,000 en la semana, pero la mercancía te costó \$1,400: ganaste \$600.',
    soloDueno: true,
  ),
];

const _segunNegocio = [
  Tema(
    Icons.table_restaurant_outlined,
    'Mesas y cocina',
    'Tomar pedidos en la mesa y que la cocina los vea al instante.',
    'La mesa 4 pide dos órdenes de panuchos sin cebolla: el mesero lo manda y en la cocina aparece y suena.',
    modulo: Module.restaurante,
  ),
  Tema(
    Icons.shopping_bag_outlined,
    'Apartados',
    'Guardarle algo a un cliente que te lo paga poco a poco.',
    'Una señora aparta unos zapatos de \$400 y deja \$100: ves cuánto le falta y hasta qué día se lo guardas.',
    modulo: Module.apartados,
  ),
  Tema(
    Icons.checkroom_outlined,
    'Pacas y lotes',
    'Saber cuándo ya recuperaste lo que invertiste.',
    'Compraste una paca en \$3,000 y llevas vendidos \$2,200: te faltan \$800 para empezar a ganar.',
    modulo: Module.pacas,
  ),
  Tema(
    Icons.event_note_outlined,
    'Pedidos por tanda',
    'Juntar los encargos de un día antes de cocinar.',
    'Vendes cochinita el domingo: anotas quién pidió y cuánto, y sabes cuántos kilos preparar.',
    modulo: Module.tandas,
  ),
  Tema(
    Icons.local_shipping_outlined,
    'Compras a proveedores',
    'Anotar lo que te surten y lo que les debes.',
    'Llega el del refresco con 5 cajas y le pagas la mitad: se suman a tu inventario y queda anotado lo que falta.',
    modulo: Module.compras,
    soloDueno: true,
  ),
];

const _equipo = [
  Tema(
    Icons.groups_outlined,
    'Equipo y roles',
    'Que tus empleados usen la app en su propio celular.',
    'Le mandas un código a tu mesero: él solo ve las mesas, no tus ganancias.',
  ),
  Tema(
    Icons.pin_outlined,
    'Personas del mostrador',
    'Saber quién hizo cada venta cuando comparten el mismo aparato.',
    'Tu hija y tú atienden en la misma computadora: cada quien pone su PIN y la venta queda a su nombre.',
    soloDueno: true,
  ),
  Tema(
    Icons.cloud_rounded,
    'Respaldo en la nube',
    'No perder nada si se te pierde el celular.',
    'Se te cayó al agua: entras con tu cuenta en otro celular y ahí están tus ventas y tus fiados.',
  ),
];

/// La explicación de un módulo de Más, por su nombre.
Tema? temaDe(String titulo) =>
    [..._cuidar, ..._segunNegocio, ..._equipo].where((t) => t.titulo == titulo).firstOrNull;

/// La primera vez que se abre algo de Más, antes se explica para qué es. Después abre directo.
Future<bool> explicarAntes(BuildContext context, WidgetRef ref, String titulo) async {
  final memoria = ref.read(memoriaProvider);
  final tema = temaDe(titulo);
  final clave = 'explicado-$titulo';
  if (memoria == null || tema == null || memoria.visto(clave)) return true;
  final abrir = await showGSheet<bool>(
    context,
    (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(tema.titulo),
        const SizedBox(height: 4),
        Text(tema.para, style: GText.sans(size: 16, weight: FontWeight.w700).copyWith(height: 1.35)),
        const SizedBox(height: 12),
        _Ejemplo(tema.ejemplo),
        const SizedBox(height: 18),
        GButton(label: 'Abrir', expand: true, big: true, onPressed: () => Navigator.of(ctx).pop(true)),
      ],
    ),
  );
  if (abrir != true) return false;
  await memoria.marcarVisto(clave);
  return true;
}

class _Ejemplo extends StatelessWidget {
  const _Ejemplo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
    decoration: BoxDecoration(color: GColors.izamalSuave, borderRadius: BorderRadius.circular(GShape.radiusSmall)),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Ejemplo: ',
            style: GText.sans(size: 13.5, weight: FontWeight.w800).copyWith(height: 1.4),
          ),
          TextSpan(text: texto),
        ],
      ),
      style: GText.sans(size: 13.5).copyWith(height: 1.4),
    ),
  );
}

/// "¿Para qué sirve cada cosa?": todas las partes de la app en palabras sencillas, con ejemplos.
class GuiaScreen extends ConsumerWidget {
  const GuiaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    final dueno = ref.watch(permissionsProvider).editCatalog;
    bool ve(Tema t) => dueno || !t.soloDueno;
    final usa = [for (final t in _segunNegocio) if (ve(t) && store.uses(t.modulo!)) t];
    final noUsa = [for (final t in _segunNegocio) if (ve(t) && !store.uses(t.modulo!)) t];

    List<Widget> grupo(String titulo, List<Tema> temas) => [
      if (temas.isNotEmpty) SectionTitle(titulo),
      for (final t in temas)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: GCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: GColors.marcaSuave,
                        borderRadius: BorderRadius.circular(GShape.radiusSmall),
                      ),
                      child: Icon(t.icono, size: 21, color: GColors.marca),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.titulo, style: GText.sans(size: 16, weight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text(t.para, style: GText.sans(size: 14, color: GColors.tintaSuave).copyWith(height: 1.35)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Ejemplo(t.ejemplo),
              ],
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('¿Para qué sirve cada cosa?')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.only(top: 4, bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GButton(
                    label: 'Ver el recorrido otra vez',
                    icon: Icons.play_arrow_rounded,
                    expand: true,
                    onPressed: () {
                      Navigator.of(context).popUntil((r) => r.isFirst);
                      ref.read(pedirRecorridoProvider.notifier).pedir();
                    },
                  ),
                ),
                ...grupo('Para vender', _vender),
                ...grupo('Para cuidar tu dinero', [for (final t in _cuidar) if (ve(t)) t]),
                ...grupo('Para tu tipo de negocio', usa),
                ...grupo('Para tu equipo y tu respaldo', [for (final t in _equipo) if (ve(t)) t]),
                ...grupo('Todavía no lo usas', noUsa),
                if (noUsa.isNotEmpty && dueno)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: Text(
                      'Si alguna te sirve, préndela en Más, en la parte de "Lo que uso".',
                      style: GText.muted(size: 13.5),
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
