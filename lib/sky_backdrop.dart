import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'app_colors.dart';
import 'day_night.dart';
import 'sky_life.dart';

// =============================================================================
// THE LANDSCAPE BEHIND THE PAGES
//   assets/images/background.jpg, coloured for the time of day: a deeper sky and
//   a low sun in light, a violet-blue night with stars in dark. What moves in it
//   (the moon, clouds, birds, armies) is in sky_life.dart and home_ambient.dart.
//
//   All of it (picture, colours, stars, halos) is drawn once into a single image
//   of the screen's size, so a frame costs one image copy, however much there is
//   in the sky. It is drawn again only for another size or another theme.
//
//   While the day turns into night (day_night.dart) both of them are there, one
//   over the other, with the sunset between: _DuskPainter.
// =============================================================================
class SkyBackdrop extends StatefulWidget {
  const SkyBackdrop({super.key});

  static const String asset = 'assets/images/background.jpg';

  @override
  State<SkyBackdrop> createState() => _SkyBackdropState();
}

class _SkyBackdropState extends State<SkyBackdrop> {
  static ui.Image? _picture; // the decoded landscape, shared by every page

  // The day and the night of this screen, drawn when first needed and kept for the
  // next page (it opens with the sky there) and for the next change of the theme.
  static final Map<_Look, ui.Image> _looks = {};
  static Size _looksSize = Size.zero;
  static double _looksScale = 0;

  ui.Image? _shown;
  bool _shownDark = false;
  bool _arrived = _picture == null; // fade in only when it comes after the page
  Timer? _resize;

  // only while the day turns into night or back
  ui.Image? _bare, _night;

  // The first sunset needs the other picture and a few effects this browser has
  // not made yet. They are made while nothing happens, so the click finds them.
  static bool _warm = false;
  bool _rehearsing = false;
  Timer? _soon;

  @override
  void initState() {
    super.initState();
    if (_picture == null) _load();
    DayNight.changing.addListener(_onChanging);
  }

