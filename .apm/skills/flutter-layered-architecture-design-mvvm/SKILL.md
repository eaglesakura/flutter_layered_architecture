---
name: flutter-layered-architecture-design-mvvm
description: >-
  Flutter Layered Architecture の Screen 層（Screen層）MVVM 設計と Golden Test（見た目回帰）の正本。
  画面実装・Widget実装・Widget 実装・Screen 層の骨格、ViewModel追加、
  ViewModel / State / Entity / Event、Screen / ScreenImpl、
  `onXXXX` / `onInitialize`、watch/read / updateWithLock / 使い捨て Delegate、
  Alchemist・ScreenImpl Golden・State→Entity・testing_golden・goldens/CI で必ず使う。
  「画面を作る」「画面実装」「Widget実装」「Screen層」「ScreenImpl」
  「Golden」「alchemist」「見た目回帰」でもこの SKILL を優先する。
  `@viewModel` / `@entity` 付与、画面の `@state`・`@delegate` annotation でも使う。
  MVVM 画面では Golden は必須。
  Analyzer の viewmodel_* / stateful_* / state_entity_* / delegate_* 診断修正だけは
  flutter-layered-architecture-linter-rule、
  `@state` / `@delegate` の共通付与は design-coding-rules、
  Usecase / Repository だけの設計は design-usecase / design-repository、
  画面遷移（Factory/Launcher）だけは flutter-layered-architecture-design-screen-navigation、
  testing_core / injectForTesting だけの Unit ハーネスは flutter-layered-architecture-design-test、
  package 地図だけは flutter-layered-architecture-design-workspace を使う。
---
# Flutter Layered Architecture / Screen 層 MVVM + Golden

Screen 層は **Model–View–ViewModel** で組む。可変状態は ViewModel の State、表示は Entity、操作は `onXXXX()`、見た目は Widget。
Golden Test は **表示状態ごとの見た目回帰**と、MVVM では **State→Entity 変換と UI マッピングの整合**を同時に担保する（MVVM 画面では必須）。

構造の機械的保証は本 SKILL の annotation references と `flutter-layered-architecture-linter-rule` が担う。
本 SKILL は lint が見ない設計判断と、Golden の設計・ハーネス参考実装も含む。

正本の例: `@flutter_layered_architecture/example/screen/feature/todo_list/`。

## スコープ外（別正本）

| 関心 | 正本 |
| --- | --- |
| `@state` / `@delegate` の共通付与 | `design-coding-rules`（`annotation-state.md` / `annotation-delegate.md` / `annotation-common.md`） |
| `viewmodel_*` / `stateful_*` / `state_entity_*` / `delegate_*` の深い修正 | `flutter-layered-architecture-linter-rule` |
| Usecase / Repository | `design-usecase` / `design-repository` |
| 画面遷移・Factory / Launcher | `flutter-layered-architecture-design-screen-navigation` |
| `testing_core` / Mock / injectForTesting | `flutter-layered-architecture-design-test` |
| Provider / injection 結線形 | `flutter-layered-architecture-design-dependency-injection` |
| package 所属 | `flutter-layered-architecture-resolve-package-layer` |
| Dart コーディング規約 | `flutter-layered-architecture-design-coding-rules` |
| workspace | `flutter-layered-architecture-design-workspace`

## いつ使うか

* Screen の ViewModel / State / Entity / Event / Widget を新規・改修するとき
* 画面実装・Widget 実装・Screen 層の骨格を決めるとき
* `onXXXX` の切り方、`onInitialize` の起動位置、watch/read の方針
* ViewModel Unit Test の組み立て
* Screen（特に MVVM）の見た目回帰・Golden 追加・更新・失敗調査
* `testing_golden`（または同等）ハーネスの新設・改修

## 作業手順

