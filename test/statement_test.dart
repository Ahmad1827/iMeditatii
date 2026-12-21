// A statement in sections: the text as written, only placed better.
import 'details_io.dart';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:iMeditatii/statement.dart';

void main() {
  markupTests();
  pictureTests();
  test('the olympiad line becomes the source, the example paragraph goes to the example', () {
    final p = StatementParts.parse(
      'Olimpiada de Informatică, etapa județeană (OJI) 2024, clasa a IX-a. Ca la olimpiadă, datele se citesc din fișierul macarie.in, iar rezultatul se scrie în fișierul macarie.out.\n\n'
      'Macarie a primit o temă.\n\nExemplu: pentru A = (32, 42) ...',
      file: 'macarie',
    );
    expect(p.source, 'Olimpiada de Informatică, etapa județeană (OJI) 2024, clasa a IX-a.'); // the file sentence: in its own box
    expect(p.body, ['Macarie a primit o temă.']);
    expect(p.examples, ['Exemplu: pentru A = (32, 42) ...']);
  });

  test('a plain statement is all task', () {
    final p = StatementParts.parse('Se dau două numere întregi. Să se calculeze suma lor.');
    expect(p.source, '');
    expect(p.body, ['Se dau două numere întregi. Să se calculeze suma lor.']);
    expect(p.examples, isEmpty);
  });

  test('function headers and rows of numbers go in monospace, prose stays prose', () {
    expect(StatementParts.isCodeLine('int impare(int n)'), isTrue);
    expect(StatementParts.isCodeLine('void dublare(int &n)'), isTrue);
    expect(StatementParts.isCodeLine('int medie(int v[], int n)'), isTrue);
    expect(StatementParts.isCodeLine('1 3 -10 2 1'), isTrue);
    expect(StatementParts.isCodeLine('Scrie definiția completă a subprogramului:'), isFalse);
    expect(StatementParts.isCodeLine('1. Indicii liniilor lui T cu suma elementelor maximă.'), isFalse);
    expect(StatementParts.isCodeLine('-10⁹ ≤ a, b ≤ 10⁹'), isFalse);
    expect(StatementParts.runs('Exemplu: pentru matricea\n1 2\n3 4\ncâștigul este 42.'), [
      (false, 'Exemplu: pentru matricea'),
      (true, '1 2\n3 4'),
      (false, 'câștigul este 42.'),
    ]);
  });

  test('no text is lost: every paragraph of every problem lands somewhere', () {
    final details = readAllDetails();
    for (final subject in details.values) {
      for (final grade in (subject as Map<String, dynamic>).values) {
        for (final e in (grade as Map<String, dynamic>).values) {
          final d = '${e['description']}';
          final p = StatementParts.parse(d);
          final words = (String s) => s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).join(' ');
          expect(words([p.source, ...p.body, ...p.examples].join(' ')).length, words(d).length, reason: '${e['title']}');
          expect(p.body, isNotEmpty, reason: '${e['title']}');
        }
      }
    }
  });
}

void markupTests() {
  test('a problem with its own sections keeps them; an old one is sorted from description', () {
    final p = StatementParts.of({'context': 'Un număr e ascendent dacă ...', 'cerinta': 'Scrie subprogramul.\n\nAl doilea paragraf.', 'description': 'ignored'});
    expect(p.context, ['Un număr e ascendent dacă ...']);
    expect(p.body, ['Scrie subprogramul.', 'Al doilea paragraf.']);
    expect(StatementParts.of({'description': 'Se dă n.'}).body, ['Se dă n.']);
  });

  test('blocks: prose, bullets, lettered parts, formulas and boxes', () {
    expect(Markup.blocks('Se dă:\n• n, un număr;\n• x și y.\nApoi'), [
      const StatementBlock(BlockKind.prose, ['Se dă:']),
      const StatementBlock(BlockKind.bullets, ['n, un număr;', 'x și y.']),
      const StatementBlock(BlockKind.prose, ['Apoi']),
    ]);
    expect(Markup.blocks('a) Calculează \$f(1)\$.\nb) Arată că\n  f e crescătoare.'),
        [const StatementBlock(BlockKind.parts, [r'Calculează $f(1)$.', 'Arată că f e crescătoare.'], labels: ['a)', 'b)'])]);
    expect(Markup.blocks('Fie\n\$\$A=1\$\$\nși'), [
      const StatementBlock(BlockKind.prose, ['Fie']),
      const StatementBlock(BlockKind.math, ['A=1']),
      const StatementBlock(BlockKind.prose, ['și']),
    ]);
    expect(Markup.blocks('Calculează \$\$A = 1.\$\$ Apoi \$B\$.'), [
      const StatementBlock(BlockKind.prose, ['Calculează']),
      const StatementBlock(BlockKind.math, ['A = 1.']),
      const StatementBlock(BlockKind.prose, ['Apoi \$B\$.']),
    ]);
    expect(Markup.blocks('```\nab\ncd\n```'), [const StatementBlock(BlockKind.code, ['ab\ncd'])]);
    expect(Markup.blocks('Scrie:\nint f(int n)'), [
      const StatementBlock(BlockKind.prose, ['Scrie:']),
      const StatementBlock(BlockKind.code, ['int f(int n)']),
    ]);
  });

  test('spans: code, formulas, bold; an open marker and an escaped dollar stay text', () {
    expect(Markup.spans(r'Fie `n` și $x^2$, **cel mult** 5'), [
      const StatementSpan(SpanKind.text, 'Fie '),
      const StatementSpan(SpanKind.code, 'n'),
      const StatementSpan(SpanKind.text, ' și '),
      const StatementSpan(SpanKind.tex, 'x^2'),
      const StatementSpan(SpanKind.text, ', '),
      const StatementSpan(SpanKind.bold, 'cel mult'),
      const StatementSpan(SpanKind.text, ' 5'),
    ]);
    expect(Markup.spans(r'costă 5\$ și $ rămâne'), [const StatementSpan(SpanKind.text, r'costă 5$ și $ rămâne')]);
    expect(Markup.plain(r'**Scrie** `f` cu $x^2$'), 'Scrie f cu x^2');
  });

  test('every statement field of every problem has its markup closed', () {
    final details = readAllDetails();
    for (final subject in details.values) {
      for (final grade in (subject as Map<String, dynamic>).values) {
        for (final e in (grade as Map<String, dynamic>).values) {
          for (final f in ['context', 'cerinta', 'input', 'output', 'explicatie', 'hint', 'solutie']) {
            final t = (e[f] ?? '').toString().replaceAll(r'\$', '');
            expect(RegExp(r'\$').allMatches(t).length.isEven, isTrue, reason: '${e['title']}: $f has an open \$');
            expect(RegExp('`').allMatches(t).length.isEven, isTrue, reason: '${e['title']}: $f has an open `');
          }
        }
      }
    }
  });
}

