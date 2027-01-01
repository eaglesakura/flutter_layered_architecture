# `@flutter_layered_architecture/`

*このファイルのディレクトリが、 `@flutter_layered_architecture` の参照で解決されるルートディレクトリである*

## 重要ファイル構成

```text
@flutter_layered_architecture/
├── README.md                 # プロジェクト概要（英語）
├── README.ja.md              # プロジェクト概要（日本語）
├── pubspec.yaml              # Dart workspace ルート
├── analysis_options.yaml     # 共有静的解析設定
├── layered_architecture.yaml # アーキテクチャレイヤー定義（正本）
├── apm.yml                   # APM パッケージ定義（リポジトリルートが APM パッケージ）
├── docs/                     # 構成ファイル / アノテーション / linter-rule リファレンス
│   ├── layered_architecture_yaml.ja.md  # YAML スキーマ仕様（日本語）
│   ├── layered_architecture_yaml.md     # YAML スキーマ仕様（英語）
│   ├── annotations/          # アノテーションリファレンス
│   └── linter-rules/         # linter ルールリファレンス
├── packages/                 # 公開・利用する Dart/Flutter package
│   ├── annotations/          # flutter_layered_architecture_annotations
│   └── lint/                 # flutter_layered_architecture_lint
├── example/                  # Layered Architecture TODO サンプル（Web）
│   ├── app/                  # example_app
│   ├── foundation/dependency_injection/ # foundation_dependency_injection
│   ├── domain/todo/          # domain_todo
│   ├── data/repository/todo/ # data_repository_todo (+ _impl)
│   ├── data/injection/       # data_injection
│   ├── usecase/todo/         # usecase_todo (+ _impl)
│   ├── usecase/injection/    # usecase_injection
│   └── screen/feature/todo_list/ # screen_feature_todo_list
└── .apm/skills/              # Agent 向け SKILL（design-workspace / design-coding-rules / design-* / resolve / linter rule）
```

## APM SKILL

`flutter_layered_architecture_lint` / `flutter_layered_architecture_annotations`、
dart workspace 把握、コーディング規約、外部依存管理、Usecase / Repository / Screen MVVM+Golden / 画面遷移 / Unit Test 設計向け SKILL 集。
リポジトリルートの `apm.yml` が APM パッケージ定義である。

```text
.apm/skills/
├── flutter-layered-architecture-design-workspace/
│   └── SKILL.md             # dart workspace 構造の把握
├── flutter-layered-architecture-design-coding-rules/
│   ├── SKILL.md             # Dart / Flutter コーディング規約
│   ├── assets/              # データオブジェクト等の snippets
│   └── references/          # コメント / DTO / Delegate 判断 / enum / 例外 等
├── flutter-layered-architecture-design-dependencies/
│   ├── SKILL.md             # 外部 pub 依存管理（ルート版 / 子 any）
│   └── references/          # 版方針 / 追加・更新
├── flutter-layered-architecture-design-usecase/
│   ├── SKILL.md             # Usecase 設計・実装パターン
│   └── references/          # Request / package 地図 / 依存・Fake
├── flutter-layered-architecture-design-repository/
│   ├── SKILL.md             # Repository 設計・実装パターン
│   └── references/          # package 地図 / 状態・入出力 / テスト
├── flutter-layered-architecture-design-dependency-injection/
│   ├── SKILL.md             # Provider / injection / Container 結線
│   └── references/          # provider・injection package・container・testing
├── flutter-layered-architecture-design-mvvm/
│   ├── SKILL.md             # Screen 層 MVVM + Golden Test（見た目回帰）
│   ├── assets/              # testing_golden / screen_golden_example 参考実装
│   └── references/          # View / Action / State・Entity / Golden 手順
├── flutter-layered-architecture-design-screen-navigation/
│   ├── SKILL.md             # 画面遷移・Factory / Launcher 設計
│   └── references/          # IF 役割 / Request・Result / Proxy・impl
├── flutter-layered-architecture-design-test/
│   ├── SKILL.md             # Unit Test ハーネス（testing_core / testing_injection / _test）
│   ├── assets/              # testing_core / testing_injection / _test 参考実装
│   └── references/          # ファイルレイアウト / Mock 方針
├── flutter-layered-architecture-resolve-package-layer/
│   └── SKILL.md             # package → レイヤー所属の解決
└── flutter-layered-architecture-linter-rule/
    ├── SKILL.md             # Analyzer 診断の入口（rule 一覧）
    └── references/          # 診断コード別（<rule_id>.md）
```

Annotation 付与ガイドは各 design / design-coding-rules の `references/annotation-*.md` に分散している
（`@usecase` → design-usecase、`@viewModel`/`@entity` → design-mvvm、`@stateful` → design-repository、`@state`/`@delegate`/共通 → design-coding-rules）。

### Workspace

ルート `pubspec.yaml` の `workspace:`・アプリ入口・子 package の `resolution: workspace` を読む。