  void _onChanging() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _resize?.cancel();
    _soon?.cancel();
    DayNight.changing.removeListener(_onChanging);
    _shown?.dispose();
    _dropDusk();
    super.dispose();
  }

  void _load() {
    final stream = const AssetImage(SkyBackdrop.asset).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      _picture ??= info.image.clone();
      info.dispose();
      stream.removeListener(listener);
      if (mounted) setState(() {});
    }, onError: (e, _) {
      stream.removeListener(listener);
      debugPrint('iMeditatii: nu găsesc ${SkyBackdrop.asset} (verifică pubspec.yaml): $e');
    });
    stream.addListener(listener);
  }

  /// Another picture in the place of [old], for as long as this page needs it.
  ui.Image _swap(ui.Image? old, ui.Image now) {
    if (old != null && old.isCloneOf(now)) return old;
    _later(old);
    return now.clone();
  }

  void _later(ui.Image? old) {
    // the frame on the screen may still be using it
    if (old != null) SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  static bool _has(Size size, double scale, _Look look) => _looksSize == size && _looksScale == scale && _looks[look] != null;

  static _Look _of(bool dark) => dark ? _Look.night : _Look.day;

  static ui.Image _look(Size size, double scale, _Look look) {
    if (_looksSize != size || _looksScale != scale) {
      for (final i in _looks.values) {
        i.dispose();
      }
      _looks.clear();
      _looksSize = size;
      _looksScale = scale;
    }
    return _looks[look] ??= () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(scale);
      paintLandscape(canvas, size, _picture!, dark: look == _Look.night, sun: look != _Look.bare);
      final picture = recorder.endRecording();
      final image = picture.toImageSync((size.width * scale).round(), (size.height * scale).round());
      picture.dispose();
      return image;
    }();
  }

  void _prepare(Size size, double scale) {
    if (_soon != null || (_warm && _Look.values.every((l) => _has(size, scale, l)))) return;
    _soon = Timer(const Duration(milliseconds: 3500), _prepareNext);
  }

  /// One picture at a time, with a pause after it, then the rehearsal.
  void _prepareNext() {
    _soon = null;
    if (!mounted || DayNight.changing.value) return;
    for (final l in _Look.values) {
      if (_looks[l] != null) continue;
      _look(_looksSize, _looksScale, l);
      _soon = Timer(const Duration(milliseconds: 600), _prepareNext);
      return;
    }
    if (_warm) return;
    _warm = true;
    DayNight.rehearse();
    // a sunset for one frame, with the landscape over it
    setState(() => _rehearsing = true);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _rehearsing = false);
    });
  }

  void _dropDusk() {
    _later(_bare);
    _later(_night);
    _bare = _night = null;
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark;
    return LayoutBuilder(builder: (context, box) {
      final size = box.biggest;
      if (_picture != null && !size.isEmpty) {
        // past the picture's own pixels there is nothing sharper to draw
        final ratio = MediaQuery.devicePixelRatioOf(context);
        final scale = math.min(ratio, math.max(1.0, 2048 / size.width));
        if (DayNight.changing.value) {
          _bare = _swap(_bare, _look(size, scale, _Look.bare));
          _night = _swap(_night, _look(size, scale, _Look.night));
          _shown = _swap(_shown, _look(size, scale, _of(dark)));
          _shownDark = dark;
          return CustomPaint(size: size, painter: _DuskPainter(_bare!, _night!));
        }
        _resize?.cancel();
        if (_shown != null && _shownDark == dark && !_has(size, scale, _of(dark))) {
          // the window is being resized: stretch what is there, draw when it stops
          _resize = Timer(const Duration(milliseconds: 160), () {
            if (mounted) setState(() => _look(size, scale, _of(dark)));
          });
        } else {
          _shown = _swap(_shown, _look(size, scale, _of(dark)));
          _shownDark = dark;
          _prepare(size, scale);
        }
      }
      _dropDusk();
      if (_rehearsing && _shown != null && _looks.length == _Look.values.length) {
        return CustomPaint(size: size, painter: _DuskPainter(_looks[_Look.bare]!, _looks[_Look.night]!, at: 0.42, under: _shown));
      }
      final image = _shown;
      final view = image == null
          ? const SizedBox.expand()
          : RawImage(image: image, fit: BoxFit.fill, width: size.width, height: size.height, filterQuality: FilterQuality.low);
      if (image != null && !_arrived) return view;
      // until the landscape comes: its colours, so the page opens on a sky
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [Color(0xFF14142C), Color(0xFF232450), Color(0xFF37386A), Color(0xFF26334A), Color(0xFF161F2C)]
                : const [Color(0xFFBFDDF5), Color(0xFFD6EAF8), Color(0xFFE3F0F4), Color(0xFFB9D59A), Color(0xFF7DA873)],
            stops: const [0, 0.34, 0.65, 0.69, 1],
          ),
        ),
        child: _arrived
            ? AnimatedOpacity(
                opacity: image == null ? 0 : 1,
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOut,
                onEnd: () => setState(() => _arrived = false),
                child: view,
              )
            : view,
      );
    });
  }
}

/// The pictures of a screen: the day, the night, and the day without the light of its
/// sun, for when the sun moves (day_night.dart) and takes the light with it.
enum _Look { day, night, bare }

/// Where the sun is, as a part of the screen. (The moon moves: sky_life.dart.)
const Offset _daySun = Offset(0.80, 0.10);

