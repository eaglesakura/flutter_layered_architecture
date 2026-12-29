import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_layered_architecture_lint/src/provider/provider_checkers.dart';
import 'package:test/test.dart';

void main() {
  group('isProviderLikeExpression / providerRootName', () {
    test('Provider', () {
      final init = topLevelInitializer('final x = Provider((ref) => 1);');
      expect(isProviderLikeExpression(init), isTrue);
      expect(providerRootNameFromExpression(init), 'Provider');
      expect(providerRootName(init as MethodInvocation), 'Provider');
    });

    test('Provider 型引数付き（MethodInvocation）', () {
      final init = topLevelInitializer(
        'final x = Provider<TodoRepository>((ref) => throw 0);',
      );
      expect(init, isA<MethodInvocation>());
      expect(isProviderLikeExpression(init), isTrue);
      expect(providerRootNameFromExpression(init), 'Provider');
      expect(createCallbackOfProviderLike(init), isNotNull);
    });

    test('const Provider（InstanceCreationExpression）', () {
      final init = topLevelInitializer(
        'final x = const Provider((ref) => 1);',
      );
      expect(init, isA<InstanceCreationExpression>());
      expect(isProviderLikeExpression(init), isTrue);
      expect(providerRootNameFromExpression(init), 'Provider');
      expect(createCallbackOfProviderLike(init), isNotNull);
    });

    test('const Provider 型引数付き（InstanceCreationExpression）', () {
      final init = topLevelInitializer(
        'final x = const Provider<int>((ref) => 1);',
      );
      expect(init, isA<InstanceCreationExpression>());
      expect(isProviderLikeExpression(init), isTrue);
      expect(dependenciesLiteralsOf(init), isEmpty);
    });

    // 未解決 parseString では .autoDispose / .family が MethodInvocation になる。
    // 実 Analyzer（FEI）の回帰は provider_checkers_resolved_test.dart を参照。
    test('構文パス: Provider.autoDispose 型引数付き（MethodInvocation）', () {
      final init = topLevelInitializer(
        'final x = Provider.autoDispose<int>((ref) => 1);',
      );
      expect(init, isA<MethodInvocation>());
      expect(isProviderLikeExpression(init), isTrue);
      expect(providerRootNameFromExpression(init), 'Provider');
    });

    test('構文パス: Provider.family / autoDispose / 複合（MethodInvocation）', () {
      const cases = <_LabeledSource>[
        _LabeledSource(label: 'Provider.autoDispose', value: 'Provider'),
        _LabeledSource(label: 'Provider.family', value: 'Provider'),
        _LabeledSource(label: 'Provider.autoDispose.family', value: 'Provider'),
        _LabeledSource(label: 'Provider.family.autoDispose', value: 'Provider'),
        _LabeledSource(label: 'FutureProvider.family', value: 'FutureProvider'),
        _LabeledSource(label: 'Provider.autoDispose<int>', value: 'Provider'),
        _LabeledSource(
          label: 'Provider.family<int, String>',
          value: 'Provider',
        ),
        _LabeledSource(
          label: 'Provider.autoDispose.family<int, String>',
          value: 'Provider',
        ),
        _LabeledSource(
          label: 'Provider.family.autoDispose<int, String>',
          value: 'Provider',
        ),
      ];
      for (final c in cases) {
        final prefix = c.label;
        final root = c.value;
        final hasFamily = prefix.contains('family');
        final create = hasFamily ? '(ref, id) => 1' : '(ref) => 1';
        final init = topLevelInitializer('final x = $prefix($create);');
        expect(init, isA<MethodInvocation>(), reason: prefix);
        expect(
          isProviderLikeExpression(init),
          isTrue,
          reason: prefix,
        );
        expect(
          providerRootNameFromExpression(init),
          root,
          reason: prefix,
        );
      }
    });

    test('StateStreamProvider.autoDispose.stateBy', () {
      final init = topLevelInitializer(
        'final x = StateStreamProvider.autoDispose.stateBy(a, (vm) => vm.e);',
      );
      expect(isProviderLikeExpression(init), isTrue);
      expect(providerRootNameFromExpression(init), 'StateStreamProvider');
      expect(endsWithStateBy(init), isTrue);
    });

    test('非 provider', () {
      final init = topLevelInitializer('final x = Object();');
      expect(isProviderLikeExpression(init), isFalse);
    });

    test('ルート名 table-driven', () {
      const roots = [
        'Provider',
        'FutureProvider',
        'StreamProvider',
        'StateNotifierProvider',
        'NotifierProvider',
        'AsyncNotifierProvider',
        'StreamNotifierProvider',
        'StateStreamProvider',
      ];
      for (final root in roots) {
        final init = topLevelInitializer('final x = $root((ref) => 1);');
        expect(
          isProviderLikeExpression(init),
          isTrue,
          reason: root,
        );
        expect(providerRootNameFromExpression(init), root, reason: root);
      }
    });
  });

  group('createCallbackOfProviderLike', () {
    test('Provider create あり', () {
      final init = topLevelInitializer('final x = Provider((ref) => 1);');
      expect(createCallbackOfProviderLike(init), isNotNull);
    });

    test('構文パス: family / autoDispose / 複合でも create あり', () {
      const prefixes = [
        'Provider.autoDispose',
        'Provider.family',
        'Provider.autoDispose.family',
        'Provider.family.autoDispose',
        'Provider.family<int, String>',
        'Provider.autoDispose.family<int, String>',
      ];
      for (final prefix in prefixes) {
        final hasFamily = prefix.contains('family');
        final create = hasFamily ? '(ref, id) => 1' : '(ref) => 1';
        final init = topLevelInitializer('final x = $prefix($create);');
        expect(
          createCallbackOfProviderLike(init),
          isNotNull,
          reason: prefix,
        );
      }
    });

    test('stateBy は create 無し', () {
      final init = topLevelInitializer(
        'final x = StateStreamProvider.autoDispose.stateBy(a, (vm) => vm.e);',
      );
      expect(createCallbackOfProviderLike(init), isNull);
    });
  });

  group('dependenciesLiteralsOf', () {
    test('一覧', () {
      final init = topLevelInitializer(
        'final x = Provider((ref) => 1, dependencies: [Other.provider, Extra.provider]);',
      );
      expect(dependenciesLiteralsOf(init), [
        'Other.provider',
        'Extra.provider',
      ]);
    });

    test('型引数付き + dependencies', () {
      final init = topLevelInitializer(
        'final x = Provider<Impl>((ref) => Impl(ref.watch(Other.provider)), '
        'dependencies: [Other.provider]);',
      );
      expect(dependenciesLiteralsOf(init), ['Other.provider']);
    });

    test('欠落は空', () {
      final init = topLevelInitializer('final x = Provider((ref) => 1);');
      expect(dependenciesLiteralsOf(init), isEmpty);
    });

    test('空リスト', () {
      final init = topLevelInitializer(
        'final x = Provider((ref) => 1, dependencies: []);',
      );
      expect(dependenciesLiteralsOf(init), isEmpty);
    });
  });

  group('directRefInvocations', () {
    test('直下 watch / read を検出、ネスト関数は除外', () {
      final init = topLevelInitializer('''
final x = Provider((ref) {
  final a = ref.watch(Other.provider);
  final b = ref.read(Other.provider);
  void nested() {
    ref.read(Nested.provider);
  }
  return 1;
});
''');
      final create = createCallbackOfProviderLike(init)!;
      expect(directRefInvocations(create, 'watch').length, 1);
      expect(directRefInvocations(create, 'read').length, 1);
    });

    test('式本体のコンストラクタ引数内 watch も直下', () {
      final init = topLevelInitializer(
        'final x = Provider((ref) => Impl(ref.watch(Other.provider)));',
      );
      final create = createCallbackOfProviderLike(init)!;
      final watches = directRefInvocations(create, 'watch').toList();
      expect(watches.length, 1);
      expect(refWatchArgumentLiteral(watches.single), 'Other.provider');
    });

    test('構文パス: family / autoDispose / 複合でも create 直下の ref.read を検出', () {
      const cases = <_LabeledSource>[
        _LabeledSource(
          label: 'Provider.autoDispose',
          value: 'final x = Provider.autoDispose((ref) => Impl(ref.read(Other.provider)));',
        ),
        _LabeledSource(
          label: 'Provider.family',
          value: 'final x = Provider.family((ref, id) => Impl(ref.read(Other.provider)));',
        ),
        _LabeledSource(
          label: 'Provider.autoDispose.family',
          value: 'final x = Provider.autoDispose.family((ref, id) => Impl(ref.read(Other.provider)));',
        ),
        _LabeledSource(
          label: 'Provider.family.autoDispose',
          value: 'final x = Provider.family.autoDispose((ref, id) => Impl(ref.read(Other.provider)));',
        ),
        _LabeledSource(
          label: 'Provider.autoDispose.family 型引数付き',
          value: 'final x = Provider.autoDispose.family<int, String>((ref, id) => Impl(ref.read(Other.provider)));',
        ),
        _LabeledSource(
          label: 'FutureProvider.family',
          value: 'final x = FutureProvider.family((ref, id) async => Impl(ref.read(Other.provider)));',
        ),
      ];
      for (final c in cases) {
        final label = c.label;
        final source = c.value;
        final init = topLevelInitializer(source);
        expect(isProviderLikeExpression(init), isTrue, reason: label);
        final create = createCallbackOfProviderLike(init);
        expect(create, isNotNull, reason: label);
        expect(
          directRefInvocations(create!, 'read').length,
          1,
          reason: label,
        );
      }
    });
  });

  group('isWatchListedInDependencies', () {
    test('一致', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider)),
  dependencies: [Other.provider],
);
''');
      final create = createCallbackOfProviderLike(init)!;
      final watch = directRefInvocations(create, 'watch').single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider)),
  dependencies: [],
);
''');
      final create = createCallbackOfProviderLike(init)!;
      final watch = directRefInvocations(create, 'watch').single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('余分は許容（一致分は true）', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider)),
  dependencies: [Other.provider, Extra.provider],
);
''');
      final create = createCallbackOfProviderLike(init)!;
      final watch = directRefInvocations(create, 'watch').single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('複数 watch の部分欠落', () {
      final init = topLevelInitializer('''