* `flutter-layered-architecture-design-workspace`

### Coding rules

言語・ファイル・コメント・定番パターン。`@state` / `@delegate` 付与と annotation 共通ルールも含む。

* `flutter-layered-architecture-design-coding-rules`

### Dependencies

外部 pub の追加・版上げ・揃え。ルートに実効版、worktree は `any`。
選定一覧（どのライブラリを推奨するか）は README「推奨ライブラリ」と各 design SKILL の「推奨ライブラリ」。

* `flutter-layered-architecture-design-dependencies`

### Design

Linter が保証しない設計と実装パターン。型 annotation 付与も各 design SKILL が正本。

* `flutter-layered-architecture-design-usecase` — Usecase の切り出し・Request・`@usecase`
* `flutter-layered-architecture-design-repository` — Repository の窓口・状態・`@stateful`
* `flutter-layered-architecture-design-dependency-injection` — Provider / `{layer}_injection` / Container
* `flutter-layered-architecture-design-mvvm` — Screen MVVM + Golden・`@viewModel` / `@entity`
* `flutter-layered-architecture-design-screen-navigation` — 画面遷移（`launch`/`push`・Factory / Launcher / Input DI / Proxy）
* `flutter-layered-architecture-design-test` — Unit Test ハーネス（`testing_core` / `testing_injection` / `_test`）と命名三区分・leaf・ブラックボックス

### Architecture layer

package の所属レイヤーを `layered_architecture.yaml` から機械的に解決する。

* `flutter-layered-architecture-resolve-package-layer`

### Linter rules

`flutter_layered_architecture_lint` の Analyzer 診断把握・修正の正本は
`flutter-layered-architecture-linter-rule`。詳細は `references/<rule_id>.md`。

例: `usecase_single_method` → `references/usecase_single_method.md`

| カテゴリ | rules |
| --- | --- |
| architecture | `architecture_layer_dependency`, `architecture_implementation_dependency`, `architecture_unit_test_package_dependency` |
| file_layout | `one_public_type_per_file`, `public_type_file_name`, `unexported_public_must_be_internal` |
| switch | `switch_type_match` |
| record | `avoid_builtin_record` |
| async | `avoid_future_ignore` |
| provider | `provider_static_final`, `provider_ref_watch`, `provider_dependencies` |
| usecase | `usecase_single_method`, `usecase_method_signature`, `usecase_immutable` |
| delegate | `delegate_execute_method`, `delegate_immutable`, `delegate_internal`, `delegate_no_nested_delegate`, `delegate_no_usecase_instantiation` |
| stateful | `stateful_immutable`, `stateful_has_mutable_state_stream`, `stateful_closes_mutable_state_stream`, `stateful_mutable_state_stream_state`, `stateful_methods_use_delegate` |
| viewmodel | `viewmodel_internal`, `viewmodel_has_entity_getter`, `viewmodel_entity_annotated`, `viewmodel_entity_differs_from_state`, `viewmodel_on_method_names` |
| state_entity | `state_entity_freezed`, `state_entity_internal`, `state_entity_exclusive`, `state_entity_required_parameters`, `state_entity_no_named_factory` |

## ドキュメントの追従

アノテーション・linter・`layered_architecture.yaml`・公開 API などを **実装または仕様変更したとき** は、対応する `docs/`（および必要ならルート `README`）を **同じ変更の一部として** 更新する。

* 新規ルール / アノテーション → `docs/linter-rules/` または `docs/annotations/` にリファレンスを追加し、ルート `README` の表へリンクする
* 新規ルール向け SKILL 追記 → `flutter-layered-architecture-linter-rule` の一覧と `references/<rule_id>.md` を追加し、本ファイルのルール表も更新する
* 新規アノテーション向け SKILL 追記 → 用途に合う design / design-coding-rules の対応表と `references/annotation-*.md` を更新する
* `layered_architecture.yaml` のスキーマ・意味の変更 → `docs/layered_architecture_yaml.ja.md` / `.md` を更新する
* 振る舞い・診断メッセージ・設定キーの変更 → 既存ドキュメントの Details / Enable / 例も実装に合わせて直す
* 日本語（`.ja.md`）と英語（`.md`）の両方がある場合は両方を更新する（`README.ja.md` を正とし、`README.md` は英訳）

実装だけを先にマージし、ドキュメント更新を後回しにしない。

## バレルファイル

本リポジトリにおける **バレルファイル** は、各 package の `lib/` **直下**にある `.dart` ファイルのうち、`library;`（または名前付き `library ...;`）ディレクティブが記述されたものを指す。

* `lib/src/` 配下はバレルではない
* `library` ディレクティブが無い `lib/` 直下ファイルはバレルとして扱わない（無視してよい）
* package 役割（DI 用 `_injection`、実装用 `_impl`）は **pubspec の `name` サフィックス**で表す。バレルに library annotation で宣言しない

