# enum / sealed の switch 型マッチ（`switch_type_match`）

`enum` / `sealed class` の分岐は、網羅的な `switch` の型マッチだけで行う。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/switch_type_match` の修正・抑制判断
* `enum` / `sealed class` の分岐の書き方を決めるとき

## 関連アノテーション

* （アノテーション非依存。コーディング規約）

## 推奨設計

* 全ケースを列挙し、バリアント追加時にコンパイラが漏れを検出できるようにする
* 「特定の 1 ケースか」の判定も `==` / `is` ではなく `switch` で全ケースを列挙して書く
* `Iterable` のフィルタは `whereType<T>()` を使う（`is` による分岐を避ける）

## ルールが検証すること

* `enum` / `sealed class`（SDK・外部型、nullable、型パラメータ bound を含む）が対象
* `switch` 文の `default:` と、トップレベルの catch-all パターン（`_` / `final x` / `S x` / `S()` など）は WARNING
* `==` / `!=`（`null` 比較は除く）、`is` / `is!`、`if-case` は WARNING
* `when` ガード付きパターン、ネストした `_`、`enum` / `sealed` 以外の `switch` は対象外
* `lib/` 配下のみ。`part of` ファイルは対象外

## 良い例

```dart
bool isRed(Color color) => switch (color) {
  .red => true,
  .green || .blue => false,
};
```

## 悪い例

```dart
int f(Color color) => switch (color) {
  .red => 1,
  _ => 0, // → switch_type_match
};

bool isRed(Color color) => color == .red; // → switch_type_match
```

## 抑制コメント

行・箇所ごとに抑制してよい。理由は `switch()` や比較文の冒頭に `NOTE: {ignoreの理由}` として残すことを推奨する（Lint は検査しない）。

```dart
// NOTE: red のみが関心事。他の色は別の箇所で処理される。
// ignore: flutter_layered_architecture_lint/switch_type_match
bool isRed(Color color) => color == .red;
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* コーディング規約: `flutter-layered-architecture-design-coding-rules` の `references/enum.md`
* アノテーション package: `flutter_layered_architecture_annotations`
