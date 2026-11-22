import 'dart:convert';
import 'dart:io';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iMeditatii/classes_models.dart';
import 'package:iMeditatii/homework_export.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  testWidgets('a homework sheet: pages laid out, every problem on them', (t) async {
    await t.runAsync(() async {
      await _font('Arimo', ['assets/fonts/Arimo-Regular.ttf', 'assets/fonts/Arimo-Bold.ttf']);
      await _font('Cousine', ['assets/fonts/Cousine-Bold.ttf']);
      await _font('Inter', ['assets/fonts/Inter-Regular.ttf', 'assets/fonts/Inter-Bold.ttf']);
      final kx = '${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev/flutter_math_fork-0.7.4/lib/katex_fonts/fonts';
      for (final f in Directory(kx).listSync().whereType<File>()) {
        final family = f.uri.pathSegments.last.split('-').first;
        await _font('packages/flutter_math_fork/$family', [f.path]);
      }
    });
    t.view.physicalSize = const Size(1400, 1000);
    t.view.devicePixelRatio = 1;
    final problems = [
      for (final id in ['1', '2', '3', '4', '5', '6', '7', '8']) HwProblem(id: id, title: 'P$id', subject: 'Matematică', grade: '9'),
      for (final id in ['1', '4', '9']) HwProblem(id: id, title: 'I$id', subject: 'Informatică', grade: '9'),
    ];
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(onPressed: () => showHomeworkExport(c, problems: problems, chapter: '1. Mulțimi'), child: const Text('go')),
      ),
    ));
    await t.tap(find.text('go'));
    await t.pump();
    for (var i = 0; i < 100 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.textContaining('Nume și prenume'), findsNothing);
    expect(find.textContaining('Exercițiul 11.'), findsWidgets);
    expect(find.textContaining('11 pagini A4'), findsOneWidget);
    debugPrint(find.textContaining('pagini A4').evaluate().map((e) => (e.widget as Text).data).join());
    // the pages as the files get them, to look at
    final out = Platform.environment['SHEET_OUT'];
    if (out != null) {
      final boundaries = find.descendant(of: find.byType(FittedBox), matching: find.byType(RepaintBoundary)).evaluate().toList();
      for (final (i, e) in boundaries.indexed) {
        final b = e.renderObject! as RenderRepaintBoundary;
        await t.runAsync(() async {
          final img = await b.toImage(pixelRatio: 1);
          final png = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$out/page-${i + 1}.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
    }
    expect(t.takeException(), isNull);
  });

  test('the PDF: one A4 page per picture', () async {
    const w = 159, h = 225;
    final white = Uint8List(w * h * 4)..fillRange(0, w * h * 4, 255);
    final bytes = await sheetPdf([(white, w, h), (white, w, h)], title: 'Temă');
    final text = latin1.decode(bytes, allowInvalid: true);
    expect(text.startsWith('%PDF-'), isTrue);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(text).length, 2);
    expect(text, contains('/MediaBox[0 0 595.27559 841.88976]'));
  });
}
