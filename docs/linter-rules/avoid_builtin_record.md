# avoid_builtin_record

Do not use builtin Dart Record types in declarations, signatures, or held values. Prefer a named class, Freezed model, or a private class.

## Details

DO NOT place a concrete Record type (`(A, B)`, `({int hoge})`, empty `()`, one-element `(int,)`, and nested forms such as `Future<(A, B)>`) on top-level function / method / constructor signatures, fields, or locals declared in an outer function body under `lib/` and `test/`.

The rule reports (WARNING) when the static type at a forbidden position contains a concrete `RecordType`:

* Top-level function / method / getter return types (including inferred returns)
* Parameters of top-level functions, methods, and constructors (positional, named, optional, field formal, and setter value)
* Top-level variables and instance / static fields
* Locals declared in an outer function body (top-level function, method, or constructor body), including inferred `var x = (1, 2)`
* Catch exception parameters in an outer scope whose `on` type is a concrete Record (for example `on (int, int) catch (e)`)
* Nested uses such as `List<(A, B)>`, `Map<String, (A, B)>`, nullable `(A, B)?`, and type-parameter bounds that resolve to a concrete Record when they appear in a forbidden position

Not reported:

* Returns and parameters of local functions, and locals / type-parameter bounds / catch bindings inside those bodies
* Returns and parameters of anonymous functions (closures), including annotated and inferred forms, and their bodies
* Callback type arguments inferred as Record when a closure returns a Record (for example `callback(() => (1, 2))`)
* Untyped pattern destructuring in an outer body (for example `final (:a, :b) = callback(() => …)`)
* Untyped locals inside a function body that hold a closure whose inferred type is a FunctionType with Record in its signature (for example `void f() { final g = () => (1, 2); }`). Inferred top-level variables / fields, and an explicit `(int, int) Function()` annotation, are still forbidden
* The abstract type `Record` (including `List<Record>` and `Record r = (1, 2)`)
* `typedef` declarations alone (for example `typedef Pair = (int, int);`); use sites that resolve to a concrete Record are still reported
* Pattern destructuring without a Record type annotation (for example `final (a, b) = …`)
* `as` / `is` type checks
* Untyped `catch (e)`, and `on` clauses that do not bind an exception variable
* Ordinary named parameters that are not Record-typed (for example `void example({required int hoge}) {}`)
* `$1` / named Record getters on an existing value
* Files that are `part of` another library, paths outside `lib/` and `test/`, and basenames matching `probe_*.dart` / `*_lint_probe.dart` / `*.gen.dart`

Alternatives:

* Cross-file model → Freezed (or a public named class in its own file)
* Same-file helper → `private class` (`_`-prefixed; does not count toward `one_public_type_per_file`)
* Single-field value → `extension type` (see coding-rules `data_object`)
* Empty Record substitute → a field-less private class
* Short-lived pairs inside a function → Record on a local function or closure (small-scope exception)

Ignoring is allowed per line or place.

BAD:

```dart
(int, int) pair() => (1, 2);

void take(({int hoge}) arg) {}

void takeNamed({required ({int hoge}) arg}) {}

void local() {
  var x = (1, 2); // outer-body local is forbidden
}
```

GOOD:

```dart
final class Pair {
  const Pair(this.a, this.b);
  final int a;
  final int b;
}

Pair pair() => const Pair(1, 2);

void example({required int hoge}) {}

void take(Pair arg) {}

typedef PairAlias = (int, int); // declaration only is allowed

bool isPair(Object e) => e is (int, int);

Object castPair(Object e) => e as (int, int);

T callback<T>(T Function() fn) => fn();

void smallScope() {
  ({int a, int b}) inner() => (a: 1, b: 2);
  final (:a, :b) = callback(() => inner());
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
// ignore: flutter_layered_architecture_lint/avoid_builtin_record
```
