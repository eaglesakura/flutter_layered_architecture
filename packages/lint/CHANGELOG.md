## 0.4.0

- Add `avoid_future_ignore`: forbid use of `Future.ignore()` in `lib/` directory. Use `unawaited()` for non-awaited futures instead.

## 0.3.0

- Add `avoid_builtin_record`: forbid concrete builtin Dart Record types in returns, parameters, fields, and locals under `lib/` and `test/`. Nested forms (`Future<(A, B)>`, etc.), inferred Record types, typed pattern bindings, and `on` clause catch parameters are included. Abstract `Record`, typedef declarations alone, untyped pattern destructuring, `as` / `is`, and ordinary named parameters are allowed. Enabled by default; ignore with `// ignore: flutter_layered_architecture_lint/avoid_builtin_record`.
- Migrate existing Record typedefs / literals in this package to private classes so the new rule stays green.
- `avoid_builtin_record`: allow concrete Record types on local functions and anonymous functions (including inferred closure signatures and callback type-argument inference). Top-level function / method / constructor signatures, fields, and locals declared in an outer function body remain forbidden.

## 0.2.4

- `provider_dependencies`: for `ref.watch(family(id))` and `ref.watch(family.call(id))` with an identifier-chain family, require the family itself in `dependencies` (not the invocation literal). `family(id).select(...)` remains out of scope, same as other non-identifier `.select` receivers.

## 0.2.3

- Provider helpers recognize resolved `.autoDispose` / `.family` (and combinations) as `FunctionExpressionInvocation`, so `provider_static_final`, `provider_ref_watch`, and `provider_dependencies` inspect them the same as plain `Provider(...)`.

## 0.2.2

- `provider_dependencies`: for a single `.select(...)` with an identifier-chain receiver, require the base provider in `dependencies` (not the full `.select` expression). Chains of two or more `.select` and non-identifier receivers remain out of scope.

## 0.2.1

- Align `test` with Flutter SDK-pinned `test_api` and resolve as a dart workspace package.

## 0.2.0

- Add `switch_type_match`: `enum` / `sealed class` values must be branched with an exhaustive `switch` type match. Warns on `default:` / top-level catch-all patterns (`_` etc.) and on `==` / `!=` / `is` / `is!` / `if-case` for such values. Enabled by default; ignore per place with `// ignore: flutter_layered_architecture_lint/switch_type_match` (leaving `NOTE: {reason}` at the head of the `switch` is recommended).

## 0.1.2

- `lib/` / `test/` path checks (`isUnderLibDirectory` / `isUnderTestDirectory`) use package-relative paths from the nearest `pubspec.yaml`, so workspaces under `/var/lib/...` no longer treat `test/` files as `lib/`.

## 0.1.1

- `delegate_execute_method` counts only **public** instance methods: private (`_`-prefixed) helpers are allowed alongside `execute`, in addition to `@visibleForTesting` methods.
- `@usecase` / `@delegate` rules only apply to files under `lib/` (test Mocks that `implements` annotated types are out of scope).
- `@usecase` / `@delegate` rules also apply to types that `extends` / `implements` / `with` a type annotated with those annotations (re-annotating the subtype is optional).
- `delegate_no_nested_delegate`, `delegate_no_usecase_instantiation`, and `stateful_methods_use_delegate` treat subtypes of `@delegate` / `@usecase` types the same way when resolving types.
- `delegate_execute_method`, `usecase_single_method`, and `usecase_method_signature` ignore instance methods annotated with `@visibleForTesting` / `@VisibleForTesting()` when counting or selecting the production method (test-only surface).
- `state_entity_no_named_factory` allows Freezed sealed variant redirecting named factories (`factory Foo.bar(...) = FooBar`) and still forbids body-backed helpers (for example `.initial()` / `.zero()`).
- `state_entity_required_parameters` checks every redirecting data factory (unnamed and sealed variants).
- Stateful rule diagnostics (`stateful_immutable`, `stateful_has_mutable_state_stream`, `stateful_closes_mutable_state_stream`, `stateful_mutable_state_stream_state`, `stateful_methods_use_delegate`) name the annotation actually present on the type (`@viewModel`, `@stateful`, or both).

## 0.1.0

- Initial release.
- Analyzer plugin (`analysis_server_plugin`) for Flutter Layered Architecture conventions.
- Architecture layer rules:
  - `architecture_layer_dependency`
  - `architecture_implementation_dependency`
- File layout / public API rules:
  - `one_public_type_per_file`
  - `public_type_file_name`
  - `unexported_public_must_be_internal`
- Annotation-backed rules for `@usecase`, `@delegate`, `@stateful`, `@viewModel`, and `@state` / `@entity`.
- Optional `layered_architecture.yaml` configuration (layer `path_prefix`, ignore lists, file-name keywords).
