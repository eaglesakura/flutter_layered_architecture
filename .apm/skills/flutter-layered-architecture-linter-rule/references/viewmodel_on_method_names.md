# @viewModel メソッドは on* 命名（`viewmodel_on_method_names`）

インスタンス / extension メソッドは `on` で始める（close / _close 除く）。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/viewmodel_on_method_names` の修正・抑制判断


## 関連アノテーション

* `@viewModel`

## 推奨設計

* 画面イベント（タップ等）を `onAddTodo` のように揃える
* getter / setter は対象外。close 系は例外

## ルールが検証すること

* on で始まらないインスタンス/extension メソッドがあると WARNING

## 良い例

```dart
extension on TodoListScreenViewModel {
  Future<void> onAddTodo() => OnAddTodoDelegate(...).execute();
}
```

## 悪い例

```dart
extension on TodoListScreenViewModel {
  Future<void> addTodo() async {} // → viewmodel_on_method_names
}
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/viewmodel_on_method_names
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* アノテーション package: `flutter_layered_architecture_annotations`
* 関連 linter rule: `stateful_methods_use_delegate`
