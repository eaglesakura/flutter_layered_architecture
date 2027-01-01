# flutter_layered_architecture_lint

Analyzer plugin for Flutter Layered Architecture conventions.

Requires Dart 3.14+ (Flutter 3.50+). Pair with
[`flutter_layered_architecture_annotations`](https://pub.dev/packages/flutter_layered_architecture_annotations).

Architecture and annotation violations are reported as **WARNING**. Rules are
**on by default** when the plugin is enabled.

## Getting started

```yaml
dependencies:
  flutter_layered_architecture_annotations: ^0.1.0

# Analyzer plugins are resolved from your package graph / pub cache.
dev_dependencies:
  flutter_layered_architecture_lint: ^0.1.0
```

Enable the plugin with a top-level `plugins:` section in the **workspace /
package root** `analysis_options.yaml` (not under `analyzer:`, and not in a
nested options file):

```yaml
plugins:
  flutter_layered_architecture_lint: ^0.1.0
```

After changing `plugins:`, restart the Dart Analysis Server in the IDE.

### Enable or disable individual rules

```yaml
plugins:
  flutter_layered_architecture_lint:
    diagnostics:
      one_public_type_per_file: false
      public_type_file_name: false
      usecase_single_method: true
```

- `true` / `false` — enable or disable that rule
- `info` / `warning` / `error` — enable with that severity (when supported)

To suppress a finding in code:

```dart
// ignore: flutter_layered_architecture_lint/one_public_type_per_file
// ignore_for_file: flutter_layered_architecture_lint/one_public_type_per_file
```

## Rules

### Architecture layer

| Lint code | Check |
| --- | --- |
| `architecture_layer_dependency` | Warns when a package under `layered_architecture.yaml` depends on a higher layer (pubspec direct deps only) |
| `architecture_implementation_dependency` | Warns when a non-`_injection` or cross-layer package depends on `_impl` packages (pubspec `name` suffix; direct deps only) |
| `architecture_unit_test_package_dependency` | Warns when an in-layer package depends on a unit-test package (`*_test`) via dependencies/dev_dependencies (leaf) |

Uses the nearest `layered_architecture.yaml` found upward from the package root.
Missing or invalid definitions, overlapping `path_prefix` values, and
`dep.level > self.level` (when both sides have `level`) are warnings. Packages
outside every `path_prefix` (e.g. this lint package) are skipped. Unused layer
entries with no packages are allowed. Import-only deps are covered by
`depend_on_referenced_packages`, not this rule.
Optional `rules.architecture_layer_dependency.ignore` and
`rules.architecture_implementation_dependency.ignore` list package names
(exact match) that skip dependency-direction or `_impl` dependency checks only;
unresolved or malformed ignore entries warn and disable skipping.

Helper unit test:

```bash
cd packages/lint && dart run test/architecture_layer_checkers_test.dart
```

### File layout

| Lint code | Check |
| --- | --- |
| `one_public_type_per_file` | At most one public named type (`class` / `enum` / `mixin` / named `extension` / `extension type`) per file |
| `public_type_file_name` | When exactly one public type exists, the file name must be its `lower_snake_case` form |
| `unexported_public_must_be_internal` | Public top-level symbols not exported from a `lib/` barrel (`library;`) must be `@internal` or private |

Optional keywords in the nearest `layered_architecture.yaml`:

```yaml
rules:
  public_type_file_name:
    keywords:
      UseCase: usecase
      ViewModel: viewmodel
```

With `UseCase: usecase`, type `AddTodoUseCase` expects `add_todo_usecase.dart`
(without keywords it would be `add_todo_use_case.dart`). Keywords are applied in
YAML declaration order (earlier keys win on overlapping segments). Missing or
empty `rules` / `keywords` keeps the default PascalCase→snake conversion.
Matching is case-sensitive (`UseCase` does not match type segment `Usecase`).

Skipped for `part of` files and paths under `test/`. Private (`_`-prefixed) types and `typedef`s are ignored by the one-type / file-name rules. Zero public types is allowed.

`unexported_public_must_be_internal` covers all public top-level symbols (`class` / `enum` / `mixin` / named `extension` / `extension type` / function / variable / `typedef`). Barrels are `lib/*.dart` files that declare `library;`. Packages with no such barrel are skipped.

Helper unit tests (assert runner; `package:test` conflicts with this workspace's `analyzer`/`flutter_test` pins):

```bash
cd packages/lint && dart run test/file_layout_checkers_test.dart
cd packages/lint && dart run test/public_api_checkers_test.dart
```

### Switch type match

| Lint code | Check |
| --- | --- |
| `switch_type_match` | Warns on `default` / catch-all patterns in `switch`, and on `==` / `!=` / `is` / `is!` / `if-case` for `enum` / `sealed` values (use an exhaustive `switch` type match) |

### Record

| Lint code | Check |
| --- | --- |
| `avoid_builtin_record` | Warns on concrete builtin Record types on top-level function / method signatures, fields, and outer-body locals under `lib/` and `test/` (use a named class, Freezed, or a private class; local functions, closures, abstract `Record`, typedef declarations, pattern destructuring, and ordinary named parameters are allowed) |

Helper unit test:

```bash
cd packages/lint && dart test test/avoid_builtin_record_checkers_test.dart
```

### Async

| Lint code | Check |
| --- | --- |
| `avoid_future_ignore` | Warns on `Future.ignore()` under `lib/` (SDK `dart:async` `FutureExtensions.ignore` only; `test/`, `part of` files, and generated files such as `*.gen.dart` are skipped; `unawaited()` and same-named methods on other types are allowed) |

Helper unit test:

```bash
cd packages/lint && dart test test/avoid_future_ignore_checkers_test.dart
```

### Riverpod Provider

| Lint code | Check |
| --- | --- |
| `provider_static_final` | Provider-like declarations must be `static final` on a class-like type (not top-level) |
| `provider_ref_watch` | Prefer `ref.watch` over `ref.read` inside Provider create callbacks |
| `provider_dependencies` | Each `ref.watch` argument in create must appear in `dependencies` (base provider for a single `.select`; family itself for `family(id)` / `family.call(id)`; literal match otherwise; extras allowed; no watches → skip) |

Helper unit test:

```bash
cd packages/lint && dart run test/provider_checkers_test.dart
```

### `@usecase`

| Lint code | Check |
| --- | --- |
| `usecase_single_method` | Warns when two or more public instance methods exist |
| `usecase_method_signature` | The single public method has parameters and a non-void return type |
| `usecase_immutable` | All fields are `final`/`const`, and a `const` constructor exists |

### `@delegate`

| Lint code | Check |
| --- | --- |
| `delegate_execute_method` | Declares exactly one **public** instance method named `execute` (private / `@visibleForTesting` allowed) |
| `delegate_immutable` | All fields are `final`/`const`, and a `const` constructor exists |
| `delegate_internal` | Also annotated with `@internal` |
| `delegate_no_nested_delegate` | Must not accept or instantiate other `@delegate` types |
| `delegate_no_usecase_instantiation` | Must not instantiate `@usecase` types (inject via constructor) |

### `@stateful`

| Lint code | Check |
| --- | --- |
| `stateful_immutable` | All fields are `final`/`const`, and a `const` constructor exists |
| `stateful_has_mutable_state_stream` | Declares at least one `MutableStateStream` field |
| `stateful_closes_mutable_state_stream` | Calls `MutableStateStream.close()` somewhere in the class |
| `stateful_mutable_state_stream_state` | `MutableStateStream<T>` requires `T` to be annotated with `@state` |
| `stateful_methods_use_delegate` | Instance/extension methods must call `@delegate.execute` (`close`/`_close` excepted) |

`@viewModel` also inherits these `@stateful` checks.

### `@viewModel`

| Lint code | Check |
| --- | --- |
| `viewmodel_internal` | Also annotated with `@internal` |
| `viewmodel_has_entity_getter` | Declares `StateStream<T> get entity` |
| `viewmodel_entity_annotated` | `entity` type argument `T` requires `@entity` |
| `viewmodel_entity_differs_from_state` | `entity` model type must differ from the `MutableStateStream` state model |
| `viewmodel_on_method_names` | Instance/extension methods are named `on...` (`close`/`_close` excepted) |

### `@state` / `@entity`

Types annotated with `@state` or `@entity` are checked for structure even when not referenced elsewhere.
Freezed shape, `@internal`, factory parameters, and named factories are enforced here (`@stateful` / `@viewModel` only require the annotation on the root type argument).

| Lint code | Check |
| --- | --- |
| `state_entity_freezed` | `@state` / `@entity` types must be Freezed-annotated |
| `state_entity_internal` | Must also be `@internal` |
| `state_entity_exclusive` | Must not carry both `@state` and `@entity` |
| `state_entity_required_parameters` | Primary factory: all `required`, no `@Default`, no Dart defaults |
| `state_entity_no_named_factory` | No named factories on the type |

**Breaking change:** reference-side checks no longer inspect Freezed on `MutableStateStream` / `entity` type arguments directly.
Annotate root state and entity models with `@state` / `@entity` and satisfy `state_entity_*` (Freezed, `@internal`, factories).

## Additional information

- Repository: <https://github.com/eaglesakura/flutter_layered_architecture>
- Japanese README: [README.ja.md](README.ja.md)
- Rule references: repository `docs/linter-rules/`
