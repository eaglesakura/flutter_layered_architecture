---
name: flutter-layered-architecture-linter-rule
description: >-
  `flutter_layered_architecture_lint` の Analyzer 診断（WARNING）を把握・修正するときの正本。
  診断コード（例: `delegate_execute_method` / `architecture_layer_dependency`）が
  ログや Problems に出たとき、抑制コメントを判断するとき、必ずこの SKILL を使い、
  該当する `references/<rule_id>.md` だけを読む。
  annotation 付与判断は対応する `design-*` / `design-coding-rules`（`annotation-*.md`）、
  設計パターンは `design-*`、一般 Dart 規約は `design-coding-rules` を使う。
  プラグイン名や `flutter_layered_architecture_lint/` 付き診断が出たらこの SKILL を優先する。
---
# Flutter Layered Architecture / Linter Rule

analyzer プラグイン `flutter_layered_architecture_lint` が出す診断の把握・修正の入口。
重要度はすべて **WARNING**。抑制は次の形式:

```dart
// ignore: flutter_layered_architecture_lint/<rule_id>
```

## いつ使うか

* `flutter_layered_architecture_lint/<rule_id>` 診断の意味把握・修正
* 抑制（ignore）してよいかの判断
* 診断コード名だけ分かっていて、規約の詳細を確認したいとき

## いつ使わないか

* アノテーション付与判断 → 対応する `design-usecase` / `design-mvvm` / `design-repository` / `design-coding-rules`
* Usecase / Repository / Screen MVVM / DI などの設計 → 対応する `design-*`
* 一般 Dart 規約・コメント・DTO → `flutter-layered-architecture-design-coding-rules`
* package のレイヤー所属解決のみ → `flutter-layered-architecture-resolve-package-layer`

## 作業手順

1. Analyzer / Problems / CI ログから診断コード（`rule_id`）を特定する
2. 下の一覧で `references/<rule_id>.md` を特定する
3. **該当する reference を 1 本だけ読む**（無関係な rule はロードしない）
4. 良い例に合わせてコードを修正する（抑制は意図が明確なときだけ）
5. analyze を再実行して当該診断が消えたことを確認する

## rule 一覧

### architecture

| rule_id | 詳細 |
| --- | --- |
| `architecture_layer_dependency` | [references/architecture_layer_dependency.md](./references/architecture_layer_dependency.md) |
| `architecture_implementation_dependency` | [references/architecture_implementation_dependency.md](./references/architecture_implementation_dependency.md) |
| `architecture_unit_test_package_dependency` | [references/architecture_unit_test_package_dependency.md](./references/architecture_unit_test_package_dependency.md) |

### file_layout

| rule_id | 詳細 |
| --- | --- |
| `one_public_type_per_file` | [references/one_public_type_per_file.md](./references/one_public_type_per_file.md) |
| `public_type_file_name` | [references/public_type_file_name.md](./references/public_type_file_name.md) |
| `unexported_public_must_be_internal` | [references/unexported_public_must_be_internal.md](./references/unexported_public_must_be_internal.md) |

### switch

| rule_id | 詳細 |
| --- | --- |
| `switch_type_match` | [references/switch_type_match.md](./references/switch_type_match.md) |

### record

| rule_id | 詳細 |
| --- | --- |
| `avoid_builtin_record` | [references/avoid_builtin_record.md](./references/avoid_builtin_record.md) |

### async

| rule_id | 詳細 |
| --- | --- |
| `avoid_future_ignore` | [references/avoid_future_ignore.md](./references/avoid_future_ignore.md) |

### provider

| rule_id | 詳細 |
| --- | --- |
| `provider_static_final` | [references/provider_static_final.md](./references/provider_static_final.md) |
| `provider_ref_watch` | [references/provider_ref_watch.md](./references/provider_ref_watch.md) |
| `provider_dependencies` | [references/provider_dependencies.md](./references/provider_dependencies.md) |

### usecase

| rule_id | 詳細 |
| --- | --- |
| `usecase_single_method` | [references/usecase_single_method.md](./references/usecase_single_method.md) |
| `usecase_method_signature` | [references/usecase_method_signature.md](./references/usecase_method_signature.md) |
| `usecase_immutable` | [references/usecase_immutable.md](./references/usecase_immutable.md) |

