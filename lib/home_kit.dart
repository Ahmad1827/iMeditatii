import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'design_system.dart' show Pb;

// =============================================================================
// THE HOME PAGE'S PIECES
//   HomeInk     its colours, light (over the day sky) and dark (over the night)
//   HomeCard    a solid card; its shadow is one small image, stretched
//   HomeTap     hover + press for anything that can be clicked
//   HomeButton  the two buttons of the page
//   HomeReveal  how the page arrives, once
// =============================================================================
class HomeInk {
  static bool get _d => AppColors.isDark;

  static Color get card => _d ? const Color(0xFF1E1F31) : Colors.white;
  static Color get line => _d ? const Color(0x14FFFFFF) : const Color(0x14123024);
  static Color get inset => _d ? const Color(0x0FFFFFFF) : const Color(0x0D123024);
  static Color get hover => _d ? const Color(0x0DFFFFFF) : const Color(0x0A123024);
  static Color get thumb => _d ? const Color(0xFF3A3C57) : Colors.white;

  // On a card
  static Color get text => _d ? const Color(0xFFECEDF6) : const Color(0xFF17231D);
  static Color get muted => _d ? const Color(0xFFA3A6BF) : const Color(0xFF5D6B64);

  // Straight on the sky
  static Color get skyText => _d ? const Color(0xFFF5F5FC) : const Color(0xFF12241B);
  static Color get skyMuted => _d ? const Color(0xFFC4C7E2) : const Color(0xFF42564C);

  static Color get green => _d ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
  static const Color solid = Color(0xFF15803D);

  /// One colour per subject, shared by rows and chips; readable as text.
  static Color subject(String s) {
    final l = s.toLowerCase();
    if (l.startsWith('mat')) return _d ? const Color(0xFFFB8A8D) : const Color(0xFFC9363B);
    if (l.contains('python')) return _d ? const Color(0xFF7DB2FF) : const Color(0xFF2563EB);
    if (l.contains('c++') || l.contains('info')) return _d ? const Color(0xFFB49BFF) : const Color(0xFF6D3FE0);
    if (l.contains('engl') || l.contains('limb') || l.contains('rom')) return _d ? const Color(0xFF4FD6C4) : const Color(0xFF0F766E);
    return _d ? const Color(0xFFF6C15C) : const Color(0xFFA15C00);
  }
}

const Curve homeEase = Cubic(0.23, 1, 0.32, 1);

/// Digits of one width, so a number that changes doesn't move what follows.
const List<ui.FontFeature> homeDigits = [ui.FontFeature.tabularFigures()];

// ----------------------------------------------------------------- CARD
class HomeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  const HomeCard({super.key, required this.child, this.padding = EdgeInsets.zero, this.color});

  static const double radius = 20;

  @override
  Widget build(BuildContext context) {
    final fill = color ?? HomeInk.card;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _CardShadow(AppColors.isDark),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: HomeInk.line),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// The shadow of every card, blurred once per theme and then drawn as nine
/// parts (corners as they are, sides stretched): a blur the size of a card, on
/// every frame of a scroll, is the most expensive thing a page like this has.
class _CardShadow extends CustomPainter {
  final bool dark;

  const _CardShadow(this.dark);

  static const double _pad = 72; // how far it reaches past the card
  static const double _core = 164; // the card it is drawn for
  static final Map<bool, ui.Image> _images = {};

  static ui.Image _image(bool dark) => _images[dark] ??= () {
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        final card = RRect.fromRectAndRadius(
          const Rect.fromLTWH(_pad, _pad, _core, _core),
          const Radius.circular(HomeCard.radius),
        );
        final tint = dark ? const Color(0xFF05050F) : const Color(0xFF1B3D3A);
        void layer(double y, double sigma, double opacity, [double spread = 0]) => c.drawRRect(
              card.shift(Offset(0, y)).inflate(spread),
              Paint()
                ..color = tint.withOpacity(opacity)
                ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
            );
        layer(18, 17, dark ? 0.42 : 0.13, -6);
        layer(5, 5, dark ? 0.26 : 0.06, -1);
        layer(1, 1, dark ? 0.30 : 0.06);
        const side = _pad * 2 + _core;
        return rec.endRecording().toImageSync(side.round(), side.round());
      }();

