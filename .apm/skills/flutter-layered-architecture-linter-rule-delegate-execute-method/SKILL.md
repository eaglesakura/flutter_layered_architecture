---
name: flutter-layered-architecture-linter-rule-delegate-execute-method
description: >-
  Flutter Layered Architecture の linter rule `delegate_execute_method`。
  `@delegate` 型の public インスタンスメソッドはちょうど1つで名前は `execute`。
  private（`_`）メソッドと `@visibleForTesting` 付きメソッドは許可（件数に含めない）。
  @delegate の実装・修正、処理切り出し、診断 `delegate_execute_method` の修正、規約に沿った設計では必ず使う。
  プラグイン `flutter_layered_architecture_lint`（analysis_server_plugin）と対になる。
---
# @delegate の public 入口は execute のみ（`delegate_execute_method`）

`@delegate` 型の **public** インスタンスメソッドはちょうど1つで、名前は `execute`。

意図は「外から見える入口を `execute` に一本化する」ことであり、次は許可する。

* **private メソッド**（名前が `_` で始まる）— 実装ヘルパーとしてクラス内に置いてよい
* **`@visibleForTesting` / `@VisibleForTesting()` 付きメソッド** — テスト専用公開として件数に含めない

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。
コマンド実行時は、プロジェクト規定のツールチェイン（あれば）に従う。

## いつ使うか

* `delegate_execute_method` 診断の修正・抑制判断
* @delegate の実装・修正、処理切り出し
* 関連ルール（`delegate_immutable`, `delegate_internal`, `stateful_methods_use_delegate`）と合わせて規約を満たす設計をするとき

## 関連アノテーション

* `@delegate`
* `@internal`

## 推奨設計

* Delegate は単一処理ユニット。**外向きの入口は常に `execute`**
* 内部ヘルパーは private メソッドでよい（ライブラリ private のトップレベル関数に逃がす必要はない）
* テストから触りたい補助面だけ `@visibleForTesting` を付ける

## ルールが検証すること

* 適用ファイル: パッケージの `lib/` 配下のみ（`test/` の Mock 等は対象外）
* 対象判定: 型自身の `@delegate` に加え、`extends` / `implements` / `with` で辿れるスーパータイプに付与されていれば適用する（型階層継承。`@viewModel`→`@stateful` の同クラス OR とは別）
* **public** かつ `@visibleForTesting` でないインスタンスメソッドが、ちょうど1つで名前が `execute` でないと WARNING

## 良い例

```dart
@internal
@delegate
final class OnAddTodoDelegate {
  const OnAddTodoDelegate({required this.state});
  final MutableStateStream<TodoListScreenState> state;

  Future<void> execute() async {
    await _validate();
    // ...
  }

  /// 実装ヘルパー（private なので許可）。
  Future<void> _validate() async {}

  @visibleForTesting
  void debugReset() {}
}
```

## 悪い例

```dart
@internal
@delegate
final class Bad {
  const Bad();

  /// public な入口が execute 以外 → delegate_execute_method
  Future<void> run() async {}
}
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/delegate_execute_method
```

## 関連

* プラグイン有効化: ワークスペースルート `analysis_options.yaml` の top-level `plugins:`
* アノテーション package: `flutter_layered_architecture_annotations`
* 関連 linter rule: `delegate_immutable`, `delegate_internal`, `stateful_methods_use_delegate`