### delegate

| rule_id | 詳細 |
| --- | --- |
| `delegate_execute_method` | [references/delegate_execute_method.md](./references/delegate_execute_method.md) |
| `delegate_immutable` | [references/delegate_immutable.md](./references/delegate_immutable.md) |
| `delegate_internal` | [references/delegate_internal.md](./references/delegate_internal.md) |
| `delegate_no_nested_delegate` | [references/delegate_no_nested_delegate.md](./references/delegate_no_nested_delegate.md) |
| `delegate_no_usecase_instantiation` | [references/delegate_no_usecase_instantiation.md](./references/delegate_no_usecase_instantiation.md) |

### stateful

| rule_id | 詳細 |
| --- | --- |
| `stateful_immutable` | [references/stateful_immutable.md](./references/stateful_immutable.md) |
| `stateful_has_mutable_state_stream` | [references/stateful_has_mutable_state_stream.md](./references/stateful_has_mutable_state_stream.md) |
| `stateful_closes_mutable_state_stream` | [references/stateful_closes_mutable_state_stream.md](./references/stateful_closes_mutable_state_stream.md) |
| `stateful_mutable_state_stream_state` | [references/stateful_mutable_state_stream_state.md](./references/stateful_mutable_state_stream_state.md) |
| `stateful_methods_use_delegate` | [references/stateful_methods_use_delegate.md](./references/stateful_methods_use_delegate.md) |

### viewmodel

| rule_id | 詳細 |
| --- | --- |
| `viewmodel_internal` | [references/viewmodel_internal.md](./references/viewmodel_internal.md) |
| `viewmodel_has_entity_getter` | [references/viewmodel_has_entity_getter.md](./references/viewmodel_has_entity_getter.md) |
| `viewmodel_entity_annotated` | [references/viewmodel_entity_annotated.md](./references/viewmodel_entity_annotated.md) |
| `viewmodel_entity_differs_from_state` | [references/viewmodel_entity_differs_from_state.md](./references/viewmodel_entity_differs_from_state.md) |
| `viewmodel_on_method_names` | [references/viewmodel_on_method_names.md](./references/viewmodel_on_method_names.md) |

### state_entity

| rule_id | 詳細 |
| --- | --- |
| `state_entity_freezed` | [references/state_entity_freezed.md](./references/state_entity_freezed.md) |
| `state_entity_internal` | [references/state_entity_internal.md](./references/state_entity_internal.md) |
| `state_entity_exclusive` | [references/state_entity_exclusive.md](./references/state_entity_exclusive.md) |
| `state_entity_required_parameters` | [references/state_entity_required_parameters.md](./references/state_entity_required_parameters.md) |
| `state_entity_no_named_factory` | [references/state_entity_no_named_factory.md](./references/state_entity_no_named_factory.md) |

必要な参照だけ読む。一覧の全部を一度にロードしない。

## 他 SKILL との境界

| 関心 | 正本 |
| --- | --- |
| `@usecase` / `@delegate` / `@state` 等の付与 | 対応する `design-*` / `design-coding-rules`（`annotation-*.md`） |
| 言語・コメント・DTO・切り出し判断 | `flutter-layered-architecture-design-coding-rules` |
| Usecase / Repository / DI / Screen 設計 | 対応する `flutter-layered-architecture-design-*` |
| package → レイヤー所属 | `flutter-layered-architecture-resolve-package-layer` |

## ルールを増やすとき（メンテ）

1. `packages/lint` にルール実装を追加する
2. `docs/linter-rules/` に人間向けリファレンスを追加する
3. 本 SKILL の一覧表に 1 行追加する
4. `references/<rule_id>.md` を新規追加する（既存と同型の見出し）
5. `AGENTS.md` の Linter rules 表も更新する

## 関連

* Lint プラグイン: `flutter_layered_architecture_lint`（`analysis_options.yaml` の top-level `plugins:`）
* アノテーション package: `flutter_layered_architecture_annotations`
