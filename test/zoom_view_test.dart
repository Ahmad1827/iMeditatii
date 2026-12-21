import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iMeditatii/zoom_view.dart';

void main() {
  // a tall page in a 400 × 300 view
  Future<ZoomViewState> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ZoomView(child: Column(children: [for (var i = 0; i < 40; i++) SizedBox(height: 50, child: Text('rândul $i'))])),
      ),
    ));
    return tester.state<ZoomViewState>(find.byType(ZoomView));
  }

  ScrollPosition vertical(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).first).position;
  ScrollPosition horizontal(WidgetTester tester) => tester.state<ScrollableState>(find.byType(Scrollable).at(1)).position;

  Future<void> wheel(WidgetTester tester, Offset delta) async {
    final p = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(p.hover(const Offset(200, 150)));
    await tester.sendEventToBinding(p.scroll(delta));
    await tester.pump();
  }

  Future<void> pinch(WidgetTester tester, double scale) async {
    final p = TestPointer(1, PointerDeviceKind.trackpad);
    await tester.sendEventToBinding(p.hover(const Offset(200, 150)));
    await tester.sendEventToBinding(p.scale(scale));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('the wheel scrolls the page at 100%', (tester) async {
    final z = await pump(tester);
    await wheel(tester, const Offset(0, 200));
    expect(vertical(tester).pixels, 200);
    expect(z.zoom, 1);
    expect(horizontal(tester).maxScrollExtent, 0); // nothing sideways at the page's width
  });

  testWidgets('a pinch zooms, and zoomed in the page scrolls both ways', (tester) async {
    final z = await pump(tester);
    await pinch(tester, 1.25);
    await pinch(tester, 1.6); // a big step is held to ×1.25
    expect(z.zoom, closeTo(1.5625, 1e-6));
    expect(vertical(tester).maxScrollExtent, closeTo(2000 * 1.5625 - 300, 1e-6));
    expect(horizontal(tester).maxScrollExtent, closeTo(400 * 0.5625, 1e-6));
    // the point under the pointer stayed under it
    expect(vertical(tester).pixels, closeTo(150 * 0.5625, 1e-6));
    expect(horizontal(tester).pixels, closeTo(200 * 0.5625, 1e-6));
    await wheel(tester, const Offset(0, 300));
    expect(vertical(tester).pixels, closeTo(150 * 0.5625 + 300, 1e-6));
    await wheel(tester, const Offset(60, 0));
    expect(horizontal(tester).pixels, closeTo(200 * 0.5625 + 60, 1e-6));
  });

  testWidgets('zoomed in and back out, the page still scrolls to its end', (tester) async {
    final z = await pump(tester);
    await pinch(tester, 1.25);
    await pinch(tester, 1.25);
    await wheel(tester, const Offset(0, 4000));
    for (var i = 0; i < 6; i++) {
      await pinch(tester, 0.8);
    }
    expect(z.zoom, closeTo(0.5, 1e-6));
    expect(vertical(tester).maxScrollExtent, 2000 * 0.5 - 300);
    expect(horizontal(tester).maxScrollExtent, 0);
    expect(vertical(tester).pixels, inInclusiveRange(0, 700));
    await wheel(tester, const Offset(0, -5000));
    expect(vertical(tester).pixels, 0);
    await wheel(tester, const Offset(0, 5000));
    expect(vertical(tester).pixels, 700);
    // and back to 100% with the button
    await tester.tap(find.byTooltip('Pe toată lățimea (0)'));
    await tester.pump();
    await tester.pump();
    expect(z.zoom, 1);
    expect(vertical(tester).maxScrollExtent, 2000 - 300);
  });

  testWidgets('Ctrl + the wheel zooms instead of scrolling', (tester) async {
    final z = await pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await wheel(tester, const Offset(0, -150));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(z.zoom, closeTo(1.25, 1e-6)); // one notch: a step, not a jump
    expect(vertical(tester).pixels, greaterThan(0)); // moved to keep the pointer's point, not scrolled 150 up
  });

  testWidgets('the buttons and the keys step the zoom', (tester) async {
    final z = await pump(tester);
    await tester.tap(find.byTooltip('Mărește (+)'));
    await tester.pump();
    expect(z.zoom, 1.25);
    await tester.tap(find.byTooltip('Micșorează (−)'));
    await tester.tap(find.byTooltip('Micșorează (−)'));
    await tester.pump();
    expect(z.zoom, 0.8);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
    await tester.pump();
    expect(z.zoom, 1);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('two fingers zoom', (tester) async {
    final z = await pump(tester);
    final a = await tester.startGesture(const Offset(150, 150), pointer: 1);
    final b = await tester.startGesture(const Offset(250, 150), pointer: 2);
    await tester.pump();
    await a.moveTo(const Offset(100, 150));
    await b.moveTo(const Offset(300, 150));
    await tester.pump();
    await tester.pump();
    expect(z.zoom, closeTo(2, 1e-6));
    await a.up();
    await b.up();
    await tester.pump();
    // one finger scrolls again
    await tester.drag(find.text('rândul 5'), const Offset(0, -100));
    await tester.pump();
    expect(vertical(tester).pixels, greaterThan(0));
  });
}
