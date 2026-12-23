import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import 'theme_manager.dart';

// =============================================================================
// FROM DAY TO NIGHT AND BACK
//   ThemeManager.toggleTheme changes every colour of the app in one frame. This
//   makes it an evening (or a morning) instead:
//
//   * the sky goes through it for real: the sun sets behind the hills, the
//     horizon burns, the stars come out and the moon rises on the other side (and
//     in the morning the moon sets where the sun did). All of that is
//     painted from one number, DayNight.night (sky_backdrop, home_ambient);
//   * everything else (cards, texts, the bar) melts from one look into the
//     other: a ThemeFade keeps a picture of its child as it was and lets it fade
//     over the new one.
//
//   The rebuild with the new colours happens under that picture, before the clock
//   starts, so its cost is never seen as a jump.
// =============================================================================
class DayNight {
  /// 0 by day, 1 by night, between them while one turns into the other.
  static final ValueNotifier<double> night = ValueNotifier(ThemeManager.isDark ? 1 : 0);

  /// How much of the old look of the pages is gone (1: all of it).
  static final ValueNotifier<double> fade = ValueNotifier(1);

  static final ValueNotifier<bool> changing = ValueNotifier(false);

  /// Which of the two is on the way: the sky turns to the right in both, so what
  /// sets does it on the right and what rises does it on the left. Turned back half
  /// way, a change goes back over its own way.
  static bool morning = false;

  /// Without the animations of the background, the sky changes its colours too,
  /// but nothing travels across it.
  static bool calm = false;

  /// The skies on the screen: each says where it is (null: not seen now).
  static final Set<Rect? Function()> skies = {};

  static const Duration full = Duration(milliseconds: 3200);
  static const Duration plain = Duration(milliseconds: 700); // pages without a sky
  static const Duration still = Duration(milliseconds: 450); // animations off

  /// For the small things that only change a colour or two (AnimatedContainer).
  static const Duration soft = Duration(milliseconds: 900);

  static final Set<_ThemeFadeState> _faders = {};
  static Ticker? _clock;
  static double _from = 0, _to = 0;
  static Duration _length = full;

  /// To be called before anything is drawn: the theme may have been changed
  /// without an animation (read from the preferences at the start).
  static void settle() {
    if (changing.value) return;
    final now = ThemeManager.isDark ? 1.0 : 0.0;
    if (night.value != now) night.value = now;
  }

  /// The first pictures of a page cost more than the others: the browser makes the
  /// effects they need. Asked for once in a quiet moment, they are ready later.
  static void rehearse() {
    if (changing.value) return;
    for (final f in _faders) {
      for (final (_, image) in f._pictures()) {
        image.dispose();
      }
    }
  }

  /// ThemeManager calls this just before the colours change.
  static void begin() {
    settle();
    final reduced = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    calm = reduced || !ThemeManager.motionNotifier.value;
    final sky = skies.any((where) => where() != null);
    for (final f in _faders) {
      f._keep();
    }
    _clock?.dispose();
    _clock = null;
    _from = night.value;
    _to = ThemeManager.isDark ? 0 : 1;
    if (_from == 0 || _from == 1) morning = _from == 1;
    final way = (_to - _from).abs().clamp(0.35, 1.0);
    _length = (calm ? still : (sky ? full : plain)) * way;
    fade.value = 0;
    changing.value = true;
    // the next frame builds the new look; the clock starts after it
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!changing.value || _clock != null) return;
      _clock = Ticker(_tick)..start();
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  static void _tick(Duration e) {
    final p = (e.inMicroseconds / _length.inMicroseconds).clamp(0.0, 1.0).toDouble();
    if (p >= 1) {
      _clock?.dispose();
      _clock = null;
      night.value = _to;
      fade.value = 1;
      changing.value = false;
      return;
    }
    night.value = _from + (_to - _from) * Curves.easeInOutSine.transform(p);
    // with a sky, the cards wait for the light to turn
    final wait = _length > plain ? 0.10 : 0.0, end = _length > plain ? 0.70 : 1.0;
    fade.value = Curves.easeInOutSine.transform(((p - wait) / (end - wait)).clamp(0.0, 1.0).toDouble());
  }
}

/// A part of [t]'s way, from [a] to [b], as 0 to 1, soft at both ends.
double span(double t, double a, double b) {
  final k = ((t - a) / (b - a)).clamp(0.0, 1.0).toDouble();
  return k * k * (3 - 2 * k);
}

