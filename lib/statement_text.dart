import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import 'design_system.dart';
import 'statement.dart';

// =============================================================================
// A STATEMENT'S TEXT, AS WRITTEN
//   Draws the markup of statement.dart: formulas typeset (matrices, fractions,
//   integrals), code in monospace, bullets and lettered parts lined up. Put it
//   in a SelectionArea to let the text be copied.
// =============================================================================

class StatementText extends StatelessWidget {
  final String text;
  final double fontSize;
  final double height;
  final Color? color;
  final FontWeight? weight;

  /// As on an exam sheet: black on white in the papers' faces (Arimo sets like
  /// their Arial, Cousine Bold like their Courier New), the lines justified,
  /// code without a box. The same in the dark theme: paper is white.
  final bool paper;

  const StatementText(this.text, {super.key, this.fontSize = 15.5, this.height = 1.7, this.color, this.weight, this.paper = false});

  static const Color ink = Color(0xFF111111);

  /// Code on the sheet, at the size of the text around it.
  static TextStyle paperCode(double size, {double? height}) =>
      TextStyle(fontFamily: 'Cousine', fontWeight: FontWeight.w700, fontSize: size, height: height, color: ink, letterSpacing: 0);

  @override
  Widget build(BuildContext context) {
    final blocks = Markup.blocks(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, b) in blocks.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 8), child: _block(b)),
      ],
    );
  }

  TextStyle get _style => paper
      ? TextStyle(fontFamily: 'Arimo', fontSize: fontSize, height: height, color: ink, fontWeight: weight, letterSpacing: 0)
      : TextStyle(fontSize: fontSize, height: height, color: color ?? Pb.text, fontWeight: weight);

  Widget _block(StatementBlock b) {
    switch (b.kind) {
      case BlockKind.prose:
        return line(b.text, _style, paper: paper);
      case BlockKind.math:
        return Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _tex(b.text, _style, display: true),
          ),
        );
      case BlockKind.code:
        if (paper) {
          return Padding(
            padding: const EdgeInsets.only(left: 24),
            child: FitLines(b.text, style: paperCode(fontSize * 0.95, height: 1.3)),
          );
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(color: Pb.codeBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: Pb.border)),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(b.text, style: Pb.mono(fontSize - 1.5, color: Pb.text)),
          ),
        );
      case BlockKind.figure:
        return StatementFigure(b.text, size: b.figureSize, paper: paper);
      case BlockKind.bullets:
      case BlockKind.parts:
        final parts = b.kind == BlockKind.parts;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in b.items.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: parts ? 28 : 18,
                      child: parts
                          ? Text(b.labels[i], style: _style.copyWith(fontWeight: FontWeight.w700, color: paper ? ink : Pb.primary))
                          : Padding(
                              padding: EdgeInsets.only(top: fontSize * height / 2 - 3, left: 4),
                              child: Container(width: 6, height: 6, decoration: BoxDecoration(color: paper ? ink : Pb.primary, shape: BoxShape.circle)),
                            ),
                    ),
                    Expanded(child: line(item, _style, paper: paper)),
                  ],
                ),
              ),
          ],
        );
    }
  }

  /// One run of prose, its formulas and code inline.
  static Widget line(String text, TextStyle style, {bool paper = false}) {
    final size = style.fontSize ?? 15.5;
    return Text.rich(
      textAlign: paper ? TextAlign.justify : null,
      TextSpan(
        style: style,
        children: [
          for (final s in Markup.spans(text))
            switch (s.kind) {
              SpanKind.text => TextSpan(text: s.text),
              SpanKind.bold => TextSpan(text: s.text, style: const TextStyle(fontWeight: FontWeight.w700)),
              SpanKind.code when paper => TextSpan(text: s.text, style: paperCode(size * 0.95)),
              SpanKind.code => TextSpan(
                  text: s.text,
                  style: Pb.mono(size * 0.9, color: Pb.inlineCode, height: style.height ?? 1.6).copyWith(backgroundColor: Pb.codeChip),
                ),
              SpanKind.tex => WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: _tex(s.text, style)),
            },
        ],
      ),
    );
  }

  static Widget _tex(String tex, TextStyle style, {bool display = false}) => Math.tex(
        tex,
        mathStyle: display ? MathStyle.display : MathStyle.text,
        textStyle: style.copyWith(fontSize: (style.fontSize ?? 15.5) * 1.08, height: 1),
        onErrorFallback: (_) => Text(tex, style: Pb.mono((style.fontSize ?? 15.5) * 0.9, color: style.color)),
      );
}

/// A figure of the statement, where the text puts it: at its own size, made
/// smaller when the column is narrower, never larger. With its size known its
/// place is kept while it loads, so nothing below it jumps (or is measured
/// short on a printed page). Figures are drawn on white: on the page they sit
/// on a white card, in the dark theme too.
class StatementFigure extends StatelessWidget {
  final String asset;
  final (double, double)? size;
  final bool paper;

  const StatementFigure(this.asset, {super.key, this.size, this.paper = false});

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const SizedBox.shrink());
    final s = size;
    Widget fig = s == null
        ? image
        : ConstrainedBox(
            constraints: BoxConstraints(maxWidth: s.$1),
            child: AspectRatio(aspectRatio: s.$1 / s.$2, child: image),
          );
    if (!paper) {
      fig = Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Pb.border)),
        child: fig,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(alignment: paper ? Alignment.center : Alignment.centerLeft, child: fig),
    );
  }
}

/// Lines that must be seen whole (an example's data, code on the sheet): at
/// their size when they fit, made smaller when one is too long, and wrapped
/// once they would be smaller than [minScale] of it. Nothing is cut or hidden
/// behind a scroll, which a printed page couldn't scroll anyway.
///
/// Give [width] when the lines sit inside an IntrinsicHeight (a LayoutBuilder
/// can't be measured there); without it the width is the one available.
class FitLines extends StatelessWidget {
  final String text;
  final TextStyle style;
  final double? width;
  final double minScale;

  const FitLines(this.text, {super.key, required this.style, this.width, this.minScale = 0.72});

  /// The font size [text] is drawn at in [width].
  static double sizeFor(String text, TextStyle style, double width, TextScaler scaler, {double minScale = 0.72}) {
    final size = style.fontSize ?? 14;
    if (!width.isFinite || width <= 0) return size;
    final p = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, textScaler: scaler)..layout();
    final natural = p.width;
    p.dispose();
    if (natural <= width) return size;
    final s = width / natural * 0.995; // a hair under, so rounding can't wrap it
    return size * (s < minScale ? minScale : s);
  }

  Widget _at(BuildContext context, double w) {
    final t = text.isEmpty ? ' ' : text;
    final size = sizeFor(t, style, w, MediaQuery.textScalerOf(context), minScale: minScale);
    return Text(t, style: style.copyWith(fontSize: size));
  }

  @override
  Widget build(BuildContext context) =>
      width != null ? _at(context, width!) : LayoutBuilder(builder: (context, c) => _at(context, c.maxWidth));
}
