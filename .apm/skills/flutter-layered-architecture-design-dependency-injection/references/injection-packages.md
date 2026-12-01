# `{レイヤー名}_injection` と app 集約

## なぜ分けるか

* `_impl` package への pub 依存は、同一レイヤーの `_injection` package に限定される（`architecture_implementation_dependency`）
* レイヤーごとの結線一覧を `{レイヤー名}_injection` に置くと、app は「呼ぶ順番」だけに集中できる
* Flutter では `main`（やテスト入口）が `ProviderContainer` を保持するため、**最終呼び出しは app** になる

## package 命名

| 単位 | pubspec `name` | 例 |
| --- | --- | --- |
| 既定（レイヤー 1 package） | `{layer}_injection` | `data_injection` / `usecase_injection` / `screen_injection` |
| 構成で分ける場合 | `{layer}_{構成名}_injection` | `infra_mobile_injection` / `infra_testing_injection` |
| 実装 | `_impl` で終わる | `usecase_todo_impl` |

バレルは `library;` + export のみ。library annotation で役割を宣言しない。
所属は `resolve-package-layer` で確認する。

## Release / Debug バレル

Release と Debug で結線が異なる場合は **package を分けず**、export バレルを分ける。

* 例: `screen_injection_release.dart` / `screen_injection_debug.dart`
* **理由:** リリースビルド時に debug 向け等の不要な import をコンパイラの import ツリーに含めないため。同一 library に同居させると、release 側だけ呼んでも debug 依存が取り込まれ、不要な class 群がリリースビルドに含まれうる
* 単一クラスの `bindRelease` / `bindDebug` メソッド分割はしない（import ツリーが分離されない）
* **例外:** Unit Test 向け（`infra_testing_injection` 等）はローカル PC のみで使う前提のため、機能ごとのバレル分割は不要。単一入口にまとめてよい

## Injection 入口 API

推奨は **static inject**（インスタンス化しない）。

```dart
class InfraMobileInjection {
  const InfraMobileInjection._();

  static Future<void> inject(DependencyBuilder builder) async {
    // …
  }
}
```

* 同期で足りるなら `static void inject(DependencyBuilder builder)` でもよい
* 単純な `builder.inject(IF.provider, Impl.provider)` で足りる結線はそのままでよい
* inject 時にロジック（非同期初期化・`addOverrides`・組み立て等）が必要な場合、**private / `@internal` な Provider** を同クラス（または同 library）に置いてよい
* app / 他 package からその private Provider を直接 watch しない（公開 IF の `provider` 経由）

## レイヤー injection package

配置の目安（example）:

```text
…/data/injection/          # data_injection（pubspec name が _injection で終わる）
…/usecase/injection/       # usecase_injection
```

バレル:

```dart
library;

export 'src/data_injection.dart';
```

入口例（static inject）:

```dart
class DataInjection {
  const DataInjection._();

  static void inject(DependencyBuilder builder) {
    builder.inject(TodoRepository.provider, InMemoryTodoRepository.provider);
  }
}
```

```dart
class UsecaseInjection {
  const UsecaseInjection._();

  static void inject(DependencyBuilder builder) {
    builder.inject(ListTodosUsecase.provider, ListTodosUsecaseImpl.provider);
    builder.inject(AddTodoUsecase.provider, AddTodoUsecaseImpl.provider);
  }
}
```

example の既存コードが `*InjectionBindings` + インスタンス `bind` のまま残っていてもよいが、**新規・移行時は static `inject` を推奨**する。

## app からの最終呼び出し

```dart
void main() async {
  final builder = DependencyBuilder();
  await InfraMobileInjection.inject(builder);
  DataInjection.inject(builder);
  UsecaseInjection.inject(builder);
  ScreenInjectionRelease.inject(builder);
  // 必要なアプリだけ
  // ScreenInjectionDebug.inject(builder);
  runApp(
    UncontrolledProviderScope(
      container: builder.build(),
      child: const ExampleApp(),
    ),
  );
}
```

推奨順: Infra → Data → Usecase → Screen(release) → 必要なら Screen(debug)。
Grand Tube / やさしい漢字は app 内 `inject.dart` で同順にまとめている。

## DO / DO NOT

### DO

* レイヤー結線は `{layer}_injection`（構成差は `{layer}_{構成名}_injection`）、最終 `build` は app
* `_impl` への依存は `_injection` に閉じる
* inject 入口は static `inject` を推奨する
* Release / Debug はバレル分離し、app は必要な方だけ import する

### DO NOT

* IF 公開 package や app 本体を `_injection` 名にして実装依存を正当化する（役割が違う）
* 画面や Usecase 実装から他レイヤーの `_impl` を直接 dependencies に足す
* Release / Debug を同一 library に同居させて import ツリーを汚染する
* private / internal Provider を公開 IF の代わりに外部から watch する