final x = Provider((ref) {
  final a = ref.watch(A.provider);
  final b = ref.watch(B.provider);
  return Impl(a, b);
}, dependencies: [A.provider]);
''');
      final create = createCallbackOfProviderLike(init)!;
      final deps = dependenciesLiteralsOf(init);
      final watches = directRefInvocations(create, 'watch').toList();
      expect(watches.length, 2);
      expect(isWatchListedInDependencies(watches[0], deps), isTrue);
      expect(isWatchListedInDependencies(watches[1], deps), isFalse);
    });
  });

  group('watchDependencyLiteralForDependencies', () {
    test('1段 select Prefixed → ベース字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.x))),
  dependencies: [Other.provider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), 'Other.provider');
    });

    test('1段 select SimpleIdentifier → ベース字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(exampleProvider.select((v) => v.x))),
  dependencies: [exampleProvider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), 'exampleProvider');
    });

    test('2段 select → null（スキップ）', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.a).select((a) => a.b))),
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), isNull);
    });

    test('非識別子レシーバ 1段 select → null（スキップ）', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(transform(Other.provider).select((v) => v.x))),
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), isNull);
    });

    test('非 select → 全体字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider)),
  dependencies: [Other.provider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), 'Other.provider');
    });

    test('family SimpleIdentifier → family 本体字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family(id))),
  dependencies: [_family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), '_family');
    });

    test('family Prefixed → family 本体字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.family(id))),
  dependencies: [Other.family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), 'Other.family');
    });

    test('family PropertyAccess → family 本体字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Foo.bar.family(id))),
  dependencies: [Foo.bar.family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), 'Foo.bar.family');
    });

    test('括弧付き family → family 本体字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch((_family)(id))),
  dependencies: [_family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), '_family');
    });

    test('family.call → family 本体字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family.call(id))),
  dependencies: [_family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), '_family');
    });

    test('family + select → null（スキップ）', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family(id).select((v) => v.x))),
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), isNull);
    });
  });

  group('isIdentifierChainExpression（select レシーバ経由）', () {
    test('PropertyAccess Foo.bar.baz.select のベース字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Foo.bar.baz.select((v) => v.x))),
  dependencies: [Foo.bar.baz],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(watchDependencyLiteralForDependencies(watch), 'Foo.bar.baz');
      expect(isWatchListedInDependencies(watch, ['Foo.bar.baz']), isTrue);
    });
  });

  group('isWatchListedInDependencies（select）', () {
    test('select SimpleIdentifier 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(exampleProvider.select((v) => v.x))),
  dependencies: [exampleProvider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('select Prefixed 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.x))),
  dependencies: [Other.provider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('select Prefixed 欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.x))),
  dependencies: [],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('select 全体字面のみは欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.x))),
  dependencies: [Other.provider.select((v) => v.x)],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('select 別 Provider のみは欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.x))),
  dependencies: [Unrelated.provider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('括弧付き select 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch((Other.provider).select((v) => v.x))),
  dependencies: [Other.provider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('括弧付き select 欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch((Other.provider).select((v) => v.x))),
  dependencies: [],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('PropertyAccess select 欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Foo.bar.baz.select((v) => v.x))),
  dependencies: [],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('2段 select は deps 空でも true（スキップ）', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.a).select((a) => a.b))),
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(isWatchListedInDependencies(watch, const []), isTrue);
    });

    test('複数 watch 混在（通常適合 + select 欠落）', () {
      final init = topLevelInitializer('''
