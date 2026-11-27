import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iMeditatii/problem_statement.dart';
import 'package:iMeditatii/statement_sheet.dart';
import 'package:iMeditatii/statement_text.dart';

// the test font draws every character as a square as wide as the font is big
final _long = List.generate(5, (i) => '${1000 + i}').join(' '); // 24 characters: shrinks on the sheet
final _huge = List.generate(40, (i) => '${1000 + i}').join(' '); // too long to shrink: wraps

/// Each line of [text] drawn whole: in no horizontal scroll, no wider than the
/// room it has, nothing clipped.
void expectWhole(WidgetTester t, String text, {required bool wraps}) {
  final f = find.text(text);
  expect(f, findsOneWidget);
  expect(find.ancestor(of: f, matching: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.right)), findsNothing);
  final p = t.renderObject<RenderParagraph>(find.descendant(of: f, matching: find.byType(RichText)));
  expect(p.size.width, lessThanOrEqualTo(p.constraints.maxWidth));
  expect(p.didExceedMaxLines, isFalse);
  final lines = p.computeDryLayout(BoxConstraints(maxWidth: p.constraints.maxWidth)).height / p.getFullHeightForCaret(const TextPosition(offset: 0));
  expect(lines.round() > 1, wraps, reason: 'lines: $lines');
  expect(t.takeException(), isNull);
}

void main() {
  testWidgets('a long line of an example shrinks to fit, one too long wraps', (t) async {
    t.view.physicalSize = const Size(700, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final ex = {'input': _long, 'output': _huge};
    // the sheet, also what the homework PDF is cut from
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: StatementSheet(SheetText(title: 'T', paragraphs: const ['p'], examples: [ex])),
        ),
      ),
    ));
    expectWhole(t, _long, wraps: false);
    expectWhole(t, _huge, wraps: true);
    expect((t.widget<Text>(find.text(_long)).style!.fontSize)!, lessThan(14));

    // the problem's page, the boxes side by side and one under the other
    for (final w in [900.0, 400.0]) {
      t.view.physicalSize = Size(w, 2400);
      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProblemStatement(problem: {'title': 'T', 'cerinta': 'c', 'examples': [ex]}),
          ),
        ),
      ));
      await t.pumpAndSettle();
      expectWhole(t, _long, wraps: false);
      expectWhole(t, _huge, wraps: true);
    }
  });

  test('a line that fits keeps its size', () {
    const style = TextStyle(fontSize: 14);
    expect(FitLines.sizeFor('1 2 3', style, 400, TextScaler.noScaling), 14);
    expect(FitLines.sizeFor('1 2 3', style, 10, TextScaler.noScaling), 14 * 0.72);
  });
}
