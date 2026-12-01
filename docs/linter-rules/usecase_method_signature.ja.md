# usecase_method_signature

`@usecase` の唯一の public インスタンスメソッドは、引数あり・非 void 戻り値とする。

## Details

DO `@usecase` 型の唯一の本番 public インスタンスメソッドに、1 つ以上のパラメータと非 void の戻り値型を付ける。入力は Request 型、出力はドメイン結果型で明示する。

本ルールは `@visibleForTesting` を除いた public インスタンスメソッドがちょうど 1 つのときだけ、そのメソッドを検査する。本番メソッドが 2 つ以上のときは `usecase_single_method` が扱う。Severity は WARNING である。

関連アノテーション: `@usecase`。

対象判定: 型自身にアノテーションがある場合に加え、`extends` / `implements` / `with` で辿れるスーパータイプに `@usecase` / `@delegate` がある場合も適用する（`@viewModel`→`@stateful` の同クラス OR とは別）。適用ファイルは最寄りの `pubspec.yaml` 基準の相対パス `lib/` 配下のみ（`test/` の Mock 等は対象外）。

BAD:

```dart
@usecase
abstract interface class Bad {
  const Bad();

  void execute() {}
}
```

GOOD:

```dart
@usecase
abstract interface class ListTodosUsecase {
  const ListTodosUsecase();

  Future<List<Todo>> execute(ListTodosRequest request);

  @visibleForTesting
  Future<void> debugReset() async {}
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
// ignore: flutter_layered_architecture_lint/usecase_method_signature
```
