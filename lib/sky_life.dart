import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'day_night.dart' show span;

// =============================================================================
// WHAT LIVES IN THE LANDSCAPE
//   The sun, the moon and their way over the sky, twinkling and falling stars, birds,
//   fireflies at night and floating seeds by day, and the ridge of the painting
//   the armies walk on. HomeSky (home_ambient.dart) moves and draws them.
//
//   Most of it is a function of the time alone, with nothing to keep or update,
//   and nothing here blurs while the page runs: the sun, the moon and the clouds
//   are pictures (tool/sky/*.py), a glow is one small image.
// =============================================================================

/// The painted pictures of the sky, loaded once for all the pages.
class SkyPictures {
  static const String moonAsset = 'assets/images/moon.webp';
  static const String cloudsAsset = 'assets/images/clouds.webp';

  static const String sunAsset = 'assets/images/sun.webp';

  static ui.Image? moon;
  static ui.Image? sun;
  static ui.Image? clouds;

  /// Changes when one of them arrives.
  static final ValueNotifier<int> arrived = ValueNotifier(0);

  static final Stopwatch _since = Stopwatch();
  static bool _asked = false;

  static void load() {
    if (_asked) return;
    _asked = true;
    _one(cloudsAsset, (i) => clouds = i);
    _one(moonAsset, (i) => moon = i);
    _one(sunAsset, (i) => sun = i);
  }

  /// 0 to 1 after they arrive, so they come into the sky instead of popping up.
  static double get fade => (_since.elapsedMilliseconds / 700).clamp(0.0, 1.0).toDouble();

  static void _one(String asset, void Function(ui.Image) keep) {
    final stream = AssetImage(asset).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      keep(info.image.clone());
      info.dispose();
      stream.removeListener(listener);
      _since.start();
      arrived.value++;
    }, onError: (e, _) {
      stream.removeListener(listener);
      debugPrint('iMeditatii: nu găsesc $asset (verifică pubspec.yaml): $e');
    });
    stream.addListener(listener);
  }
}

double _ease(double t) => span(t, 0, 1);

// ----------------------------------------------------------------- THE MOON
/// How wide the moon is drawn (its radius), and its way over the sky: a shallow
/// arc along the top, above the greeting of the home page, never behind it.
double moonRadius(Size s) => math.min(s.shortestSide * 0.044, (_greeting(s) - 16) / 2).clamp(17, 38).toDouble();

Offset moonAt(Size s, double u) {
  final r = moonRadius(s), room = _greeting(s) - 2 * r - 8;
  final side = 2 * u - 1;
  return Offset(-r + u * (s.width + 2 * r), r + 6 + room * (0.35 + 0.6 * side * side));
}

/// How far down the greeting of the home page begins (home_screen centres it in
/// about half of the screen; under 1000 px it wraps and starts right at the top).
double _greeting(Size s) => s.width < 1000 ? 60 : 52 + math.max(0, ((s.height * 0.52).clamp(360, 560) - 301) / 2);

/// The sun and the moon go the same way: up from behind the hills on the left, over the
/// sky, down behind them on the right. Where on it each of them is (0 left, 1 right)
/// follows the clock, not the page, so it goes on from the same place on the next page.
double moonProgress(Size s, DateTime now) => _onWay(s, now, _moonShift ??= risen - _onWay(s, now, 0));
double sunProgress(Size s, DateTime now) => _onWay(s, now, _sunShift ??= risen - _onWay(s, now, 0));

double _onWay(Size s, DateTime now, double shift) {
  const speed = 7.0; // pixels a second: as slow as the clouds
  final way = s.width + 2 * moonRadius(s);
  return (now.millisecondsSinceEpoch / 1000 * speed / way + shift) % 1.0;
}

double? _moonShift, _sunShift;

/// A night (or a day) that begins on the screen (day_night.dart) has its moon (its sun)
/// rise where it is seen, and go on from there.
void moonRises(Size s, DateTime now) => _moonShift = risen - _onWay(s, now, 0);
void sunRises(Size s, DateTime now) => _sunShift = risen - _onWay(s, now, 0);

/// Where on its way one that has just risen is: at the top, on the left. It also stands
/// there when the animations are off.
const double risen = 0.24;

/// Where things come up from behind the hills, and where they go down, as parts of
/// the width.
const double riseSide = 0.07, setSide = 0.92;

