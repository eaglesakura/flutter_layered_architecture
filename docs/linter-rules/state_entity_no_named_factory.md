# state_entity_no_named_factory

Do not define body-backed named factories (for example `.initial()` / `.zero()`) on `@state` / `@entity` types.

## Details

DO NOT define body-backed named factories (`factory Foo.bar() => ...`) on `@state` / `@entity` types. Call sites must pass every argument to the data factory. This checks the structure of the annotated type itself. Severity: WARNING.

Freezed sealed variant redirecting named factories (`factory Foo.bar(...) = FooBar`) are allowed. Only non-redirecting helper factories are forbidden.

Related annotations: `@state`, `@entity`.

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

GOOD (Freezed sealed variants):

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

This rule ships with the `flutter_layered_architecture_lint` analyzer plugin. Enable the plugin in the workspace root `analysis_options.yaml`:

```yaml
plugins:
  flutter_layered_architecture_lint:
    path: packages/lint
```

Requires Dart 3.14+ (Flutter 3.50+). After changing `plugins:`, restart the Dart Analysis Server.

## Suppress

```dart
// ignore: flutter_layered_architecture_lint/state_entity_no_named_factory
```
