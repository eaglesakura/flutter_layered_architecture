# @delegate の入れ子禁止（`delegate_no_nested_delegate`）

`@delegate` が別の `@delegate` を受け取ったり生成したりしない。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/delegate_no_nested_delegate` の修正・抑制判断


## 関連アノテーション

* `@delegate`

## 推奨設計

* Delegate 同士の連鎖は依存グラフを複雑にする
* 共通処理は Usecase / ヘルパーへ寄せ、Delegate は画面操作単位に保つ

## 移行ガイド

### Delegate in Delegateの対応

* `@delegate` で Delegate in Delegate（別 `@delegate` の受け取り・生成）になった場合の**基本方針**は、共通コードを Usecase へ切り出すこと
* Delegate は画面操作（または親の 1 処理）単位に保ち、複数 Delegate から再利用したい処理は Usecase 側へ寄せる（ヘルパーへの切り出しは補助手段）

## ルールが検証すること

* 適用ファイル: 最寄りの `pubspec.yaml` 基準の相対パス `lib/` 配下のみ（`test/` の Mock 等は対象外）。

* 対象判定: 型自身の `@usecase` / `@delegate` に加え、`extends` / `implements` / `with` で辿れるスーパータイプに付与されていれば適用する（型階層継承。`@viewModel`→`@stateful` の同クラス OR とは別）。

* コンストラクタ引数の型が `@delegate` 付き、または内部で `@delegate` 型を new すると WARNING

## 良い例

```dart
@internal
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate({required this.addTodoUsecase});
  final AddTodoUsecase addTodoUsecase; // @usecase は受け取り可
  Future<void> execute() async { ... }
}
```

## 悪い例

```dart
@internal
@delegate
final class Outer {
  const Outer({required this.inner});
  final OtherDelegate inner; // @delegate → delegate_no_nested_delegate
  Future<void> execute() async {}
}
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/delegate_no_nested_delegate
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* アノテーション package: `flutter_layered_architecture_annotations`
* 関連 linter rule: `delegate_execute_method`, `delegate_no_usecase_instantiation`
