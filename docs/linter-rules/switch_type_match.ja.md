# switch_type_match

`enum` / `sealed class` の分岐は、網羅的な `switch` の型マッチだけで行う。catch-all 分岐と `==` / `!=` / `is` / `is!` / `if-case` は禁止する。

## Details

DO 静的型が `enum` または `sealed class` の値（SDK・外部の型、nullable、それらを bound とする型パラメータを含む）は、`switch` ですべてのケースを明示して分岐する。バリアントを追加したとき、変更が必要な箇所をコンパイラがすべて検出できる。

次を WARNING として報告する:

* `switch` 文の `default:`
* `switch` 文 / 式のトップレベル catch-all パターン: subject 型全体を受ける `_` / `final x` / `S x` / `S()`、およびその組み合わせ（`a || _` / `(_)` / `x?` / `_ as S`）
* いずれかのオペランドが `enum` / `sealed` 値の `==` / `!=`（`null` との比較は許可）
* `enum` / `sealed` 値への `is` / `is!`
* `enum` / `sealed` 値への `if (value case ...)`（collection `if` を含む）

報告しないもの:

* `when` ガード付きのパターン（`_ when cond => ...` を含む）
* パターン内にネストした `_`（例: `Box(value: _)`、record パターン）
* `enum` / `sealed` 以外の型（`int` / `String` / `Object` など）の `switch`
* `part of` ファイル、`lib/` 以外のファイル

ignore は行・箇所ごとに許容する。`switch()` や比較文の冒頭に `NOTE: {ignoreの理由}` として理由を残すことを推奨する（Lint は検査しない）。

BAD:

```dart
int f(Color color) => switch (color) {
  .red => 1,
  _ => 0,
};

bool isRed(Color color) => color == .red;

bool isLoading(UiState state) => state is Loading;
```

GOOD:

```dart
int f(Color color) => switch (color) {
  .red => 1,
  .green || .blue => 0,
};

bool isRed(Color color) => switch (color) {
  .red => true,
  .green || .blue => false,
};

bool isLoading(UiState state) => switch (state) {
  Loading() => true,
  Ready() || Failed() => false,
};
```

理由付きで ignore する場合:

```dart
// NOTE: red のみが関心事。他の色は別の箇所で処理される。
// ignore: flutter_layered_architecture_lint/switch_type_match
bool isRed(Color color) => color == .red;
```

## Enable

本ルールは `flutter_layered_architecture_lint` analyzer プラグインに含まれる。ワークスペースルートの `analysis_options.yaml` でプラグインを有効化する:

```yaml
plugins:
  flutter_layered_architecture_lint:
    path: packages/lint
```

Dart 3.14+（Flutter 3.50+）が必要である。`plugins:` を変更したら Dart Analysis Server を再起動する。

## Suppress

```dart
// ignore: flutter_layered_architecture_lint/switch_type_match
```
