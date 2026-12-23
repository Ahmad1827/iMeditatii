import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/day_night.dart';
import 'package:iMeditatii/home_ambient.dart';
import 'package:iMeditatii/sky_backdrop.dart';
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
    for (var ms = 0; ms < 2700; ms += 50) {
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
    for (var i = 0; i < 26; i++) {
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

  test('the sun ends behind the hills and the moon comes from behind them, on every screen', () {
    for (final size in const [Size(390, 784), Size(820, 1100), Size(1440, 840), Size(1920, 1000), Size(2560, 1300)]) {
      final down = sunAt(size, 1);
      expect(down.dy - sunRadius(size), greaterThan(skylineAt(size, down.dx)), reason: '$size');
      expect(sunAt(size, 0).dy, lessThan(size.height * 0.2));
      for (final u in const [0.05, moonAtRest, 0.95]) {
        for (final morning in const [false, true]) {
          final from = moonRise(size, u, 0, morning: morning);
          expect(from.dy - moonRadius(size), greaterThan(skylineAt(size, from.dx)), reason: '$size $u');
          expect(moonRise(size, u, 1, morning: morning), moonAt(size, u));
          expect((moonRise(size, u, 0.999, morning: morning) - moonAt(size, u)).distance, lessThan(4));
        }
      }
      final up = sunAt(size, 1, morning: true);
      expect(up.dy - sunRadius(size), greaterThan(skylineAt(size, up.dx)), reason: '$size');
      expect(sunAt(size, 0, morning: true), sunAt(size, 0));
      for (var x = 0.0; x <= size.width; x += 20) {
        expect(skylineAt(size, x), lessThan(ridgeAt(size, x)), reason: '$size at $x');
      }
      final now = DateTime(2026, 12, 23, 21);
      moonRises(size, now);
      expect(moonProgress(size, now), closeTo(moonRisen, 0.001));
    }
  });

  test('the sun and the moon are never on the same side while one follows the other', () {
    for (final size in const [Size(390, 784), Size(820, 1100), Size(1440, 840), Size(1920, 1000), Size(2560, 1300)]) {
      // in the evening the sun sets on the right and the moon comes up on the left
      for (var n = 0.0; n <= 1; n += 0.05) {
        final sun = sunAt(size, n), moon = moonRise(size, moonRisen, span(n, 0.42, 1));
        expect(sun.dx, greaterThan(size.width * 0.75), reason: '$size $n');
        expect(moon.dx, lessThan(size.width * 0.3), reason: '$size $n');
      }
      // in the morning the moon sets on the right, from wherever it is, before the sun,
      // up on the left, is over the hills
      for (final u in const [0.05, moonRisen, 0.5, 0.75, 0.95]) {
        for (var n = 1.0; n >= 0; n -= 0.05) {
          final sun = sunAt(size, n, morning: true), moon = moonRise(size, u, span(n, 0.5, 1), morning: true);
          bool seen(Offset at, double r) => at.dy - r < skylineAt(size, at.dx);
          if (n < 0.42 || !seen(sun, sunRadius(size)) || !seen(moon, moonRadius(size))) continue;
          expect(moon.dx - sun.dx, greaterThan(size.width * 0.5), reason: '$size $u $n');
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
    await wait(1300);
    expect(DayNight.morning, isFalse);
    ThemeManager.toggleTheme(); // no: back over the same way
    expect(DayNight.morning, isFalse);
    await wait(2800);
    ThemeManager.toggleTheme();
    await wait(2800);
    expect(DayNight.night.value, 1);
    ThemeManager.toggleTheme(); // morning
    expect(DayNight.morning, isTrue);
    await wait(1300);
    ThemeManager.toggleTheme();
    expect(DayNight.morning, isTrue);
    await wait(2800);
    expect(DayNight.night.value, 1);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('with the animations off there is a moon too, wherever it was when they stopped', (t) async {
    t.view.physicalSize = const Size(1440, 840);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    const size = Size(1440, 840);
    // a moment when the moon is out of the sky, at the edge of its way
    var now = DateTime(2026, 12, 23, 21);
    while (moonProgress(size, now) > 0.01) {
      now = now.add(const Duration(seconds: 1));
    }
    HomeSky.clock = () => now;
    addTearDown(() => HomeSky.clock = DateTime.now);
    final edge = GlobalKey();
    await t.pumpWidget(MaterialApp(
      home: RepaintBoundary(
        key: edge,
        child: ValueListenableBuilder(valueListenable: ThemeManager.themeNotifier, builder: (_, __, ___) => HomeSky(cardsHidden: true, child: const SizedBox())),
      ),
    ));
    for (var i = 0; i < 40 && SkyPictures.moon == null; i++) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(SkyPictures.moon, isNotNull);

    Future<int> light(Offset at) async => (await t.runAsync(() async {
          final image = await (edge.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final bytes = (await image.toByteData())!;
          var sum = 0;
          for (var dy = -8; dy <= 8; dy += 4) {
            for (var dx = -8; dx <= 8; dx += 4) {
              sum += bytes.getUint8(((at.dy + dy).round() * image.width + (at.dx + dx).round()) * 4 + 1);
            }
          }
          image.dispose();
          return sum ~/ 25;
        }))!;

    ThemeManager.motionNotifier.value = false; // at the edge
    await t.pump();
    ThemeManager.toggleTheme();
    for (var ms = 0; ms < 700; ms += 50) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(DayNight.night.value, 1);
    expect(await light(moonAt(size, moonRisen)), greaterThan(100));
    expect(await light(moonAt(size, 0.8)), lessThan(80));
    await t.pumpWidget(const SizedBox());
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