final x = Provider((ref) {
  final a = ref.watch(A.provider);
  final b = ref.watch(B.provider.select((v) => v.x));
  return Impl(a, b);
}, dependencies: [A.provider]);
''');
      final deps = dependenciesLiteralsOf(init);
      final watches = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).toList();
      expect(watches.length, 2);
      expect(isWatchListedInDependencies(watches[0], deps), isTrue);
      expect(isWatchListedInDependencies(watches[1], deps), isFalse);
    });

    test('余分 deps + select 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.x))),
  dependencies: [Other.provider, Extra.provider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });
  });

  group('isWatchListedInDependencies（family）', () {
    test('family SimpleIdentifier 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family(id))),
  dependencies: [_family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('family Prefixed 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.family(id))),
  dependencies: [Other.family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('family PropertyAccess 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Foo.bar.family(id))),
  dependencies: [Foo.bar.family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('括弧付き family 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch((_family)(id))),
  dependencies: [_family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('family.call 適合', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family.call(id))),
  dependencies: [_family],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isTrue,
      );
    });

    test('family 本体欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family(id))),
  dependencies: [],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('family 呼び出し全体字面のみは欠落', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family(id))),
  dependencies: [_family(id)],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        isWatchListedInDependencies(watch, dependenciesLiteralsOf(init)),
        isFalse,
      );
    });

    test('family + select は deps 空でも true（スキップ）', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(_family(id).select((v) => v.x))),
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(isWatchListedInDependencies(watch, const []), isTrue);
    });
  });

  group('refWatchArgumentLiteral（select 回帰）', () {
    test('select 付きでも全体字面', () {
      final init = topLevelInitializer('''
