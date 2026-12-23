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
//   warm horizon in light, a violet-blue night with stars in dark. What moves in it
//   (the sun, the moon, clouds, birds, armies) is in sky_life.dart and home_ambient.dart.
//
//   All of it (picture, colours, stars, halos) is drawn once into a single image
//   of the screen's size, so a frame costs one image copy, however much there is
//   in the sky. It is drawn again only for another size or another theme.
//
//   While the day turns into night (day_night.dart) both of them are there, one
//   over the other, with the sunset between: _DuskPainter.
// =============================================================================
class SkyBackdrop extends StatefulWidget {
  const SkyBackdrop({super.key, this.sun});

  /// Where on its way the sun is now, for the evening to burn around it.
  final double Function()? sun;

  static const String asset = 'assets/images/background.jpg';

  @override
  State<SkyBackdrop> createState() => _SkyBackdropState();
}

class _SkyBackdropState extends State<SkyBackdrop> {
  static ui.Image? _picture; // the decoded landscape, shared by every page

  // The day and the night of this screen, drawn when first needed and kept for the
  // next page (it opens with the sky there) and for the next change of the theme.
  static final Map<bool, ui.Image> _looks = {};
  static Size _looksSize = Size.zero;
  static double _looksScale = 0;

  ui.Image? _shown;
  bool _shownDark = false;
  bool _arrived = _picture == null; // fade in only when it comes after the page
  Timer? _resize;

  // only while the day turns into night or back
  ui.Image? _day, _night;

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

  static bool _has(Size size, double scale, bool dark) => _looksSize == size && _looksScale == scale && _looks[dark] != null;

  static ui.Image _look(Size size, double scale, bool dark) {
    if (_looksSize != size || _looksScale != scale) {
      for (final i in _looks.values) {
        i.dispose();
      }
      _looks.clear();
      _looksSize = size;
      _looksScale = scale;
    }
    return _looks[dark] ??= () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(scale);
      paintLandscape(canvas, size, _picture!, dark: dark);
      final picture = recorder.endRecording();
      final image = picture.toImageSync((size.width * scale).round(), (size.height * scale).round());
      picture.dispose();
      return image;
    }();
  }

  void _prepare(Size size, double scale) {
    if (_soon != null || (_warm && _has(size, scale, !_shownDark))) return;
    _soon = Timer(const Duration(milliseconds: 3500), _prepareNext);
  }

  /// One picture at a time, with a pause after it, then the rehearsal.
  void _prepareNext() {
    _soon = null;
    if (!mounted || DayNight.changing.value) return;
    for (final dark in const [false, true]) {
      if (_looks[dark] != null) continue;
      _look(_looksSize, _looksScale, dark);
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
    _later(_day);
    _later(_night);
    _day = _night = null;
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
          _day = _swap(_day, _look(size, scale, false));
          _night = _swap(_night, _look(size, scale, true));
          _shown = _swap(_shown, _look(size, scale, dark));
          _shownDark = dark;
          return CustomPaint(size: size, painter: _DuskPainter(_day!, _night!, widget.sun ?? _risen));
        }
        _resize?.cancel();
        if (_shown != null && _shownDark == dark && !_has(size, scale, dark)) {
          // the window is being resized: stretch what is there, draw when it stops
          _resize = Timer(const Duration(milliseconds: 160), () {
            if (mounted) setState(() => _look(size, scale, dark));
          });
        } else {
          _shown = _swap(_shown, _look(size, scale, dark));
          _shownDark = dark;
          _prepare(size, scale);
        }
      }
      _dropDusk();
      if (_rehearsing && _shown != null && _looks.length == 2) {
        return CustomPaint(size: size, painter: _DuskPainter(_looks[false]!, _looks[true]!, _risen, at: 0.42, under: _shown));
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

void paintLandscape(Canvas canvas, Size size, ui.Image picture, {required bool dark}) {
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

double _risen() => risen;

/// Day and night over each other, and what is between them: the horizon on fire and the
/// light of it on the grass, around the sun (which sky_life.dart draws, like all day).
class _DuskPainter extends CustomPainter {
  _DuskPainter(this.day, this.night, this.sun, {this.at, this.under}) : super(repaint: DayNight.night);
  final ui.Image day, night;
  final double Function() sun;

  // a rehearsal: at a moment of its own, and hidden by the picture it is under
  final double? at;
  final ui.Image? under;

  @override
  void paint(Canvas canvas, Size size) {
    _paint(canvas, size);
    final cover = under;
    if (cover == null) return;
    paintSun(canvas, size, risen, 0, night: 0.42);
    paintMoon(canvas, size, risen, fade: 0.9, rise: 0.8);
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
      picture(day, 1);
      picture(night, n);
      return;
    }

    final place = sunAt(size, sun(), n, morning: DayNight.morning), r = moonRadius(size);
    final horizon = skylineAt(size, place.dx);
    picture(day, 1);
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
          Offset(place.dx, math.min(place.dy, horizon + r)),
          wide,
          [c(0xFFC86E, 0.62), c(0xFF8A4A, 0.26), c(0xFF5E50, 0.08), c(0xFF5E50, 0)],
          const [0, 0.16, 0.48, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _DuskPainter old) => old.day != day || old.night != night;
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
