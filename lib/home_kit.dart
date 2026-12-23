import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'clean_kit.dart' show CkAvatar;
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
  Widget build(BuildContext context) => RepaintBoundary(
        child: DecoratedBox(
          decoration: HomeDeco(color: color),
          child: Padding(padding: padding, child: child),
        ),
      );
}

/// The look of a card, for any Container: solid, a thin edge, a soft shadow.
///
/// The shadow is blurred once per theme and then drawn as nine parts (corners
/// as they are, sides stretched): a blur the size of a card, on every frame of
/// a scroll, is the most expensive thing a page like this has.
class HomeDeco extends Decoration {
  final double radius;
  final Color color;
  final Color edge;
  final bool shadow;
  final bool _dark;

  HomeDeco({this.radius = HomeCard.radius, Color? color, Color? edge, this.shadow = true})
      : color = color ?? HomeInk.card,
        edge = edge ?? HomeInk.line,
        _dark = AppColors.isDark;

  RRect _box(Rect r) => RRect.fromRectAndRadius(r, Radius.circular(radius));

  @override
  EdgeInsetsGeometry get padding => const EdgeInsets.all(1);

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) => Path()..addRRect(_box(rect));

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) => _box(Offset.zero & size).contains(position);

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _HomeDecoPainter(this);

  @override
  bool operator ==(Object other) =>
      other is HomeDeco && other.radius == radius && other.color == color && other.edge == edge && other.shadow == shadow && other._dark == _dark;

  @override
  int get hashCode => Object.hash(radius, color, edge, shadow, _dark);
}

class _HomeDecoPainter extends BoxPainter {
  final HomeDeco deco;

  _HomeDecoPainter(this.deco);

  // A stretched shadow needs a card at least as big as the one it was drawn for
  // (its corners would shrink and show past the edges), so a row or a small tile
  // has a smaller one of its own.
  static const double _pad = 72, _core = 164; // how far it reaches past the card, and that card
  static const double _smallPad = 32, _smallCore = 44;
  static final Map<(bool, bool), ui.Image> _images = {};

  static ui.Image _image(bool dark, bool small) => _images[(dark, small)] ??= () {
        final pad = small ? _smallPad : _pad, core = small ? _smallCore : _core;
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        final card = RRect.fromRectAndRadius(
          Rect.fromLTWH(pad, pad, core, core),
          Radius.circular(small ? 14 : HomeCard.radius),
        );
        final tint = dark ? const Color(0xFF05050F) : const Color(0xFF1B3D3A);
        void layer(double y, double sigma, double opacity, [double spread = 0]) => c.drawRRect(
              card.shift(Offset(0, y)).inflate(spread),
              Paint()
                ..color = tint.withOpacity(opacity)
                ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
            );
        if (small) {
          layer(7, 7, dark ? 0.36 : 0.11, -3);
          layer(2, 2, dark ? 0.24 : 0.05, -1);
        } else {
          layer(18, 17, dark ? 0.42 : 0.13, -6);
          layer(5, 5, dark ? 0.26 : 0.06, -1);
        }
        layer(1, 1, dark ? 0.30 : 0.06);
        final side = (pad * 2 + core).round();
        return rec.endRecording().toImageSync(side, side);
      }();

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    if (deco.shadow && rect.shortestSide >= _smallCore) {
      final small = rect.shortestSide < _core;
      final pad = small ? _smallPad : _pad, middle = pad + (small ? _smallCore : _core) / 2;
      canvas.drawImageNine(
        _image(deco._dark, small),
        Rect.fromCenter(center: Offset(middle, middle), width: 4, height: 4),
        rect.inflate(pad),
        Paint()..filterQuality = FilterQuality.low,
      );
    }
    final box = deco._box(rect);
    canvas.drawRRect(box, Paint()..color = deco.color);
    canvas.drawDRRect(box, box.deflate(1), Paint()..color = deco.edge);
  }
}

// ----------------------------------------------------------------- TITLE
/// The top of a page: its name straight on the sky, a line under it, what can
/// be done there, and at most one small card on the right. The same on every
/// screen, a step smaller than the greeting of the home page. A dashboard, where
/// it greets someone by name, has it on a [card].
class HomeTitle extends StatelessWidget {
  final String title;
  final String? text;
  final Widget? above; // a way back, or where the page is
  final List<Widget> actions;
  final Widget? side;
  final double sideWidth;
  final bool narrow;

