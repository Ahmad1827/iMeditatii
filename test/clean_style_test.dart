// The look every screen shares (Pb, HomeDeco, the Pb* pieces, the title on the
// sky): text can be read in both themes, nothing overflows on a phone, and a
// short card doesn't get a tall card's shadow.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/clean_kit.dart';
import 'package:iMeditatii/home_kit.dart';
import 'package:iMeditatii/theme_deck.dart';
import 'package:iMeditatii/theme_manager.dart';
import 'package:iMeditatii/ui_components.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

Future<void> show(WidgetTester t, double width, Widget child) async {
  t.view.physicalSize = Size(width, 1000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: ThemeData(fontFamily: 'Inter'), home: Scaffold(body: SingleChildScrollView(child: child))));
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  tearDown(() {
    ThemeManager.themeNotifier.value = ThemeMode.light;
    ThemeManager.deckNotifier.value = false;
  });

  for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
    test('every text colour can be read on what it sits on, ${mode.name}', () {
      ThemeManager.themeNotifier.value = mode;
      final pairs = <String, (Color, Color)>{
        for (final (name, back) in [('surface', Pb.surface), ('page', Pb.page), ('gray', Pb.gray), ('hover', Pb.hoverBg), ('code', Pb.codeBg)]) ...{
          'text on $name': (Pb.text, back),
          'muted on $name': (Pb.muted, back),
        },
        'link on surface': (Pb.link, Pb.surface),
        'link on page': (Pb.link, Pb.page),
        'success': (Pb.successText, Pb.successBg),
        'danger': (Pb.dangerText, Pb.dangerBg),
        'info': (Pb.infoText, Pb.infoBg),
        'warning': (Pb.warningText, Pb.warningBg),
        'secondary': (Pb.secondaryText, Pb.secondaryBg),
        'white on primary': (Colors.white, Pb.primary),
        'white on danger': (Colors.white, Pb.danger),
        'white on secondary': (Colors.white, Pb.secondary),
      };
      for (final e in pairs.entries) {
        expect(contrast(e.value.$1, e.value.$2), greaterThanOrEqualTo(4.5), reason: e.key);
      }
    });

    test('any accent becomes a readable text colour on a card and on its own tint, ${mode.name}', () {
      ThemeManager.themeNotifier.value = mode;
      const accents = [Pb.primary, Pb.danger, Color(0xFF3B82F6), Color(0xFFF59E0B), Color(0xFFE5484D), Color(0xFF8B5CF6), Color(0xFF14B8A6), Color(0xFF10B981)];
      for (final c in accents) {
        for (final back in [Pb.surface, Pb.gray, Color.alphaBlend(c.withOpacity(0.14), Pb.surface)]) {
          expect(contrast(Pb.ink(c), back), greaterThanOrEqualTo(4.45), reason: '$c');
        }
        expect(Pb.ink(c), Pb.ink(c));
      }
    });

    testWidgets('a name stands on a card, as tall as the one beside it, ${mode.name}', (t) async {
      ThemeManager.themeNotifier.value = mode;
      const side = HomeCard(padding: EdgeInsets.all(20), child: Text('Alături'));
      for (final width in const [320.0, 390.0, 1100.0]) {
        final narrow = width < 900;
        for (final head in [
          HomeTitle(
            card: true,
            title: 'Bună, Alexandru-Constantin',
            text: 'O propoziție despre ce se poate face aici, pe mai multe rânduri pe telefon.',
            narrow: narrow,
            actions: [for (final a in ['Atelier', 'Clase și teme', 'Problemă nouă']) HomeButton(text: a, primary: a == 'Atelier', onTap: () {})],
            side: side,
          ),
          HomeWho(
            name: 'Alexandru-Constantin Popescu-Ionescu',
            image: '',
            color: Pb.primary,
            narrow: narrow,
            text: 'Profesor de informatică, 3 ani de experiență',
            tags: const [HomeTag('Profil verificat', Pb.primary), Text('un.email.destul.de.lung@exemplu.ro')],
            actions: [HomeButton(text: 'Editează profilul', primary: false, onTap: () {})],
            onPhoto: () {},
            side: side,
          ),
        ]) {
          await show(t, width, head);
          expect(t.takeException(), isNull, reason: '$width px');
          final cards = find.byType(HomeCard);
          expect(cards, findsNWidgets(2));
          final (a, b) = (t.getRect(cards.first), t.getRect(cards.last));
          if (narrow) {
            expect(b.top, greaterThan(a.bottom));
            expect(b.width, a.width);
          } else {
            expect((b.top, b.bottom), (a.top, a.bottom));
            expect(b.left, greaterThan(a.right));
          }
        }
      }
    });

    testWidgets('the shared pieces fit a phone and a desktop, ${mode.name}', (t) async {
      ThemeManager.themeNotifier.value = mode;
      ThemeManager.deckNotifier.value = true;
      for (final width in const [320.0, 390.0, 1100.0]) {
        await show(
          t,
          width,
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            HomeTitle(
              title: 'Un titlu destul de lung pentru o pagină',
              text: 'O propoziție despre ce se poate face aici, pe mai multe rânduri pe telefon.',
              narrow: width < 900,
              above: HomeBack(text: 'Înapoi', onTap: () {}),
              actions: [for (final v in PbVariant.values) PbButton(text: v.name, icon: Icons.check, variant: v, onPressed: () {})],
              side: const PbCard(title: 'Card', child: Text('Conținut')),
            ),
            for (final s in PbSize.values) PbButton(text: 'Un buton', size: s, fullWidth: true, onPressed: () {}),
            for (final a in PbAlertType.values) PbAlert(type: a, icon: Icons.info_outline, text: 'Un mesaj mai lung, care ocupă mai multe rânduri pe telefon.'),
            Container(decoration: ckDeco(r: 16), height: 40),
            Align(alignment: Alignment.centerLeft, child: ThemeDeck(compact: width < 750)),
          ]),
        );
        expect(t.takeException(), isNull, reason: '$width px');
      }
    });
  }

  testWidgets('a button is pressed once, and not at all while it is off or loading', (t) async {
    var n = 0;
    await show(
      t,
      500,
      Column(children: [
        PbButton(text: 'Merge', onPressed: () => n++),
        const PbButton(text: 'Oprit', onPressed: null),
        PbButton(text: 'Se încarcă', loading: true, onPressed: () => n++),
      ]),
    );
    await t.tap(find.text('Merge'));
    await t.tap(find.text('Oprit'));
    await t.tap(find.text('Se încarcă'));
    expect(n, 1);
  });

  testWidgets('a button with no room for its words shortens them', (t) async {
    await show(
      t,
      500,
      Column(children: [
        SizedBox(width: 90, child: PbButton(text: 'Un text mult prea lung', icon: Icons.check, onPressed: () {})),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [PbButton(text: 'Fără margini', onPressed: () {})])),
      ]),
    );
    expect(t.takeException(), isNull);
  });

  // A shadow stretched below the size it was drawn for shows as a dark ring:
  // darkest a step away from the card instead of right next to it.
  testWidgets('the shadow only gets lighter away from a card, also from a short one', (t) async {
    for (final height in const [44.0, 60.0, 120.0, 240.0]) {
      final key = GlobalKey();
      await show(
        t,
        600,
        RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: Colors.white,
            child: Padding(padding: const EdgeInsets.all(100), child: Container(height: height, decoration: HomeDeco())),
          ),
        ),
      );
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
        final px = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        int red(int x, int y) => px.getUint8((y * img.width + x) * 4);
        final below = [for (var d = 2; d < 96; d++) red(300, 100 + height.round() + d)];
        final right = [for (var d = 2; d < 96; d++) red(500 + d, 100 + height.round() ~/ 2)];
        for (final side in [below, right]) {
          for (var i = 1; i < side.length; i++) {
            expect(side[i], greaterThanOrEqualTo(side[i - 1] - 1), reason: '$height px high, ${i + 2} px away');
          }
          expect(side.last, greaterThan(250), reason: 'the shadow ends');
        }
        expect(below.first, lessThan(250), reason: 'there is a shadow');
        img.dispose();
      });
    }
  });
}