## アーキテクチャレイヤーの特定方法

package の所属レイヤーは、`layered_architecture.yaml` の定義と package 実パスから機械的に決める。手作業の命名推測（`usecase_*` など）では判定しない。

手順・判定結果の扱いの正本は  
`flutter-layered-architecture-resolve-package-layer` SKILL とする。

* YAML スキーマ: `docs/layered_architecture_yaml.ja.md`
* 依存方向（`level`）・診断: `flutter-layered-architecture-linter-rule`（`references/architecture_layer_dependency.md`）

## Cloud Agent 環境

Cloud Agent は Ubuntu で `.cursor/Dockerfile` をビルドし、install で `scripts/mise/cloud-agent-install.sh` を実行する。boot ごとの `start` は `scripts/mise/cloud-agent-start.sh` で、user-scope の APM パッケージを `main` 最新へ更新する。

ツールの正本はルート `.mise.toml`。

* `flutter` `3.50.0` / `yq` `4.54.3` は CI と同じ版を維持する
* `apm` は `0.40.1`
* Markdown 検査用に Node.js `26.15.1` と `markdownlint-cli2` `0.25.0`
* SKILL 検証用に Python `3.14.11` と PyYAML `6.0.5`

`mise` で扱えない OS パッケージだけを Dockerfile の `apt` で入れる。

```bash
mise trust
mise install
flutter pub get
mise run fla:format:check
mise run fla:analyze
mise run fla:test
mise run fla:lint:markdown
bash scripts/mise/cloud-agent-install.sh
```

## APM の導入と二重の役割

ルート `apm.yml`（`flutter-layered-architecture` `0.1.0`）と `.apm/skills/` の 11 SKILL は、利用側へ配布する APM パッケージの正本であり、同時にこのリポジトリで開発する対象でもある。

`apm install <package>` をリポジトリルートで実行すると、解決結果がルート `apm.yml` へ書き込まれる。外部パッケージをルート `apm.yml` へ直接足してはいけない。利用側へ意図しない依存が伝播する。

環境用の導入は user-scope の `apm install -g --target cursor` で行う。書き込み先は `~/.apm/` であり、ルート `apm.yml` と `.apm/` は変更しない。

導入するパッケージはすべて `#main` である。

* `eaglesakura/flutter_layered_architecture#main`
* `eaglesakura/agent-skills/packages/agent-creator#main`
* `eaglesakura/agent-skills/packages/agentic-workspace#main`
* `eaglesakura/agent-skills/packages/coding-xm3#main`
* `eaglesakura/agent-skills/packages/cursor-extensions#main`
* `eaglesakura/agent-skills/packages/github#main`
* `eaglesakura/agent-skills/packages/ohitorisama#main`
* `eaglesakura/agent-skills/packages/flutter#main`

APM 0.40.1 の user-scope では、SKILL は `~/.agents/skills/` へ、command は `~/.cursor/commands/` へ展開される。`~/.cursor/skills/` には展開されない。

`scripts/mise/mise-env.sh` は `FLA_MISE_OPT_DIR`（未設定時は `/opt/mise`）が
ディレクトリとして存在するときだけ、Cloud Agent 向けの `MISE_*` 既定と
`/opt/mise/shims` の PATH 前置を行う。存在しない環境（darwin 等のローカル）では
`MISE_*` と `PATH` を変更せず、開発マシンの mise と既存 `PATH` を使う。
未設定なら `FLA_MISE_OPT_DIR` に既定値 `/opt/mise` を代入する。
既に設定されている `MISE_*` は上書きしない。
`MISE_TRUSTED_CONFIG_PATHS` の既定は、呼び出し側が `FLA_MISE_TRUSTED_ROOT` を
明示したときだけ付ける。`python-packages-install.sh` は従来どおり付けない。
Cloud Agent の install / start（`cloud-agent-install.sh` / `cloud-agent-start.sh`）の
呼び出し関係はこの判定の前後で変えない。

再実行:

```bash
bash scripts/mise/apm-install-env.sh
mise run fla:apm:install
```

`apm` 0.30 以降は、credential を含む `url.*.insteadOf` があると GitHub 依存の取得を拒否する。Cloud Agent はその rewrite を git 設定へ書く。`scripts/mise/apm-run.sh` が、`apm` プロセスにだけその rewrite を外した git 設定を渡す。手動でも `apm install` を直接叩かず、上記コマンドを使う。

自身の SKILL を編集するときは、正本の `.apm/skills/` を直す。環境へ入るコピーは GitHub の `main` から取得する。`.apm/.gitignore` の `*-workspace/` 無視と `flutter-layered-architecture-design-workspace/` の追跡はそのまま維持する。

導入後の `git status` で、ルート `apm.yml` と `.apm/` に差分が出てはいけない。`apm_modules/`、`apm.lock.yaml`、`.agents/`、`.cursor/` 配下の生成物はコミットしない。
