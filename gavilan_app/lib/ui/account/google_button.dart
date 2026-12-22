import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../widgets/buttons.dart';

/// "Entrar con Google", con su G de colores como lo pide Google.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onPressed, this.label = 'Entrar con Google'});

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    child: Pressable(
      onTap: onPressed,
      scale: 0.97,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          decoration: BoxDecoration(
            color: GColors.superficie,
            borderRadius: BorderRadius.circular(GShape.radius),
            border: Border.all(color: GColors.tintaTenue, width: 1.3),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(dimension: 21, child: CustomPaint(painter: _G())),
              const SizedBox(width: 11),
              Flexible(child: Text(label, style: GText.sans(size: 16, weight: FontWeight.w700))),
            ],
          ),
        ),
      ),
    ),
  );
}

class _G extends CustomPainter {
  const _G();

  @override
  void paint(Canvas canvas, Size size) {
    final grueso = size.width * 0.2;
    final arco = (Offset.zero & size).deflate(grueso / 2);
    void tramo(double desde, double hasta, Color color) => canvas.drawArc(
      arco,
      desde * math.pi / 180,
      (hasta - desde) * math.pi / 180,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = grueso
        ..color = color,
    );
    tramo(0, 45, const Color(0xFF4285F4));
    tramo(45, 145, const Color(0xFF34A853));
    tramo(145, 210, const Color(0xFFFBBC05));
    tramo(210, 318, const Color(0xFFEA4335));
    canvas.drawRect(
      Rect.fromLTRB(size.width * 0.5, size.height * 0.4, size.width, size.height * 0.6),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_G oldDelegate) => false;
}
