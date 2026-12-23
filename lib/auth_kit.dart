// =============================================================================
// THE ACCOUNT PAGES (sign in, sign up, finish the profile): the words straight
// on the sky, the form on one narrow card beside them. Clean style only.
// =============================================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'custom_navbar.dart' show CustomNavbar;
import 'home_ambient.dart' show HomeSky, HomeScene;
import 'home_kit.dart';
import 'ui_components.dart' show Pb;

class AuthPage extends StatefulWidget {
  final String title;
  final String text;

  /// Said one under another beside the form; a phone has no room for them.
  final List<(IconData, String)> points;

  /// Right under the words, on a phone too (how much is left to fill in).
  final Widget? under;
  final Widget form;
  final bool narrow;
  final double formWidth;
  final bool navbar;

  /// Runs once when the form is turned down: the card shakes its head.
  final Animation<double>? shake;

  const AuthPage({
    super.key,
    required this.title,
    required this.text,
    required this.form,
    required this.narrow,
    this.points = const [],
    this.under,
    this.formWidth = 440,
    this.navbar = true,
    this.shake,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final GlobalKey _words = GlobalKey();
  final GlobalKey _card = GlobalKey();

  Widget _shaking(Widget child) {
    final s = widget.shake;
    if (s == null) return child;
    return AnimatedBuilder(
      animation: s,
      builder: (_, child) => Transform.translate(offset: Offset(math.sin(s.value * math.pi * 6) * 9 * (1 - s.value), 0), child: child),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = widget.narrow;

    final words = KeyedSubtree(
      key: _words,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: homeEase,
        layoutBuilder: (cur, prev) => Stack(alignment: Alignment.topLeft, children: [...prev, if (cur != null) cur]),
        child: Column(
          key: ValueKey(widget.title),
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            HomeTitle(title: widget.title, text: widget.text, narrow: narrow),
            if (widget.under != null) ...[SizedBox(height: narrow ? 14 : 22), widget.under!],
            if (!narrow && widget.points.isNotEmpty) ...[
              const SizedBox(height: 26),
              for (final (icon, t) in widget.points)
                Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 20, color: HomeInk.skyText),
                      const SizedBox(width: 12),
                      Flexible(child: Text(t, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, color: HomeInk.skyText, height: 1.4))),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );

    final card = KeyedSubtree(
      key: _card,
      child: _shaking(HomeCard(padding: EdgeInsets.all(narrow ? 20 : 28), child: widget.form)),
    );

    final page = HomeSky(
      scene: HomeScene.fantasy,
      blockers: [_words, _card],
      child: LayoutBuilder(
        builder: (context, vp) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: vp.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 28, vertical: narrow ? 22 : 36),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: narrow ? 480 : 1040),
                  child: narrow
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [HomeReveal(child: words), const SizedBox(height: 18), HomeReveal(delayMs: 60, child: card)],
                        )
                      : Row(
                          children: [
                            Expanded(child: HomeReveal(child: words)),
                            const SizedBox(width: 56),
                            SizedBox(width: widget.formWidth, child: HomeReveal(delayMs: 60, child: card)),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Pb.page,
      body: widget.navbar ? Column(children: [const CustomNavbar(), Expanded(child: page)]) : page,
    );
  }
}

/// The name of a field, over it.
class AuthLabel extends StatelessWidget {
  final String text;
  final String? hint;
  const AuthLabel(this.text, {super.key, this.hint});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Flexible(child: Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Pb.text))),
            if (hint != null) ...[
              const SizedBox(width: 6),
              Text(hint!, style: TextStyle(fontSize: 13, color: Pb.muted)),
            ],
          ],
        ),
      );
}

InputDecoration authInput(String hint, IconData icon, {Widget? suffix, bool readOnly = false}) {
  OutlineInputBorder bad() => OutlineInputBorder(borderRadius: Pb.radius, borderSide: BorderSide(color: Pb.ink(Pb.danger)));
  return Pb.input(hint: hint).copyWith(
    prefixIcon: Icon(icon, size: 19, color: Pb.muted),
    prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 42),
    suffixIcon: suffix,
    fillColor: readOnly ? HomeInk.inset : null,
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    errorBorder: bad(),
    focusedErrorBorder: bad(),
    errorStyle: TextStyle(fontSize: 13, color: Pb.ink(Pb.danger)),
  );
}

/// Shows and hides what was typed as a password.
class AuthEye extends StatelessWidget {
  final bool shown;
  final VoidCallback onTap;
  const AuthEye({super.key, required this.shown, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: shown ? 'Ascunde parola' : 'Arată parola',
        splashRadius: 18,
        icon: Icon(shown ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 19, color: Pb.muted),
        onPressed: onTap,
      );
}

/// One of the few things to choose from (student or teacher), with a tick on
/// the one chosen.
class AuthPick extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String text;
  final VoidCallback? onTap;

  const AuthPick({super.key, required this.selected, required this.icon, required this.title, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final green = HomeInk.green;
    return Semantics(
      selected: selected,
      child: HomeTap(
        onTap: onTap ?? () {},
        press: 0.98,
        builder: (h) => AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 13),
          decoration: BoxDecoration(
            color: selected ? HomeInk.solid.withOpacity(0.10) : (h ? HomeInk.hover : HomeInk.hover.withOpacity(0)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? green.withOpacity(0.7) : Pb.inputBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: selected ? green : Pb.muted),
                  const SizedBox(width: 9),
                  Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Pb.text))),
                  AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 160),
                    curve: homeEase,
                    child: Icon(Icons.check_circle, size: 18, color: green),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(text, style: TextStyle(fontSize: 13, color: Pb.muted, height: 1.4)),
            ],
          ),
        ),
      ),
    );
  }
}