1. 1 画面の ViewModel 境界を決める（タブ親子などスコープが互いに素なら複数可）
2. State（可変）・Entity（表示）・Event（ワンショット）の役割を分ける
3. 推奨 Annotation を付け、lint を満たす骨格を置く（下表の annotation references / linter-rule）
4. Screen / ScreenImpl・`onXXXX`・必要なら画面固有 Usecase を整える（下表の MVVM references）
5. 遷移が必要なら `design-screen-navigation` へ
6. **MVVM では Golden を必須** — ハーネス・状態網羅・ScreenImpl 撮影（下表の Golden references / `assets/`）

必要な reference だけ読む。無関係な章はロードしない。annotation は **対象ごと 1 本**。

## 推奨 Annotation

付与位置・併記・連動 lint の正本は下表の annotation references。

| 対象 | Annotation | 詳細 |
| --- | --- | --- |
| ViewModel | `@viewModel` + `@internal` | [annotation-view-model.md](./references/annotation-view-model.md)（`@stateful` は二重に書かない） |
| ScreenState（`MutableStateStream<T>` の `T`） | `@state` + `@internal` + `@freezed` | `design-coding-rules` [annotation-state.md](../flutter-layered-architecture-design-coding-rules/references/annotation-state.md) |
| ScreenEntity（`entity` の `T`） | `@entity` + `@internal` + `@freezed` | [annotation-entity.md](./references/annotation-entity.md) |
| ScreenEvent | （FLA 型 annotation なし） | `@state` / `@entity` は付けない |
| `onXXXX` 本体・State→Entity 変換 | `@delegate` + `@internal` | `design-coding-rules` [annotation-delegate.md](../flutter-layered-architecture-design-coding-rules/references/annotation-delegate.md) |
| 画面固有 Usecase | `@usecase` | `design-usecase`（`annotation-usecase.md`） |
| Widget / Screen / ScreenImpl | （なし） | FLA 型 annotation は付けない |

## 役割分担（lint が見ない判断）

| 要素 | 役割 |
| --- | --- |
| ScreenState | 画面の可変真実。Repository / Usecase インスタンスは載せない |
| ScreenEntity | View 向け表示モデル。State と型を分ける |
| ScreenEvent | 一過性の副作用（snackbar 等） |
| ViewModel | DI・ライフサイクル・`state` / `entity` /（任意）`event` の入口 |
| Widget | 見た目とユーザー入力。ビジネスロジックは書かない |

## 原則（要約）

* **1 画面 = 1 ViewModel**（スコープが独立なら柔軟に）
* Riverpod は **DI とライフサイクル**に限る。`Provider.autoDispose` を手書き（**`@riverpod` は使わない**）
* ルートは `{画面名}Screen`、見た目は `{画面名}ScreenImpl` で **完全分離**。子は Entity を必要分だけ watch、操作は `ref.read`
* 操作は **`onXXXX()`**。本体は使い捨て Delegate。非同期初期化は **`onInitialize()`**（`Future` で完了検知）。ルート Screen の mount から呼ぶ
* **テストでは `onInitialize()` を自動実行しない**。テスト側が明示呼び出しする
* `updateWithLock` 内は短い状態遷移のみ。画面遷移は `design-screen-navigation`
* Widget は Stateless 系。`StatefulWidget` は作らない
* **Golden**: ScreenImpl を撮る。State→Delegate→Entity→Provider override。ViewModel を Mock しない。CI/platform golden を両方コミット

## 推奨ライブラリ

横断一覧はリポジトリ README「推奨ライブラリ」。本 SKILL が前提とするもの:

| 用途 | パッケージ |
| --- | --- |
| DI・ライフサイクル / UI | `flutter_riverpod` / `hooks_riverpod` / `flutter_hooks` |
| State ストリーム | `state_stream` / `state_stream_riverpod` |
| 深い比較 watch | `flutter_riverpod_watch_plus`（`watchBy`） |
| 不変データ | `freezed`（State / Entity / Event） |
| Golden | `alchemist` |
| VM テスト補助 | `riverpod_container_async_test` |

* `@riverpod` / `riverpod_annotation` は使わない
* 版の置き場所は `flutter-layered-architecture-design-dependencies`

## Golden 全体像（MVVM）

```text
ScreenState → StateToEntityDelegate.execute() → ScreenEntity
  → entity Provider override → ScreenImpl
```