void paintLandscape(Canvas canvas, Size size, ui.Image picture, {required bool dark, bool sun = true}) {
  final all = Offset.zero & size;
  final fitted = applyBoxFit(BoxFit.cover, Size(picture.width.toDouble(), picture.height.toDouble()), size);
  final source = Alignment.bottomCenter
      .inscribe(fitted.source, Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()));
  // where the hills begin on this screen (0.67 of the picture)
  final horizon =
      ((picture.height * 0.67 - source.top) / source.height).clamp(0.2, 0.9).toDouble();

  // more colour in the watercolour than the file has
  canvas.drawImageRect(
    picture,
    source,
    all,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = ColorFilter.matrix(_saturation(dark ? 1.0 : 1.32)),
  );

  Paint sky(List<Color> colors, List<double> stops, BlendMode mode) => Paint()
    ..blendMode = mode
    ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), colors, stops);

  if (!dark) {
    canvas.drawRect(
      all,
      sky(
        const [Color(0xFFBFDFF8), Color(0xFFDDEFFB), Color(0xFFFFF6E6), Color(0xFFFFFFFF), Color(0xFFE9F3E2)],
        [0, horizon * 0.5, horizon * 0.94, math.min(1, horizon + 0.06), 1],
        BlendMode.multiply,
      ),
    );
    if (sun) _daylight(canvas, size, sunAt(size, 0), 1);
    return;
  }

  canvas.drawRect(
    all,
    sky(
      const [Color(0xFF14142C), Color(0xFF232450), Color(0xFF3D3B73), Color(0xFF39476F), Color(0xFF1C2541)],
      [0, horizon * 0.5, horizon * 0.97, math.min(1, horizon + 0.05), 1],
      BlendMode.multiply,
    ),
  );

  // stars: always the same ones, thinner towards the horizon
  final rnd = math.Random(27);
  final count = (size.width * size.height / 7800).round().clamp(60, 260).toInt();
  for (var i = 0; i < count; i++) {
    final x = rnd.nextDouble() * size.width;
    final up = math.pow(rnd.nextDouble(), 1.35).toDouble();
    final y = up * size.height * horizon * 0.92;
    final big = rnd.nextDouble();
    final light = (0.25 + rnd.nextDouble() * 0.6) * (1 - 0.75 * up);
    final color = big > 0.7 ? const Color(0xFFCFD6FF) : const Color(0xFFF4F1FF);
    canvas.drawCircle(Offset(x, y), big > 0.94 ? 1.5 : (big > 0.7 ? 1.05 : 0.7), Paint()..color = color.withOpacity(light));
  }

}

/// The light around the sun of the day.
void _daylight(Canvas canvas, Size size, Offset sun, double strength) {
  if (strength <= 0) return;
  const color = Color(0xFFFFF4D2);
  final radius = size.height * 0.62;
  canvas.drawCircle(
    sun,
    radius,
    Paint()
      ..shader = ui.Gradient.radial(
        sun,
        radius,
        [color.withOpacity(0.85 * strength), color.withOpacity(0.272 * strength), color.withOpacity(0)],
        const [0, 0.38, 1],
      ),
  );
}

/// Where the sun is while the day ends: from its place, over to the right and
/// down behind the hills. In the [morning] it comes up on the left, where the moon
/// isn't, and goes over the sky to its place.
Offset sunAt(Size size, double night, {bool morning = false}) {
  final a = span(night, 0, morning ? 0.70 : 0.62) * math.pi / 2;
  final from = Offset(size.width * _daySun.dx, size.height * _daySun.dy);
  final x = size.width * (morning ? riseSide : _daySun.dx + 0.07), y = skylineAt(size, x) + sunRadius(size) * 1.5;
  return Offset(from.dx + (x - from.dx) * math.sin(a), from.dy + (y - from.dy) * (1 - math.cos(a)));
}

double sunRadius(Size size) => moonRadius(size) * 1.2;

/// Day and night over each other, and what is between them: the sun going down
/// behind the hills, the horizon on fire, the light of it on the grass.
class _DuskPainter extends CustomPainter {
  _DuskPainter(this.bare, this.night, {this.at, this.under}) : super(repaint: DayNight.night);
  final ui.Image bare, night;

  // a rehearsal: at a moment of its own, and hidden by the picture it is under
  final double? at;
  final ui.Image? under;

