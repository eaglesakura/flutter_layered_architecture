# `ref.watch` は `dependencies` に列挙（`provider_dependencies`）

create コールバック直下で `ref.watch` した参照は、同じ Provider の `dependencies` に列挙する。
通常は第1引数のソース字面一致。ちょうど 1 段の `.select(...)` かつレシーバが識別子連鎖のときは **ベース Provider** の字面で照合する。
識別子連鎖の family 呼び出し（`family(id)` / `family.call(id)`）は **family 本体** の字面で照合する。
2 段以上の `.select` 連鎖、および非識別子レシーバの `.select`（`family(id).select(...)` を含む）は本ルール未検査である。

診断は analyzer プラグイン `flutter_layered_architecture_lint` が WARNING として報告する。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/provider_dependencies` の修正・抑制判断

## 関連アノテーション

* なし

## 推奨設計

* `ref.watch(P)` なら `dependencies: [...]` に `P` を字面どおり書く
* `ref.watch(P.select(...))`（1 段・識別子連鎖レシーバ）なら `dependencies` にベース `P` を書く（`.select(...)` 全体字面は不可）
* `ref.watch(F(id))` / `ref.watch(F.call(id))`（`F` が識別子連鎖）なら `dependencies` に family 本体 `F` を書く（`F(id)` 全体字面は不可）
* IF stub や `stateBy` のみ（`ref.watch` 無し）では `dependencies` を強制しない
* 余分な dependencies エントリは許容

## ルールが検証すること

* 直下 `ref.watch(P)` があるのに `dependencies` に `P` 字面が無い → WARNING（各 watch 1 件）
* 直下 `ref.watch(P.select(...))`（1 段・識別子連鎖レシーバ）があるのにベース `P` が無い → WARNING
* 直下 `ref.watch(F(id))` / `ref.watch(F.call(id))`（`F` が識別子連鎖）があるのに family 本体 `F` が無い → WARNING
* `.autoDispose` / `.family`（および複合）付き Provider も対象
* `ref.watch` が 0 件 → 検査しない
* 2 段以上の `.select` 連鎖、非識別子レシーバの `.select`（`family(id).select(...)` を含む） → 本ルール未検査（deps 欠落でも本診断は出ない）

## 良い例

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(ref.watch(TodoRepository.provider)),
  dependencies: [TodoRepository.provider],
);
```

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(
    ref.watch(TodoRepository.provider.select((r) => r)),
  ),
  dependencies: [TodoRepository.provider],
);
```

```dart
static final provider = Provider.family<User, String>(
  (ref, id) => User(ref.watch(profileFamily(id))),
  dependencies: [profileFamily],
);
```

## 悪い例

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(ref.watch(TodoRepository.provider)),
); // → provider_dependencies
```

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(
    ref.watch(TodoRepository.provider.select((r) => r)),
  ),
  dependencies: [TodoRepository.provider.select((r) => r)], // 全体字面のみ → provider_dependencies
);
```

```dart
static final provider = Provider.family<User, String>(
  (ref, id) => User(ref.watch(profileFamily(id))),
  dependencies: [profileFamily(id)], // 呼び出し全体字面のみ → provider_dependencies
);
```

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/provider_dependencies
```

## 関連

* 関連 linter rule: `provider_static_final`, `provider_ref_watch`
* DI 設計: `flutter-layered-architecture-design-dependency-injection`
