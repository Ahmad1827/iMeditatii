import 'package:flutter_test/flutter_test.dart';
import 'package:iMeditatii/output_checkers.dart';

void main() {
  test('Mister accepts any array the algorithm turns into B, and nothing else', () {
    const input = '5 3\n1 2 2 2 1\n';
    expect(outputMatches('mister', input, '5 2 4 3 5', '5 2 4 3 5'), isTrue); // the statement's answer
    expect(outputMatches('mister', input, '5 2 4 3 5', '4 1 3 2 5'), isTrue); // the other one it names
    expect(outputMatches('mister', input, '5 2 4 3 5', '1 2 3 4 5'), isFalse); // gives B = 1 1 1 1 1
    expect(outputMatches('mister', input, '5 2 4 3 5', '5 2 4 3'), isFalse); // too short
    expect(outputMatches('mister', input, '5 2 4 3 5', '6 2 4 3 5'), isFalse); // a value above N
    expect(outputMatches('mister', input, '5 2 4 3 5', 'x'), isFalse);
  });

  test('Rotații: any rotations that take Gigel home, for the third task only', () {
    const input = '3\n4\nNNSV\n2 2\n';
    expect(outputMatches('rotatii', input, '0 270 90 90', '0 270 90 90'), isTrue);
    expect(outputMatches('rotatii', input, '0 270 90 90', '0 90 90 180'), isTrue); // the other answer the statement names
    expect(outputMatches('rotatii', input, '0 270 90 90', '0 0 0 0'), isFalse);
    expect(outputMatches('rotatii', input, '0 270 90 90', '0 270 90 45'), isFalse);
    expect(outputMatches('rotatii', '1\n4\nNNSV\n0 270 90 90\n', '2 2', '2 2'), isTrue);
    expect(outputMatches('rotatii', '1\n4\nNNSV\n0 270 90 90\n', '2 2', '2 3'), isFalse);
  });

  test('Eliberare: every car must have an empty road when it leaves', () {
    const input = '2 3\n>^v\n<^<\n';
    const statement = '1 2\n2 2\n2 1\n2 3\n1 3\n1 1';
    expect(outputMatches('eliberare', input, '', statement), isTrue);
    expect(outputMatches('eliberare', input, '', '1 2\n2 1\n2 2\n2 3\n1 3\n1 1'), isTrue); // 2 1 is free from the start
    expect(outputMatches('eliberare', input, '', '1 1\n1 2\n2 2\n2 1\n2 3\n1 3'), isFalse); // 1 1 is blocked by 1 2
    expect(outputMatches('eliberare', input, '', '1 2\n2 2\n2 1\n2 3\n1 3'), isFalse); // one car left behind
    expect(outputMatches('eliberare', input, '', '1 2\n1 2\n2 1\n2 3\n1 3\n1 1'), isFalse); // the same car twice
  });

  test('a real number is right within 0.001', () {
    expect(outputMatches('real3', '', '2.800000', '2.8'), isTrue);
    expect(outputMatches('real3', '', '2.800000', '2.8009'), isTrue);
    expect(outputMatches('real3', '', '2.800000', '2.802'), isFalse);
    expect(outputMatches('real3', '', '8.000000', '8'), isTrue);
    expect(outputMatches('real3', '', '8.000000', ''), isFalse);
  });

  test('Veri: walks with the smallest value, the first repeated node last', () {
    const input = '2\n4 4\n1 2 4\n1 3\n3 2\n2 3\n2 4\n';
    const right = '3\n1 3 2 3\n1\n3 2\n2\n3 2 4';
    expect(outputMatches('veri', input, right, right), isTrue);
    expect(outputMatches('veri', input, right, '4\n1 3 2 3 2\n0\n2\n1\n2 4'), isFalse); // the statement's wrong triplet
    expect(outputMatches('veri', '1\n4 4\n1 2 4\n1 3\n3 2\n2 3\n2 4\n', '5', '5'), isTrue);
  });

  test('without a checker the output must be the expected text', () {
    expect(outputMatches(null, '', '3', '3'), isTrue);
    expect(outputMatches(null, '', '3', '4'), isFalse);
    expect(outputMatches('nu-exista', '', '3', '3'), isTrue);
  });
}
