# 組み込み Record 禁止（`avoid_builtin_record`）

組み込みの Dart Record 型を、宣言・シグネチャ・保持に使わない。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/avoid_builtin_record` の修正・抑制判断
* Record の代替（Freezed / private class / extension type）を選ぶとき

## 関連アノテーション

* （アノテーション非依存。コーディング規約）

## 推奨設計

* ファイル外へ出すなら Freezed（または独立ファイルの名前付きクラス）
* 同一ファイル内なら `private class`（`one_public_type_per_file` の件数に含まれない）
* 単一値は `extension type`（`design-coding-rules` の `data_object`）
* 空 Record の代替はフィールド無しの private class

## ルールが検証すること

* `lib/` および `test/` 配下（`part of`、probe、`*.gen.dart` は対象外）
* 戻り値・引数・フィールド・ローカル変数など、禁止位置の静的型に具体 `RecordType` が含まれると WARNING
* 入れ子（`Future` / `List` / `Map` / nullable / 型引数境界など）も診断
* 型注釈が無くても、推論結果が具体 Record なら診断
* 抽象 `Record`、typedef 宣言のみ、型注釈無しのパターン分解、`as` / `is`、通常の名前付き引数（非 Record 型）は対象外
* 型注釈付きのパターン束縛は診断する
* typedef 経由で禁止位置に使うと WARNING

## 良い例

```dart
final class Pair {
  const Pair(this.a, this.b);
  final int a;
  final int b;
}

Pair pair() => const Pair(1, 2);

void example({required int hoge}) {}
```

## 悪い例

```dart
(int, int) pair() => (1, 2); // → avoid_builtin_record

void take(({int hoge}) arg) {} // → avoid_builtin_record

void local() {
  var x = (1, 2); // → avoid_builtin_record
}
```

## 抑制コメント

行・箇所ごとに抑制してよい。

```dart
// ignore: flutter_layered_architecture_lint/avoid_builtin_record
(int, int) legacyPair() => (1, 2);
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* コーディング規約: `flutter-layered-architecture-design-coding-rules` の `references/data_object.md`
* Usecase 戻り値: `flutter-layered-architecture-design-usecase` の `references/request-and-return.md`
* アノテーション package: `flutter_layered_architecture_annotations`
