# state_entity_no_named_factory

`@state` / `@entity` 型に body 付き named factory（例: `.initial()` / `.zero()`）を定義しない。

## Details

DO `@state` / `@entity` 型で body 付き named factory（`factory Foo.bar() => ...`）を定義しない。初期値の省略はせず、呼び出し側でデータ factory の全引数を明示する。注釈付き型自身の構造を検査する。Severity は WARNING である。

Freezed sealed バリアントの redirecting named factory（`factory Foo.bar(...) = FooBar`）は許可する。禁止対象は redirect のない helper factory のみである。

関連アノテーション: `@state`, `@entity`。

BAD:

```dart
@internal
@state
@freezed
abstract class Bad with _$Bad {
  const factory Bad({required int value}) = _Bad;

  factory Bad.zero() => const Bad(value: 0);
}
```

GOOD:

```dart
const TodoListScreenState(
  isLoading: true,
  todos: [],
  draftTitle: '',
);
```

GOOD（Freezed sealed バリアント）:

```dart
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
// ignore: flutter_layered_architecture_lint/state_entity_no_named_factory
```
