import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../widgets/buttons.dart';
import 'pasos.dart';

/// Por dónde sale el globo respecto a lo que señala.
enum _Lado { arriba, abajo, izquierda, derecha, centro }

/// El recorrido de la primera vez: oscurece la pantalla, ilumina una pestaña o un botón y explica para qué sirve.
///
/// Va encima de la app de verdad (no son dibujos), así que lo que se ve es lo que se va a usar.
/// Se puede omitir en cualquier paso, con el botón o con "atrás" del celular.
class Recorrido extends StatefulWidget {
  const Recorrido({super.key, required this.pasos, required this.alCambiar, required this.alTerminar});

  final List<Paso> pasos;

  /// Se llama al entrar a cada paso, para abrir la pestaña que toca.
  final ValueChanged<Paso> alCambiar;

  /// true si llegó al final; false si lo omitió.
  final ValueChanged<bool> alTerminar;

  @override
  State<Recorrido> createState() => _RecorridoState();
}

class _RecorridoState extends State<Recorrido> with TickerProviderStateMixin {
  late final _mover = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final _pulso = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  final _foco = FocusNode(debugLabel: 'recorrido');

  int _i = 0;
  Rect? _desde;
  Rect? _hoyo;
  Rect? _pestana;

  Paso get _paso => widget.pasos[_i];

  @override
  void initState() {
    super.initState();
    _mover.addListener(_medir);
    WidgetsBinding.instance.addPostFrameCallback((_) => _entrar());
  }

  @override
  void dispose() {
    _mover.dispose();
    _pulso.dispose();
    _foco.dispose();
    super.dispose();
  }

  /// Dónde está en la pantalla lo que se señala, visto desde el recorrido.
  Rect? _lugar(GlobalKey? key) {
    final caja = key?.currentContext?.findRenderObject();
    final mio = context.findRenderObject();
    if (caja is! RenderBox || mio is! RenderBox || !caja.attached || !caja.hasSize || !mio.hasSize) return null;
    return caja.localToGlobal(Offset.zero, ancestor: mio) & caja.size;
  }

  void _medir() {
    if (!mounted) return;
    final meta = _lugar(_paso.blanco);
    final tab = _paso.pestana == null ? null : Blancos.pestana(_paso.pestana!);
    setState(() {
      final t = Curves.easeOutCubic.transform(_mover.value);
      _hoyo = meta == null ? null : Rect.lerp(_desde ?? meta.inflate(60), meta, t);
      _pestana = tab == null || tab == _paso.blanco || _paso.blanco == null ? null : _lugar(tab);
    });
  }

