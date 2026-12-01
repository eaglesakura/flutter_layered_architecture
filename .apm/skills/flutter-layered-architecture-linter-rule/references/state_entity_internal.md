# `@state` / `@entity` に @internal（`state_entity_internal`）

`@state` または `@entity` が付いた型には `@internal` を併記する。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/state_entity_internal` の修正・抑制判断


## 関連アノテーション

* `@state` / `@entity`
* `@internal`（`package:meta`）

## 良い例

```dart
@internal
@state
@freezed
abstract class TodoListScreenState with _$TodoListScreenState { ... }
```

## 悪い例

```dart
@state
@freezed
abstract class Bad with _$Bad { ... } // @internal なし → state_entity_internal
```

## 抑制

```dart
// ignore: flutter_layered_architecture_lint/state_entity_internal
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* 関連 linter rule: `state_entity_freezed`, `viewmodel_internal`
