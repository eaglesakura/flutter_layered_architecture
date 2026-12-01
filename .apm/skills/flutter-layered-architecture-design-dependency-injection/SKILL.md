---
name: flutter-layered-architecture-design-dependency-injection
description: >-
  Flutter Layered Architecture の Dependency Injection（Riverpod Provider 結線）正本 SKILL。
  インターフェース／実装の `static final provider`、実体型 Provider、
  `_impl` / `_injection` サフィックス package、
  `{レイヤー名}_injection` での bind、app からの最終 inject 呼び出し、
  ProviderContainer / DependencyBuilder / ProviderContainerBuilder 構築を扱う。
  「DI を足す」「Provider を結線」「inject / override」「UnimplementedError の stub」
  「実装を差し替えたい」「layer injection」「DependencyBuilder」でも必ず使う。
  Unit Test ハーネス（testing_core / testing_injection / _test）は
  flutter-layered-architecture-design-test、
  Usecase / Repository / Screen の切り出し自体は各 design-*、
  package 命名の詳細は本 SKILL の references、型 annotation は対応する design-* / design-coding-rules、
  実装 package 依存制限は flutter-layered-architecture-linter-rule（references/architecture_implementation_dependency.md）、
  package 所属は flutter-layered-architecture-resolve-package-layer を使う。
---
# Flutter Layered Architecture / Dependency Injection

Riverpod の **Provider を IF と実装で分け、injection package で結線する**のが本アーキテクチャの DI である。
Usecase / Repository / Navigation など「何を切るか」は各 design SKILL が正本。
本 SKILL は **どう Provider を置き、どう bind し、どこから Container を組むか** に限定する。

正本の例: `@flutter_layered_architecture/example/`（`data_injection` / `usecase_injection` / `foundation_dependency_injection` / `example_app`）。
アプリ規模の呼び出し順の参考: Grand Tube / やさしい漢字の `app/feature/*/lib/src/injection/inject.dart`（Infra → Data → Usecase → Screen）。

## スコープ外（別正本）

| 関心 | 正本 |
| --- | --- |
| Usecase の切り出し・命名・Request | `flutter-layered-architecture-design-usecase` |
| Repository の窓口・状態 | `flutter-layered-architecture-design-repository` |
| Screen MVVM | `flutter-layered-architecture-design-mvvm` |
| 画面遷移 Factory / Launcher | `flutter-layered-architecture-design-screen-navigation` |
| 型への `@usecase` 等の付与 | 対応する `design-usecase` / `design-mvvm` / `design-repository` / `design-coding-rules` |
| 実装 package への依存制限 | `flutter-layered-architecture-linter-rule`（`references/architecture_implementation_dependency.md`） |
| レイヤー依存方向 | `flutter-layered-architecture-linter-rule`（`references/architecture_layer_dependency.md`） |
| package 所属 | `flutter-layered-architecture-resolve-package-layer` |
| Unit Test ハーネス（testing_core / injectForTesting） | `flutter-layered-architecture-design-test` |
| Dart コーディング規約 | `flutter-layered-architecture-design-coding-rules` |

## いつ使うか

* IF / 実装に `static final provider` を足す・直す
* `{レイヤー}_injection` で `inject(IF.provider, Impl.provider)` する
* app からレイヤー injection を呼び、`ProviderContainer` を組む
* テストで Fake / Mock を差し替える
* Usecase・Repository・Navigation 設計のあとに結線だけが残っているとき

## 作業手順

1. IF に stub `provider`（未結線は `UnimplementedError`）を置く
2. 実装に **実体型** `Provider<XxxImpl>` を置き、`ref.watch` と `dependencies` で依存を明示する
3. 実装 package の pubspec `name` を `_impl` で終わるようにする（バレルは `library;` + export）
4. 同レイヤーの `{レイヤー名}_injection`（`_injection` サフィックス）で IF → 実装を bind する
5. **app** がレイヤー injection を呼び、Container を `build` して `UncontrolledProviderScope` 等へ渡す
6. 細部は必要時だけ `references/` を読む

## 全体像

```text
IF package          … Xxx.provider → UnimplementedError（呼び出し側は常に IF.provider）
_impl package       … XxxImpl.provider → 実体（Provider<XxxImpl>）。name が _impl で終わる
{layer}_injection   … builder.inject(Xxx.provider, XxxImpl.provider)。name が _injection で終わる
app                 … 各 layer injection を呼び、builder.build() → ProviderScope
```

Flutter では入口（`main` / テストハーネス）が Container を持つ必要があるため、
**最終的な inject 呼び出しと `build` は app（またはテスト用集約）が行う**。
レイヤーごとの結線一覧は `{レイヤー名}_injection` に寄せ、app は順序付きでそれを呼ぶだけにする。

推奨の呼び出し順（下位 → 上位）:

1. Infra（初期化を含むものがあれば先）
2. Data
3. Usecase
4. Screen(release) → 必要なら Screen(debug)

## Provider の形（要約）

**IF（stub）**

```dart
static final provider = Provider<AddTodoUsecase>(
  (ref) => throw UnimplementedError('AddTodoUsecase is not bound'),
);
```

**実装（実体型を推奨）**

