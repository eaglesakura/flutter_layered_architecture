# entity と state モデルは別型（`viewmodel_entity_differs_from_state`）

`entity` のモデル型は `MutableStateStream` の状態型と異なる必要がある。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/viewmodel_entity_differs_from_state` の修正・抑制判断


## 関連アノテーション

* `@viewModel`

## 推奨設計

* State はドメイン寄り、Entity は表示寄りに分離する
* 同じ型を流すと View が内部状態に結合する

## ルールが検証すること

* entity の型引数と MutableStateStream の型引数が同一だと WARNING

## 良い例

```dart
final MutableStateStream<TodoListScreenState> state;
StateStream<TodoListScreenEntity> get entity => ...;
```

## 悪い例

```dart
final MutableStateStream<TodoListScreenState> state;
StateStream<TodoListScreenState> get entity => state; // → viewmodel_entity_differs_from_state
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/viewmodel_entity_differs_from_state
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* アノテーション package: `flutter_layered_architecture_annotations`
* 関連 linter rule: `viewmodel_has_entity_getter`, `viewmodel_entity_annotated`