/// The way between the hills ([up] 0) and the place in the sky (1): on the left for one
/// that rises, on the right for one that is [setting].
Offset skyWay(Size s, double u, double up, {required bool setting}) {
  final to = moonAt(s, u);
  if (up >= 1) return to;
  final a = up * math.pi / 2, x = s.width * (setting ? setSide : riseSide);
  final y = skylineAt(s, x) + moonRadius(s) * 1.6;
  return Offset(x + (to.dx - x) * (1 - math.cos(a)), y + (to.dy - y) * math.sin(a));
}

/// Where the moon is while the night comes ([rise] 0 to 1), or, in the [morning], goes.
Offset moonRise(Size s, double u, double rise, {bool morning = false}) => skyWay(s, u, rise, setting: morning);

/// Where the sun is: by day ([night] 0) at its place, down on the right by the time the
/// night is there, up from the left in the [morning].
Offset sunAt(Size s, double u, double night, {bool morning = false}) =>
    skyWay(s, u, 1 - span(night, 0, morning ? 0.70 : 0.62), setting: !morning);

/// They come into the sky and leave it at its edges.
double _inSky(Size s, Offset at) {
  final r = moonRadius(s), u = (at.dx + r) / (s.width + 2 * r);
  return _ease(math.min(u, 1 - u) / 0.06);
}

ui.Shader? _dayShader;
double _dayRadius = 0;

/// How far the rays reach in the picture of the sun (tool/sky/sun.py), in its radii.
const double sunReach = 3.2;

/// The sun, the same all the time: only its light turns to orange, little by little, all
/// the way down to the hills. [now] turns its rays, slowly.
void paintSun(Canvas canvas, Size size, double u, double now, {double night = 0, bool morning = false, double fade = 1}) {
  final at = sunAt(size, u, night, morning: morning);
  final r = moonRadius(size), line = skylineAt(size, at.dx);
  final show = fade * _inSky(size, at);
  if (show <= 0) return;

  // the light around it, which the night puts out
  final light = show * (1 - span(night, 0.26, 0.62));
  if (light > 0) {
    final wide = size.height * 0.62;
    if (_dayShader == null || _dayRadius != wide) {
      _dayRadius = wide;
      const c = Color(0xFFFFF4D2);
      _dayShader = ui.Gradient.radial(Offset.zero, wide, [c.withOpacity(0.85), c.withOpacity(0.272), c.withOpacity(0)], const [0, 0.38, 1]);
    }
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.drawCircle(
      Offset.zero,
      wide,
      Paint()
        ..shader = _dayShader
        ..color = Colors.white.withOpacity(light),
    );
    canvas.restore();
  }

  final picture = SkyPictures.sun;
  if (picture == null || at.dy - r * 1.1 > line) return;
  final low = span(night, 0, 0.58);
  Paint tinted(Color evening) => Paint()
    ..filterQuality = FilterQuality.medium
    ..color = Colors.white.withOpacity(show)
    ..colorFilter = low == 0 ? null : ColorFilter.mode(Color.lerp(Colors.white, evening, low)!, BlendMode.modulate);
  // in the picture: the corona, and to the right of it the disc
  final cell = picture.height.toDouble(), disc = picture.width - cell;
  canvas.save();
  if (night > 0) canvas.clipPath(skyAbove(size));
  canvas.translate(at.dx, at.dy);
  canvas.save();
  canvas.rotate(now * 0.035);
  canvas.drawImageRect(
    picture,
    Rect.fromLTWH(0, 0, cell, cell),
    Rect.fromCircle(center: Offset.zero, radius: r * sunReach),
    tinted(const Color(0xFFFFB07A))..blendMode = BlendMode.screen,
  );
  canvas.restore();
  canvas.drawImageRect(
    picture,
    Rect.fromLTWH(cell, 0, disc, disc),
    Rect.fromCircle(center: Offset.zero, radius: r * sunReach * disc / cell),
    tinted(const Color(0xFFFFAE78)),
  );
  canvas.restore();
}

ui.Shader? _haloShader;
double _haloRadius = 0;

