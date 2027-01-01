# flutter_layered_architecture_lint

Flutter Layered Architecture の規約向け Analyzer プラグインである。

Dart 3.14+（Flutter 3.50+）が必要である。
[`flutter_layered_architecture_annotations`](https://pub.dev/packages/flutter_layered_architecture_annotations)
と併用する。

アーキテクチャおよびアノテーション違反は **WARNING** として報告される。プラグイン有効時、ルールは**既定でオン**である。

## Getting started

```yaml
dependencies:
  flutter_layered_architecture_annotations: ^0.1.0

# Analyzer プラグインは package graph / pub cache から解決される。
dev_dependencies:
  flutter_layered_architecture_lint: ^0.1.0
```

**ワークスペース／package ルート**の `analysis_options.yaml` に、トップレベルで `plugins:` を追加する（`analyzer:` 配下ではない。ネストした options では指定できない）:

```yaml
plugins:
  flutter_layered_architecture_lint: ^0.1.0
```

`plugins:` を変更したら IDE の Dart Analysis Server を再起動すること。

### 個別ルールの有効・無効

```yaml
plugins:
  flutter_layered_architecture_lint:
    diagnostics:
      one_public_type_per_file: false
      public_type_file_name: false
      usecase_single_method: true
```

- `true` / `false` — そのルールを有効／無効にする
- `info` / `warning` / `error` — 有効にしたうえで重要度を指定する（analyzer が対応している場合）

該当箇所だけ抑止する場合:

```dart
// ignore: flutter_layered_architecture_lint/one_public_type_per_file
// ignore_for_file: flutter_layered_architecture_lint/one_public_type_per_file
```

## Rules

### Architecture layer

| Lint code | Check |
| --- | --- |
| `architecture_layer_dependency` | `layered_architecture.yaml` 配下の package が上位レイヤーに依存している場合に警告する（pubspec の直接依存のみ） |
| `architecture_implementation_dependency` | `_injection` 以外、またはレイヤー横断の package が `_impl` package に依存している場合に警告する（pubspec `name` サフィックス判定。直接依存のみ） |
| `architecture_unit_test_package_dependency` | レイヤー内 package が unit-test package（`*_test`）に `dependencies` / `dev_dependencies` 経由で依存している場合に警告する（leaf） |

package ルートから上方探索して見つかった最寄りの `layered_architecture.yaml` を使う。
定義の欠落・不正、`path_prefix` の重複、両側に `level` があるときの `dep.level > self.level` は警告になる。
どの `path_prefix` にも属さない package（本 lint package など）はスキップする。
所属 package が無い未使用レイヤー定義は許容する。
import のみの依存は本ルールではなく `depend_on_referenced_packages` の対象である。
任意の `rules.architecture_layer_dependency.ignore` と
`rules.architecture_implementation_dependency.ignore` は、依存方向または `_impl` 依存チェックのみをスキップする package 名（完全一致）の一覧である。
解決できない／不正な ignore エントリは警告し、スキップを無効化する。

ヘルパーユニットテスト:

```bash
cd packages/lint && dart run test/architecture_layer_checkers_test.dart
```

### File layout

| Lint code | Check |
| --- | --- |
| `one_public_type_per_file` | 1 ファイルあたり公開の名前付き型（`class` / `enum` / `mixin` / 名前付き `extension` / `extension type`）は最大 1 つ |
| `public_type_file_name` | 公開型がちょうど 1 つのとき、ファイル名はその `lower_snake_case` 形式でなければならない |
| `unexported_public_must_be_internal` | `lib/` バレル（`library;`）から export されていない公開トップレベルシンボルは `@internal` または private でなければならない |

最寄りの `layered_architecture.yaml` の任意キーワード:

```yaml
rules:
  public_type_file_name:
    keywords:
      UseCase: usecase
      ViewModel: viewmodel
```

`UseCase: usecase` のとき、型 `AddTodoUseCase` は `add_todo_usecase.dart` を期待する
（キーワード無しなら `add_todo_use_case.dart`）。
キーワードは YAML の宣言順で適用する（重複セグメントでは先勝ち）。
`rules` / `keywords` が無い、または空の場合は既定の PascalCase→snake 変換のままである。
照合は大文字小文字を区別する（`UseCase` は型セグメント `Usecase` に一致しない）。

`part of` ファイルと `test/` 配下はスキップする。
private（`_` 接頭辞）の型と `typedef` は one-type / file-name ルールの対象外である。
公開型が 0 個のファイルは許容する。

`unexported_public_must_be_internal` は公開トップレベルシンボル全般
（`class` / `enum` / `mixin` / 名前付き `extension` / `extension type` / 関数 / 変数 / `typedef`）を対象とする。
バレルは `library;` を宣言した `lib/*.dart` である。そのようなバレルが無い package はスキップする。

ヘルパーユニットテスト（assert runner。`package:test` はこの workspace の `analyzer` / `flutter_test` ピンと衝突するため）:

```bash
cd packages/lint && dart run test/file_layout_checkers_test.dart
cd packages/lint && dart run test/public_api_checkers_test.dart
```

### Switch type match

| Lint code | Check |
| --- | --- |
| `switch_type_match` | `enum` / `sealed` 値の `switch` の `default` / catch-all パターン、および `==` / `!=` / `is` / `is!` / `if-case` を警告する（網羅的な `switch` の型マッチを使う） |

### Record

| Lint code | Check |
| --- | --- |
| `avoid_builtin_record` | `lib/`・`test/` 配下で具体の組み込み Record をトップレベル関数・メソッドのシグネチャ、フィールド、外側の関数本体のローカル変数などに使うと警告する（名前付きクラス / Freezed / private class を使う。ローカル関数・無名関数の Record、抽象 `Record`、typedef 宣言、パターン分解、通常の名前付き引数は許可） |

ヘルパー単体テスト:

```bash
cd packages/lint && dart test test/avoid_builtin_record_checkers_test.dart
```

### Async

| Lint code | Check |
| --- | --- |
| `avoid_future_ignore` | `lib/` 配下の `Future.ignore()` を警告する（`dart:async` の `FutureExtensions.ignore` のみ。`test/`・`part of`・`*.gen.dart` 等の生成ファイルは対象外。`unawaited()` と同名メソッドを持つ独自型は対象外） |

ヘルパー単体テスト:

```bash
cd packages/lint && dart test test/avoid_future_ignore_checkers_test.dart
```

### Riverpod Provider

| Lint code | Check |
| --- | --- |
| `provider_static_final` | Provider 相当の宣言はクラス系型上の `static final` でなければならない（トップレベル不可） |
| `provider_ref_watch` | Provider の create コールバック内では `ref.read` より `ref.watch` を優先する |
| `provider_dependencies` | create 内の各 `ref.watch` 引数は `dependencies` に現れなければならない（1 段 `.select` はベース Provider、`family(id)` / `family.call(id)` は family 本体。それ以外はリテラル一致。余分は許容。watch が無ければスキップ） |

ヘルパーユニットテスト:

```bash
cd packages/lint && dart run test/provider_checkers_test.dart
```

### `@usecase`

| Lint code | Check |
| --- | --- |
| `usecase_single_method` | 公開インスタンスメソッドが 2 つ以上ある場合に警告する |
| `usecase_method_signature` | 唯一の公開メソッドは引数を持ち、戻り値は non-void である |
| `usecase_immutable` | 全フィールドが `final` / `const` であり、`const` コンストラクタが存在する |

### `@delegate`

| Lint code | Check |
| --- | --- |
| `delegate_execute_method` | 名前が `execute` の**公開**インスタンスメソッドをちょうど 1 つ宣言する（private / `@visibleForTesting` は許容） |
| `delegate_immutable` | 全フィールドが `final` / `const` であり、`const` コンストラクタが存在する |
| `delegate_internal` | `@internal` も付与されている |
| `delegate_no_nested_delegate` | 他の `@delegate` 型を受け取ったり生成したりしてはならない |
| `delegate_no_usecase_instantiation` | `@usecase` 型を生成してはならない（コンストラクタ経由で注入する） |

### `@stateful`

| Lint code | Check |
| --- | --- |
| `stateful_immutable` | 全フィールドが `final` / `const` であり、`const` コンストラクタが存在する |
| `stateful_has_mutable_state_stream` | `MutableStateStream` フィールドを 1 つ以上宣言する |
| `stateful_closes_mutable_state_stream` | クラス内のどこかで `MutableStateStream.close()` を呼ぶ |
| `stateful_mutable_state_stream_state` | `MutableStateStream<T>` の `T` は `@state` アノテーション付きでなければならない |
| `stateful_methods_use_delegate` | インスタンス／extension メソッドは `@delegate.execute` を呼ばなければならない（`close` / `_close` は例外） |

`@viewModel` はこれらの `@stateful` 検査も継承する。

### `@viewModel`

| Lint code | Check |
| --- | --- |
| `viewmodel_internal` | `@internal` も付与されている |
| `viewmodel_has_entity_getter` | `StateStream<T> get entity` を宣言する |
| `viewmodel_entity_annotated` | `entity` の型引数 `T` は `@entity` が必要である |
| `viewmodel_entity_differs_from_state` | `entity` のモデル型は `MutableStateStream` の state モデルと異なっていなければならない |
| `viewmodel_on_method_names` | インスタンス／extension メソッドは `on...` という名前である（`close` / `_close` は例外） |

### `@state` / `@entity`

`@state` または `@entity` が付いた型は、他から参照されていなくても構造を検査する。
Freezed 形状、`@internal`、factory 引数、名前付き factory はここで強制する
（`@stateful` / `@viewModel` はルート型引数へのアノテーションのみを要求する）。

| Lint code | Check |
| --- | --- |
| `state_entity_freezed` | `@state` / `@entity` 型は Freezed アノテーション付きでなければならない |
| `state_entity_internal` | `@internal` も付与されていなければならない |
| `state_entity_exclusive` | `@state` と `@entity` の両方を付けてはならない |
| `state_entity_required_parameters` | 主 factory: すべて `required`、`@Default` なし、Dart のデフォルト値なし |
| `state_entity_no_named_factory` | 型に名前付き factory を置いてはならない |

**破壊的変更:** 参照側の検査は、`MutableStateStream` / `entity` の型引数上の Freezed を直接見なくなった。
ルートの state / entity モデルに `@state` / `@entity` を付け、`state_entity_*`（Freezed、`@internal`、factory）を満たすこと。

## Additional information

- Repository: <https://github.com/eaglesakura/flutter_layered_architecture>
- English README: [README.md](README.md)
- Rule references: リポジトリの `docs/linter-rules/`
