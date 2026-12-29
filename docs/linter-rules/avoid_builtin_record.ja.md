# avoid_builtin_record

組み込みの Dart Record 型を、宣言・シグネチャ・保持に使わない。名前付きクラス、Freezed モデル、または private class を使う。

## Details

DO NOT `lib/` および `test/` 配下で、具体 Record 型（`(A, B)`、`({int hoge})`、空の `()`、1 要素の `(int,)`、および `Future<(A, B)>` などの入れ子）を戻り値・引数・フィールド・ローカル変数などの保持位置に置かない。

禁止位置の静的型に具体の `RecordType` が含まれるとき、WARNING として報告する:

* 関数 / メソッド / getter の戻り型（推論された戻りを含む）
* 仮引数（位置・名前付き・optional・フィールド仮引数・setter の値）
* トップレベル変数、インスタンス / static フィールド、ローカル変数（推論 `var x = (1, 2)` を含む）
* `on` 句の型が具体 Record の catch 例外変数（例: `on (int, int) catch (e)`）
* `List<(A, B)>`、`Map<String, (A, B)>`、nullable `(A, B)?`、具体 Record に解決する型引数境界などの入れ子

報告しないもの:

* 抽象型 `Record`（`List<Record>` や `Record r = (1, 2)` を含む）
* `typedef` 宣言のみ（例: `typedef Pair = (int, int);`）。禁止位置での利用は診断する
* 型注釈無しのパターン分解（例: `final (a, b) = …`）
* `as` / `is` による型判定
* `on` 句無しの `catch (e)`、および変数を束縛しない `on` 句のみの catch
* Record 型ではない通常の名前付き引数（例: `void example({required int hoge}) {}`）
* 既存値への `$1` / 名前付き Record getter アクセス
* `part of` ファイル、`lib/`・`test/` 以外のパス、basename が `probe_*.dart` / `*_lint_probe.dart` / `*.gen.dart` のファイル

代替:

* ファイル外へ出すモデル → Freezed（または 1 ファイル 1 public 型の名前付きクラス）
* 同一ファイル内のヘルパー → `private class`（`_` 接頭。`one_public_type_per_file` の件数に含まれない）
* 単一フィールドの値 → `extension type`（coding-rules の `data_object` を参照）
* 空 Record の代替 → フィールド無しの private class

ignore は行・箇所ごとに許容する。

BAD:

```dart
(int, int) pair() => (1, 2);

void take(({int hoge}) arg) {}

void takeNamed({required ({int hoge}) arg}) {}

void local() {
  var x = (1, 2);
}
```

GOOD:

```dart
final class Pair {
  const Pair(this.a, this.b);
  final int a;
  final int b;
}

Pair pair() => const Pair(1, 2);

void example({required int hoge}) {}

void take(Pair arg) {}

typedef PairAlias = (int, int); // 宣言のみは許可

bool isPair(Object e) => e is (int, int);

Object castPair(Object e) => e as (int, int);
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
// ignore: flutter_layered_architecture_lint/avoid_builtin_record
```