  /// On a card of its own, as tall as the one beside it, instead of on the sky.
  final bool card;

  const HomeTitle({
    super.key,
    required this.title,
    required this.narrow,
    this.text,
    this.above,
    this.actions = const [],
    this.side,
    this.sideWidth = 320,
    this.card = false,
  });

  @override
  Widget build(BuildContext context) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (above != null) ...[above!, SizedBox(height: narrow ? 10 : 12)],
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontSize: card ? (narrow ? 26 : 34) : (narrow ? 30 : 42),
              fontWeight: FontWeight.w700,
              letterSpacing: card ? (narrow ? -0.6 : -0.9) : (narrow ? -0.7 : -1.2),
              height: 1.12,
              color: card ? HomeInk.text : HomeInk.skyText,
            ),
          ),
        ),
        if (text != null) ...[
          SizedBox(height: narrow ? 8 : 10),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: card ? double.infinity : 560),
            child: Text(
              text!,
              style: TextStyle(fontSize: card ? (narrow ? 15 : 16) : (narrow ? 15.5 : 17), color: card ? HomeInk.muted : HomeInk.skyMuted, height: 1.5),
            ),
          ),
        ],
        if (actions.isNotEmpty) ...[
          SizedBox(height: narrow ? 16 : 20),
          Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
        ],
      ],
    );
    if (card) return _headCard(words, side, sideWidth, narrow);
    if (side == null) return Align(alignment: Alignment.centerLeft, heightFactor: 1, child: words);
    return narrow
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [words, const SizedBox(height: 20), side!])
        : Row(children: [Expanded(child: words), const SizedBox(width: 36), SizedBox(width: sideWidth, child: side)]);
  }
}

/// The card a page starts with; the one beside it is made as tall.
Widget _headCard(Widget child, Widget? side, double sideWidth, bool narrow) {
  final card = HomeCard(
    padding: narrow ? const EdgeInsets.all(18) : const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
    child: Align(alignment: Alignment.centerLeft, heightFactor: 1, child: child),
  );
  if (side == null) return card;
  return narrow
      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [card, const SizedBox(height: 14), side])
      : IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Expanded(child: card), const SizedBox(width: 20), SizedBox(width: sideWidth, child: side)],
          ),
        );
}

/// A small square button with only an icon; what it does is in its tooltip.
class HomeIcon extends StatelessWidget {
  final IconData icon;
  final String tip;
  final VoidCallback? onTap; // null: only drawn (a menu around it takes the tap)
  final Color? color;
  final double size;

  /// Straight on the sky: solid, with an edge.
  final bool onSky;

  const HomeIcon(this.icon, {super.key, required this.tip, required this.onTap, this.color, this.size = 36, this.onSky = false});

  @override
  Widget build(BuildContext context) {
    Widget box(bool h) => Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: onSky ? (h ? Color.alphaBlend(HomeInk.inset, HomeInk.card) : HomeInk.card) : (h ? HomeInk.inset : null),
            borderRadius: BorderRadius.circular(onSky ? 12 : 10),
            border: onSky ? Border.all(color: HomeInk.line) : null,
          ),
          child: Icon(icon, size: size * 0.52, color: color ?? (h ? HomeInk.text : HomeInk.muted)),
        );
    if (onTap == null) return box(false);
    return Tooltip(message: tip, child: HomeTap(label: tip, onTap: onTap!, press: 0.94, builder: box));
  }
}

/// A quiet way back, straight on the sky.
class HomeBack extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const HomeBack({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) => HomeTap(
        onTap: onTap,
        press: 0.97,
        builder: (h) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_back, size: 17, color: h ? HomeInk.skyText : HomeInk.skyMuted),
            const SizedBox(width: 7),
            Text(text, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: h ? HomeInk.skyText : HomeInk.skyMuted, height: 1.3)),
          ],
        ),
      );
}

/// Where a page is: "Probleme / Informatică / Clasa a IX-a", on the sky. The
/// last one is the page itself; the others lead back.
class HomePath extends StatelessWidget {
  final List<(String, String?)> steps; // the words, and the address they lead to

  /// How to get to an address: a link the browser knows, and the tap.
  final Widget Function(String to, Widget child) link;
  final ValueChanged<String> onGo;

  const HomePath(this.steps, {super.key, required this.link, required this.onGo});

