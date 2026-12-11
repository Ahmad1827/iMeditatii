// The Grile zone: multiple-choice questions by chapter (assets/data/grile.json,
// built and checked by tool/grile/build.py), taken as tests with an
// explanation after every answer and the last answers kept on the device.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:iMeditatii/grile.dart';
import 'package:iMeditatii/theme_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final source = File('assets/data/grile.json').readAsStringSync();
  final sets = GrileSet.parse(source);
  final exercises = jsonDecode(File('assets/data/exercises.json').readAsStringSync()) as Map<String, dynamic>;

  setUpAll(() => GrileSet.load()); // read for real once, so the zone below finds it read
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ThemeManager.themeNotifier.value = ThemeMode.light;
    ThemeManager.styleNotifier.value = AppStyleMode.clean;
  });

  test('every grilă parses, has four different options, one right, an explanation and a level', () {
    final raw = jsonDecode(source)['seturi'] as List;
    expect(sets.length, raw.length);
    final ids = <String>{};
    for (final (k, s) in sets.indexed) {
      final count = [for (final sec in raw[k]['sectiuni'] as List) ...(sec['intrebari'] as List)].length;
      expect(s.all.length, count, reason: '${s.id}: a grilă that does not parse');
      // its chapter is a real chapter of the problem list
      expect((exercises[s.subject]?[s.grade] as Map?)?.containsKey(s.chapter), isTrue, reason: s.chapter);
      for (final q in s.all) {
        expect(ids.add(q.id), isTrue, reason: 'the id ${q.id} twice');
        expect(q.options.length, 4, reason: q.id);
        expect(q.options.toSet().length, 4, reason: q.id);
        expect(q.explanation, isNotEmpty, reason: q.id);
        expect(['ușoară', 'medie', 'grea', 'dificil', 'foarte dificil', 'extrem de dificil'], contains(q.level), reason: q.id);
      }
      // the right answer isn't always in the same place
      expect(s.all.map((q) => q.answer).toSet().length, 4, reason: s.id);
    }
    final dei = sets.firstWhere((s) => s.id == 'dei');
    expect(dei.chapter, '4. Divide et Impera');
    expect(dei.all.length, 132);
    expect(dei.sections.length, 8);
    final rec = sets.firstWhere((s) => s.id == 'rec');
    expect((rec.grade, rec.chapter), ('10', '3. Recursivitate'));
    expect(rec.all.length, 63);
    expect(rec.sections.length, 8);
    // BAC, Subiectele I și II: three steps above grea, three of each in every section
    final bac = sets.firstWhere((s) => s.id == 'bac');
    expect(bac.grade, '12');
    expect(bac.all.length, 63);
    for (final sec in bac.sections) {
      for (final l in ['dificil', 'foarte dificil', 'extrem de dificil']) {
        expect(sec.questions.where((q) => q.level == l).length, 3, reason: '${sec.title}: $l');
      }
    }
  });

  testWidgets('a quick test: ten questions, the explanation after each, the score at the end, the answers kept', (t) async {
    await t.binding.setSurfaceSize(const Size(1100, 2600));
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: GrileView(subject: 'Informatică', isMobile: false, random: Random(7)))),
    ));
    await t.pumpAndSettle();
    expect(find.text('Recursivitate'), findsOneWidget);
    expect(find.text('Divide et Impera'), findsOneWidget);
    // the BAC set under it, with its own three steps to pick from
    expect(find.text('BAC · Subiectele I și II'), findsOneWidget);
    for (final l in ['Dificile (21)', 'Foarte dificile (21)', 'Extrem de dificile (21)']) {
      expect(find.text(l), findsOneWidget);
    }
    expect(find.text('Încă n-ai răspuns la nicio grilă de aici.'), findsNWidgets(3));

    await t.tap(find.text('Test rapid · 10').first);
    await t.pumpAndSettle();
    final all = sets.first.all; // Recursivitate, the first set
    for (var k = 0; k < 10; k++) {
      expect(find.text('${k + 1} / 10'), findsOneWidget);
      // the question on screen, and its right option; the first two answered wrong
      // (some questions share their wording, so the options and the code say which)
      final q = all.firstWhere((q) =>
          find.text(q.question).evaluate().isNotEmpty &&
          q.options.every((o) => find.text(o).evaluate().isNotEmpty) &&
          (q.code == null || find.textContaining(q.code!.split('\n').first, findRichText: true).evaluate().isNotEmpty));
      final right = q.options[q.answer];
      final target = k < 2 ? q.options.firstWhere((o) => o != right) : right;
      await t.tap(find.text(target).first);
      await t.pumpAndSettle();
      expect(find.textContaining(k < 2 ? 'Greșit. Răspunsul corect: ' : 'Corect!'), findsOneWidget);
      expect(find.text(q.explanation), findsOneWidget);
      await t.tap(find.text(k == 9 ? 'Vezi rezultatul' : 'Următoarea'));
      await t.pumpAndSettle();
    }
    expect(find.text('8 din 10 corecte'), findsOneWidget);
    expect(find.text('Ce ai greșit'), findsOneWidget);
    expect(find.text('Reia greșelile · 2'), findsOneWidget);

    final saved = jsonDecode((await SharedPreferences.getInstance()).getString(GrileProgress.key)!) as Map<String, dynamic>;
    expect(saved.length, 10);
    expect(saved.values.where((v) => v == false).length, 2);

    // back to the zone: the two wrong ones wait under „Greșelile mele”
    await t.tap(find.text('Înapoi la grile'));
    await t.pumpAndSettle();
    expect(find.text('Greșelile mele · 2'), findsOneWidget);
    expect(find.textContaining('Corecte: 8 · greșite: 2'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('the keyboard answers: a letter picks, Enter goes on, Escape leaves', (t) async {
    await t.binding.setSurfaceSize(const Size(1100, 2600));
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: GrileView(subject: 'Informatică', isMobile: false, random: Random(3)))),
    ));
    await t.pumpAndSettle();
    await t.tap(find.text('Exersează').first);
    await t.pumpAndSettle();
    expect(find.textContaining('1 / '), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.keyB);
    await t.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^(Corect!|Greșit\.)')), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.textContaining('2 / '), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Pe secțiuni'), findsNWidgets(3)); // one per set
  });

  testWidgets('on a phone nothing overflows, code included', (t) async {
    await t.binding.setSurfaceSize(const Size(360, 3200));
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: GrileView(subject: 'Informatică', isMobile: true, random: Random(1)))),
    ));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    // the section of what code prints: every question has code
    final i = sets.first.sections.indexWhere((s) => s.title == 'Ce se afișează');
    await t.tap(find.text('Exersează').at(i));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('a subject without grile says so', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: GrileView(subject: 'Matematică', isMobile: false))));
    await t.pumpAndSettle();
    expect(find.text('Nu sunt încă grile pentru Matematică.'), findsOneWidget);
  });
}
