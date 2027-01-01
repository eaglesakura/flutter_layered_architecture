# `Future.ignore()` 禁止（`avoid_future_ignore`）

`lib/` 配下で `Future.ignore()` を使わない。エラーを握りつぶすため、try-catch による明示的なエラー処理へ切り替える。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/avoid_future_ignore` の修正・抑制判断
* `Future.ignore()` と `unawaited()` / try-catch の使い分けを決めるとき

## 関連アノテーション

* （アノテーション非依存。コーディング規約）

## 推奨設計

* エラーを扱う必要がある場合は try-catch で明示的に処理する（型指定 catch・理由コメントは `design-coding-rules` の `try-catch`）
* 完了検知が不要な起動は `unawaited(future)` を使う。エラーを握りつぶさない
* `test/` への警告は対象外。Unit Test への反映は開発者任意

## ルールが検証すること

* `lib/` 配下（`part of`、probe、`*.gen.dart` は対象外）。`test/` は対象外
* 型解決により `dart:async` の `FutureExtensions.ignore` 呼び出し（直接呼び出し・変数経由・チェーン含む）が WARNING
* 同名メソッドを持つ独自型、および `Future` に対する自作 `ignore()` 拡張は対象外
* `await`・`.then`・`.catchError`・`.onError`・`unawaited()` は対象外
* 未解決の場合は診断しない

## 良い例

```dart
void load() async {
  try {
    await fetchTodo();
  } on FormatException catch (e) {
    // 数値形式が不正な場合の処理
  }
}

void startBackground() {
  unawaited(fetchTodo()); // 完了検知不要な起動
}
```

## 悪い例

```dart
Future<int>.value(1).ignore();
```

## 抑制

```dart
// ignore: flutter_layered_architecture_lint/avoid_future_ignore
```
