import 'package:flutter/material.dart';

import 'app_colors.dart';

/// A card over the sky, the same as the home cards: solid (#1E2023 in dark,
/// white in light), a thin edge and a soft shadow, so the landscape shows
/// around it, not through it. [dense] and [frost] are kept so the screens
/// that pass them still compile; they no longer change anything.
class GlassBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final bool dense;
  final bool frost;

  const GlassBox({super.key, required this.child, this.radius = 16, this.padding, this.dense = false, this.frost = true});

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark;
    final r = BorderRadius.circular(radius);
    return CustomPaint(
      painter: GlassShadow(radius, Colors.black.withOpacity(dark ? 0.45 : 0.14)),
      child: ClipRRect(
        borderRadius: r,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1E2023) : Colors.white,
            borderRadius: r,
            border: Border.all(color: (dark ? Colors.white : Colors.black).withOpacity(0.07)),
          ),
          child: padding == null ? child : Padding(padding: padding!, child: child),
        ),
      ),
    );
  }
}

/// A soft shadow under a glass card, drawn only outside it: a see-through card
/// would otherwise show its own shadow through itself.
class GlassShadow extends CustomPainter {
  final double radius;
  final Color color;

  const GlassShadow(this.radius, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (color.alpha == 0) return;
    final rect = Offset.zero & size;
    final box = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipPath(Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(90))
      ..addRRect(box));
    canvas.drawRRect(
      box.shift(const Offset(0, 16)).deflate(14),
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(GlassShadow old) => old.color != color || old.radius != radius;
}
