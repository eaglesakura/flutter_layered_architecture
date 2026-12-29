---
name: flutter-layered-architecture-design-coding-rules
description: >-
  Flutter Layered Architecture 向け Dart / Flutter コーディング規約 SKILL。
  `*.dart` の実装・修正・リファクタ、ドキュメントコメント、enum、try-catch、
  早期 return・関数化／メソッド化、`@internal` / `@visibleForTesting` 等の可視性、
  ファイルレイアウト、Delegate の切り出し判断、
  データオブジェクト（extension type / freezed / DTO）、
  `dart fix --apply` → analyze → format では必ずロードし、該当 `references/` だけ読む。
  「値オブジェクト作って」「コメント規約」「型付き catch」「ファイル分割」
  「早期 return」「private メソッドに切り出して」でも使う。
  `@delegate` / `@state` 付与の共通ルール、annotation import でもこの SKILL を使う。
  `@viewModel` / `@entity` は design-mvvm、`@stateful` は design-repository、
  `@usecase` は design-usecase、
  file_layout / delegate_* 診断の深い修正は flutter-layered-architecture-linter-rule、
  画面 MVVM・Usecase / Repository 設計は design-* を使う。
  アプリ起動・DTD は flutter-app-debug、Maestro UI、Markdown 整形のみでは使わない。
---
# Flutter Layered Architecture / コーディング規約

`*.dart` を書く・直すときの **言語・ファイル・コメント・定番パターン** の土台である。
`@state` / `@delegate` の付与共通と annotation import も本 SKILL が正本。
レイヤー設計・画面固有 annotation・診断コードの深い修正は別 SKILL へ。

Linter が保証する構造の深い修正は本 SKILL に再掲しない。該当箇所は案内表へ進む。

## スコープ外（別正本）

| 関心 | 正本 |
| --- | --- |
| `@viewModel` / `@entity` 付与 | `design-mvvm`（`annotation-view-model.md` / `annotation-entity.md`） |
| `@stateful` 付与 | `design-repository`（`annotation-stateful.md`） |
| `@usecase` 付与 | `design-usecase`（`annotation-usecase.md`） |
| `_injection` / `_impl` package 命名・結線 | `flutter-layered-architecture-design-dependency-injection` |
| Delegate の構造診断の深い修正 | `flutter-layered-architecture-linter-rule`（`references/delegate_*.md`） |
| 1 ファイル 1 public 型・ファイル名一致・未 export は `@internal` | `flutter-layered-architecture-linter-rule`（`one_public_type_per_file` / `public_type_file_name` / `unexported_public_must_be_internal`） |
| 組み込み Record 禁止 | `flutter-layered-architecture-linter-rule`（`avoid_builtin_record`）＋本 SKILL の `data_object` |
| State / Entity の Freezed 構築診断 | `flutter-layered-architecture-linter-rule`（`references/state_entity_*.md`） |
| Screen MVVM / Usecase / Repository 設計 | `design-mvvm` / `design-usecase` / `design-repository` |
| package 所属レイヤー | `resolve-package-layer` |
| workspace 構造 | `flutter-layered-architecture-design-workspace` |
| アプリ起動・DTD | `flutter-app-debug` |

## いつ使うか

* Dart の新規実装・修正・レビュー指摘の反映
* データオブジェクト / Delegate の切り出し判断 / enum / 例外 / 可視性 / ファイル配置 / コメント
* 早期 return・関数化／メソッド化（class private メソッド vs トップレベル）
* Analyzer 警告の直し方に迷ったとき

## 作業手順

1. 変更対象の種類を特定する（DTO、Delegate、enum、コメントのみ、など）
2. Annotation / lint 対象なら対応表へ進み、本 SKILL の重複説明は読まない
3. 下表から必要な `references/`（と snippets）だけロードする
4. 規約に沿って実装する
5. Analyzer / Formatter で検証する（迷ったら [fix-error](./references/fix-error.md)）

## Annotation / Lint で満たされるもの（案内）

| やりたいこと | 案内先 |
| --- | --- |
| annotation 共通（import / 継承 / WARNING） | [annotation-common.md](./references/annotation-common.md) |
| `@delegate` を付ける・構造を満たす | [annotation-delegate.md](./references/annotation-delegate.md) + linter-rule `delegate_*` |
| `@state`（状態モデル） | [annotation-state.md](./references/annotation-state.md) |
| `@entity`（画面表示モデル） | `design-mvvm`（`annotation-entity.md`） |
| `@viewModel` / `@stateful` / `@usecase` | 対応する `design-mvvm` / `design-repository` / `design-usecase` |
| 1 public 型 / ファイル名・未 export `@internal` | 対応する `flutter-layered-architecture-linter-rule` |
| 画面の `onXXXX`・使い捨て Delegate | `design-mvvm`（`action-and-delegate.md`） |