  void _entrar() {
    if (!mounted) return;
    widget.alCambiar(_paso);
    _desde = _hoyo;
    _mover.forward(from: 0);
    // Tres latidos alrededor de lo que se señala, y ya: que llame la atención sin marear.
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulso.value = 0;
    } else {
      _pulso.repeat(count: 3);
    }
  }

  void _ir(int i) {
    HapticFeedback.selectionClick();
    if (i >= widget.pasos.length) return widget.alTerminar(true);
    if (i < 0) return;
    setState(() => _i = i);
    _entrar();
  }

  KeyEventResult _tecla(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.handled;
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      widget.alTerminar(false);
    } else if (e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.arrowRight) {
      _ir(_i + 1);
    } else if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _ir(_i - 1);
    }
    return KeyEventResult.handled;
  }

  _Lado _ladoDe(Rect hoyo, Size pantalla) {
    // En la computadora las pestañas van a la izquierda: el globo sale a su lado.
    if (pantalla.width >= 900 && hoyo.right < 130) return _Lado.derecha;
    final abajo = pantalla.height - hoyo.bottom;
    if (hoyo.top >= abajo && hoyo.top > 280) return _Lado.arriba;
    if (abajo > 280) return _Lado.abajo;
    if (hoyo.left > 400) return _Lado.izquierda;
    if (pantalla.width - hoyo.right > 400) return _Lado.derecha;
    return _Lado.centro;
  }

  @override
  Widget build(BuildContext context) {
    // Si gira el celular o cambia el tamaño de la ventana, se vuelve a medir.
    final pantalla = MediaQuery.sizeOf(context);
    final margen = MediaQuery.paddingOf(context);
    if (!_mover.isAnimating) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _lugar(_paso.blanco) != _hoyo) _medir();
      });
    }

    final hoyo = _hoyo?.inflate(6);
    final lado = hoyo == null ? _Lado.centro : _ladoDe(hoyo, pantalla);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.alTerminar(false);
      },
      child: BlockSemantics(
        child: Focus(
          focusNode: _foco,
          autofocus: true,
          onKeyEvent: _tecla,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // Tocar lo iluminado también avanza: es lo que da ganas de hacer.
                  onTapUp: (d) {
                    if (hoyo != null && hoyo.contains(d.localPosition)) _ir(_i + 1);
                  },
                  child: AnimatedBuilder(
                    animation: _pulso,
                    builder: (context, _) => CustomPaint(
                      painter: _Sombra(hoyo: hoyo, pestana: _pestana, latido: _pulso.isAnimating ? _pulso.value : null),
                    ),
                  ),
                ),
              ),
              CustomSingleChildLayout(
                delegate: _Acomodo(hoyo: hoyo, lado: lado, margen: margen),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  layoutBuilder: (actual, _) => actual ?? const SizedBox.shrink(),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(a), child: child),
                  ),
                  child: _Globo(
                    key: ValueKey(_i),
                    paso: _paso,
                    numero: _i,
                    total: widget.pasos.length,
                    alOmitir: () => widget.alTerminar(false),
                    alSiguiente: () => _ir(_i + 1),
                    alAnterior: _i == 0 ? null : () => _ir(_i - 1),
                  ),
                ),
              ),
              if (hoyo != null && lado != _Lado.centro)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _Pico(hoyo: hoyo, lado: lado)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

const _separacion = 16.0;

/// Pone el globo junto a lo que señala, sin salirse de la pantalla ni quedar bajo la barra de botones.
class _Acomodo extends SingleChildLayoutDelegate {
  const _Acomodo({required this.hoyo, required this.lado, required this.margen});

  final Rect? hoyo;
  final _Lado lado;
  final EdgeInsets margen;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) {
    final alto = c.maxHeight - margen.vertical - 24;
    final libre = switch (lado) {
      _Lado.arriba => hoyo!.top - margen.top - _separacion - 12,
      _Lado.abajo => c.maxHeight - margen.bottom - hoyo!.bottom - _separacion - 12,
      _ => alto,
    };
    return BoxConstraints(maxWidth: math.min(360, c.maxWidth - 32), maxHeight: math.max(160, math.min(alto, libre)));
  }

  @override
  Offset getPositionForChild(Size s, Size g) {
    final h = hoyo;
    final x = h == null || lado == _Lado.centro
        ? (s.width - g.width) / 2
        : switch (lado) {
            _Lado.izquierda => h.left - _separacion - g.width,
            _Lado.derecha => h.right + _separacion,
            _ => h.center.dx - g.width / 2,
          };
    final y = h == null || lado == _Lado.centro
        ? (s.height - g.height) / 2
        : switch (lado) {
            _Lado.arriba => h.top - _separacion - g.height,
            _Lado.abajo => h.bottom + _separacion,
            _ => h.center.dy - g.height / 2,
          };
    double entre(double v, double a, double b) => b < a ? a : v.clamp(a, b).toDouble();
    return Offset(
      entre(x, 16, s.width - g.width - 16),
      entre(y, margen.top + 12, s.height - margen.bottom - g.height - 12),
    );
  }

  @override
  bool shouldRelayout(_Acomodo o) => o.hoyo != hoyo || o.lado != lado || o.margen != margen;
}

/// La sombra con el hueco iluminado y su aro de achiote.
class _Sombra extends CustomPainter {
  const _Sombra({required this.hoyo, required this.pestana, required this.latido});

  final Rect? hoyo;
  final Rect? pestana;
  final double? latido;