  @override
  Widget build(BuildContext context) => Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 2,
        children: [
          for (final (i, (words, to)) in steps.indexed) ...[
            if (i > 0) Padding(padding: const EdgeInsets.symmetric(horizontal: 7), child: Text('/', style: TextStyle(fontSize: 14, color: HomeInk.skyMuted))),
            to == null
                ? Text(words, style: TextStyle(fontSize: 14, color: HomeInk.skyMuted))
                : link(
                    to,
                    HomeTap(
                      onTap: () => onGo(to),
                      builder: (h) => Text(
                        words,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: HomeInk.skyText,
                          decoration: h ? TextDecoration.underline : null,
                          decorationColor: HomeInk.skyText,
                        ),
                      ),
                    ),
                  ),
          ],
        ],
      );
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
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: fg, height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One choice out of a few, side by side; the chosen one is raised.
class HomeSegments extends StatelessWidget {
  final List<String> labels;
  final List<String>? tips; // what a screen reader says, where the label is short
  final List<IconData>? icons;
  final int selected; // -1: none
  final ValueChanged<int> onPick;

  /// Straight on the sky: solid, a little taller.
  final bool onSky;

  /// Only the chosen one keeps its words (icons, on a narrow screen).
  final bool terse;

  const HomeSegments({
    super.key,
    required this.labels,
    required this.selected,
    required this.onPick,
    this.tips,
    this.icons,
    this.onSky = false,
    this.terse = false,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(onSky ? 4 : 3),
        decoration: BoxDecoration(
          color: onSky ? HomeInk.card : HomeInk.inset,
          borderRadius: BorderRadius.circular(onSky ? 14 : 12),
          border: onSky ? Border.all(color: HomeInk.line) : null,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < labels.length; i++) _one(i)]),
        ),
      );

  Widget _one(int i) {
    final sel = i == selected;
    final words = !terse || sel || icons == null;
    return HomeTap(
      label: tips?[i] ?? (words ? null : labels[i]),
      onTap: () => onPick(i),
      builder: (h) {
        // on the solid one the chosen part is green: a raised part wouldn't show
        final ink = sel ? (onSky ? HomeInk.green : HomeInk.text) : (h ? HomeInk.text : HomeInk.muted);
        final part = Container(
          constraints: const BoxConstraints(minWidth: 38),
          alignment: Alignment.center,
          height: onSky ? 38 : 32,
          padding: EdgeInsets.symmetric(horizontal: onSky ? 15 : 11),
          decoration: BoxDecoration(
            color: sel ? (onSky ? HomeInk.green.withOpacity(0.12) : HomeInk.thumb) : (h && onSky ? HomeInk.hover : null),
            borderRadius: BorderRadius.circular(onSky ? 10 : 9),
            border: Border.all(color: sel ? (onSky ? HomeInk.green.withOpacity(0.3) : HomeInk.line) : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icons != null) Icon(icons![i], size: onSky ? 18 : 16, color: ink),
              if (icons != null && words) const SizedBox(width: 7),
              if (words)
                Text(
                  labels[i],
                  style: TextStyle(fontSize: onSky ? 15 : 13.5, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: ink),
                ),
            ],
          ),
        );
        return words ? part : Tooltip(message: labels[i], child: part);
      },
    );
  }
}

/// A word or two in a colour: a difficulty, a kind, a state.
class HomeTag extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool small;

  /// Straight on the sky: solid, with an edge.
  final bool onSky;

  const HomeTag(this.text, this.color, {super.key, this.icon, this.small = false, this.onSky = false});

  @override
  Widget build(BuildContext context) {
    final ink = Pb.ink(color);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10, vertical: small ? 2.5 : 4),
      decoration: BoxDecoration(
        color: onSky ? Color.alphaBlend(color.withOpacity(0.10), HomeInk.card) : color.withOpacity(0.13),
        borderRadius: BorderRadius.circular(8),
        border: onSky ? Border.all(color: HomeInk.line) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: small ? 13 : 14, color: ink), const SizedBox(width: 5)],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: small ? 12 : 12.5, fontWeight: FontWeight.w600, color: ink, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

