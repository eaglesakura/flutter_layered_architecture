# @viewModel に @internal（`viewmodel_internal`）

`@viewModel` 型には `@internal` を併記する。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/viewmodel_internal` の修正・抑制判断


## 関連アノテーション

* `@viewModel`
* `@internal（package:meta）`

## 推奨設計

* ViewModel は Screen パッケージ内の実装詳細として扱う

## ルールが検証すること

* `@viewModel` があるのに `@internal` が無いと WARNING

## 良い例

```dart
@internal
@viewModel
final class TodoListScreenViewModel { ... }
```

## 悪い例

```dart
@viewModel
final class TodoListScreenViewModel { ... } // → viewmodel_internal
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/viewmodel_internal
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* アノテーション package: `flutter_layered_architecture_annotations`
* 関連 linter rule: `viewmodel_has_entity_getter`, `delegate_internal`
