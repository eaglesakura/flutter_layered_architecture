# @delegate に @internal（`delegate_internal`）

`@delegate` 型には `@internal` を併記する。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/delegate_internal` の修正・抑制判断


## 関連アノテーション

* `@delegate`
* `@internal（package:meta）`

## 推奨設計

* Delegate はパッケージ内実装詳細であり公開 API に載せない
* バレル未 export と合わせて `@internal` で意図を明示する

## ルールが検証すること

* 適用ファイル: 最寄りの `pubspec.yaml` 基準の相対パス `lib/` 配下のみ（`test/` の Mock 等は対象外）。

* 対象判定: 型自身の `@usecase` / `@delegate` に加え、`extends` / `implements` / `with` で辿れるスーパータイプに付与されていれば適用する（型階層継承。`@viewModel`→`@stateful` の同クラス OR とは別）。

* `@delegate` があるのに `@internal` / `@Internal` が無いと WARNING

## 良い例

```dart
@internal
@delegate
final class OnAddTodoDelegate { ... }
```

## 悪い例

```dart
@delegate
final class OnAddTodoDelegate { ... } // → delegate_internal
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/delegate_internal
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* アノテーション package: `flutter_layered_architecture_annotations`
* 関連 linter rule: `delegate_execute_method`, `unexported_public_must_be_internal`
