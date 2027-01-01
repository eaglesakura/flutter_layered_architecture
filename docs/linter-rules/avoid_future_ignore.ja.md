# avoid_future_ignore

`lib/` 配下で `Future.ignore()` を使わない。エラーを握りつぶすため、try-catch による明示的なエラー処理へ切り替える。

## Details

`lib/` 配下で、解決済み element が `dart:async` の `FutureExtensions.ignore` である `.ignore()` を呼び出さない。

禁止位置に `Future.ignore()` があるとき、WARNING として報告する:

* `Future<T>.value(1).ignore()` のような直接呼び出し
* 変数・メソッド呼び出しのチェーンを経由した呼び出し（例: `getFuture().ignore()`）

報告しないもの:

* `Future` でない型の同名メソッド（例: 独自クラスの `void ignore()`）
* `Future` に対する自作拡張の `ignore()`（`dart:async` の `FutureExtensions.ignore` 以外）
* `await`・`.then`・`.catchError`・`.onError` による Future の扱い
* `unawaited(future)`（完了検知不要な起動の既存パターン。エラーを握りつぶさない）
* `part of` ファイル、`lib/` 以外のパス（`test/` を含む）、basename が `probe_*.dart` / `*_lint_probe.dart` / `*.gen.dart` のファイル

代替:

* エラーを扱う必要がある場合 → try-catch で明示的に処理する（型指定 catch・理由コメントは coding-rules の `try-catch` を参照）
* 完了検知が不要な起動 → `unawaited(future)` を使う

ignore は行・箇所ごとに許容する。

BAD:

```dart
Future<int>.value(1).ignore();

void load() {
  final future = fetchTodo();
  future.ignore(); // エラーが握りつぶされる
}
```

GOOD:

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
// ignore: flutter_layered_architecture_lint/avoid_future_ignore
```