/// Something to turn on or off, or one of many to choose: a filter, a chapter.
class HomeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? color; // its own; a dot of it before the label, unless there is an icon
  final IconData? icon;
  final int? count; // at 0 the chip fades

  /// Straight on the sky: solid.
  final bool onSky;

  const HomeChip(this.label, {super.key, required this.selected, required this.onTap, this.color, this.icon, this.count, this.onSky = false});

  @override
  Widget build(BuildContext context) {
    final accent = color ?? HomeInk.green;
    final ink = Pb.ink(accent);
    final base = onSky ? HomeInk.card : Colors.transparent;
    Widget chip(bool h) => Container(
          padding: EdgeInsets.symmetric(horizontal: onSky ? 13 : 11, vertical: onSky ? 8 : 6.5),
          decoration: BoxDecoration(
            color: selected ? Color.alphaBlend(accent.withOpacity(0.13), base) : (h ? Color.alphaBlend(HomeInk.hover, base) : base),
            borderRadius: BorderRadius.circular(onSky ? 12 : 10),
            border: Border.all(color: selected ? accent.withOpacity(0.55) : HomeInk.line),
          ),
          child: Opacity(
            opacity: count == 0 && !selected ? 0.45 : 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14.5, color: selected || color != null ? ink : HomeInk.muted),
                  const SizedBox(width: 6),
                ] else if (color != null) ...[
                  Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? ink : HomeInk.text, height: 1.3),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text('$count', style: TextStyle(fontSize: 12.5, color: selected ? ink : HomeInk.muted, fontFeatures: homeDigits)),
                ],
              ],
            ),
          ),
        );
    return onTap == null ? chip(false) : HomeTap(onTap: onTap!, press: 0.97, builder: chip);
  }
}

/// How far along, as a thin round bar.
class HomeProgress extends StatelessWidget {
  final double value;
  final Color? color;
  final double height;

  const HomeProgress(this.value, {super.key, this.color, this.height = 8});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          minHeight: height,
          backgroundColor: HomeInk.inset,
          color: color ?? HomeInk.green,
        ),
      );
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

/// Someone's photo and name on a card, with a smaller one beside it.
class HomeWho extends StatelessWidget {
  final String name;
  final String image;
  final Color color;
  final String? text;
  final List<Widget> tags;
  final List<Widget> actions;
  final Widget? above;
  final Widget? side;
  final double sideWidth;
  final bool narrow;
  final VoidCallback? onPhoto; // their own photo, that they can change
  final bool uploading;

  const HomeWho({
    super.key,
    required this.name,
    required this.image,
    required this.color,
    required this.narrow,
    this.text,
    this.tags = const [],
    this.actions = const [],
    this.above,
    this.side,
    this.sideWidth = 340,
    this.onPhoto,
    this.uploading = false,
  });

  @override
  Widget build(BuildContext context) {
    final face = Stack(
      alignment: Alignment.bottomRight,
      children: [
        CkAvatar(name: name, image: image, size: narrow ? 76 : 108, color: color),
        if (onPhoto != null)
          Tooltip(
            message: 'Schimbă poza',
            child: HomeTap(
              label: 'Schimbă poza',
              press: 0.94,
              onTap: () {
                if (!uploading) onPhoto!();
              },
              builder: (h) => Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: HomeInk.solid, shape: BoxShape.circle, border: Border.all(color: HomeInk.card, width: 3)),
                child: uploading
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 16),
              ),
            ),
          ),
      ],
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            name,
            style: TextStyle(fontSize: narrow ? 24 : 34, fontWeight: FontWeight.w700, letterSpacing: narrow ? -0.5 : -0.9, height: 1.12, color: HomeInk.text),
          ),
        ),
        if (text != null && text!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(text!, style: TextStyle(fontSize: narrow ? 15 : 16, color: HomeInk.muted, height: 1.45)),
        ],
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: tags),
        ],
        if (actions.isNotEmpty && !narrow) ...[const SizedBox(height: 16), Wrap(spacing: 10, runSpacing: 10, children: actions)],
      ],
    );
    final who = Row(children: [face, SizedBox(width: narrow ? 14 : 24), Expanded(child: words)]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (above != null) ...[Align(alignment: Alignment.centerLeft, child: above!), SizedBox(height: narrow ? 12 : 16)],
        _headCard(
          narrow && actions.isNotEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [who, const SizedBox(height: 16), Wrap(spacing: 10, runSpacing: 10, children: actions)],
                )
              : who,
          side,
          sideWidth,
          narrow,
        ),
      ],
    );
  }
}