  @override
  void paint(Canvas canvas, Size size) {
    const middle = _pad + _core / 2;
    canvas.drawImageNine(
      _image(dark),
      Rect.fromCenter(center: const Offset(middle, middle), width: 4, height: 4),
      (Offset.zero & size).inflate(_pad),
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_CardShadow old) => old.dark != dark;
}

// ----------------------------------------------------------------- TAP
class HomeTap extends StatefulWidget {
  final Widget Function(bool hover) builder;
  final VoidCallback onTap;

  /// How much it gives under the finger; 1 for wide rows.
  final double press;
  final String? label;

  const HomeTap({super.key, required this.builder, required this.onTap, this.press = 1, this.label});

  @override
  State<HomeTap> createState() => _HomeTapState();
}

class _HomeTapState extends State<HomeTap> {
  bool _hover = false;
  bool _down = false;

  void _press(bool down) {
    if (widget.press != 1 && down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    var child = widget.builder(_hover);
    if (widget.press != 1) {
      child = AnimatedScale(
        scale: _down ? widget.press : 1,
        duration: const Duration(milliseconds: 130),
        curve: homeEase,
        child: child,
      );
    }
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          child: child,
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- BUTTON
class HomeButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onTap;
  final bool primary;

  const HomeButton({super.key, required this.text, required this.onTap, this.icon, this.primary = true});

  @override
  Widget build(BuildContext context) {
    final fg = primary ? Colors.white : HomeInk.text;
    return HomeTap(
      onTap: onTap,
      press: 0.97,
      builder: (h) => Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: primary
              ? (h ? const Color(0xFF126B33) : HomeInk.solid)
              : (h ? Color.alphaBlend(HomeInk.inset, HomeInk.card) : HomeInk.card),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: primary ? const Color(0x33052E16) : HomeInk.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 19, color: fg), const SizedBox(width: 8)],
            Text(text, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: fg, height: 1.2)),
          ],
        ),
      ),
    );
  }
}

/// A quiet link with an arrow, at the foot of a card.
class HomeMore extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const HomeMore({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) => HomeTap(
        onTap: onTap,
        press: 0.97,
        builder: (h) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: h ? HomeInk.green.withOpacity(0.10) : null, borderRadius: BorderRadius.circular(10)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: HomeInk.green)),
              const SizedBox(width: 6),
              Icon(Icons.arrow_forward, size: 16, color: HomeInk.green),
            ],
          ),
        ),
      );
}

/// Grey bars where the text will be, at the size it will have: nothing jumps
/// when it arrives. They stand still: an animation here would cost frames
/// exactly while the page loads.
class HomeBar extends StatelessWidget {
  final double width;
  final double height;

  const HomeBar(this.width, {super.key, this.height = 11});

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: HomeInk.inset, borderRadius: BorderRadius.circular(height / 2)),
      );
}

class HomeNote extends StatelessWidget {
  final String text;
  const HomeNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 14, color: HomeInk.muted, height: 1.5));
}

InputDecoration homeSearch(String hint) {
  OutlineInputBorder edge(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c, width: 1.4));
  return Pb.input(hint: hint).copyWith(
    prefixIcon: Icon(Icons.search, size: 18, color: HomeInk.muted),
    prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 38),
    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
    hintStyle: TextStyle(color: HomeInk.muted, fontSize: 14),
    fillColor: HomeInk.inset,
    border: edge(Colors.transparent),
    enabledBorder: edge(Colors.transparent),
    focusedBorder: edge(HomeInk.green.withOpacity(0.7)),
  );
}

// ----------------------------------------------------------------- REVEAL
class HomeReveal extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const HomeReveal({super.key, required this.child, this.delayMs = 0});

  @override
  State<HomeReveal> createState() => _HomeRevealState();
}

class _HomeRevealState extends State<HomeReveal> with SingleTickerProviderStateMixin {
  static const int _length = 380;
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Duration(milliseconds: widget.delayMs + _length))..forward();
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Interval(widget.delayMs / (widget.delayMs + _length), 1, curve: homeEase),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: _a,
      child: AnimatedBuilder(
        animation: _a,
        child: widget.child,
        builder: (_, child) => Transform.translate(offset: Offset(0, 14 * (1 - _a.value)), child: child),
      ),
    );
  }
}
