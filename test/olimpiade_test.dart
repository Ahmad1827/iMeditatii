import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/grade_label.dart';
import 'package:iMeditatii/output_checkers.dart';

import 'details_io.dart';

void main() {
  final list = jsonDecode(File('assets/data/exercises.json').readAsStringSync())['Informatică']['Olimpiade'] as Map<String, dynamic>;
  final details = readAllDetails()['Informatică']['Olimpiade'] as Map<String, dynamic>;

  test('Olimpiade: a chapter per OJI year, newest first, each problem with a guide, tests and its source', () {
    expect(list.keys.first, '1. OJI 2026');
    expect(list.keys.toList(), ['1. OJI 2026', '2. OJI 2025', '3. OJI 2024', '4. OJI 2023']);
    for (final chapter in list.values) {
      for (final e in chapter as List) {
        final d = details[e['id']] as Map<String, dynamic>;
        expect(e['sursa'], startsWith('OJI '), reason: e['title']);
        final ghid = '${d['ghid']}';
        expect(File('web$ghid').existsSync(), isTrue, reason: '${e['title']}: $ghid');
        expect((d['tests'] as List).isNotEmpty, isTrue, reason: e['title']);
        expect(d['official_solution']['code'], contains('int main'), reason: e['title']);
        for (final p in (d['imagine_originala'] as List? ?? const [])) {
          expect(File('$p').existsSync(), isTrue, reason: '$p');
        }
        final checker = d['verificare'] as String?;
        if (checker != null) expect(outputCheckers.containsKey(checker), isTrue, reason: checker);
      }
    }
  });

  test('the sections come after the grades, AcadNet then Olimpiade', () {
    final g = ['Olimpiade', '12', 'AcadNet', '9', '10'];
    g.sort(compareGrades);
    expect(g, ['9', '10', '12', 'AcadNet', 'Olimpiade']);
  });
}