  @override
  void paint(Canvas canvas, Size size) {
    _paint(canvas, size);
    final cover = under;
    if (cover == null) return;
    paintMoon(canvas, size, moonAtRest, fade: 0.9, rise: 0.8);
    canvas.drawImageRect(
      cover,
      Offset.zero & Size(cover.width.toDouble(), cover.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  void _paint(Canvas canvas, Size size) {
    final n = at ?? DayNight.night.value, all = Offset.zero & size;
    void picture(ui.Image image, double light) {
      if (light <= 0) return;
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        all,
        Paint()
          ..filterQuality = FilterQuality.low
          ..color = Colors.white.withOpacity(light),
      );
    }

    if (DayNight.calm && at == null) {
      picture(bare, 1);
      _daylight(canvas, size, sunAt(size, 0), 1);
      picture(night, n);
      return;
    }

    final sun = sunAt(size, n, morning: DayNight.morning), r = sunRadius(size);
    final horizon = skylineAt(size, sun.dx);
    picture(bare, 1);
    _daylight(canvas, size, sun, 1 - span(n, 0.26, 0.62));
    picture(night, span(n, 0.24, 0.96));

    // the colours of the evening: strongest when the sun touches the hills
    final glow = math.pow(math.sin(math.pi * ((n - 0.06) / 0.86).clamp(0.0, 1.0)), 1.2).toDouble();
    if (glow <= 0.001) return;
    Color c(int rgb, double a) => Color(0xFF000000 | rgb).withOpacity((a * glow).clamp(0.0, 1.0).toDouble());
    final low = horizon / size.height;
    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [c(0x3B3F86, 0.42), c(0x8A5AA0, 0.50), c(0xE8758A, 0.62), c(0xFFA35C, 0.80), c(0xFFB46E, 0.38), c(0x8C4A5C, 0.17), c(0x3A2A55, 0.20)],
          [0, low * 0.42, low * 0.74, low * 0.97, math.min(0.96, low + 0.015), math.min(0.97, low + 0.12), 1],
        ),
    );
    final wide = size.longestSide * 0.62;
    canvas.drawRect(
      all,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          Offset(sun.dx, math.min(sun.dy, horizon + r)),
          wide,
          [c(0xFFC86E, 0.62), c(0xFF8A4A, 0.26), c(0xFF5E50, 0.08), c(0xFF5E50, 0)],
          const [0, 0.16, 0.48, 1],
        ),
    );

    // the sun itself, behind the hills
    final up = span(n, 0, 0.10);
    if (up > 0 && sun.dy - r < horizon + r * 2) {
      final red = span(n, 0.2, 0.55);
      canvas.save();
      canvas.clipPath(skyAbove(size));
      canvas.drawCircle(
        sun,
        r,
        Paint()
          ..shader = ui.Gradient.radial(sun, r, [
            Color.lerp(const Color(0xFFFFFDF0), const Color(0xFFFFE9A8), red)!.withOpacity(up),
            Color.lerp(const Color(0xFFFFF3C4), const Color(0xFFFFB454), red)!.withOpacity(up),
            Color.lerp(const Color(0xFFFFE79A), const Color(0xFFFF7F45), red)!.withOpacity(up),
            Color.lerp(const Color(0xFFFFE79A), const Color(0xFFFF7F45), red)!.withOpacity(0),
          ], const [0, 0.6, 0.93, 1]),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DuskPainter old) => old.bare != bare || old.night != night;
}

List<double> _saturation(double s) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  final k = 1 - s;
  return [
    r * k + s, g * k, b * k, 0, 0, //
    r * k, g * k + s, b * k, 0, 0, //
    r * k, g * k, b * k + s, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

// =============================================================================
// A CLOCK FOR SCENES
//   While a Ticker runs, Flutter draws the whole page again at every refresh of
//   the screen (60, 144 times a second), also when nothing on it has changed.
//   This one asks for a frame only when it is time for the next one, so a scene
//   that moves 30 times a second costs 30 frames and the rest stay free for
//   scrolling and typing. In a hidden tab no frame comes, so it waits.
// =============================================================================
class PacedTicker {
  PacedTicker(this._onTick, {this.wait = const Duration(milliseconds: 26)});

  final void Function(Duration elapsed) _onTick;

  /// How long to rest after a frame; the next one comes at the refresh after it
  /// (26 ms: every second refresh at 60 Hz, every fourth at 144 Hz).
  Duration wait;

  bool _active = false;
  bool _muted = false;
  Timer? _rest;
  int? _frameId;
  Duration? _start;

  bool get isActive => _active;

  void start() {
    if (_active) return;
    _active = true;
    _start = null;
    _ask();
  }

  void stop() {
    _active = false;
    _cancel();
  }

  /// A page under another one: nothing moves until it is seen again.
  set muted(bool value) {
    if (value == _muted) return;
    _muted = value;
    if (_muted) {
      _cancel();
    } else if (_active) {
      _ask();
    }
  }

  void dispose() => stop();

  void _cancel() {
    _rest?.cancel();
    _rest = null;
    if (_frameId != null) SchedulerBinding.instance.cancelFrameCallbackWithId(_frameId!);
    _frameId = null;
  }

  void _ask() {
    if (!_active || _muted || _frameId != null) return;
    _frameId = SchedulerBinding.instance.scheduleFrameCallback((now) {
      _frameId = null;
      _start ??= now;
      _onTick(now - _start!);
      if (_active && !_muted) _rest = Timer(wait, _ask);
    });
  }
}