```dart
static final provider = Provider<AddTodoUsecaseImpl>(
  (ref) => AddTodoUsecaseImpl(ref.watch(TodoRepository.provider)),
  dependencies: [TodoRepository.provider],
);
```

* 呼び出し側は常に **IF の `provider`** を `watch` / `read` する
* 実装側の型パラメータは **実装クラス**（`Provider<XxxImpl>`）を推奨する。`inject` は `T2 extends T` で結線できる
* 必要なら `ref.keepAlive()` / `onDispose` / `onDisposeAsync`
* 呼び出し側で `new XxxImpl(...)` しない

詳細: [provider-patterns.md](./references/provider-patterns.md)

## `{レイヤー名}_injection` と app

* package 命名:
  * 既定: `{layer}_injection`（例: `data_injection` / `usecase_injection` / `screen_injection`）
  * 構成差があるとき: `{layer}_{構成名}_injection`（例: `infra_mobile_injection` / `infra_testing_injection`）
  * 所属は `resolve-package-layer`
* injection package の pubspec `name` は `_injection` で終わる。バレルは `library;` + export
* 入口 API は **`static Future<void> inject(DependencyBuilder)`**（同期なら `static void inject`）を推奨。インスタンスの `bind` は推奨しない
* 単純な結線:

```dart
builder.inject(TodoRepository.provider, InMemoryTodoRepository.provider);
builder.inject(AddTodoUsecase.provider, AddTodoUsecaseImpl.provider);
```

* inject 時にロジック（非同期初期化・`addOverrides`・組み立て等）が必要な場合、**private / `@internal` な Provider** を同クラスに置いてよい。外部からは公開 IF の `provider` だけを watch する
* Release / Debug で結線が異なる場合は package を分けず **export バレルを分ける**（例: `screen_injection_release.dart` / `screen_injection_debug.dart`）
  * **理由:** リリースビルド時に debug 等の不要 import をコンパイラの import ツリーに含めず、不要な class 群の混入を防ぐ
  * 単一クラスの `bindRelease` / `bindDebug` メソッド分割はしない
* app はレイヤー injection を順に呼び、`builder.build()` する

詳細: [injection-packages.md](./references/injection-packages.md)

## 推奨ライブラリ

横断一覧はリポジトリ README「推奨ライブラリ」。本 SKILL が前提とするもの:

| 用途 | パッケージ |
| --- | --- |
| Provider / DI | `flutter_riverpod` |
| Container 構築 | `riverpod_container_builder`（`ProviderContainerBuilder`） |
| 初期化 Future 待機 | `riverpod_container_async`（`registerInitializeTasks` / `waitInitializeTasks`） |

* `@riverpod` / `riverpod_annotation` は使わない
* 版の置き場所は `flutter-layered-architecture-design-dependencies`

## Container 構築

* 推奨: `riverpod_container_builder` の `ProviderContainerBuilder`（`inject` / `injectValue`）
* プロジェクト固有ラッパ（example / アプリの `DependencyBuilder`）があってもよい。必須ではない
* 任意の手段で `ProviderContainer` を組み立ててよいが、**IF stub を実装 Provider で override する**契約は同じ

詳細: [container-build.md](./references/container-build.md)

## テスト差し替え

* 本番と同じ IF `provider` に対し、Fake / Mock の Provider または `injectValue` で差し替える
* 本番 package は `_testing` に依存しない。テスト集約は app 外（例: `testing_injection`）に置いてよい

詳細: [testing.md](./references/testing.md)

## 他 design SKILL との役割分担

| 作業 | 先に読む | DI 部分 |
| --- | --- | --- |
| Usecase 追加 | `design-usecase` | 本 SKILL（Provider・usecase_injection・app） |
| Repository 追加 | `design-repository` | 本 SKILL（Provider・data_injection・app） |
| 画面遷移 IF / Factory | `design-screen-navigation` | 本 SKILL（Factory 等の Provider 結線） |
| Annotation の付け方だけ | 対応する `design-*` / `design-coding-rules` | 本 SKILLは「いつ・どこで結線するか」 |

Usecase / Repository スキル側の package・Provider 案内は、本 SKILL への誘導に留めている。

## ナレッジベース

### DO: IF と実装の両方に `provider` を置く

* IF は未結線失敗、実装は実体。結線は injection が担う

### DO: 実装 Provider は実体型にする

* `Provider<XxxImpl>` を推奨。呼び出しは IF `provider` 経由のまま

### DO: レイヤー結線は `{layer}_injection`、最終呼び出しは app

* Flutter の入口制約を守りつつ、実装依存を injection に閉じる
* 構成差は `{layer}_{構成名}_injection`。Release / Debug 差はバレル分離

### DO: inject 入口は static `inject` を使う

* `static Future<void> inject(DependencyBuilder)`（または sync）。必要なら private Provider を同クラスに置いてよい

### DO NOT: app や IF package から `_impl` package を直接 dependencies に足す

* `architecture_implementation_dependency` の対象。同レイヤー `_injection` 経由にする

### DO NOT: 呼び出し側で実装を `new` する

* 差し替えと循環回避のため、常に Provider 経由

### DO NOT: Release / Debug 結線を同一 library に同居させる

* import ツリー汚染で不要 class がリリースビルドに混入しうる。バレルを分ける