/// Can give a picture of a part of itself: every pixel comes back from the
/// graphics card, so only what is needed is asked for.
class _Keeper extends SingleChildRenderObjectWidget {
  const _Keeper({super.key, super.child});
  @override
  _RenderKeeper createRenderObject(BuildContext context) => _RenderKeeper();
}

class _RenderKeeper extends RenderRepaintBoundary {
  ui.Image keep(Rect part, double dense) => (layer! as OffsetLayer).toImageSync(part, pixelRatio: dense);
}

/// Melts its child from the old theme into the new one (see above).
class ThemeFade extends StatefulWidget {
  const ThemeFade({super.key, required this.child, this.aroundSky = false});
  final Widget child;

  /// The child has skies in it: the picture of the old look leaves them out, they
  /// change by themselves (and what stands on them has its own ThemeFade).
  final bool aroundSky;

  @override
  State<ThemeFade> createState() => _ThemeFadeState();
}

class _ThemeFadeState extends State<ThemeFade> {
  final GlobalKey _edge = GlobalKey();
  List<(Rect, ui.Image)> _old = const [];

  @override
  void initState() {
    super.initState();
    DayNight._faders.add(this);
    DayNight.changing.addListener(_onChanging);
  }

  @override
  void dispose() {
    DayNight._faders.remove(this);
    DayNight.changing.removeListener(_onChanging);
    _drop();
    super.dispose();
  }

  void _drop() {
    final old = _old;
    _old = const [];
    if (old.isEmpty) return;
    // the frame on the screen may still be using them
    SchedulerBinding.instance.addPostFrameCallback((_) {
      for (final (_, image) in old) {
        image.dispose();
      }
    });
  }

  void _onChanging() {
    if (DayNight.changing.value || _old.isEmpty || !mounted) return;
    setState(_drop);
  }

  void _keep() {
    final kept = _pictures();
    if (kept.isEmpty) return;
    setState(() {
      _drop();
      _old = kept;
    });
  }

  /// The child as it is on the screen now, in as few pixels as will do.
  List<(Rect, ui.Image)> _pictures() {
    if (!mounted || !TickerMode.getNotifier(context).value) return const [];
    final box = _edge.currentContext?.findRenderObject();
    if (box is! _RenderKeeper || !box.attached || !box.hasSize || box.size.isEmpty) return const [];
    final size = box.size;
    // sharp, but never more than a big screen's worth of pixels
    final dense = math.min(MediaQuery.devicePixelRatioOf(context), math.sqrt(7e6 / (size.width * size.height)));
    var parts = [Offset.zero & size];
    if (widget.aroundSky) {
      // the page without its sky: the bar above it, what is under it or beside it
      final corner = box.localToGlobal(Offset.zero);
      for (final where in DayNight.skies) {
        final r = where()?.shift(-corner);
        if (r == null) continue;
        parts = [
          for (final p in parts)
            if (!p.overlaps(r))
              p
            else ...[
              Rect.fromLTRB(p.left, p.top, p.right, r.top),
              Rect.fromLTRB(p.left, r.bottom, p.right, p.bottom),
              Rect.fromLTRB(p.left, math.max(p.top, r.top), r.left, math.min(p.bottom, r.bottom)),
              Rect.fromLTRB(r.right, math.max(p.top, r.top), p.right, math.min(p.bottom, r.bottom)),
            ],
        ];
      }
    }
    final kept = <(Rect, ui.Image)>[];
    try {
      for (final p in parts) {
        if (p.width >= 1 && p.height >= 1) kept.add((p, box.keep(p, dense)));
      }
    } catch (_) {
      // not drawn yet: this part changes at once
    }
    return kept;
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    return _Keeper(
      key: _edge,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          RepaintBoundary(child: widget.child),
          if (old.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(child: CustomPaint(painter: _OldLook(old))),
              ),
            ),
        ],
      ),
    );
  }
}

class _OldLook extends CustomPainter {
  _OldLook(this.kept) : super(repaint: DayNight.fade);
  final List<(Rect, ui.Image)> kept;

  @override
  void paint(Canvas canvas, Size size) {
    final left = 1 - DayNight.fade.value;
    if (left <= 0) return;
    final paint = Paint()
      ..filterQuality = FilterQuality.low
      ..color = Colors.white.withOpacity(left);
    for (final (part, image) in kept) {
      canvas.drawImageRect(image, Offset.zero & Size(image.width.toDouble(), image.height.toDouble()), part, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OldLook old) => old.kept != kept;
}
