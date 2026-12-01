# @delegate のイミュータブル構造（`delegate_immutable`）

`@delegate` は final フィールドと const コンストラクタを持つ。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/delegate_immutable` の修正・抑制判断


## 関連アノテーション

* `@delegate`
* `@internal`

## 推奨設計

* 依存と state 参照はすべて final。const で組み立て可能にする

## ルールが検証すること

* 適用ファイル: 最寄りの `pubspec.yaml` 基準の相対パス `lib/` 配下のみ（`test/` の Mock 等は対象外）。

* 対象判定: 型自身の `@usecase` / `@delegate` に加え、`extends` / `implements` / `with` で辿れるスーパータイプに付与されていれば適用する（型階層継承。`@viewModel`→`@stateful` の同クラス OR とは別）。

* フィールドがすべて final/const でない、または const コンストラクタが無いと WARNING

## 良い例

```dart
@internal
@delegate
final class OnInitializeDelegate {
  const OnInitializeDelegate({required this.state, required this.listTodosUsecase});
  final MutableStateStream<TodoListScreenState> state;
  final ListTodosUsecase listTodosUsecase;
  Future<void> execute() async { ... }
}
```

## 悪い例

```dart
@internal
@delegate
final class Bad {
  Bad(this.state);
  MutableStateStream<TodoListScreenState> state; // → delegate_immutable
  Future<void> execute() async {}
}
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/delegate_immutable
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* アノテーション package: `flutter_layered_architecture_annotations`
* 関連 linter rule: `delegate_execute_method`, `delegate_internal`
