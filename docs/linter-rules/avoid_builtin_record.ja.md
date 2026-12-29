# avoid_builtin_record

組み込みの Dart Record 型を、宣言・シグネチャ・保持に使わない。名前付きクラス、Freezed モデル、または private class を使う。

## Details

DO NOT `lib/` および `test/` 配下で、具体 Record 型（`(A, B)`、`({int hoge})`、空の `()`、1 要素の `(int,)`、および `Future<(A, B)>` などの入れ子）を、トップレベル関数・メソッド・コンストラクタのシグネチャ、フィールド、外側の関数本体のローカル変数などの保持位置に置かない。

禁止位置の静的型に具体の `RecordType` が含まれるとき、WARNING として報告する:

* トップレベル関数 / メソッド / getter の戻り型（推論された戻りを含む）
* トップレベル関数・メソッド・コンストラクタの仮引数（位置・名前付き・optional・フィールド仮引数・setter の値）
* トップレベル変数、インスタンス / static フィールド
* 外側の関数本体（トップレベル関数・メソッド・コンストラクタ本体）で宣言されるローカル変数（推論 `var x = (1, 2)` を含む）
* 外側スコープの `on` 句で具体 Record を束縛する catch 例外変数（例: `on (int, int) catch (e)`）
* `List<(A, B)>`、`Map<String, (A, B)>`、nullable `(A, B)?`、具体 Record に解決する型引数境界などの入れ子（禁止位置にあるとき）

報告しないもの:

* ローカル関数の戻り・引数、およびその本体内部のローカル変数・型引数境界・catch
* 無名関数（関数式・クロージャ）の戻り・引数（型注釈および推論を含む）、およびその本体内部
* コールバックへ Record を返すクロージャを渡し、型引数が Record に推論される場合（例: `callback(() => (1, 2))`）
* 外側で型注釈無しのパターン分解（例: `final (:a, :b) = callback(() => …)`）
* 外側の関数本体内で型注釈無しにクロージャを保持し、変数の推論型が FunctionType（戻り・引数に Record）になる場合（例: `void f() { final g = () => (1, 2); }`）。トップレベル変数・フィールドでの推論保持、および明示注釈の `(int, int) Function()` は禁止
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
* 関数内の一時的な組 → ローカル関数・クロージャでの Record（小スコープ例外）

ignore は行・箇所ごとに許容する。

BAD:

```dart
(int, int) pair() => (1, 2);

void take(({int hoge}) arg) {}

void takeNamed({required ({int hoge}) arg}) {}

void local() {
  var x = (1, 2); // 外側本体のローカルは禁止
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

T callback<T>(T Function() fn) => fn();

void smallScope() {
  ({int a, int b}) inner() => (a: 1, b: 2);
  final (:a, :b) = callback(() => inner());
}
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
