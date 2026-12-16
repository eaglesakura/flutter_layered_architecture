# provider_dependencies

create コールバック直下で `ref.watch` した参照は、同じ Provider の `dependencies` に列挙する。
通常は第1引数のソース字面（`toSource().trim()`）一致。ちょうど 1 段の `.select(...)` かつレシーバが識別子連鎖のときは **ベース Provider** の字面で照合する。
識別子連鎖の family 呼び出し（`family(id)` / `family.call(id)`）は **family 本体** の字面で照合する。

## Details

DO `ref.watch(P)` なら `dependencies` に `P` を含める。`ref.watch(P.select(...))`（1 段・識別子連鎖レシーバ）なら `P` を含める。`ref.watch(F(id))` / `ref.watch(F.call(id))`（`F` が識別子連鎖）なら `F` を含める。

DO NOT 検査対象の `ref.watch` について `dependencies` 省略・`[]`・ベース欠落・select 全体字面のみの列挙・family 呼び出し全体字面のみの列挙。2 段以上の `.select` 連鎖、および非識別子レシーバの `.select`（`family(id).select(...)` を含む）は **本ルール未検査**（deps 欠落でも本診断は出ない）。`ref.watch` が無い宣言（IF stub、`stateBy` のみ等）は検査しない。余分なエントリは許容。`.autoDispose` / `.family`（および複合）付き Provider も検査対象。Severity は WARNING。複数欠落は各検査対象 `ref.watch` 位置に 1 件。

BAD:

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(ref.watch(TodoRepository.provider)),
);
```

GOOD:

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(ref.watch(TodoRepository.provider)),
  dependencies: [TodoRepository.provider],
);
```

GOOD（1 段 select）:

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(
    ref.watch(TodoRepository.provider.select((r) => r)),
  ),
  dependencies: [TodoRepository.provider],
);
```

GOOD（family 呼び出し）:

```dart
static final provider = Provider.family<User, String>(
  (ref, id) => User(ref.watch(profileFamily(id))),
  dependencies: [profileFamily],
);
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
// ignore: flutter_layered_architecture_lint/provider_dependencies
```