## 推奨ライブラリ

横断一覧はリポジトリ README「推奨ライブラリ」。本 SKILL が前提とするもの:

| 用途 | パッケージ |
| --- | --- |
| 一般 DTO / 値オブジェクト | `freezed`（Screen State/Entity は `design-mvvm`） |

* 版の置き場所は `flutter-layered-architecture-design-dependencies`

## 文脈に応じたドキュメントのロード

各行の「使うとき」は **その参照をロードするトリガー** である（SKILL 本体の description と同粒度）。
ユーザー表現・作業文脈が一致したら該当行だけ読む。全部を一度にロードしない。

| 参照 | 使うとき（ロード・トリガー） |
| --- | --- |
| [クラス作成テンプレート](./assets/architecture_data_object.code-snippets) | freezed / extension type / DTO の **ひな形・スニペット**が欲しいとき。「値オブジェクトの雛形」「data object のテンプレ」でも読む |
| [annotation-common](./references/annotation-common.md) | `@usecase` / `@delegate` / `@state` 等の **import パス・共通ルール・WARNING**。「annotation の付け方共通」「annotations パッケージの import」でも読む |
| [annotation-state](./references/annotation-state.md) | **`@state` を付ける・直す**とき。`MutableStateStream<T>` の `T`、状態モデル定義。「state アノテーション」でも読む（Screen Entity は `design-mvvm`） |
| [annotation-delegate](./references/annotation-delegate.md) | **`@delegate` を付ける・構造を満たす**とき。付与条件・連動 lint の入口。「delegate アノテーション」「execute 1 つ」でも読む（切り出し判断は delegate-pattern） |
| [data_object](./references/data_object.md) | **一般 DTO / 値オブジェクト / freezed / extension type** を書く・直すとき。組み込み Record の代替（Freezed / private class / extension type）も含む。「値オブジェクト作って」「DTO 規約」「Union Type」「Record 禁止」「avoid_builtin_record」でも読む（Screen State/Entity は `design-mvvm`） |
| [delegate-pattern](./references/delegate-pattern.md) | Delegate を **切るか迷う・配置・命名・寿命・単体テスト**のとき。「メソッドが肥大化」「処理を切り出したい」でも読む（`@delegate` 付与自体は annotation-delegate） |
| [code_comment](./references/code_comment.md) | **ドキュメントコメント / Example / 日本語コメント**を書く・直すとき。「コメント規約」「dartdoc」「Example を付けて」でも読む |
| [code_internal](./references/code_internal.md) | **`@visibleForTesting` / `@protected` / private との使い分け**に迷うとき。「テスト用に公開」「可視性」「@internal 以外の meta」でも読む（未 export `@internal` 必須は linter-rule） |
| [dart_file_layout](./references/dart_file_layout.md) | **library / バレル名・`lib/src` 配置**の慣習。「ファイル分割」「どこに置く」「library 名」でも読む（1 public 型・ファイル名一致は linter-rule） |
| [enum](./references/enum.md) | **enum / sealed / switch 網羅 / dot-shorthands**。「`.foo` で書いて」「default 禁止」「switch_type_match」でも読む |
| [function-method](./references/function-method.md) | **早期 return・ガード句・関数化／メソッド化**。「ネストを減らして」「private メソッドに切り出して」「トップレベル関数に逃がさない」「スコープを小さく」でも読む |
| [try-catch](./references/try-catch.md) | **try-catch / Error と Exception の区別・握りつぶし**。「型付き catch」「Error を catch してよいか」「catch に理由コメント」でも読む |
| [exception-definition](./references/exception-definition.md) | **独自 Exception / Error を定義**するとき。「message / cause / stackTrace」「toString に PII を出さない」でも読む（catch 側は try-catch） |
| [fix-error](./references/fix-error.md) | **Analyzer 警告・解析エラーの直し方**に迷うとき。`dart fix --apply` → analyze → format。「警告を消して」「静的解析エラー」でも読む |

## 他 SKILL との境界

* 画面 MVVM / `@viewModel` / `@entity`: `flutter-layered-architecture-design-mvvm`
* 画面遷移: `flutter-layered-architecture-design-screen-navigation`
* Usecase / `@usecase`: `design-usecase`
* Repository / `@stateful`: `design-repository`
* アプリ起動・DTD: `flutter-app-debug`

## ナレッジベース

### DO: まず Annotation / lint の対象かを切り分ける

* 構造保証は診断側。本 SKILL は言語慣習と切り出し判断に留める

### DO: プロジェクト規定のコマンド prefix を付ける

* `mise` / `fvm` 等がある場合はそのルールに従う

### DO NOT: Annotation で検査される構造を本 SKILL に再掲して判断と混ぜる

* `@delegate` のメソッド数・不変性・State/Entity の Freezed 必須併記は各正本へ
