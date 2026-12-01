# delegate_execute_method

`@delegate` types must declare exactly one **public** instance method named `execute`.

## Details

DO declare exactly one **public** instance method on an `@delegate` type, and name it `execute`. Parameter lists and return types are unrestricted. Delegate is a single processing unit whose outward entry point is always `execute`.

The following are not counted (allowed):

* **Private methods** (`_`-prefixed) — implementation helpers may live on the class
* Methods annotated with **`@visibleForTesting` / `@VisibleForTesting()`** — test-only surface

Severity is WARNING.

Related annotations: `@delegate`, `@internal`.

Applicability: in addition to types that declare the annotation, rules also apply to types reached via `extends` / `implements` / `with` from an annotated `@usecase` / `@delegate` type (type-hierarchy inheritance; distinct from the same-class `@viewModel`→`@stateful` rule-set OR). Only files under the package-relative `lib/` directory (from the nearest `pubspec.yaml`) are checked (`test/` Mocks are out of scope).

BAD:

```dart
@internal
@delegate
final class Bad {
  const Bad();

  Future<void> run() async {}
}
```

GOOD:

```dart
@internal
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate({required this.state});

  final MutableStateStream<TodoListScreenState> state;

  Future<void> execute() async {
    await _validate();
    // ...
  }

  Future<void> _validate() async {}

  @visibleForTesting
  void debugReset() {}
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
// ignore: flutter_layered_architecture_lint/delegate_execute_method
```
