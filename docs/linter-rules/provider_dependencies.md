# provider_dependencies

List every direct `ref.watch` in the create callback in the same Provider's `dependencies`.
Normally this is a literal match on the first argument's source (`toSource().trim()`). For exactly one `.select(...)` with an identifier-chain receiver, match the **base Provider** literal instead.
For an identifier-chain family invocation (`family(id)` / `family.call(id)`), match the **family itself**.

## Details

DO include `P` in `dependencies` for `ref.watch(P)`. For `ref.watch(P.select(...))` (single `.select`, identifier-chain receiver), include `P`. For `ref.watch(F(id))` / `ref.watch(F.call(id))` where `F` is an identifier chain, include `F`.

DO NOT for in-scope `ref.watch`: omit `dependencies`, use only `[]`, miss the base provider, list only the full `.select` expression literal, or list only the full family invocation literal. Chains of two or more `.select`, and `.select` with a non-identifier receiver (including `family(id).select(...)`), are **out of scope** for this rule (no diagnostic even if `dependencies` is missing or empty). Declarations with no `ref.watch` (IF stubs, `stateBy`-only, etc.) are skipped. Extra dependency entries are allowed. Providers with `.autoDispose` / `.family` (and combinations) are also in scope. Severity is WARNING. Each missing in-scope `ref.watch` reports one diagnostic at that location.

BAD:

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(ref.watch(TodoRepository.provider)),
);
```

GOOD:

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(ref.watch(TodoRepository.provider)),
  dependencies: [TodoRepository.provider],
);
```

GOOD (single `.select`):

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(
    ref.watch(TodoRepository.provider.select((r) => r)),
  ),
  dependencies: [TodoRepository.provider],
);
```

GOOD (family invocation):

```dart
static final provider = Provider.family<User, String>(
  (ref, id) => User(ref.watch(profileFamily(id))),
  dependencies: [profileFamily],
);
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
// ignore: flutter_layered_architecture_lint/provider_dependencies
```
