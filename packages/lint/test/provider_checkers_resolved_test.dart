import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_layered_architecture_lint/src/provider/provider_checkers.dart';
import 'package:test/test.dart';

import 'support/resolved_source_harness.dart';

/// Riverpod の `.autoDispose` / `.family` Builder（`call`）を模したスタブ.
///
/// 解決済み AST ではこれらの呼び出しが [FunctionExpressionInvocation] になる.
const _providerStubHeader = '''
class FamilyBuilder {
  const FamilyBuilder();
  Object call(
    Object Function(dynamic ref, dynamic arg) create, {
    List<Object>? dependencies,
  }) =>
      create;

  AutoDisposeFamilyBuilder get autoDispose => const AutoDisposeFamilyBuilder();
}

class AutoDisposeFamilyBuilder {
  const AutoDisposeFamilyBuilder();
  Object call(
    Object Function(dynamic ref, dynamic arg) create, {
    List<Object>? dependencies,
  }) =>
      create;
}

class AutoDisposeProviderBuilder {
  const AutoDisposeProviderBuilder();
  Object call(
    Object Function(dynamic ref) create, {
    List<Object>? dependencies,
  }) =>
      create;

  FamilyBuilder get family => const FamilyBuilder();
}

class Provider<T> {
  Provider(this.create, {this.dependencies});
  final Object Function(dynamic ref) create;
  final List<Object>? dependencies;

  static const autoDispose = AutoDisposeProviderBuilder();
  static const family = FamilyBuilder();
}

class Other {
  static final provider = Provider<int>((ref) => 0);
}
''';

void main() {
  late ResolvedSourceHarness harness;

  setUpAll(() {
    harness = ResolvedSourceHarness.create();
  });

  tearDownAll(() async {
    await harness.dispose();
  });

  Future<Expression> resolvedFieldInitializer(String fieldSource) async {
    final result = await harness.resolve('''
$_providerStubHeader
final class Sample {
$fieldSource
}
''');
    final classDecl = result.unit.declarations
        .whereType<ClassDeclaration>()
        .singleWhere((d) => d.namePart.typeName.lexeme == 'Sample');
    final field = classDecl.body.members.whereType<FieldDeclaration>().single;
    return field.fields.variables.single.initializer!;
  }

  group('解決済み AST（FunctionExpressionInvocation / 実 Analyzer 経路）', () {
    const cases = <_LabeledSource>[
      _LabeledSource(
        label: 'Provider.autoDispose',
        value: '''
  static final autoDisposed = Provider.autoDispose(
    (ref) => ref.read(Other.provider),
  );
''',
      ),
      _LabeledSource(
        label: 'Provider.family',
        value: '''
  static final family = Provider.family(
    (ref, id) => ref.read(Other.provider),
  );
''',
      ),
      _LabeledSource(
        label: 'Provider.autoDispose.family',
        value: '''
  static final autoDisposeFamily = Provider.autoDispose.family(
    (ref, id) => ref.read(Other.provider),
  );
''',
      ),
      _LabeledSource(
        label: 'Provider.family.autoDispose',
        value: '''
  static final familyAutoDispose = Provider.family.autoDispose(
    (ref, id) => ref.read(Other.provider),
  );
''',
      ),
      _LabeledSource(
        label: 'Provider.autoDispose 型引数付き',
        value: '''
  static final autoDisposed = Provider.autoDispose<int>(
    (ref) => ref.watch(Other.provider),
  );
''',
      ),
      _LabeledSource(
        label: 'Provider.autoDispose.family 型引数付き',
        value: '''
  static final autoDisposeFamily = Provider.autoDispose.family<int, String>(
    (ref, id) => ref.watch(Other.provider),
  );
''',
      ),
    ];

    for (final c in cases) {
      final label = c.label;
      final fieldSource = c.value;
      test('$label を provider-like として検出し create 直下の ref 呼び出しを取る', () async {
        final init = await resolvedFieldInitializer(fieldSource);
        expect(init, isA<FunctionExpressionInvocation>(), reason: label);
        expect(isProviderLikeExpression(init), isTrue, reason: label);
        expect(providerRootNameFromExpression(init), 'Provider', reason: label);
        final create = createCallbackOfProviderLike(init);
        expect(create, isNotNull, reason: label);
        final reads = directRefInvocations(create!, 'read').length;
        final watches = directRefInvocations(create, 'watch').length;
        expect(reads + watches, 1, reason: label);
      });
    }

    test('plain Provider は InstanceCreation のまま検出される', () async {
      final init = await resolvedFieldInitializer('''
  static final plain = Provider<int>(
    (ref) => ref.watch(Other.provider),
  );
''');
      expect(init, isA<InstanceCreationExpression>());
      expect(isProviderLikeExpression(init), isTrue);
      expect(providerRootNameFromExpression(init), 'Provider');
      expect(createCallbackOfProviderLike(init), isNotNull);
      expect(
        directRefInvocations(
          createCallbackOfProviderLike(init)!,
          'watch',
        ).length,
        1,
      );
    });
  });
}

/// テスト用のラベル付きソース断片.
final class _LabeledSource {
  const _LabeledSource({required this.label, required this.value});

  final String label;
  final String value;
}
