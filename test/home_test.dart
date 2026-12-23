// The home page's parts at several widths, and the clock of the scene behind
// it, which must leave the screen alone between two of its frames.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/home_ambient.dart';
import 'package:iMeditatii/home_catalog.dart';
import 'package:iMeditatii/home_hero.dart';
import 'package:iMeditatii/home_side.dart';
import 'package:iMeditatii/sky_backdrop.dart';
import 'package:iMeditatii/sky_life.dart';
import 'package:iMeditatii/theme_manager.dart';

Map<String, dynamic> problem(int id, String title, {String subject = 'Informatică', String grade = '9'}) =>
    {'subject': subject, 'grade': grade, 'id': '$id', 'title': title, 'kind': 'cod', 'difficulty': 'extrem de dificil'};

final problems = [
  for (var i = 1; i <= 9; i++) problem(i, 'Problema numărul $i cu un titlu destul de lung cât să nu încapă pe un rând'),
  problem(20, 'Integrala', subject: 'Matematică', grade: '12'),
  problem(21, 'Fuel Wars', grade: 'AcadNet'),
];

Future<void> show(WidgetTester t, double width, Widget child) async {
  t.view.physicalSize = Size(width, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: ThemeData(fontFamily: 'Inter'),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Widget catalog({List<Map<String, dynamic>>? of, Set<String> solved = const {}}) =>
    HomeCatalog(exercises: of, solved: solved, leaders: const [], leadersError: false);

void main() {
  tearDown(() => ThemeManager.themeNotifier.value = ThemeMode.light);

  for (final width in const [320.0, 390.0, 640.0, 760.0, 1100.0]) {
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('nothing overflows at $width px, ${mode.name}', (t) async {
        ThemeManager.themeNotifier.value = mode;
        await show(
          t,
          width,
          Column(children: [
            HomeHero(name: 'Constantin-Alexandru', solved: 1234, loading: false, dailyPath: '/x', narrow: width < 900),
            catalog(of: problems),
            catalog(),
            const HomePosts(posts: [
              {'title': 'Un anunț cu un titlu lung, pe mai multe rânduri', 'body': 'Text', 'author': 'Echipa', 'date': '01.12.2026', 'link': null},
            ]),
            const HomePosts(posts: null),
            const HomeFact(),
          ]),
        );
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('the catalog: grade, subject and search narrow the list; a second tap on the subject lifts it', (t) async {
    await show(t, 760, catalog(of: problems, solved: {'Informatică_9_1'}));
    expect(find.text('7 din 11 probleme'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await t.tap(find.text('XII'));
    await t.pump();
    expect(find.text('1 din 1 probleme'), findsOneWidget);
    expect(find.text('Integrala'), findsOneWidget);

    await t.tap(find.text('Toate'));
    await t.pump();
    await t.tap(find.text('Matematică').first);
    await t.pump();
    expect(find.text('1 din 1 probleme'), findsOneWidget);
    await t.tap(find.text('Matematică').first);
    await t.pump();
    expect(find.text('7 din 11 probleme'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'fuel');
    await t.pump();
    expect(find.text('Fuel Wars'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump();
    expect(find.text('Nimic nu se potrivește filtrelor.'), findsOneWidget);
    await t.enterText(find.byType(TextField), '');

    await t.tap(find.text('Lecții'));
    await t.pump();
    expect(find.textContaining('lecții'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('a level is five problems', (t) async {
    await show(t, 390, const HomeHero(name: null, solved: 9, loading: false, dailyPath: '/x', narrow: true));
    expect(find.text('Nivelul 2'), findsOneWidget);
    expect(find.text('Încă o problemă până la nivelul 3'), findsOneWidget);
  });

  testWidgets('the fact changes by itself and by the arrow', (t) async {
    await show(t, 390, const HomeFact());
    String shown() => t.widgetList<Text>(find.textContaining(' din ${homeFacts.length}')).single.data!;
    final first = shown();
    await t.pump(const Duration(seconds: 15));
    final second = shown();
    expect(second, isNot(first));
    await t.tap(find.byIcon(Icons.arrow_forward));
    await t.pump();
    expect(shown(), isNot(second));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the scene asks for a frame only when its next one is due', (t) async {
    await t.pumpWidget(const SizedBox());
    final times = <Duration>[];
    final clock = PacedTicker(times.add)..start();
    await t.pump();
    expect(times, [Duration.zero]);
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse, reason: 'a Ticker would keep every refresh busy');
    await t.pump(const Duration(milliseconds: 33));
    await t.pump();
    expect(times.length, 2);

    clock.muted = true;
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(times.length, 2, reason: 'under another page nothing moves');
    clock.muted = false;
    await t.pump();
    expect(times.length, 3);

    clock.dispose();
    await t.pump(const Duration(seconds: 1));
    expect(times.length, 3);
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });

  test('the moon stays in the sky above the greeting, all the way over, on every screen', () {
    // the space of the page under the bar, and where the greeting starts in it
    for (final (size, greeting) in const [
      (Size(390, 784), 60.0),
      (Size(820, 1100), 60.0),
      (Size(900, 542), 60.0),
      (Size(1366, 650), 82.0),
      (Size(1440, 720), 90.0),
      (Size(1440, 840), 124.0),
      (Size(1920, 1000), 150.0),
    ]) {
      final r = moonRadius(size);
      final from = (size.width / 2 - 576) / size.width; // the page's own column
      for (var u = 0.0; u <= 1; u += 0.01) {
        final at = moonAt(size, u);
        expect(at.dy - r, greaterThan(0), reason: '$size $u');
        if (u > from && u < 1 - from) expect(at.dy + r, lessThan(greeting), reason: '$size $u');
      }
    }
  });

  test('the moon follows the clock slowly, and comes round again', () {
    const size = Size(1440, 840);
    final start = DateTime(2026, 12, 23, 21);
    moonRises(size, start);
    var before = moonProgress(size, start), rounds = 0;
    for (var s = 1; s <= 440; s++) {
      final u = moonProgress(size, start.add(Duration(seconds: s)));
      if (u < before) {
        rounds++;
      } else {
        expect((moonAt(size, u) - moonAt(size, before)).distance, lessThan(9));
      }
      before = u;
    }
    expect(rounds, 2);
  });

  test('the ridge the armies walk on is on the hills and has no steps', () {
    for (final size in const [Size(390, 784), Size(1440, 840), Size(2560, 1300)]) {
      for (var x = -100.0; x < size.width + 100; x += 4) {
        final y = ridgeAt(size, x);
        expect(y, inInclusiveRange(size.height * 0.66, size.height * 0.80), reason: '$size at $x');
        expect((ridgeAt(size, x + 4) - y).abs(), lessThan(3), reason: '$size at $x');
      }
    }
  });

  for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
    for (final scene in HomeScene.values) {
      testWidgets('two minutes of ${scene.name}, ${mode.name}: the scene draws without errors, and stops when told to', (t) async {
        ThemeManager.themeNotifier.value = mode;
        addTearDown(() => ThemeManager.motionNotifier.value = true);
        await t.pumpWidget(MaterialApp(home: HomeSky(scene: scene, child: const SizedBox.expand())));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        for (var i = 0; i < 1200; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(t.takeException(), isNull);
        ThemeManager.motionNotifier.value = false;
        await t.pump(const Duration(milliseconds: 100));
        await t.pump(const Duration(milliseconds: 100));
        expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
        await t.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('the small hide button hides the page, then says how to bring it back', (t) async {
    t.view.physicalSize = const Size(1200, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var hidden = false;
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (_, set) => HomeSky(
            smallToggle: true,
            cardsHidden: hidden,
            onToggleCards: () => set(() => hidden = !hidden),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Ascunde panourile'), findsNothing);
    await t.tap(find.byIcon(Icons.visibility_off_outlined));
    await t.pump(const Duration(milliseconds: 700));
    expect(hidden, isTrue);
    await t.tap(find.text('Arată panourile'));
    await t.pump(const Duration(milliseconds: 700));
    expect(hidden, isFalse);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the landscape is dark enough at night for light text, light enough by day for dark text', (t) async {
    await t.runAsync(() async {
      final data = await DefaultAssetBundle.of(t.element(find.byType(View))).load(SkyBackdrop.asset);
      final picture = (await (await ui.instantiateImageCodec(data.buffer.asUint8List())).getNextFrame()).image;
      Future<List<double>> look(bool dark) async {
        const size = Size(360, 220);
        final rec = ui.PictureRecorder();
        paintLandscape(Canvas(rec), size, picture, dark: dark);
        final image = await rec.endRecording().toImage(360, 220);
        final px = (await image.toByteData())!;
        // the left half of the sky, where the greeting is
        return [
          for (var y = 10; y < 110; y += 10)
            for (var x = 10; x < 180; x += 10)
              Color.fromARGB(255, px.getUint8((y * 360 + x) * 4), px.getUint8((y * 360 + x) * 4 + 1), px.getUint8((y * 360 + x) * 4 + 2))
                  .computeLuminance(),
        ];
      }

      double contrast(double a, double b) => a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
      final muted = {false: const Color(0xFF42564C), true: const Color(0xFFC4C7E2)};
      for (final dark in const [false, true]) {
        for (final l in await look(dark)) {
          expect(contrast(l, muted[dark]!.computeLuminance()), greaterThan(4.5), reason: 'dark: $dark');
        }
      }
    });
  });
}
