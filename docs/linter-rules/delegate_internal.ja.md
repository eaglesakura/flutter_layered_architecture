# delegate_internal

`@delegate` 型には `@internal` を併記する。

## Details

DO すべての `@delegate` 型に `@internal`（`package:meta`）を併記する。Delegate はパッケージ内の実装詳細であり、公開 API として扱わない。

Severity は WARNING である。

関連アノテーション: `@delegate`、`@internal`。

対象判定: 型自身にアノテーションがある場合に加え、`extends` / `implements` / `with` で辿れるスーパータイプに `@usecase` / `@delegate` がある場合も適用する（`@viewModel`→`@stateful` の同クラス OR とは別）。適用ファイルは最寄りの `pubspec.yaml` 基準の相対パス `lib/` 配下のみ（`test/` の Mock 等は対象外）。

BAD:

```dart
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate();

  Future<void> execute() async {}
}
```

GOOD:

```dart
@internal
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate();

  Future<void> execute() async {}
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
// ignore: flutter_layered_architecture_lint/delegate_internal
```