void pictureTests() {
  test('a figure is a line of its own, with its size; plain text leaves it out', () {
    final b = Markup.blocks('Grilă:\n\n![362x362](assets/acadnet/2001_1.png)\n\nCelulele gri.');
    expect(b.map((b) => b.kind), [BlockKind.prose, BlockKind.figure, BlockKind.prose]);
    expect(b[1].text, 'assets/acadnet/2001_1.png');
    expect(b[1].figureSize, (362.0, 362.0));
    expect(Markup.blocks('![](a.png)').single.figureSize, isNull);
    expect(Markup.blocks('Vezi ![](a.png) aici').single.kind, BlockKind.prose); // in a sentence it is text
    expect(Markup.figures('a\n![1x2](x.png)\nb\n![3x4](y.png)'), ['x.png', 'y.png']);
    expect(Markup.plain('Grilă:\n![362x362](assets/acadnet/2001_1.png)\nGata.').contains('!['), isFalse);
  });

  test('a statement shows each of its figures where it belongs, at its real size', () {
    final details = readAllDetails();
    var n = 0;
    for (final subject in details.values) {
      for (final grade in (subject as Map<String, dynamic>).values) {
        for (final e in (grade as Map<String, dynamic>).values) {
          final text = [for (final k in ['context', 'cerinta', 'description', 'input', 'output', 'explicatie']) '${e[k] ?? ''}'].join('\n');
          // nothing sends the reader to a button the sheet doesn't have
          expect(text.contains('butonul „Figurile”'), isFalse, reason: '${e['title']}');
          final pics = e['imagine_originala'];
          final shown = {for (final k in ['context', 'cerinta', 'input', 'output', 'explicatie']) ...Markup.figures('${e[k] ?? ''}')};
          if (shown.isEmpty) continue;
          n++;
          // all of them, each once, and nothing that isn't one of its own
          expect(shown, {...(pics as List)}, reason: '${e['title']}');
          for (final k in ['context', 'cerinta', 'input', 'output', 'explicatie']) {
            for (final b in Markup.blocks('${e[k] ?? ''}').where((b) => b.kind == BlockKind.figure)) {
              final bytes = File(b.text).readAsBytesSync();
              if (b.text.endsWith('.png')) {
                final w = bytes.buffer.asByteData().getUint32(16), h = bytes.buffer.asByteData().getUint32(20);
                expect(b.figureSize, (w.toDouble(), h.toDouble()), reason: '${e['title']}: ${b.text}');
              } else {
                expect(b.figureSize, isNotNull, reason: '${e['title']}: ${b.text}');
              }
            }
          }
        }
      }
    }
    expect(n, greaterThanOrEqualTo(28)); // AcadNet 14, OJI 14 (Veri's figures still open from the button)
  });

  test('every original picture a problem links to comes with the app', () {
    final details = readAllDetails();
    var n = 0;
    for (final subject in details.values) {
      for (final grade in (subject as Map<String, dynamic>).values) {
        for (final e in (grade as Map<String, dynamic>).values) {
          final p = e['imagine_originala'];
          if (p == null) continue;
          n++;
          // one page of a BAC paper, or the figures of an AcadNet or OJI statement
          for (final f in p is List ? p : [p]) {
            expect(File('$f').existsSync(), isTrue, reason: '${e['title']}: $f');
          }
          expect('${e['sursa']}', anyOf(startsWith('BAC'), startsWith('AcadNet'), startsWith('OJI')), reason: '${e['title']}');
        }
      }
    }
    expect(n, greaterThan(0));
  });
}