void paintMoon(Canvas canvas, Size size, double u, {double fade = 1, double rise = 1, bool morning = false}) {
  final picture = SkyPictures.moon;
  if (picture == null) return;
  final at = moonRise(size, u, rise, morning: morning);
  final show = fade * _inSky(size, at);
  if (show <= 0) return;
  final r = moonRadius(size);
  final halo = size.height * 0.34;
  if (_haloShader == null || _haloRadius != halo) {
    _haloRadius = halo;
    const c = Color(0xFFA9B2F5);
    _haloShader = ui.Gradient.radial(
      Offset.zero,
      halo,
      [c.withOpacity(0.36), c.withOpacity(0.12), c.withOpacity(0.035), c.withOpacity(0)],
      const [0, 0.24, 0.6, 1],
    );
  }
  canvas.save();
  if (rise < 1) canvas.clipPath(skyAbove(size));
  canvas.translate(at.dx, at.dy);
  canvas.drawCircle(
    Offset.zero,
    halo,
    Paint()
      ..shader = _haloShader
      ..color = Colors.white.withOpacity(show),
  );
  canvas.rotate((u - 0.5) * 0.5); // it leans as it goes, as the real one does
  canvas.drawImageRect(
    picture,
    Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()),
    Rect.fromCircle(center: Offset.zero, radius: r * 1.02),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Colors.white.withOpacity(show),
  );
  canvas.restore();
}

// ----------------------------------------------------------------- STARS
class _Star {
  _Star(math.Random r)
      : x = r.nextDouble(),
        y = 0.02 + 0.44 * math.pow(r.nextDouble(), 1.2).toDouble(),
        size = 0.9 + r.nextDouble() * 0.9,
        pace = 0.7 + r.nextDouble() * 1.3,
        phase = r.nextDouble() * math.pi * 2;
  final double x, y, size, pace, phase;
}

final math.Random _starSeed = math.Random(5);
final List<_Star> _twinkling = List.generate(24, (_) => _Star(_starSeed));

/// A few of the stars (the others are painted on the sky) shine and fade.
void paintTwinkles(Canvas canvas, Size size, double now, {double strength = 1}) {
  final dot = Paint();
  final ray = Paint()..strokeWidth = 0.8;
  final narrow = size.width < 900;
  for (final s in _twinkling) {
    // not among the letters of the greeting, where a star reads as an accent
    if (narrow ? (s.y > 0.07 && s.y < 0.31) : (s.x > 0.08 && s.x < 0.48 && s.y > 0.12)) continue;
    final wave = 0.5 + 0.5 * math.sin(now * s.pace + s.phase);
    final light = (0.18 + 0.78 * wave * wave) * strength;
    final at = Offset(s.x * size.width, s.y * size.height);
    dot.color = const Color(0xFFF3F1FF).withOpacity(light);
    canvas.drawCircle(at, s.size, dot);
    if (s.size > 1.5 && light > 0.45) {
      final l = 6.5 * (light - 0.45) / 0.5;
      ray.color = const Color(0xFFDDE1FF).withOpacity((light - 0.45) * 0.9);
      canvas.drawLine(at - Offset(l, 0), at + Offset(l, 0), ray);
      canvas.drawLine(at - Offset(0, l), at + Offset(0, l), ray);
    }
  }
}

/// A falling star now and then: one in each stretch of [_fallEvery] seconds.
const double _fallEvery = 16;

void paintFallingStar(Canvas canvas, Size size, double now) {
  final turn = (now / _fallEvery).floor();
  final r = math.Random(turn * 7919 + 13);
  final start = 3 + r.nextDouble() * (_fallEvery - 5);
  const length = 0.95;
  final t = (now - turn * _fallEvery - start) / length;
  if (t <= 0 || t >= 1) return;
  final right = r.nextBool();
  final angle = 0.30 + r.nextDouble() * 0.28;
  final way = Offset((right ? 1 : -1) * math.cos(angle), math.sin(angle));
  final from = Offset(size.width * (right ? 0.08 + r.nextDouble() * 0.5 : 0.42 + r.nextDouble() * 0.5), size.height * (0.03 + r.nextDouble() * 0.16));
  final head = from + way * (math.min(size.width, 900) * 0.36 * (1 - math.pow(1 - t, 2)).toDouble());
  final tail = head - way * (120 * math.sin(t * math.pi));
  final light = math.sin(t * math.pi);
  canvas.drawLine(
    tail,
    head,
    Paint()
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(tail, head, [const Color(0x00DDE1FF), const Color(0xFFF6F4FF).withOpacity(0.9 * light)]),
  );
  canvas.drawCircle(head, 1.6, Paint()..color = Colors.white.withOpacity(light));
}

// ----------------------------------------------------------------- MEADOW
ui.Image? _glow;