  @override
  void paint(Canvas canvas, Size size) {
    final todo = Path()..addRect(Offset.zero & size);
    final huecos = Path();
    final h = hoyo;
    final aro = h == null ? null : RRect.fromRectAndRadius(h, const Radius.circular(18));
    if (aro != null) huecos.addRRect(aro);
    if (pestana != null) huecos.addRRect(RRect.fromRectAndRadius(pestana!.deflate(2), const Radius.circular(16)));
    canvas.drawPath(
      Path.combine(PathOperation.difference, todo, huecos),
      Paint()..color = const Color(0xC71B1A19),
    );
    if (aro == null) return;
    if (latido case final t?) {
      canvas.drawRRect(
        aro.inflate(3 + 16 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 * (1 - t) + 0.5
          ..color = GColors.izamal.withValues(alpha: 0.9 * (1 - t)),
      );
    }
    canvas.drawRRect(
      aro.inflate(1.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = GColors.izamal,
    );
  }

  @override
  bool shouldRepaint(_Sombra o) => o.hoyo != hoyo || o.pestana != pestana || o.latido != latido;
}

/// El piquito del globo, pegado a lo que señala.
class _Pico extends CustomPainter {
  const _Pico({required this.hoyo, required this.lado});

  final Rect hoyo;
  final _Lado lado;

  @override
  void paint(Canvas canvas, Size size) {
    const largo = 11.0;
    const ancho = 11.0;
    final dentroX = hoyo.center.dx.clamp(40.0, math.max(40.0, size.width - 40)).toDouble();
    final (punta, a, b) = switch (lado) {
      _Lado.arriba => (
        Offset(dentroX, hoyo.top - _separacion + largo),
        const Offset(-ancho, -largo - 1),
        const Offset(ancho, -largo - 1),
      ),
      _Lado.abajo => (
        Offset(dentroX, hoyo.bottom + _separacion - largo),
        const Offset(-ancho, largo + 1),
        const Offset(ancho, largo + 1),
      ),
      _Lado.izquierda => (
        Offset(hoyo.left - _separacion + largo, hoyo.center.dy),
        const Offset(-largo - 1, -ancho),
        const Offset(-largo - 1, ancho),
      ),
      _ => (
        Offset(hoyo.right + _separacion - largo, hoyo.center.dy),
        const Offset(largo + 1, -ancho),
        const Offset(largo + 1, ancho),
      ),
    };
    canvas.drawPath(
      Path()..addPolygon([punta, punta + a, punta + b], true),
      Paint()..color = GColors.superficie,
    );
  }

  @override
  bool shouldRepaint(_Pico o) => o.hoyo != hoyo || o.lado != lado;
}

class _Globo extends StatelessWidget {
  const _Globo({
    super.key,
    required this.paso,
    required this.numero,
    required this.total,
    required this.alOmitir,
    required this.alSiguiente,
    required this.alAnterior,
  });

  final Paso paso;
  final int numero;
  final int total;
  final VoidCallback alOmitir;
  final VoidCallback alSiguiente;
  final VoidCallback? alAnterior;

  @override
  Widget build(BuildContext context) {
    final ultimo = numero == total - 1;
    return Material(
      color: GColors.superficie,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cuánto falta, de un vistazo.
          LinearProgressIndicator(
            value: (numero + 1) / total,
            minHeight: 5,
            backgroundColor: GColors.hundido,
            color: GColors.marca,
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (paso.blanco == null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Image.asset('assets/hawk/gavilan.png', height: 74, excludeFromSemantics: true),
                    ),
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: GColors.marcaSuave,
                          borderRadius: BorderRadius.circular(GShape.radiusSmall),
                        ),
                        child: Icon(paso.icono, size: 21, color: GColors.marca),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(paso.titulo, style: GText.sans(size: 17.5, weight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    paso.texto,
                    style: GText.sans(
                      size: 15,
                      weight: FontWeight.w500,
                      color: GColors.tintaSuave,
                    ).copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 14),
            child: Row(
              children: [
                if (!ultimo)
                  TextButton(
                    onPressed: alOmitir,
                    child: Text(
                      'Omitir',
                      style: GText.sans(size: 14.5, weight: FontWeight.w700, color: GColors.tintaSuave),
                    ),
                  ),
                if (alAnterior != null)
                  IconButton(
                    tooltip: 'Paso anterior',
                    onPressed: alAnterior,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20, color: GColors.tintaSuave),
                  ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: GButton(label: paso.boton ?? 'Siguiente', onPressed: alSiguiente),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
