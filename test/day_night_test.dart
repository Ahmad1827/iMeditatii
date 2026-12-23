import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/day_night.dart';
import 'package:iMeditatii/home_ambient.dart';
import 'package:iMeditatii/sky_life.dart';
import 'package:iMeditatii/theme_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The change from day to night (lib/day_night.dart) and the rendered figures of
// the landscape (lib/sky_cast.dart, assets/images/cast).
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ThemeManager.themeNotifier.value = ThemeMode.light;
    ThemeManager.motionNotifier.value = true;
    ThemeManager.beforeChange = DayNight.begin;
  });
  tearDown(() {
    ThemeManager.beforeChange = null;
    ThemeManager.themeNotifier.value = ThemeMode.light;
    ThemeManager.motionNotifier.value = true;
  });

  // a page as the app makes them: a bar, and under it a sky with something on it
  Widget page({bool sky = true, VoidCallback? onTap}) => ThemeFade(
        aroundSky: true,
        child: ValueListenableBuilder(
          valueListenable: ThemeManager.themeNotifier,
          builder: (_, mode, __) {
            final card = Center(
              child: GestureDetector(
                onTap: onTap,
                child: Container(key: const Key('card'), width: 200, height: 100, color: mode == ThemeMode.dark ? Colors.black : Colors.white),
              ),
            );
            return Column(children: [
              Container(height: 40, color: mode == ThemeMode.dark ? Colors.black : Colors.white),
              Expanded(child: sky ? HomeSky(child: card) : card),
            ]);
          },
        ),
      );

  Finder oldLook() => find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_OldLook');

  testWidgets('day turns into night little by little, and the page can be used meanwhile', (t) async {
    var taps = 0;
    await t.pumpWidget(MaterialApp(home: page(onTap: () => taps++)));
    await t.pump(const Duration(milliseconds: 100));
    expect(DayNight.night.value, 0);
    ThemeManager.toggleTheme();
    expect(ThemeManager.isDark, isTrue); // at once: nothing waits for the storage
    await t.pump();
    expect(oldLook(), findsNWidgets(2)); // the bar, and what stands on the sky
    expect(DayNight.night.value, 0); // the first frame looks as before
    var before = 0.0, seen = 0;
    for (var ms = 0; ms < 3300; ms += 50) {
      await t.pump(const Duration(milliseconds: 50));
      final n = DayNight.night.value;
      expect(n, greaterThanOrEqualTo(before));
      expect(n - before, lessThan(0.06), reason: 'no jump at $ms ms');
      if (n > 0 && n < 1) seen++;
      before = n;
      if (ms == 1000) await t.tap(find.byKey(const Key('card')));
    }
    expect(seen, greaterThan(40));
    expect(taps, 1);
    expect(DayNight.night.value, 1);
    expect(DayNight.changing.value, isFalse);
    await t.pump();
    expect(oldLook(), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('changed again half way, it goes back from where it was', (t) async {
    await t.pumpWidget(MaterialApp(home: page()));
    await t.pump(const Duration(milliseconds: 100));
    ThemeManager.toggleTheme();
    await t.pump();
    for (var i = 0; i < 32; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    final half = DayNight.night.value;
    expect(half, inExclusiveRange(0.3, 0.7));
    ThemeManager.toggleTheme();
    await t.pump();
    expect(DayNight.night.value, half);
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
      expect(DayNight.night.value, lessThanOrEqualTo(half));
    }
    expect(DayNight.night.value, 0);
    expect(DayNight.changing.value, isFalse);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('with the animations off, and on pages without a sky, it is short and then all is still', (t) async {
    for (final (motion, sky, longest) in const [(false, true, 550), (false, false, 550), (true, false, 800)]) {
      ThemeManager.motionNotifier.value = motion;
      await t.pumpWidget(MaterialApp(home: page(sky: sky)));
      await t.pump(const Duration(milliseconds: 100));
      ThemeManager.toggleTheme();
      await t.pump();
      expect(DayNight.changing.value, isTrue);
      for (var ms = 0; ms < longest; ms += 50) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(DayNight.changing.value, isFalse, reason: 'motion $motion, sky $sky');
      await t.pump();
      await t.pump();
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse, reason: 'motion $motion, sky $sky');
      await t.pumpWidget(const SizedBox());
    }
  });

  test('a theme set without the switch (read at the start) is there at once', () {
    ThemeManager.themeNotifier.value = ThemeMode.dark;
    DayNight.settle();
    expect(DayNight.night.value, 1);
    expect(DayNight.changing.value, isFalse);
  });

  const screens = [Size(390, 784), Size(820, 1100), Size(1440, 840), Size(1920, 1000), Size(2560, 1300)];

  test('the sun and the moon go behind the hills and come from behind them, on every screen', () {
    for (final size in screens) {
      final r = moonRadius(size);
      for (final u in const [0.05, risen, 0.585, 0.95]) {
        for (final morning in const [false, true]) {
          final moon = moonRise(size, u, 0, morning: morning), sun = sunAt(size, u, 1, morning: morning);
          expect(moon.dy - r, greaterThan(skylineAt(size, moon.dx)), reason: '$size $u');
          expect(sun.dy - r, greaterThan(skylineAt(size, sun.dx)), reason: '$size $u');
          expect(moonRise(size, u, 1, morning: morning), moonAt(size, u));
          expect(sunAt(size, u, 0, morning: morning), moonAt(size, u));
          expect((moonRise(size, u, 0.999, morning: morning) - moonAt(size, u)).distance, lessThan(4));
          expect((sunAt(size, u, 0.005, morning: morning) - moonAt(size, u)).distance, lessThan(4));
        }
      }
      for (var x = 0.0; x <= size.width; x += 20) {
        expect(skylineAt(size, x), lessThan(ridgeAt(size, x)), reason: '$size at $x');
      }
    }
  });

  test('a new sun and a new moon start at the top on the left, and go on to the right from there', () {
    for (final size in screens) {
      final now = DateTime(2026, 12, 23, 21);
      moonRises(size, now);
      sunRises(size, now);
      for (final progress in const [moonProgress, sunProgress]) {
        expect(progress(size, now), closeTo(risen, 0.001));
        var before = moonAt(size, progress(size, now));
        expect(before.dx, lessThan(size.width * 0.3));
        expect(before.dy, lessThan(size.height * 0.2));
        for (var s = 1; s <= 30; s++) {
          final at = moonAt(size, progress(size, now.add(Duration(seconds: s))));
          expect(at.dx - before.dx, inInclusiveRange(4, 10), reason: '$size after $s s');
          before = at;
        }
      }
    }
  });

  test('the sun and the moon are never on the same side while one follows the other', () {
    for (final size in screens) {
      final r = moonRadius(size);
      bool seen(Offset at) => at.dy - r < skylineAt(size, at.dx);
      // wherever the one that goes is, it is down on the right before the one that comes,
      // up on the left, is over the hills
      for (final u in const [0.05, risen, 0.5, 0.75, 0.95]) {
        for (var n = 0.0; n <= 1; n += 0.05) {
          final sun = sunAt(size, u, n), moon = moonRise(size, risen, span(n, 0.42, 1));
          if (n > 0.42 && seen(sun) && seen(moon)) expect(sun.dx - moon.dx, greaterThan(size.width * 0.5), reason: 'evening $size $u $n');
          final up = sunAt(size, risen, n, morning: true), down = moonRise(size, u, span(n, 0.5, 1), morning: true);
          if (n > 0.42 && seen(up) && seen(down)) expect(down.dx - up.dx, greaterThan(size.width * 0.5), reason: 'morning $size $u $n');
        }
      }
    }
  });

  testWidgets('a change knows if it is an evening or a morning, also when it is turned back', (t) async {
    await t.pumpWidget(MaterialApp(home: page()));
    await t.pump(const Duration(milliseconds: 100));
    Future<void> wait(int ms) async {
      for (var i = 0; i < ms; i += 50) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    ThemeManager.toggleTheme(); // evening
    await wait(1600);
    expect(DayNight.morning, isFalse);
    ThemeManager.toggleTheme(); // no: back over the same way
    expect(DayNight.morning, isFalse);
    await wait(3400);
    ThemeManager.toggleTheme();
    await wait(3400);
    expect(DayNight.night.value, 1);
    ThemeManager.toggleTheme(); // morning
    expect(DayNight.morning, isTrue);
    await wait(1600);
    ThemeManager.toggleTheme();
    expect(DayNight.morning, isTrue);
    await wait(3400);
    expect(DayNight.night.value, 1);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  // the sky alone, with its pictures there, and how to look at a place of it
  Future<Future<List<int>> Function(Offset)> openSky(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    HomeSky.dice = () => math.Random(3); // the same clouds every time, not over the sun
    addTearDown(() => HomeSky.dice = math.Random.new);
    final edge = GlobalKey();
    await t.pumpWidget(MaterialApp(
      home: RepaintBoundary(
        key: edge,
        child: ValueListenableBuilder(valueListenable: ThemeManager.themeNotifier, builder: (_, __, ___) => HomeSky(cardsHidden: true, child: const SizedBox())),
      ),
    ));
    for (var i = 0; i < 60 && (SkyPictures.moon == null || SkyPictures.sun == null || i < 20); i++) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(SkyPictures.moon, isNotNull);
    expect(SkyPictures.sun, isNotNull);
    return (at) async => (await t.runAsync(() async {
          final image = await (edge.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final bytes = (await image.toByteData())!;
          final sum = [0, 0, 0];
          for (var dy = -8; dy <= 8; dy += 4) {
            for (var dx = -8; dx <= 8; dx += 4) {
              for (var c = 0; c < 3; c++) {
                sum[c] += bytes.getUint8(((at.dy + dy).round() * image.width + (at.dx + dx).round()) * 4 + c);
              }
            }
          }
          image.dispose();
          return [for (final v in sum) v ~/ 25];
        }))!;
  }

  testWidgets('with the animations off there is a sun and a moon too, wherever they were when they stopped', (t) async {
    const size = Size(1440, 840);
    // a moment when they are out of the sky, at the edge of their way
    var now = DateTime(2026, 12, 23, 21);
    moonRises(size, now);
    sunRises(size, now);
    while (moonProgress(size, now) > 0.01) {
      now = now.add(const Duration(seconds: 1));
    }
    HomeSky.clock = () => now;
    addTearDown(() => HomeSky.clock = DateTime.now);
    final look = await openSky(t, size);
    ThemeManager.motionNotifier.value = false; // at the edge
    await t.pump();
    final here = moonAt(size, risen), there = moonAt(size, 0.8);
    expect((await look(here))[0] - (await look(there))[0], greaterThan(25), reason: 'the sun');
    for (final night in const [1.0, 0.0]) {
      ThemeManager.toggleTheme();
      for (var ms = 0; ms < 700; ms += 50) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(DayNight.night.value, night);
      expect((await look(here))[0] - (await look(there))[0], greaterThan(25), reason: 'night $night');
    }
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the sun of the morning is the sun of the day: no jump in its place, its size or its colour', (t) async {
    const size = Size(1440, 840);
    await openSky(t, size); // for the pictures
    await t.pumpWidget(const SizedBox());
    Future<(List<int>, int)> sun(double n, bool morning) async => (await t.runAsync(() async {
          final rec = ui.PictureRecorder();
          final canvas = Canvas(rec)..drawColor(const Color(0xFF4060A0), BlendMode.src);
          paintSun(canvas, size, risen, 0, night: n, morning: morning);
          final image = await rec.endRecording().toImage(1440, 840);
          final px = (await image.toByteData())!;
          final at = sunAt(size, risen, n, morning: morning);
          int c(int x, int i) => px.getUint8((at.dy.round() * 1440 + x) * 4 + i);
          // the disc: from its middle to where its red begins to go
          var wide = 0;
          while (c(at.dx.round() + wide, 0) > 250) {
            wide++;
          }
          image.dispose();
          return ([for (var i = 0; i < 3; i++) c(at.dx.round(), i)], wide);
        }))!;
    for (final morning in const [true, false]) {
      var (before, wide) = await sun(0, morning);
      var was = sunAt(size, risen, 0, morning: morning);
      expect(before, [greaterThan(250), greaterThan(225), lessThan(215)]); // warm, by day too
      for (var p = 0.0; p < 0.5; p += 1 / 64) { // 50 ms each
        final n = Curves.easeInOutSine.transform(p);
        final at = sunAt(size, risen, n, morning: morning);
        if (at.dy + moonRadius(size) > skylineAt(size, at.dx)) break; // half behind the hills
        final (c, w) = await sun(n, morning);
        for (var i = 0; i < 3; i++) {
          expect((c[i] - before[i]).abs(), lessThan(14), reason: 'colour at $n: $before, $c');
        }
        expect((w - wide).abs(), lessThan(7), reason: 'size at $n');
        expect((at - was).distance, lessThan(90), reason: 'place at $n');
        (before, wide, was) = (c, w, at);
      }
    }
  });

  test('every figure has its atlas, and every frame is inside it', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const folder = 'assets/images/cast';
    final cast = jsonDecode(File('$folder/cast.json').readAsStringSync()) as Map<String, dynamic>;
    expect(cast.keys, containsAll(sceneCast));
    for (final name in sceneCast) {
      final unit = cast[name] as Map<String, dynamic>, rows = unit['rows'] as List;
      final codec = await ui.instantiateImageCodec(File('$folder/$name.webp').readAsBytesSync());
      final image = (await codec.getNextFrame()).image;
      expect(rows.length, name.startsWith('flag') || name.startsWith('dragon') ? 1 : (name.endsWith('rider') ? 4 : 5), reason: name);
      if (rows.length > 1) expect(unit['stride'], greaterThan(0.5), reason: name);
      for (final (r, row) in rows.indexed) {
        expect((row as List).length, r == 4 ? 8 : 16, reason: '$name row $r');
        for (final f in row.cast<List>()) {
          expect(f[0] + f[2], lessThanOrEqualTo(image.width), reason: name);
          expect(f[1] + f[3], lessThanOrEqualTo(image.height), reason: name);
        }
      }
    }
  });
}
