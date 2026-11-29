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
- Stateful rule diagnostics (`stateful_immutable`, `stateful_has_mutable_state_stream`, `stateful_closes_mutable_state_stream`, `stateful_mutable_state_stream_state`, `stateful_methods_use_delegate`) name the annotation actually present on the type (`@viewModel`, `@stateful`, or both).
- `@state` / `@entity` structure rules:
  - `state_entity_no_named_factory` forbids body-backed named factories (for example `.initial()` / `.zero()`), and allows Freezed sealed variant redirecting named factories (`factory Foo.bar(...) = FooBar`).
  - `state_entity_required_parameters` requires every parameter on redirecting data factories (unnamed and sealed variants) to be `required`, without `@Default` or Dart defaults.
- Optional `layered_architecture.yaml` configuration (layer `path_prefix`, ignore lists, file-name keywords).
