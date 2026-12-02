# switch_type_match

Branch on `enum` / `sealed class` values only with an exhaustive `switch` type match. Catch-all branches and `==` / `!=` / `is` / `is!` / `if-case` are forbidden.

## Details

DO branch on a value whose static type is an `enum` or a `sealed class` (including SDK / external types, nullable types, and type parameters bounded by them) only with `switch`, listing every case explicitly. Then the compiler reports every place that must change when a variant is added.

The rule reports (WARNING):

* `default:` in a `switch` statement
* a top-level catch-all pattern in a `switch` statement / expression: `_`, `final x`, `S x`, `S()` that covers the whole subject type, and combinations such as `a || _`, `(_)`, `x?`, `_ as S`
* `==` / `!=` where either operand is an `enum` / `sealed` value (comparison with `null` is allowed)
* `is` / `is!` on an `enum` / `sealed` value
* `if (value case ...)` / collection `if` with a case pattern on an `enum` / `sealed` value

Not reported:

* `when` guards, even on `_` (`_ when cond => ...`)
* `_` nested inside patterns (for example `Box(value: _)` or record patterns)
* `switch` over types other than `enum` / `sealed` (for example `int`, `String`, `Object`)
* files that are `part of` another library and files outside `lib/`

Ignoring is allowed per line or place. Leave the reason at the head of the `switch()` / comparison as `NOTE: {reason}` (recommended; the linter does not check it).

BAD:

```dart
int f(Color color) => switch (color) {
  .red => 1,
  _ => 0,
};

bool isRed(Color color) => color == .red;

bool isLoading(UiState state) => state is Loading;
```

GOOD:

```dart
int f(Color color) => switch (color) {
  .red => 1,
  .green || .blue => 0,
};

bool isRed(Color color) => switch (color) {
  .red => true,
  .green || .blue => false,
};

bool isLoading(UiState state) => switch (state) {
  Loading() => true,
  Ready() || Failed() => false,
};
```

Ignore with a reason:

```dart
// NOTE: Only the `red` case matters; other colors are handled elsewhere.
// ignore: flutter_layered_architecture_lint/switch_type_match
bool isRed(Color color) => color == .red;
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
// ignore: flutter_layered_architecture_lint/switch_type_match
```