final x = Provider(
  (ref) => Impl(ref.watch(Other.provider.select((v) => v.x))),
  dependencies: [Other.provider],
);
''');
      final watch = directRefInvocations(
        createCallbackOfProviderLike(init)!,
        'watch',
      ).single;
      expect(
        refWatchArgumentLiteral(watch),
        'Other.provider.select((v) => v.x)',
      );
    });
  });

  group('ルール A helpers', () {
    test('トップレベル provider-like', () {
      final unit = parseString(
        content: 'final x = Provider((ref) => 1);',
      ).unit;
      final top = unit.declarations
          .whereType<TopLevelVariableDeclaration>()
          .single;
      expect(providerLikeVariablesInTopLevel(top).length, 1);
    });

    test('トップレベル StateStreamProvider', () {
      final unit = parseString(
        content: 'final x = StateStreamProvider.autoDispose.stateBy(a, (vm) => vm.e);',
      ).unit;
      final top = unit.declarations
          .whereType<TopLevelVariableDeclaration>()
          .single;
      expect(providerLikeVariablesInTopLevel(top).length, 1);
    });

    test('class static final はフィールド違反なし', () {
      final field = fieldOf('''
class C {
  static final provider = Provider((ref) => 1);
}
''');
      expect(isProviderHostCompatible(fieldHostDeclaration(field)), isTrue);
      expect(isStaticFinalField(field), isTrue);
      expect(providerLikeViolatingFieldVariables(field), isEmpty);
    });

    test('instance フィールドは違反', () {
      final field = fieldOf('''
