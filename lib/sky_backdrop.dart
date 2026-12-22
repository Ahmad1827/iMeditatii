import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'app_colors.dart';

// =============================================================================
// THE LANDSCAPE BEHIND THE PAGES
//   assets/images/background.jpg, coloured for the time of day: a deeper sky and
//   a low sun in light, a violet-blue night with stars and a moon in dark.
//
//   All of it (picture, colours, stars, halos) is drawn once into a single image
//   of the screen's size, so a frame costs one image copy, however much there is
//   in the sky. It is drawn again only for another size or another theme.
// =============================================================================
class SkyBackdrop extends StatefulWidget {
  const SkyBackdrop({super.key});

  static const String asset = 'assets/images/background.jpg';

  @override
  State<SkyBackdrop> createState() => _SkyBackdropState();
}

class _SkyBackdropState extends State<SkyBackdrop> {
  static ui.Image? _picture; // the decoded landscape, shared by every page

  // The last image drawn, kept for the next page: it opens with the sky there.
  static ui.Image? _baked;
  static Size _bakedSize = Size.zero;
  static double _bakedScale = 0;
  static bool _bakedDark = false;

  ui.Image? _shown;
  bool _arrived = _picture == null; // fade in only when it comes after the page
  Timer? _resize;

  @override
  void initState() {
    super.initState();
    if (_picture == null) _load();
  }

  @override
  void dispose() {
    _resize?.cancel();
    _shown?.dispose();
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

  void _show(ui.Image image) {
    final old = _shown;
    _shown = image.clone();
    // the frame on the screen may still be using it
    if (old != null) SchedulerBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _bake(Size size, double scale, bool dark) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    paintLandscape(canvas, size, _picture!, dark: dark);
    final picture = recorder.endRecording();
    final image = picture.toImageSync((size.width * scale).round(), (size.height * scale).round());
    picture.dispose();
    _baked?.dispose();
    _baked = image;
    _bakedSize = size;
    _bakedScale = scale;
    _bakedDark = dark;
    _show(image);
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
        final sameLook = _bakedDark == dark && _bakedScale == scale && _baked != null;
        if (sameLook && _bakedSize == size) {
          _resize?.cancel();
          if (_shown == null || !_shown!.isCloneOf(_baked!)) _show(_baked!);
        } else if (_shown != null && _bakedDark == dark) {
          // the window is being resized: stretch what is there, draw when it stops
          _resize?.cancel();
          _resize = Timer(const Duration(milliseconds: 160), () {
            if (mounted) setState(() => _bake(size, scale, AppColors.isDark));
          });
        } else {
          _bake(size, scale, dark);
        }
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

/// Where the moon (or the sun) is, as a part of the screen: the moon where the
/// home page leaves the sky open, between the greeting and the card next to it.
Offset _nightMoon(Size s) => s.width < 900 ? const Offset(0.70, 0.045) : const Offset(0.575, 0.13);
const Offset _daySun = Offset(0.80, 0.10);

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
    _halo(canvas, size, _daySun, size.height * 0.62, const Color(0xFFFFF4D2), 0.85);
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

  final moon = _nightMoon(size);
  _halo(canvas, size, moon, size.height * 0.34, const Color(0xFFA9B2F5), 0.30);
  _moon(canvas, Offset(size.width * moon.dx, size.height * moon.dy), (size.shortestSide * 0.030).clamp(15, 27).toDouble());
}

void _halo(Canvas canvas, Size size, Offset at, double radius, Color color, double strength) {
  final c = Offset(size.width * at.dx, size.height * at.dy);
  canvas.drawCircle(
    c,
    radius,
    Paint()
      ..shader = ui.Gradient.radial(
        c,
        radius,
        [color.withOpacity(strength), color.withOpacity(strength * 0.32), color.withOpacity(0)],
        const [0, 0.38, 1],
      ),
  );
}

void _moon(Canvas canvas, Offset c, double r) {
  final disc = Path()..addOval(Rect.fromCircle(center: c, radius: r));
  final bite = Path()..addOval(Rect.fromCircle(center: c + Offset(-r * 0.46, -r * 0.22), radius: r * 0.86));
  canvas.drawPath(Path.combine(PathOperation.difference, disc, bite), Paint()..color = const Color(0xFFF1EFFF));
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