## アセットディレクトリ

* `./assets/`
* `apm_modules/**/flutter_layered_architecture/.apm/skills/flutter-layered-architecture-design-mvvm/assets/`

* [testing_golden](./assets/testing_golden/lib/) — 共通ハーネスの最小形
* [screen_golden_example](./assets/screen_golden_example/) — helpers + `goldenTest` 骨格

## 追加ドキュメント

### Annotation

| 参照 | 使うとき |
| --- | --- |
| [annotation-view-model.md](./references/annotation-view-model.md) | `@viewModel` 付与・連動 lint |
| [annotation-entity.md](./references/annotation-entity.md) | `@entity` 付与 |
| `design-coding-rules` の `annotation-state.md` / `annotation-delegate.md` / `annotation-common.md` | `@state` / `@delegate` / 共通 import |

### MVVM（画面骨格）

| 参照 | 使うとき |
| --- | --- |
| [view-and-widget.md](./references/view-and-widget.md) | Screen / ScreenImpl、watch/read、初期化 |
| [action-and-delegate.md](./references/action-and-delegate.md) | `onXXXX`、使い捨て Delegate、短いロック |
| [state-entity-event.md](./references/state-entity-event.md) | State / Entity / Event の設計判断 |
| [testing.md](./references/testing.md) | ViewModel / Delegate テスト |

### Golden（見た目回帰）

| 参照 | 使うとき |
| --- | --- |
| [golden-mvvm-pattern.md](./references/golden-mvvm-pattern.md) | State→Delegate→Entity、Screen/Impl、Mock 禁止 |
| [golden-file-layout.md](./references/golden-file-layout.md) | `test/golden/`・helpers・goldens 配置 |
| [golden-harness.md](./references/golden-harness.md) | `testing_golden` API・初期化 |
| [golden-screen-helpers.md](./references/golden-screen-helpers.md) | `buildGoldenScreen` / State ファクトリ |
| [golden-ci-platform.md](./references/golden-ci-platform.md) | CI vs platform、diff、アニメ停止 |
| [golden-state-coverage.md](./references/golden-state-coverage.md) | 状態網羅 |
| [golden-layout-exceptions.md](./references/golden-layout-exceptions.md) | Overflow 等の例外クリア |

## 最小の形（example）

```dart
@internal
@viewModel
final class TodoListScreenViewModel {
  static final provider = Provider.autoDispose<TodoListScreenViewModel>(...);
  final MutableStateStream<TodoListScreenState> state; // T に @state
  StateStream<TodoListScreenEntity> get entity =>       // T に @entity
      state.map(stateToEntityDelegate.execute);        // Delegate は @delegate
}
```

```dart
final class TodoListScreen extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(TodoListScreenViewModel.provider);
    useEffect(() {
      unawaited(viewModel.onInitialize());
      return null;
    }, [viewModel]);
    return const TodoListScreenImpl();
  }
}
```

## ナレッジベース

### DO: まず役割（State / Entity / Event / Widget）を決めてから型を切る

* annotation 付与の前に、何が可変真実で何が表示かを固定する

### DO: Screen（DI）と ScreenImpl（見た目）を完全分離する

* Golden は Impl を撮る。詳細は [view-and-widget.md](./references/view-and-widget.md) / [golden-mvvm-pattern.md](./references/golden-mvvm-pattern.md)

### DO: MVVM 画面は State + StateToEntityDelegate 経由で Golden する

* 本番と同じ変換を通し、見た目とマッピングの両方を回帰検知する

### DO NOT: Linter / annotation references が見る構造を本文に再掲する

* `@internal`・`entity` getter・`on` 接頭辞・Delegate 委譲は各 `annotation-*.md` / linter-rule へ

### DO NOT: 初期化や購読開始をコンストラクタ / Provider から行う

* 画面の mount に紐づける。Repository の `registerInitializeTasks` とは別（`design-repository`）

### DO NOT: ViewModel を Mock して Golden する / Screen（DI 系）を撮る

* 分離と Entity override で足りる。撮るのは ScreenImpl
