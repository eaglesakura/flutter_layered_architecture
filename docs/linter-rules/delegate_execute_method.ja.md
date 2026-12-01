# delegate_execute_method

`@delegate` 型の **public** インスタンスメソッドはちょうど 1 つで、名前は `execute` とする。

## Details

DO `@delegate` 型の **public** インスタンスメソッドをちょうど 1 つ宣言し、名前を `execute` にする。引数の有無と戻り値型は任意である。Delegate は単一処理ユニットであり、外向きの入口は常に `execute` である。

次は件数に含めない（許可する）。

* **private メソッド**（名前が `_` で始まる）— 実装ヘルパーとしてクラス内に置いてよい
* **`@visibleForTesting` / `@VisibleForTesting()` 付きメソッド** — テスト専用公開

Severity は WARNING である。

関連アノテーション: `@delegate`、`@internal`。

対象判定: 型自身にアノテーションがある場合に加え、`extends` / `implements` / `with` で辿れるスーパータイプに `@usecase` / `@delegate` がある場合も適用する（`@viewModel`→`@stateful` の同クラス OR とは別）。適用ファイルは最寄りの `pubspec.yaml` 基準の相対パス `lib/` 配下のみ（`test/` の Mock 等は対象外）。

BAD:

```dart
@internal
@delegate
final class Bad {
  const Bad();

  Future<void> run() async {}
}
```

GOOD:

```dart
@internal
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate({required this.state});

  final MutableStateStream<TodoListScreenState> state;

  Future<void> execute() async {
    await _validate();
    // ...
  }

  Future<void> _validate() async {}

  @visibleForTesting
  void debugReset() {}
}
```

## Enable

本ルールは `flutter_layered_architecture_lint` analyzer プラグインに含まれる。ワークスペースルートの `analysis_options.yaml` でプラグインを有効化する:

```yaml
plugins:
  flutter_layered_architecture_lint:
    path: packages/lint
```

Dart 3.14+（Flutter 3.50+）が必要である。`plugins:` を変更したら Dart Analysis Server を再起動する。

## Suppress

```dart
// ignore: flutter_layered_architecture_lint/delegate_execute_method
```
