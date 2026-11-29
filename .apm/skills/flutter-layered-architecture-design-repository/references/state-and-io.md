# Repository の状態・監視・入出力

## 状態を持ってよい

* Usecase と違い、Repository 実装は内部状態を持ってよい
* 現在値の getter と、変化の `Stream` / `watch*` を公開してよい
* `MutableStateStream` を持つ型は `@stateful` を付け、stateful 系 lint に従う（example の `InMemoryTodoRepository`）

```dart
@stateful
final class InMemoryTodoRepository implements TodoRepository {
  final MutableStateStream<InMemoryTodoRepositoryState> state;
  // list / add / update / delete …
}
```

操作の本体は Delegate に切り出してよい（`delegate_*` lint / `@delegate`）。

## 初期化（`onInitialize`）

購読開始や warm-up など、構築直後に必要な非同期セットアップがある実装は `onInitialize()` を用意する。

* 戻り値は `Future<T>` または `Future<void>`。呼び出し側が完了を `await` できるようにする
* 本体は `@delegate` の `execute` へ委譲する（`stateful_methods_use_delegate`）
* Delegate はメソッドの代替・切り出しとして扱い、**`onInitialize()` なら `OnInitializeDelegate`** のようにメソッド名へ揃える
* **1つの `onInitialize()` から複数の Delegate を呼ばない**。複数工程が必要でも `OnInitializeDelegate` 1 つに統合する
* **本番 provider**: `ref.registerInitializeTasks(impl.onInitialize())` で Future を積む。アプリ起動側は `waitInitializeTasks()` で完了を待てる（`riverpod_container_async`）
* **テスト用 factory**: `onInitialize()` を呼ばない。テストが必要なタイミングで明示呼び出しする（初期化完了前を検証できる）

```dart
// 本番 provider（イメージ）
final result = AccountRepositoryImpl._(...);
ref.registerInitializeTasks(result.onInitialize());
return result;

// テスト用 factory（イメージ）— 初期化は呼ばない
@visibleForTesting
factory AccountRepositoryImpl.test({...}) {
  return AccountRepositoryImpl._(...);
}

// テスト側
final repo = AccountRepositoryImpl.test(...);
await repo.onInitialize();
```

## Read / Write / 監視

* Read+Write、Read-Only、Write-Only、監視のみ、いずれも「データの窓口」として定義してよい
* 呼び出し側は DB・リモート・インメモリの差を知らない

## 入出力の形

* ドメイン型の直渡しでよい（example: `Future<Todo> add(Todo todo)`）
* 契約を明示したい操作は `*Request` / `*Result`（freezed・sealed 可）
* Write のみで完了通知だけで足りるなら `Future<void>` + Request でも可
* 監視は `Stream<T>` や `Stream<*Result>`

```dart
@freezed
sealed class PreferenceEditRequest with _$PreferenceEditRequest {
  const factory PreferenceEditRequest.putBool({
    required PreferenceKey key,
    required bool value,
  }) = PreferenceEditRequestPutBool;
  // …
  const PreferenceEditRequest._();
}
```

## DO NOT

* 公開 IF に SDK 固有型を漏らす（実装詳細のリーク）
* 状態更新を Usecase 側のフィールドに持たせる（窓口は Repository）
