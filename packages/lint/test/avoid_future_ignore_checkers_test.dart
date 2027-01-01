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

    test('Future を実装するサブタイプの ignore() を検出する', () async {
      expect(
        await violationCount('''
final class ImmediateFuture<T> implements Future<T> {
  ImmediateFuture(this._value);

  final T _value;

  @override
  Stream<T> asStream() => Stream<T>.value(_value);

  @override
  Future<T> catchError(
    Function onError, {
    bool Function(Object error)? test,
  }) =>
      this;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) async =>
      onValue(_value);

  @override
  Future<T> timeout(
    Duration timeLimit, {
    FutureOr<T> Function()? onTimeout,
  }) =>
      this;

  @override
  Future<T> whenComplete(FutureOr<void> Function() action) async {
    await action();
    return this;
  }
}

void f() {
  ImmediateFuture<int>(1).ignore();
}
'''),
        1,
      );
    });

    test('T extends Future の型パラメータ経由の ignore() を検出する', () async {
      expect(
        await violationCount('''
void ignoreLater<T extends Future<int>>(T future) {
  future.ignore();
}
'''),
        1,
      );
    });

    test('Future? に対する ?.ignore() を検出する', () async {
      expect(
        await violationCount('''
void f(Future<int>? future) {
  future?.ignore();
}
'''),
        1,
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

    test('Future に自作した ignore() 拡張は検出しない', () async {
      final result = await harness.resolve('''
import 'dart:async' hide FutureExtensions;

extension MyFutureIgnore<T> on Future<T> {
  void ignore() {}
}

void f() {
  Future<int>.value(1).ignore();
}
''');
      expect(findAvoidFutureIgnoreViolations(result.unit), isEmpty);
    });

    test('より具体的な Future 拡張の ignore() は検出しない', () async {
      expect(
        await violationCount('''
extension IntFutureIgnore on Future<int> {
  void ignore() {}
}

void f() {
  Future<int>.value(1).ignore();
}
'''),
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

    test('part of の *.g.dart はスキップする', () {
      final unit = parseString(content: "part of 'a.dart';\nclass A {}").unit;
      expect(
        shouldSkipAvoidFutureIgnoreLint(
          path: p.join(harness.root, 'lib', 'a.g.dart'),
          unit: unit,
        ),
        isTrue,
      );
    });

    test('part of の *.freezed.dart はスキップする', () {
      final unit = parseString(content: "part of 'a.dart';\nclass A {}").unit;
      expect(
        shouldSkipAvoidFutureIgnoreLint(
          path: p.join(harness.root, 'lib', 'a.freezed.dart'),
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
