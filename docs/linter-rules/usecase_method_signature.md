# usecase_method_signature

`@usecase` methods must have at least one parameter and a non-void return type.

## Details

DO give the single production public instance method on an `@usecase` type at least one parameter and a non-void return type. Prefer an explicit request type for input and a domain result type for output.

This rule inspects that method only when, after excluding `@visibleForTesting` methods, there is exactly one public instance method. Two or more production public methods are covered by `usecase_single_method`. Severity is WARNING.

Related annotation: `@usecase`.

Applicability: in addition to types that declare the annotation, rules also apply to types reached via `extends` / `implements` / `with` from an annotated `@usecase` / `@delegate` type (type-hierarchy inheritance; distinct from the same-class `@viewModel`→`@stateful` rule-set OR). Only files under the package-relative `lib/` directory (from the nearest `pubspec.yaml`) are checked (`test/` Mocks are out of scope).

BAD:

```dart
@usecase
abstract interface class Bad {
  const Bad();

  void execute() {}
}
```

GOOD:

```dart
@usecase
abstract interface class ListTodosUsecase {
  const ListTodosUsecase();

  Future<List<Todo>> execute(ListTodosRequest request);

  @visibleForTesting
  Future<void> debugReset() async {}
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
// ignore: flutter_layered_architecture_lint/usecase_method_signature
```
