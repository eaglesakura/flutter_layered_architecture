# @delegate

Marks a single-operation Delegate class extracted from a ViewModel or similar type so `flutter_layered_architecture_lint` can validate its structure.

## Details

DO attach `@delegate` to a class that owns one operation (typically called from `@stateful` / `@viewModel`). Types reached via `extends` / `implements` / `with` from a `@delegate` type also receive the same lint constraints (re-annotating the subtype is optional; type-hierarchy inheritance, distinct from the same-class `@viewModel`→`@stateful` rule-set OR). Companion `@internal` (`package:meta`) is required. The type must expose exactly one **public** instance method named `execute`, keep fields `final`/`const`, and provide a `const` constructor. Private (`_`-prefixed) methods and methods annotated with `@visibleForTesting` are not counted (implementation helpers / test-only surface). Do not nest another `@delegate` via constructor parameters or internal construction (subtypes of `@delegate` count too). Accept `@usecase` types (including their implementations) via the constructor; do not instantiate them inside the Delegate.

Rules apply only to files under package `lib/` (`test/` Mocks are out of scope).

Severity of related lint checks: WARNING.

BAD:

```dart
@delegate
final class Bad {
  Future<void> run() async {}
}
```

GOOD:

```dart
@internal
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate({
    required this.state,
    required this.addTodoUsecase,
  });

  final MutableStateStream<TodoListScreenState> state;
  final AddTodoUsecase addTodoUsecase;

  Future<void> execute() async {
    await addTodoUsecase.execute(...);
  }

  @visibleForTesting
  void debugReset() {}
}
```

## Usage

Import:

```dart
import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
```

Also import `package:meta/meta.dart` for `@internal`.

Attach to: type (for example `final class`). Do not attach to a barrel `library`.

## Related linter rules

* [delegate_execute_method](../linter-rules/delegate_execute_method.md)
* [delegate_immutable](../linter-rules/delegate_immutable.md)
* [delegate_internal](../linter-rules/delegate_internal.md)
* [delegate_no_nested_delegate](../linter-rules/delegate_no_nested_delegate.md)
* [delegate_no_usecase_instantiation](../linter-rules/delegate_no_usecase_instantiation.md)
