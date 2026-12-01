# データ factory は全引数 required（`state_entity_required_parameters`）

`@state` / `@entity` 型の redirecting データ factory
（`factory Foo(...) = _Foo` および Freezed sealed バリアント
`factory Foo.bar(...) = FooBar`）では、

* 全パラメータに `required` 明示
* `@Default` 禁止
* Dart のデフォルト引数禁止

違反パラメータごとに WARNING する。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/state_entity_required_parameters` の修正・抑制判断


## 関連アノテーション

* `@state` / `@entity`
* `@freezed`

## 良い例

```dart
@internal
@state
@freezed
abstract class TodoListScreenState with _$TodoListScreenState {
  const factory TodoListScreenState({
    required bool isLoading,
    required List<Todo> todos,
    required String draftTitle,
  }) = _TodoListScreenState;
}
```

```dart
// Freezed sealed バリアントも全パラメータ required
@internal
@state
@Freezed()
sealed class PlaybackState with _$PlaybackState {
  const factory PlaybackState.idle({
    required Uri url,
  }) = PlaybackStateIdle;

  const factory PlaybackState.ready({
    required Uri url,
    required double progress,
  }) = PlaybackStateReady;
}
```

## 悪い例

```dart
const factory Bad({
  @Default(0) int value, // → state_entity_required_parameters
}) = _Bad;

const factory Bad2({
  int value = 0, // → state_entity_required_parameters
}) = _Bad2;

const factory Bad3({
  int? value, // required 無し → state_entity_required_parameters
}) = _Bad3;
```

## 抑制

```dart
// ignore: flutter_layered_architecture_lint/state_entity_required_parameters
```

## 関連

* 関連 linter rule: `state_entity_no_named_factory`
