import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:flutter_layered_architecture_lint/src/switch_type_match/switch_type_match_checkers.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/resolved_source_harness.dart';

const _header = '''
import 'dart:io';
enum E { a, b }
sealed class S {}
final class A extends S {}
final class B extends S {}
sealed class Mid extends S {}
final class M1 extends Mid {}
final class M2 extends Mid {}
final class Box { const Box(this.value); final S value; }
''';

typedef _Kind = SwitchTypeMatchViolationKind;

/// 1 テストケース（body は [_header] の後ろへ連結する）.
final class _Case {
  const _Case(this.name, this.body, [this.expected = const []]);

  final String name;
  final String body;
  final List<_Kind> expected;
}

_Case _c(String name, String body, [List<_Kind> expected = const []]) {
  return _Case(name, body, expected);
}

void main() {
  late ResolvedSourceHarness harness;

  setUpAll(() {
    harness = ResolvedSourceHarness.create();
  });

  tearDownAll(() async {
    await harness.dispose();
  });

  Future<List<_Kind>> kindsOf(String body) async {
    final result = await harness.resolve(_header + body);
    return findSwitchTypeMatchViolations(
      result.unit,
      result.libraryElement.typeSystem,
    ).map((violation) => violation.kind).toList();
  }

  void runCases(String groupName, List<_Case> cases) {
    group(groupName, () {
      for (final testCase in cases) {
        test(testCase.name, () async {
          expect(await kindsOf(testCase.body), testCase.expected);
        });
      }
    });
  }

  runCases('許可される書き方（診断されない）', [
    _c('enum を全ケース列挙した switch 文', '''
int f(E e) {
  switch (e) {
    case .a:
      return 1;
    case .b:
      return 2;
  }
}
'''),
    _c('enum を全ケース列挙した switch 式（dot-shorthand）', '''
int f(E e) => switch (e) { .a => 1, .b => 2 };
'''),
    _c('enum を全ケース列挙した switch 式（完全修飾）', '''
int f(E e) => switch (e) { E.a => 1, E.b => 2 };
'''),
    _c('sealed を全サブクラス列挙した switch 式', '''
int f(S s) => switch (s) { A() => 1, B() => 2, Mid() => 3 };
'''),
    _c('`||` による明示列挙', '''
int f(E e) => switch (e) { .a || .b => 1 };
'''),
    _c('スタック化した case', '''
int f(E e) {
  switch (e) {
    case .a:
    case .b:
      return 1;
  }
}
'''),
    _c('when ガード付きの `_`', '''
int f(E e, bool c) => switch (e) { _ when c => 1, .a => 2, .b => 3 };
'''),
    _c('when ガード付きの型パターン', '''
int f(S s, bool c) => switch (s) { A() when c => 1, A() => 2, B() => 3, Mid() => 4 };
'''),
    _c('分岐対象と異なる中間 sealed 型パターン', '''
int f(S s) => switch (s) { Mid() => 1, A() => 2, B() => 3 };
'''),
    _c('ネスト内の `_`', '''
int f(Box b) => switch (b) { Box(value: _) => 1 };
'''),
    _c('レコード subject の `_`', '''
int f((E, E) r) => switch (r) { (.a, _) => 1, (.b, _) => 2 };
'''),
    _c('int の `_`', '''
int f(int i) => switch (i) { 1 => 1, _ => 0 };
'''),
    _c('String の default', '''
int f(String s) {
  switch (s) {
    case 'a':
      return 1;
    default:
      return 0;
  }
}
'''),
    _c('Object へ upcast した switch', '''
int f(Object o) => switch (o) { E.a => 1, _ => 0 };
'''),
    _c('nullable enum の case null と全列挙', '''
int f(E? e) => switch (e) { null => 0, .a => 1, .b => 2 };
'''),
    _c('enum と null の比較', '''
bool f(E e) => e == null;
bool g(E? e) => e != null;
bool h(E? e) => e == (null);
'''),
    _c('enum / sealed 以外の比較', '''
bool f(int a, int b) => a == b;
bool g(String a, String b) => a == b;
'''),
    _c('型が解決できない比較・パターン', '''
bool f(E e) => e == unknown;
int g(E e) => switch (e) { Unknown _ => 1, .a => 2, .b => 3 };
'''),
    _c('enum switch の中にネストした int switch の `_`', '''
int f(E e, int i) => switch (e) {
  .a => switch (i) { 1 => 1, _ => 0 },
  .b => 2,
};
'''),
  ]);

  runCases('switch の catch-all（診断される）', [
    _c(
      'enum switch 文の default',
      '''
int f(E e) {
  switch (e) {
    case .a:
      return 1;
    default:
      return 0;
  }
}
''',
      [_Kind.defaultClause],
    ),
    _c(
      'enum switch 文の case _',
      '''
int f(E e) {
  switch (e) {
    case .a:
      return 1;
    case _:
      return 0;
  }
}
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'enum switch 式の _ =>',
      '''
int f(E e) => switch (e) { .a => 1, _ => 0 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'sealed switch 式の _ =>',
      '''
int f(S s) => switch (s) { A() => 1, _ => 0 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'sealed switch 文の default',
      '''
int f(S s) {
  switch (s) {
    case A():
      return 1;
    default:
      return 0;
  }
}
''',
      [_Kind.defaultClause],
    ),
    _c(
      'sealed の型付き全捕捉 `S _`',
      '''
int f(S s) => switch (s) { A() => 1, S _ => 0 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'sealed の全捕捉 `S()`',
      '''
int f(S s) => switch (s) { A() => 1, S() => 0 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      '変数束縛 `final x`',
      '''
int f(S s) => switch (s) { A() => 1, final x => x.hashCode };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      '型付き変数束縛 `S x`',
      '''
int f(S s) => switch (s) { A() => 1, S x => x.hashCode };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      '`||` の枝の `_`',
      '''
int f(E e) => switch (e) { .a || _ => 1 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      '括弧付き `(_)`',
      '''
int f(E e) => switch (e) { .a => 1, (_) => 0 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      '`&&` の両辺が catch-all',
      '''
int f(E e) => switch (e) { .a => 1, _ && final x => x.index };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'null チェック `final x?`',
      '''
int f(E? e) => switch (e) { null => 0, .a => 1, final x? => x.index };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'nullable enum の `_`',
      '''
int f(E? e) => switch (e) { null => 0, .a => 1, _ => 2 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'キャスト `_ as E`',
      '''
int f(E e) => switch (e) { .a => 1, _ as E => 0 };
''',
      [_Kind.catchAllPattern],
    ),
    _c(
      'SDK の enum の default',
      '''
int f(HttpClientResponseCompressionState s) {
  switch (s) {
    default:
      return 1;
  }
}
''',
      [_Kind.defaultClause],
    ),
    _c(
      '型パラメータ bound（enum）の default',
      '''
int f<T extends E>(T e) {
  switch (e) {
    default:
      return 1;
  }
}
''',
      [_Kind.defaultClause],
    ),
    _c(
      '多段の型パラメータ bound の default',
      '''
int f<U extends E, T extends U>(T e) {
  switch (e) {
    default:
      return 1;
  }
}
''',
      [_Kind.defaultClause],
    ),
    _c(
      'enum の外側 default とネストした int switch',
      '''
int f(E e, int i) {
  switch (e) {
    case .a:
      return switch (i) { 1 => 1, _ => 0 };
    default:
      return 0;
  }
}
''',
      [_Kind.defaultClause],
    ),
    _c(
      '同一ファイルの複数 switch の一部のみ違反',
      '''
int f(E e) => switch (e) { .a => 1, .b => 2 };
int g(E e) => switch (e) { .a => 1, _ => 2 };
int h(S s) => switch (s) { A() => 1, B() => 2, Mid() => 3 };
int i(S s) => switch (s) { A() => 1, _ => 2 };
''',
      [_Kind.catchAllPattern, _Kind.catchAllPattern],
    ),
  ]);

  runCases('比較・型判定・if-case（診断される）', [
    _c(
      'enum への == （dot-shorthand）',
      '''
bool f(E e) => e == .a;
''',
      [_Kind.equalityComparison],
    ),
    _c(
      'enum への != （完全修飾）',
      '''
bool f(E e) => e != E.a;
''',
      [_Kind.equalityComparison],
    ),
    _c(
      '真偽値代入での ==',
      '''
void f(E e) {
  final r = e == .a;
  print(r);
}
''',
      [_Kind.equalityComparison],
    ),
    _c(
      'sealed 同士の ==',
      '''
bool f(S a, S b) => a == b;
''',
      [_Kind.equalityComparison],
    ),
    _c(
      '三項演算子の条件内の ==',
      '''
int f(E e) => e == .a ? 1 : 2;
''',
      [_Kind.equalityComparison],
    ),
    _c(
      'where ラムダ内の ==',
      '''
List<E> f(List<E> l) => l.where((x) => x == E.a).toList();
''',
      [_Kind.equalityComparison],
    ),
    _c(
      '型パラメータ bound の ==',
      '''
bool f<T extends E>(T e) => e == E.a;
''',
      [_Kind.equalityComparison],
    ),
    _c(
      'SDK の enum の ==',
      '''
bool f(HttpClientResponseCompressionState s) =>
    s == HttpClientResponseCompressionState.compressed;
''',
      [_Kind.equalityComparison],
    ),
    _c(
      'sealed への is',
      '''
bool f(S s) => s is A;
''',
      [_Kind.typeTest],
    ),
    _c(
      'sealed への is!',
      '''
bool f(S s) => s is! A;
''',
      [_Kind.typeTest],
    ),
    _c(
      'enum への is',
      '''
bool f(E e) => e is E;
''',
      [_Kind.typeTest],
    ),
    _c(
      'sealed の if-case',
      '''
void f(S s) {
  if (s case A()) {}
}
''',
      [_Kind.ifCase],
    ),
    _c(
      'enum の if-case',
      '''
void f(E e) {
  if (e case .a) {}
}
''',
      [_Kind.ifCase],
    ),
    _c(
      'collection-if の if-case',
      '''
List<int> f(E e) => [if (e case .a) 1];
''',
      [_Kind.ifCase],
    ),
  ]);

  group('shouldSkipSwitchTypeMatchLint', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('switch_type_match_skip_');
      File(p.join(tempDir.path, 'pubspec.yaml')).writeAsStringSync(
        'name: sample\nenvironment:\n  sdk: ">=3.14.0 <4.0.0"\n',
      );
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    test('lib/ の通常ファイルは対象', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipSwitchTypeMatchLint(
          path: p.join(tempDir.path, 'lib', 'a.dart'),
          unit: unit,
        ),
        isFalse,
      );
    });

    test('test/ 配下は対象外', () {
      final unit = parseString(content: 'class A {}').unit;
      expect(
        shouldSkipSwitchTypeMatchLint(
          path: p.join(tempDir.path, 'test', 'a_test.dart'),
          unit: unit,
        ),
        isTrue,
      );
    });

    test('part of ファイルは対象外', () {
      final unit = parseString(content: "part of 'x.dart';\nclass A {}").unit;
      expect(
        shouldSkipSwitchTypeMatchLint(
          path: p.join(tempDir.path, 'lib', 'x.g.dart'),
          unit: unit,
        ),
        isTrue,
      );
    });

    test('part ディレクティブを持つ主ファイルは対象', () {
      final unit = parseString(content: "part 'x.g.dart';\nclass A {}").unit;
      expect(
        shouldSkipSwitchTypeMatchLint(
          path: p.join(tempDir.path, 'lib', 'x.dart'),
          unit: unit,
        ),
        isFalse,
      );
    });
  });
}
