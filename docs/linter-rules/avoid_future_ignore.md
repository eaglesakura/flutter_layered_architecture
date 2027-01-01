# avoid_future_ignore

Do not use `Future.ignore()` in `lib/` files. It swallows errors, so handle errors explicitly with try-catch instead.

## Details

DO NOT call `.ignore()` that resolves to `FutureExtensions.ignore` from `dart:async` in `lib/` files.

The rule reports (WARNING) when a `Future.ignore()` call appears:

* Direct calls such as `Future<int>.value(1).ignore()`
* Calls reached through variables or method-call chains (for example `getFuture().ignore()`)

Not reported:

* Same-named methods on non-`Future` types (for example a custom class with `void ignore()`)
* Custom `ignore()` extensions on `Future` (anything other than `dart:async` `FutureExtensions.ignore`)
* Handling a Future with `await`, `.then`, `.catchError`, or `.onError`
* `unawaited(future)` (the established pattern for fire-and-forget launches; it does not swallow errors)
* Files that are `part of` another library, paths outside `lib/` (including `test/`), and basenames matching `probe_*.dart` / `*_lint_probe.dart` / `*.gen.dart`

Alternatives:

* When errors must be handled → handle them explicitly with try-catch (typed catch and reason comments: see coding-rules `try-catch`)
* When completion is not observed → use `unawaited(future)`

Ignore is allowed per line / per location.

BAD:

```dart
Future<int>.value(1).ignore();

void load() {
  final future = fetchTodo();
  future.ignore(); // errors are swallowed
}
```

GOOD:

```dart
void load() async {
  try {
    await fetchTodo();
  } on FormatException catch (e) {
    // Handle malformed input
  }
}

void startBackground() {
  unawaited(fetchTodo()); // fire-and-forget launch
}
```

## Enable

This rule is included in the `flutter_layered_architecture_lint` analyzer plugin. Enable the plugin in the workspace-root `analysis_options.yaml`:

```yaml
plugins:
  flutter_layered_architecture_lint:
    path: packages/lint
```

Dart 3.14+ (Flutter 3.50+) is required. Restart the Dart Analysis Server after changing `plugins:`.

## Suppress

```dart
// ignore: flutter_layered_architecture_lint/avoid_future_ignore
```