/// A soft round light, white; tinted where it is drawn.
ui.Image _glowImage() => _glow ??= () {
      final rec = ui.PictureRecorder();
      Canvas(rec).drawCircle(
        const Offset(32, 32),
        32,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(32, 32),
            32,
            const [Color(0xCCFFFFFF), Color(0x55FFFFFF), Color(0x18FFFFFF), Color(0x00FFFFFF)],
            const [0, 0.22, 0.55, 1],
          ),
      );
      return rec.endRecording().toImageSync(64, 64);
    }();

void paintGlow(Canvas canvas, Offset at, double radius, Color color) => canvas.drawImageRect(
      _glowImage(),
      const Rect.fromLTWH(0, 0, 64, 64),
      Rect.fromCircle(center: at, radius: radius),
      Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = ColorFilter.mode(color, BlendMode.modulate),
    );

/// Night: fireflies over the grass, each on its own slow loop, lit in turns.
void paintFireflies(Canvas canvas, Size size, double now, {double strength = 1}) {
  final r = math.Random(41);
  final count = (size.width / 80).round().clamp(6, 22).toInt();
  for (var i = 0; i < count; i++) {
    final x = r.nextDouble() * size.width, y = size.height * (0.72 + 0.25 * r.nextDouble());
    final p = r.nextDouble() * math.pi * 2, q = 0.7 + r.nextDouble() * 0.6;
    final wave = math.sin(now * 0.9 * q + p * 3);
    if (wave <= 0) continue;
    final light = _ease(wave * 1.3) * strength;
    final at = Offset(
      x + 44 * math.sin(now * 0.21 * q + p) + 13 * math.sin(now * 0.63 + p * 2),
      y + 17 * math.sin(now * 0.34 * q + p * 1.7) + 6 * math.cos(now * 0.8 + p),
    );
    paintGlow(canvas, at, 13, const Color(0xFFDDF08A).withOpacity(0.75 * light));
    canvas.drawCircle(at, 1.3, Paint()..color = const Color(0xFFFBFFD9).withOpacity(light));
  }
}

/// Day: dandelion seeds carried over the grass by the same wind as the clouds.
void paintSeeds(Canvas canvas, Size size, double now, {double strength = 1}) {
  final r = math.Random(17);
  final count = (size.width / 150).round().clamp(3, 11).toInt();
  final tufts = <Offset>[], stems = <Offset>[];
  for (var i = 0; i < count; i++) {
    final way = size.width + 60;
    final speed = 11 + r.nextDouble() * 12, p = r.nextDouble() * math.pi * 2;
    final x = (r.nextDouble() * way + now * speed) % way - 30;
    final y = size.height * (0.66 + 0.29 * r.nextDouble()) + 13 * math.sin(now * 0.55 + p) + 4 * math.sin(now * 1.4 + p * 2);
    final lean = 0.35 + 0.22 * math.sin(now * 0.9 + p), k = 0.8 + r.nextDouble() * 0.5;
    final up = Offset(math.sin(lean), -math.cos(lean));
    final crown = Offset(x, y) + up * (4 * k);
    stems
      ..add(Offset(x, y) - up * (5 * k))
      ..add(crown);
    for (var j = -3; j <= 3; j++) {
      final a = lean + j * 0.36;
      tufts
        ..add(crown)
        ..add(crown + Offset(math.sin(a), -math.cos(a)) * (6.2 - j.abs() * 0.35) * k);
    }
  }
  canvas.drawPoints(
    ui.PointMode.lines,
    stems,
    Paint()
      ..color = const Color(0xFF667A4E).withOpacity(0.70 * strength)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round,
  );
  canvas.drawPoints(
    ui.PointMode.lines,
    tufts,
    Paint()
      ..color = Colors.white.withOpacity(0.90 * strength)
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round,
  );
}

// ----------------------------------------------------------------- BIRDS
/// A bird far away, flying to the right: a small body and two wings that bend
/// at the elbow, the tips a beat behind. [beat] is the angle of the wing beat,
/// [force] how strongly it beats (near 0 it glides).
void paintBird(Canvas canvas, Offset at, double k, double beat, double force, Color color, {bool left = false}) {
  final elbow = -1.6 - 4.6 * math.sin(beat) * force;
  final tip = -2.4 - 8.2 * math.sin(beat - 0.75) * force;
  final paint = Paint()..color = color;
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(left ? -k : k, k);
  final path = Path();
  for (final (side, far) in const [(-1.0, 0.82), (1.0, 1.0)]) {
    final x = side * far;
    path
      ..moveTo(x * 0.6, -1.1)
      ..quadraticBezierTo(x * 4.2, elbow - 1.4, x * 7.2, elbow)
      ..quadraticBezierTo(x * 11, (elbow + tip) / 2 - 0.9, x * 15.5, tip)
      ..quadraticBezierTo(x * 10.5, (elbow + tip) / 2 + 1.7, x * 6.6, elbow + 2.4)
      ..quadraticBezierTo(x * 3.2, elbow * 0.4 + 2.2, x * 0.6, 1.3)
      ..close();
  }
  canvas.drawPath(path, paint);
  canvas.drawPath(
    Path()
      ..moveTo(5.6, -0.7)
      ..quadraticBezierTo(2.6, -2.3, -2.4, -1.0)
      ..lineTo(-6.4, -1.7)
      ..lineTo(-6.0, 0.9)
      ..quadraticBezierTo(1.4, 2.6, 5.6, -0.7)
      ..close(),
    paint,
  );
  canvas.restore();
}

