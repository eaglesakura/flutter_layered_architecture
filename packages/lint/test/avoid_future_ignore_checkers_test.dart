import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:flutter_layered_architecture_lint/src/avoid_future_ignore/avoid_future_ignore_checkers.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/resolved_source_harness.dart';

const _header = "import 'dart:async';\n";

void main() {
  late ResolvedSourceHarness harness;

  setUpAll(() {
    harness = ResolvedSourceHarness.create();
  });

  tearDownAll(() async {
    await harness.dispose();
  });

  Future<int> violationCount(String body) async {
    final result = await harness.resolve(_header + body);
    return findAvoidFutureIgnoreViolations(result.unit).length;
  }

  group('Future.ignore() を検出する', () {
    test('Future<int>.value(1).ignore() を検出する', () async {
      expect(
        await violationCount('void f() { Future<int>.value(1).ignore(); }'),
        1,
      );
    });

    test('変数経由の ignore() を検出する', () async {
      expect(
        await violationCount('''
void f() {
  final future = Future<void>.delayed(Duration.zero);
  future.ignore();
}
'''),
        1,
      );
    });

    test('メソッド呼び出しのチェーンを検出する', () async {
      expect(
        await violationCount('''
Future<int> getFuture() async => 1;

void f() {
  getFuture().ignore();
}
'''),
        1,
      );
    });

    test('2 箇所の ignore() を 2 件検出する', () async {
      expect(
        await violationCount('''
void f() {
  Future<int>.value(1).ignore();
  Future<void>.delayed(Duration.zero).ignore();
}
'''),
        2,
      );
    });
  });

  group('Future.ignore() 以外は検出しない', () {
    test('同名メソッドを持つ独自型は検出しない', () async {
      expect(
        await violationCount('''
final class Ignorer {
  void ignore() {}
}

void f() {
  Ignorer().ignore();
}
'''),
        0,
      );
    });

    test('await した Future は検出しない', () async {
      expect(
        await violationCount('void f() async { await Future<int>.value(1); }'),
        0,
      );
    });

    test('.then / .catchError / .onError は検出しない', () async {
      expect(
        await violationCount('''
void f() {
  Future<int>.value(1).then((value) => value);
  Future<int>.value(1).catchError((Object error) => 0);
  Future<int>.value(1).onError((Object error, StackTrace stackTrace) => 0);
}
'''),
        0,
      );
    });

    test('unawaited() は検出しない', () async {
      expect(
        await violationCount('void f() { unawaited(Future<int>.value(1)); }'),
        0,
      );
    });
  });

  group('shouldSkipAvoidFutureIgnoreLint', () {
    test('lib/ 配下の通常ファイルはスキップしない', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidFutureIgnoreLint(
          path: p.join(harness.root, 'lib', 'a.dart'),
          unit: unit,
        ),
        isFalse,
      );
    });

    test('test/ 配下はスキップする', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidFutureIgnoreLint(
          path: p.join(harness.root, 'test', 'a.dart'),
          unit: unit,
        ),
        isTrue,
      );
    });

    test('part of ファイルはスキップする', () {
      final unit = parseString(content: "part of 'a.dart';\nclass A {}").unit;
      expect(
        shouldSkipAvoidFutureIgnoreLint(
          path: p.join(harness.root, 'lib', 'a.dart'),
          unit: unit,
        ),
        isTrue,
      );
    });

    test('生成ファイルはスキップする', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidFutureIgnoreLint(
          path: p.join(harness.root, 'lib', 'a.gen.dart'),
          unit: unit,
        ),
        isTrue,
      );
    });

    test('lib/ 配下でないパスはスキップする', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidFutureIgnoreLint(
          path: p.join(harness.root, 'tool', 'a.dart'),
          unit: unit,
        ),
        isTrue,
      );
    });
  });
}
