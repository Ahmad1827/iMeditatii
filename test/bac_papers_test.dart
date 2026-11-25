import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/bac_papers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => BacPaper.all()); // read for real once, so the pages below find it read
  final papers = [
    for (final j in jsonDecode(File('assets/data/bac_papers.json').readAsStringSync()) as List) BacPaper.fromJson(j as Map<String, dynamic>)
  ];
  final problems = <Map<String, dynamic>>[
    for (final grade in (jsonDecode(File('assets/data/exercises.json').readAsStringSync())['Informatică'] as Map<String, dynamic>).entries)
      for (final chapter in (grade.value as Map<String, dynamic>).values)
        for (final e in chapter as List) {...(e as Map<String, dynamic>), 'grade': grade.key},
  ];

  test('every paper has its subject and its barem as PDFs in web/materiale/bac, newest year first', () {
    expect(papers.length, greaterThan(70));
    for (final p in papers) {
      for (final f in [p.subject, p.barem]) {
        final file = File('web$f');
        expect(file.existsSync(), isTrue, reason: f);
        expect(String.fromCharCodes(file.openSync().readSync(5)), '%PDF-', reason: f);
      }
      expect(p.sursa, startsWith('BAC ${p.year} · '));
    }
    final years = papers.map((p) => p.year).toList();
    expect(years, [...years]..sort((a, b) => b.compareTo(a)));
    expect(papers.map((p) => p.sursa).toSet().length, papers.length);
  });

  test('every BAC problem on the site points to its paper, but the two papers no archive still keeps', () {
    final missing = <String>{};
    for (final e in problems) {
      final s = '${e['sursa'] ?? ''}';
      if (!s.startsWith('BAC ')) continue;
      if (!papers.any((p) => p.isSourceOf(s))) missing.add(s.split(' · Subiectul').first);
    }
    expect(missing, {'BAC 2019 · Sesiunea august', 'BAC 2021 · Sesiunea specială'});
  });

  testWidgets('the tab lists a year\'s papers with the problems made from them', (t) async {
    await t.binding.setSurfaceSize(const Size(1200, 4000));
    final opened = <String>[];
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: BacPapersView(problems: problems, onOpenProblem: (e) => opened.add('${e['id']}'), isMobile: false),
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('Toți anii'), findsOneWidget);
    await t.tap(find.text('2024').first);
    await t.pumpAndSettle();
    expect(find.text('Sesiunea august'), findsOneWidget);
    expect(find.text('Subiect'), findsNWidgets(papers.where((p) => p.year == 2024).length));
    final first = problems.firstWhere((e) => '${e['sursa']}'.startsWith('BAC 2024 · Sesiunea august · Subiectul III.1'));
    await t.tap(find.text('III.1 ${first['title']}'));
    expect(opened, ['${first['id']}']);
  });

  testWidgets('on a phone the buttons go under the name, nothing overflows', (t) async {
    await t.binding.setSurfaceSize(const Size(360, 3000));
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: BacPapersView(problems: problems, onOpenProblem: (_) {}, isMobile: true))),
    ));
    await t.pump();
    await t.tap(find.text('2020').first);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Barem'), findsNWidgets(papers.where((p) => p.year == 2020).length));
    expect(t.takeException(), isNull);
  });
}
