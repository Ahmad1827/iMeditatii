// Selecting with the mouse while the code scrolls: the start stays where the
// mouse was pressed, the end follows the mouse.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iMeditatii/acs_screen.dart';
import 'package:iMeditatii/code_workbench.dart';

void main() {
  final code = [for (var i = 1; i <= 120; i++) 'int x$i = $i;'].join('\n');
  int lineOf(String text, int offset) => '\n'.allMatches(text.substring(0, offset)).length + 1;

  Future<CodeController> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(800, 400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = CodeController(text: code);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: CodeEditor(controller: c))));
    await t.pump();
    return c;
  }

  ScrollController vertical(WidgetTester t) =>
      t.widget<SingleChildScrollView>(find.byWidgetPredicate((w) => w is SingleChildScrollView && w.scrollDirection == Axis.vertical)).controller!;

  testWidgets('scrolled with the wheel while selecting, the start stays put', (t) async {
    final c = await pump(t);
    final g = await t.startGesture(const Offset(120, 60), kind: PointerDeviceKind.mouse, buttons: kPrimaryMouseButton);
    await t.pump();
    await g.moveTo(const Offset(160, 200));
    await t.pump();
    final start = c.selection.baseOffset;
    expect(lineOf(code, start), lessThan(5));
    vertical(t).jumpTo(900);
    await t.pump();
    await g.moveTo(const Offset(170, 220));
    await t.pump();
    expect(c.selection.baseOffset, start);
    expect(lineOf(code, c.selection.extentOffset), greaterThan(40));
    await g.up();
  });

  testWidgets('dragged below the editor, the code scrolls and the selection grows', (t) async {
    final c = await pump(t);
    final g = await t.startGesture(const Offset(120, 60), kind: PointerDeviceKind.mouse, buttons: kPrimaryMouseButton);
    await t.pump();
    await g.moveTo(const Offset(160, 300));
    await t.pump();
    await g.moveTo(const Offset(160, 398));
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final start = c.selection.baseOffset;
    expect(vertical(t).offset, greaterThan(0));
    expect(lineOf(code, start), lessThan(5));
    expect(lineOf(code, c.selection.extentOffset), greaterThan(20));
    await g.up();
    await t.pump(const Duration(milliseconds: 100));
    final after = vertical(t).offset;
    await t.pump(const Duration(milliseconds: 100));
    expect(vertical(t).offset, after, reason: 'stops when the mouse is let go');
  });

  test('Admitere: one course, its folder opens it', () {
    expect(acsGroup('admitere'), isNotNull);
    expect(acsSubject('admitere'), isNotNull);
    expect(acsTrail('admitere'), [('admitere', '/acs/admitere')]);
  });
}
