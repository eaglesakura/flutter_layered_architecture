import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:flutter_layered_architecture_lint/src/avoid_builtin_record/avoid_builtin_record_checkers.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/resolved_source_harness.dart';

/// 1 テストケース（違反件数の下限または 0 件を期待する）.
final class _Case {
  const _Case(this.name, this.source);

  /// テスト名.
  final String name;

  /// 解決する Dart ソース.
  final String source;
}

void main() {
  late ResolvedSourceHarness harness;

  setUpAll(() {
    harness = ResolvedSourceHarness.create();
  });

  tearDownAll(() async {
    await harness.dispose();
  });

  Future<int> violationCount(
    String source, {
    String? relativePath,
  }) async {
    final result = await harness.resolve(source, relativePath: relativePath);
    return findAvoidBuiltinRecordViolations(result.unit).length;
  }

  void runNone(String groupName, List<_Case> cases) {
    group(groupName, () {
      for (final testCase in cases) {
        // テスト対象:
        // findAvoidBuiltinRecordViolations
        //
        // テスト内容:
        // 許可される書き方では具体 Record の診断が出ない.
        test(testCase.name, () async {
          expect(
            await violationCount(testCase.source),
            0,
            reason: '${testCase.name} では診断件数が 0 であること',
          );
        });
      }
    });
  }

  void runSome(String groupName, List<_Case> cases) {
    group(groupName, () {
      for (final testCase in cases) {
        // テスト対象:
        // findAvoidBuiltinRecordViolations
        //
        // テスト内容:
        // 禁止位置に具体 Record があるとき診断が 1 件以上出る.
        test(testCase.name, () async {
          expect(
            await violationCount(testCase.source),
            greaterThanOrEqualTo(1),
            reason: '${testCase.name} では診断件数が 1 以上であること',
          );
        });
      }
    });
  }

  runNone('正常系（診断 0）', [
    const _Case(
      '通常の名前付き required 引数',
      'void example({required int hoge}) {}',
    ),
    const _Case(
      '通常の名前付き optional 引数',
      'void other({int hoge = 0, int fuga = 1}) {}',
    ),
    const _Case('抽象 Record の宣言', 'Record r;'),
    const _Case(
      '抽象 Record への Record リテラル保持',
      'Record r = (1, 2);',
    ),
    const _Case('List<Record>', 'List<Record> xs = [];'),
    const _Case(
      'typedef 宣言のみ',
      'typedef Pair = (int, int);',
    ),
    const _Case(
      '型注釈無しのパターン分解',
      'void f() { final (a, b) = (1, 2); }',
    ),
    const _Case(
      'as による Record キャスト',
      'Object f(Object e) => e as (int, int);',
    ),
    const _Case(
      'is による Record 判定',
      'bool f(Object e) => e is (int, int);',
    ),
    const _Case(
      '名前付き class の戻り・引数・ローカル',
      '''
class Pair {
  const Pair(this.a, this.b);
  final int a;
  final int b;
}
Pair f(Pair p) {
  final local = p;
  return local;
}
''',
    ),
    const _Case(
      'private class の戻り・引数・ローカル',
      '''
class _Pair {
  const _Pair(this.a, this.b);
  final int a;
  final int b;
}
_Pair f(_Pair p) {
  final local = p;
  return local;
}
''',
    ),
    const _Case(
      'Comparable<T> 循環 bound',
      'void f<T extends Comparable<T>>(T x) {}',
    ),
    const _Case(
      'catch の例外変数が抽象 Record',
      '''
void f() {
  try {} on Record catch (e) {}
}
''',
    ),
    const _Case(
      '型指定なしの catch',
      '''
void f() {
  try {} catch (e) {}
}
''',
    ),
    const _Case(
      'ローカル関数の戻りが具体 Record',
      '''
void f() {
  (int, int) local() => (1, 2);
}
''',
    ),
    const _Case(
      'ローカル関数の引数が具体 Record',
      '''
void f() {
  void local((int, int) pair) {}
  local((1, 2));
}
''',
    ),
    const _Case(
      'ローカル関数本体のローカル変数が具体 Record',
      '''
void f() {
  void local() {
    (int, int) x = (1, 2);
  }
  local();
}
''',
    ),
    const _Case(
      'クロージャの戻りが具体 Record（推論）',
      '''
void f() {
  final g = () => (1, 2);
}
''',
    ),
    const _Case(
      'クロージャの引数が具体 Record',
      '''
void f() {
  final g = ((int, int) pair) => pair;
  g((1, 2));
}
''',
    ),
    const _Case(
      'コールバック型引数推論とパターン分解',
      '''
T callback<T>(T Function() fn) => fn();

void f() {
  ({int a, int b}) inner() => (a: 1, b: 2);
  final (:a, :b) = callback(() {
    return inner();
  });
}
''',
    ),
    const _Case(
      'クロージャ本体のローカル変数が具体 Record',
      '''
void f() {
  final g = () {
    (int, int) x = (1, 2);
    return x;
  };
  g();
}
''',
    ),
    const _Case(
      'ローカル関数内の catch が具体 Record',
      '''
void f() {
  void local() {
    try {} on (int, int) catch (e) {}
  }
  local();
}
''',
    ),
  ]);

  runSome('異常系（診断あり）', [
    const _Case('位置 Record の戻り値', '(int, int) f() => (1, 2);'),
    const _Case(
      '名前付き Record の戻り値',
      '({int hoge, int fuga}) f() => (hoge: 1, fuga: 2);',
    ),
    const _Case('空 Record の戻り値', '() f() => ();'),
    const _Case('1 要素 Record の戻り値', '(int,) f() => (1,);'),
    const _Case(
      '位置引数が名前付き Record',
      'void f(({int hoge}) arg) {}',
    ),
    const _Case(
      '名前付き引数の型が Record',
      'void f({required ({int hoge}) arg}) {}',
    ),
    const _Case(
      '外側関数本体のローカル変数が具体 Record',
      'void f() { (int, int) x = (1, 2); }',
    ),
    const _Case(
      '外側でコールバック結果を Record 型ローカルへ保持',
      '''
T callback<T>(T Function() fn) => fn();

void f() {
  final (int, int) x = callback(() => (1, 2));
}
''',
    ),
    const _Case(
      '外側でコールバック結果を推論 var へ保持',
      '''
T callback<T>(T Function() fn) => fn();

void f() {
  var x = callback(() => (1, 2));
}
''',
    ),
    const _Case(
      '外側で FunctionType を明示注釈して Record を露出',
      '''
void f() {
  (int, int) Function() g = () => (1, 2);
}
''',
    ),
    const _Case(
      'トップレベルでクロージャを推論保持',
      'final g = () => (1, 2);',
    ),
    const _Case('トップレベル変数が具体 Record', '(int, int) x = (1, 2);'),
    const _Case(
      'メソッドの引数が具体 Record',
      '''
class C {
  void take((int, int) pair) {}
}
''',
    ),
    const _Case(
      'インスタンスフィールドが具体 Record',
      '''
class C {
  (int, int) field = (1, 2);
}
''',
    ),
    const _Case(
      'getter の戻りが具体 Record',
      '''
class C {
  (int, int) get pair => (1, 2);
}
''',
    ),
    const _Case(
      'setter の値が具体 Record',
      '''
class C {
  set pair((int, int) value) {}
}
''',
    ),
    const _Case(
      'コンストラクタのフィールド仮引数が具体 Record',
      '''
class C {
  C(this.pair);
  final (int, int) pair;
}
''',
    ),
    const _Case(
      'private メソッドの戻りが具体 Record',
      '''
class C {
  (int, int) _pair() => (1, 2);
}
''',
    ),
    const _Case('Future 入れ子', 'Future<(int, int)> f() async => (1, 2);'),
    const _Case(
      'Stream 入れ子',
      'Stream<(int, int)> f() async* { yield (1, 2); }',
    ),
    const _Case('List 入れ子', 'List<(int, int)> f() => [];'),
    const _Case('nullable Record', '(int, int)? f() => null;'),
    const _Case('Map の値', 'Map<String, (int, int)> f() => {};'),
    const _Case(
      '関数型の型引数境界',
      'void Function<T extends (int, int)>()? f;',
    ),
    const _Case(
      '関数宣言の型引数境界',
      'void f<T extends (int, int)>() {}',
    ),
    const _Case(
      'typedef 経由の利用',
      '''
typedef Pair = (int, int);
Pair f() => (1, 2);
''',
    ),
    const _Case('推論 var x = (1, 2)', 'void f() { var x = (1, 2); }'),
    const _Case(
      'catch の例外変数が具体 Record',
      '''
void f() {
  try {} on (int, int) catch (e) {}
}
''',
    ),
  ]);

  group('shouldSkipAvoidBuiltinRecordLint', () {
    // テスト対象:
    // shouldSkipAvoidBuiltinRecordLint
    //
    // テスト内容:
    // part of ファイルは skip する.
    test('part of は skip', () async {
      final result = await harness.resolve(
        "part of 'lib.dart';\nvoid f() {}\n",
        relativePath: 'lib/part.dart',
      );
      expect(
        shouldSkipAvoidBuiltinRecordLint(
          path: p.join(harness.root, 'lib', 'part.dart'),
          unit: result.unit,
        ),
        isTrue,
        reason: 'part of ファイルは skip されること',
      );
    });

    // テスト対象:
    // shouldSkipAvoidBuiltinRecordLint
    //
    // テスト内容:
    // lib/ の通常ファイルは skip しない.
    test('lib/ の通常ファイルは対象', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidBuiltinRecordLint(
          path: p.join(harness.root, 'lib', 'a.dart'),
          unit: unit,
        ),
        isFalse,
        reason: 'lib/ 配下の通常ファイルは skip しないこと',
      );
    });

    // テスト対象:
    // shouldSkipAvoidBuiltinRecordLint
    //
    // テスト内容:
    // test/ 配下は skip しない（診断対象）.
    test('test/ 配下は対象', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidBuiltinRecordLint(
          path: p.join(harness.root, 'test', 'a_test.dart'),
          unit: unit,
        ),
        isFalse,
        reason: 'test/ 配下は skip しないこと',
      );
    });

    // テスト対象:
    // shouldSkipAvoidBuiltinRecordLint
    //
    // テスト内容:
    // bin/ など lib/test 以外は skip する.
    test('bin/ は skip', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidBuiltinRecordLint(
          path: p.join(harness.root, 'bin', 'a.dart'),
          unit: unit,
        ),
        isTrue,
        reason: 'bin/ は skip されること',
      );
    });

    // テスト対象:
    // shouldSkipAvoidBuiltinRecordLint
    //
    // テスト内容:
    // probe_*.dart は skip する.
    test('probe_ basename は skip', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidBuiltinRecordLint(
          path: p.join(harness.root, 'lib', 'probe_x.dart'),
          unit: unit,
        ),
        isTrue,
        reason: 'probe_*.dart は skip されること',
      );
    });

    // テスト対象:
    // shouldSkipAvoidBuiltinRecordLint
    //
    // テスト内容:
    // *_lint_probe.dart は skip する.
    test('_lint_probe basename は skip', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidBuiltinRecordLint(
          path: p.join(harness.root, 'lib', 'x_lint_probe.dart'),
          unit: unit,
        ),
        isTrue,
        reason: '*_lint_probe.dart は skip されること',
      );
    });

    // テスト対象:
    // shouldSkipAvoidBuiltinRecordLint
    //
    // テスト内容:
    // *.gen.dart は skip する.
    test('*.gen.dart basename は skip', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipAvoidBuiltinRecordLint(
          path: p.join(harness.root, 'lib', 'x.gen.dart'),
          unit: unit,
        ),
        isTrue,
        reason: '*.gen.dart は skip されること',
      );
    });
  });

  group('test/ パスでも診断する', () {
    // テスト対象:
    // findAvoidBuiltinRecordViolations
    //
    // テスト内容:
    // relativePath が test/ でも禁止位置の具体 Record は診断する.
    test('test/ 配下の Record 戻り値', () async {
      expect(
        await violationCount(
          '(int, int) f() => (1, 2);',
          relativePath: 'test/record_case.dart',
        ),
        greaterThanOrEqualTo(1),
        reason: 'test/ 配下でも具体 Record 戻り値は診断されること',
      );
    });
  });

  group('ignore コメント', () {
    // テスト対象:
    // findAvoidBuiltinRecordViolations
    //
    // テスト内容:
    // checkers 直呼びは ignore を見ない. ルール経由の抑制はプラグイン側.
    test('checkers 直呼びでは ignore を適用しない', () async {
      expect(
        await violationCount('''
// ignore: flutter_layered_architecture_lint/avoid_builtin_record
(int, int) f() => (1, 2);
'''),
        greaterThanOrEqualTo(1),
        reason: 'checkers 直呼びでは ignore コメントがあっても違反を列挙すること',
      );
    });
  });
}
