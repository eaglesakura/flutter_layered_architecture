# Annotation 共通ルール

`flutter_layered_architecture_annotations` の付与で共通する約束。
個別 annotation の付与先・連動 lint は各 design SKILL / 本 SKILL の `annotation-*.md` を正とする。

## import

top-level 定数（`@usecase` 等）を使う:

```dart
import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
```

* `@internal` が必要な場合は `package:meta/meta.dart` も import する

## 診断

* 重要度はすべて **WARNING**
* 抑制は `// ignore: flutter_layered_architecture_lint/<rule_code>`
* 詳細・修正手順は `flutter-layered-architecture-linter-rule` の該当 `references/<rule_id>.md`

## バレル

* バレルは `lib/` 直下かつ `library;`（または名前付き `library`）があるファイル
* `lib/src/` はバレルではない

## `@viewModel` と `@stateful`

* 画面向け ViewModel は **`@viewModel`**（`@stateful` を二重に書かない）
* `@viewModel` は `@stateful` の制約を引き継ぐ（**同クラス上のルールセット OR**。型階層ではない）
* Repository 実装など、画面以外で `MutableStateStream` を持つ型は `@stateful`
* 正本: `design-mvvm`（`annotation-view-model.md`）/ `design-repository`（`annotation-stateful.md`）

## `@usecase` / `@delegate` の型階層継承

* IF / 基底に付ければ、`extends` / `implements` / `with` した実装型にも同じ lint 制約が適用される（`lib/` 配下のみ）
* 実装への再付与は任意（必須ではない）
* `@viewModel`→`@stateful` の「同クラス OR」とは別の仕組み
* 正本: `design-usecase`（`annotation-usecase.md`）/ 本 SKILL（`annotation-delegate.md`）

## package 役割（annotation ではない）

| 役割 | pubspec `name` | 案内 |
| --- | --- | --- |
| DI 結線 | `*_injection` で終わる | `design-dependency-injection` |
| 具象実装 | `*_impl` で終わる | `design-dependency-injection` / `architecture_implementation_dependency` |

## Annotation を増やすとき（メンテ）

1. `packages/annotations` に定数と型を追加する
2. 用途に合う design / design-coding-rules の対応表へ 1 行追加する
3. 該当 SKILL の `references/annotation-<name>.md` を追加する
4. 連動診断があれば「連動 Lint」に rule_id を列挙し、詳細は `flutter-layered-architecture-linter-rule` の `references/` を指す

## 関連

* アノテーション package: `flutter_layered_architecture_annotations`
* Lint プラグイン: `flutter_layered_architecture_lint`
* Linter rule SKILL: `flutter-layered-architecture-linter-rule`
