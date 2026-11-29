# @delegate

ViewModel 等から切り出した単一処理クラスを示し、`flutter_layered_architecture_lint` が構造を検証できるようにするアノテーションである。

## Details

DO `@stateful` / `@viewModel` などから切り出した単一処理クラスに `@delegate` を付与する。`extends` / `implements` / `with` で辿れるスーパータイプに `@delegate` があれば、実装型にも同じ lint 制約が適用される（再付与は任意。`@viewModel`→`@stateful` のような同クラス OR とは別の、型階層継承である）。併記として `@internal`（`package:meta`）が必須である。**public** インスタンスメソッドはちょうど 1 つで名前は `execute`、フィールドは `final`/`const`、コンストラクタは `const` とする。private（`_` 始まり）メソッドと `@visibleForTesting` 付きメソッドは件数に含めない（実装ヘルパー / テスト専用公開）。別の `@delegate` を引数や内部生成で入れ子にしてはならない（スーパータイプ経由の `@delegate` も対象）。`@usecase` 付き型（およびその実装）はコンストラクタで受け取り、内部で生成してはならない。

適用対象ファイルはパッケージの `lib/` 配下のみである（`test/` の Mock 等は対象外）。

関連 lint の Severity: WARNING。

BAD:

```dart
@delegate
final class Bad {
  Future<void> run() async {}
}
```

GOOD:

```dart
@internal
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate({
    required this.state,
    required this.addTodoUsecase,
  });

  final MutableStateStream<TodoListScreenState> state;
  final AddTodoUsecase addTodoUsecase;

  Future<void> execute() async {
    await addTodoUsecase.execute(...);
  }

  @visibleForTesting
  void debugReset() {}
}
```

## Usage

Import:

```dart
import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
```

`@internal` 用に `package:meta/meta.dart` も import する。

付与先: 型（`final class` など）。バレル `library` には付けない。

## Related linter rules

* [delegate_execute_method](../linter-rules/delegate_execute_method.ja.md)
* [delegate_immutable](../linter-rules/delegate_immutable.ja.md)
* [delegate_internal](../linter-rules/delegate_internal.ja.md)
* [delegate_no_nested_delegate](../linter-rules/delegate_no_nested_delegate.ja.md)
* [delegate_no_usecase_instantiation](../linter-rules/delegate_no_usecase_instantiation.ja.md)
