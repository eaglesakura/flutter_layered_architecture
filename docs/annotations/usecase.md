# @usecase

Marks a Usecase type in Flutter Layered Architecture so `flutter_layered_architecture_lint` can validate its structure.

## Details

DO attach `@usecase` to a Usecase interface (re-annotating the implementation is optional). Types reached via `extends` / `implements` / `with` from an `@usecase` type also receive the same lint constraints (type-hierarchy inheritance; distinct from the same-class `@viewModel`→`@stateful` rule-set OR). A Usecase represents one operation. Public instance methods must be at most one (two or more are WARNING). Methods annotated with `@visibleForTesting` are excluded from the count and signature check (test-only surface). Prefer a method named `execute` with a non-void return and at least one parameter. Fields must be `final`/`const`, and a `const` constructor is required.

Rules apply only to files under package `lib/` (`test/` Mocks are out of scope).

Severity of related lint checks: WARNING.

BAD:

```dart
@usecase
abstract interface class TodoUsecase {
  Future<Todo> add(AddTodoRequest request);
  Future<void> delete(String id);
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

## Usage

Import:

```dart
import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
```

Attach to: type (for example `abstract interface class` or `class`). Do not attach to a barrel `library`.

## Related linter rules

* [usecase_single_method](../linter-rules/usecase_single_method.md)
* [usecase_method_signature](../linter-rules/usecase_method_signature.md)
* [usecase_immutable](../linter-rules/usecase_immutable.md)
