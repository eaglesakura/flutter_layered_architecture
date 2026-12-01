# `@state` と `@entity` の併記禁止（`state_entity_exclusive`）

同一型に `@state` と `@entity` を両方付けない（どちらか一方のみ）。

State と Entity に同じ型を使わせないための制約である。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/state_entity_exclusive` の修正・抑制判断


## 関連アノテーション

* `@state`
* `@entity`

## 良い例

```dart
// 状態用
@internal
@state
@freezed
abstract class TodoListScreenState with _$TodoListScreenState { ... }

// 表示用（別型）
@internal
@entity
@freezed
abstract class TodoListScreenEntity with _$TodoListScreenEntity { ... }
```

## 悪い例

```dart
@internal
@state
@entity // → state_entity_exclusive
@freezed
abstract class Both with _$Both { ... }
```

## 抑制

```dart
// ignore: flutter_layered_architecture_lint/state_entity_exclusive
```

## 関連

* `viewmodel_entity_differs_from_state`（ViewModel 側の型分離）
* 関連 linter rule: `state_entity_freezed`
