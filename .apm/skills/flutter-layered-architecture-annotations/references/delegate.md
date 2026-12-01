# `@delegate`

単一処理を切り出したクラスに付与する。ViewModel / Stateful のメソッド本体はここに委譲する。

`extends` / `implements` / `with` で辿れるスーパータイプに `@delegate` があれば、実装型にも同じ lint 制約が適用される（再付与は任意。`@viewModel`→`@stateful` の同クラス OR とは別の、型階層継承）。

## いつ付けるか

* `@stateful` / `@viewModel` のインスタンス処理を切り出すとき
* Repository 実装など、状態更新の 1 操作をクラスに閉じるとき

## 付与先

* **型**（`final class` など）
* バレル `library` には付けない
* 実装型への再付与は不要（基底側にあれば制約は継承される）

* 適用ファイルはパッケージの `lib/` 配下のみ（`test/` の Mock 等は対象外）

## 必須併記

* `@internal`（`package:meta`）を併記する（継承適用される実装型も同様）

## 付与後に効く Lint

| Lint code | 要点 |
| --- | --- |
| `delegate_execute_method` | **public** インスタンスメソッドはちょうど 1 つで名前は `execute`（private / `@visibleForTesting` は除外）。スーパータイプ経由も対象 |
| `delegate_immutable` | フィールドは `final`/`const`、`const` コンストラクタあり。スーパータイプ経由も対象 |
| `delegate_internal` | `@internal` 併記。スーパータイプ経由も対象 |
| `delegate_no_nested_delegate` | 別 `@delegate`（サブタイプ含む）を受け取らない・生成しない |
| `delegate_no_usecase_instantiation` | `@usecase` 型（サブタイプ含む）を内部生成しない（注入する） |

呼び出し側（`@stateful` / `@viewModel`）では `stateful_methods_use_delegate` も効く。

詳細は次の SKILL を正とする。

* `flutter-layered-architecture-linter-rule`（`references/delegate_execute_method.md`）
* `flutter-layered-architecture-linter-rule`（`references/delegate_immutable.md`）
* `flutter-layered-architecture-linter-rule`（`references/delegate_internal.md`）
* `flutter-layered-architecture-linter-rule`（`references/delegate_no_nested_delegate.md`）
* `flutter-layered-architecture-linter-rule`（`references/delegate_no_usecase_instantiation.md`）
* `flutter-layered-architecture-linter-rule`（`references/stateful_methods_use_delegate.md`）

## 推奨形

* 命名は処理内容が分かる名前（画面なら `OnAddTodoDelegate` など）
* 依存（Usecase・`MutableStateStream` など）はコンストラクタで受け取る
* 1 Delegate = public 入口は 1 つの `execute`（private ヘルパー可）
* テスト専用公開は `@visibleForTesting` を付けて件数から除外する

## 良い例

```dart
import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
import 'package:meta/meta.dart';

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

## 悪い例

```dart
@delegate // @internal なし → delegate_internal
final class Bad {
  Future<void> run() async {} // execute 以外 → delegate_execute_method
}
```

## DO NOT

* Delegate の中で別 Delegate を new / 引数受け取りしない
* Usecase を Delegate 内で生成しない
* `@stateful` / `@viewModel` の業務メソッドにロジックを直書きしたままにしない（`execute` へ委譲）