class C {
  final provider = Provider((ref) => 1);
}
''');
      expect(providerLikeViolatingFieldVariables(field).length, 1);
    });

    test('static だが final でないフィールドは違反', () {
      final field = fieldOf('''
class C {
  static var provider = Provider((ref) => 1);
}
''');
      expect(isStaticFinalField(field), isFalse);
      expect(providerLikeViolatingFieldVariables(field).length, 1);
    });

    test('mixin 上は宿主非適合で違反', () {
      final field = fieldOf('''
mixin M {
  static final provider = Provider((ref) => 1);
}
''');
      expect(isProviderHostCompatible(fieldHostDeclaration(field)), isFalse);
      expect(providerLikeViolatingFieldVariables(field).length, 1);
    });

    test('enum 上は宿主非適合で違反', () {
      final field = fieldOf('''
enum E {
  a;
  static final provider = Provider((ref) => 1);
}
''');
      expect(isProviderHostCompatible(fieldHostDeclaration(field)), isFalse);
      expect(providerLikeViolatingFieldVariables(field).length, 1);
    });

    test('abstract interface class は適合宿主', () {
      final field = fieldOf('''
abstract interface class TodoRepository {
  static final provider = Provider((ref) => throw UnimplementedError());
}
''');
      expect(isProviderHostCompatible(fieldHostDeclaration(field)), isTrue);
      expect(providerLikeViolatingFieldVariables(field), isEmpty);
    });
  });
}

/// ソース先頭の FieldDeclaration を返す.
FieldDeclaration fieldOf(String content) {
  final unit = parseString(content: content).unit;
  for (final declaration in unit.declarations) {
    final members = switch (declaration) {
      ClassDeclaration(:final body) => body.members,
      MixinDeclaration(:final body) => body.members,
      EnumDeclaration(:final body) => body.members,
      ExtensionDeclaration(:final body) => body.members,
      ExtensionTypeDeclaration(:final body) => body.members,
      _ => null,
    };
    if (members == null) {
      continue;
    }
    for (final member in members) {
      if (member is FieldDeclaration) {
        return member;
      }
    }
  }
  throw StateError('No FieldDeclaration');
}

/// トップレベル変数の初期化子式を返す.
Expression topLevelInitializer(String content) {
  final unit = parseString(content: content).unit;
  final top = unit.declarations.whereType<TopLevelVariableDeclaration>().single;
  return top.variables.variables.single.initializer!;
}

/// テスト用のラベル付きソース断片.
final class _LabeledSource {
  const _LabeledSource({required this.label, required this.value});

  final String label;
  final String value;
}
