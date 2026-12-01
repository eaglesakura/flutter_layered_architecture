# `@stateful`

`MutableStateStream` を保持する状態保持型に付与する。画面以外（例: in-memory Repository）でも使う。

## いつ付けるか

* `MutableStateStream` をフィールドに持ち、状態更新の中核になる型
* 画面 ViewModel ではないが、同様の状態規約を lint したいとき

画面向け ViewModel は本アノテーションではなく **`@viewModel`** を付ける（`@stateful` の制約は継承される）。

## 付与先

* **型**
* バレル `library` には付けない

## 必須併記

* なし（公開境界は file_layout / `@internal` 側）
* `MutableStateStream<T>` の **ルート** `T` には [`@state`](../../flutter-layered-architecture-design-coding-rules/references/annotation-state.md) を付けた Freezed モデルを使う

## 付与後に効く Lint

| Lint code | 要点 |
| --- | --- |
| `stateful_immutable` | フィールドは `final`/`const`、`const` コンストラクタあり |
| `stateful_has_mutable_state_stream` | `MutableStateStream` フィールドを持つ |
| `stateful_closes_mutable_state_stream` | いずれかの経路で `MutableStateStream.close()` を呼ぶ |
| `stateful_mutable_state_stream_state` | `MutableStateStream<T>` の `T` に `@state` 必須（構造は `state_entity_*` が検査） |
| `stateful_methods_use_delegate` | インスタンス／extension メソッドは `@delegate.execute` へ委譲（`close` / `_close` 除く） |

詳細は次の SKILL を正とする。

* `flutter-layered-architecture-linter-rule`（`references/stateful_immutable.md`）
* `flutter-layered-architecture-linter-rule`（`references/stateful_has_mutable_state_stream.md`）
* `flutter-layered-architecture-linter-rule`（`references/stateful_closes_mutable_state_stream.md`）
* `flutter-layered-architecture-linter-rule`（`references/stateful_mutable_state_stream_state.md`）
* `flutter-layered-architecture-linter-rule`（`references/stateful_methods_use_delegate.md`）

## 推奨形

* 状態モデル `T` は `@internal` + `@state` + `@freezed`
* 更新ロジックは `@delegate` に切り出す
* ライフサイクル終了時に `close` / `_close` で stream を閉じる
* 状態の初期化は named factory ではなく、呼び出し側で主 factory の全引数を明示する

## 良い例

```dart
import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';

@stateful
final class InMemoryTodoRepository implements TodoRepository {
  const InMemoryTodoRepository({required this.state});

  final MutableStateStream<InMemoryTodoRepositoryState> state;

  @override
  Future<Todo> add(Todo todo) {
    return AddTodoInMemoryDelegate(state: state).execute(todo);
  }

  Future<void> _close() => state.close();
}
```

（`InMemoryTodoRepositoryState` には `@state` を付与する。）

## 悪い例

```dart
@stateful
final class Bad {
  Bad(); // const でない・MutableStateStream なし
  var count = 0; // mutable フィールド

  void increment() {
    count++; // delegate 未使用
  }
}
```

## DO NOT

* 画面 ViewModel に `@stateful` だけ付けて `@viewModel` を省略しない（画面は `@viewModel`）
* Freezed のみで `@state` 無しの型を `MutableStateStream` に使わない
* 業務メソッドをクラス内に直書きしたままにしない