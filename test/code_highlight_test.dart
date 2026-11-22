import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/ui_components.dart';

/// The words drawn in the colour of [like]'s token.
List<String> sameColour(String code, String like, {String lang = 'cpp'}) {
  final spans = CodeHighlighter.span(code, const TextStyle(), lang: lang).children!.cast<TextSpan>();
  final c = spans.firstWhere((s) => s.text == like).style!.color;
  return [for (final s in spans) if (s.style?.color == c && s.text!.trim().isNotEmpty) s.text!];
}

void main() {
  test('library functions have a colour of their own, when called and spelled right', () {
    const code = '#include <cstring>\nint max = 0;\nint n = strlen(s); strlenn(s);\nv.push_back(max(a, b)); s.size ();\nsort(v.begin(), v.end());';
    expect(sameColour(code, 'strlen'), ['strlen', 'push_back', 'max', 'size', 'sort', 'begin', 'end']);
  });

  test('the header after #include is drawn like a string', () {
    expect(sameColour('#include <cstring>\nchar s[] = "ab";', '"ab"'), [' <cstring>', '"ab"']);
  });

  test('python: builtins and methods', () {
    const code = 'v = sorted(map(int, input().split()))\nv.append(abs(x))\nsum = 0';
    expect(sameColour(code, 'sorted', lang: 'python'), ['sorted', 'map', 'split', 'append', 'abs']);
  });
}