// ----------------------------------------------------------------- THE RIDGE
/// The second crest of the hills in assets/images/background.jpg, from left to
/// right, as parts of the picture's height: what walks there walks on the paint.
const List<double> _ridge = [
  0.7838, 0.7736, 0.7626, 0.7559, 0.7538, 0.7520, 0.7502, 0.7461, 0.7409, 0.7376, 0.7370, //
  0.7385, 0.7350, 0.7317, 0.7360, 0.7386, 0.7414, 0.7442, 0.7478, 0.7567, 0.7654, 0.7736, //
  0.7793, 0.7831, 0.7861, 0.7837, 0.7788, 0.7731, 0.7666, 0.7581, 0.7490, 0.7442, 0.7426,
];

/// The first crest, where the sky ends: the sun and the moon go behind it.
const List<double> _skyline = [
  0.6795, 0.6732, 0.6741, 0.6804, 0.6867, 0.6876, 0.6893, 0.6849, 0.6831, 0.6786, 0.6777, //
  0.6786, 0.6840, 0.6876, 0.6876, 0.6876, 0.6858, 0.6876, 0.6867, 0.6849, 0.6804, 0.6741, //
  0.6723, 0.6723, 0.6697, 0.6688, 0.6679, 0.6661, 0.6679, 0.6688, 0.6679, 0.6679, 0.6697,
];
const Size _painting = Size(2048, 1117);

/// The height of the ridge on the screen at [x], with the picture laid out as
/// SkyBackdrop does (cover, kept at the bottom).
double ridgeAt(Size size, double x) => _crestAt(_ridge, size, x);

/// The same for the skyline.
double skylineAt(Size size, double x) => _crestAt(_skyline, size, x);

double _crestAt(List<double> crest, Size size, double x) {
  final k = math.max(size.width / _painting.width, size.height / _painting.height);
  final u = ((x - size.width / 2) / k / _painting.width + 0.5).clamp(0.0, 1.0) * (crest.length - 1);
  final i = math.min(u.floor(), crest.length - 2);
  final f = _ease(u - i);
  final y = crest[i] * (1 - f) + crest[i + 1] * f;
  return size.height - (1 - y) * _painting.height * k;
}

/// The sky without the hills, to draw in what goes behind them.
Path skyAbove(Size size) {
  final p = Path()
    ..moveTo(-size.width, -size.height)
    ..lineTo(-size.width, skylineAt(size, 0));
  for (var i = 0; i <= 48; i++) {
    final x = size.width * i / 48;
    p.lineTo(x, skylineAt(size, x));
  }
  return p
    ..lineTo(size.width * 2, skylineAt(size, size.width))
    ..lineTo(size.width * 2, -size.height)
    ..close();
}

/// Pulls the colours of what is drawn towards those of the hills, light for
/// light and dark for dark: figures seen through the same air as the landscape.
/// [night] goes from 0 (day) to 1.
ColorFilter hillAir(double night, double k) {
  double mix(List<double> day, List<double> dark, int i) => day[i] + (dark[i] - day[i]) * night;
  final lo = [for (var i = 0; i < 3; i++) mix(const [30, 66, 50], const [12, 17, 36], i)];
  final hi = [for (var i = 0; i < 3; i++) mix(const [214, 232, 180], const [92, 104, 160], i)];
  const w = [0.2126, 0.7152, 0.0722];
  return ColorFilter.matrix([
    for (var row = 0; row < 3; row++) ...[
      for (var col = 0; col < 3; col++) (row == col ? 1 - k : 0) + k * (hi[row] - lo[row]) / 255 * w[col],
      0,
      k * lo[row],
    ],
    0, 0, 0, 1, 0, //
  ]);
}
