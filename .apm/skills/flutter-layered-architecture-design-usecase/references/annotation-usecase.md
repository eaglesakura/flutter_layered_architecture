# `@usecase`

1 操作を表す Usecase の interface に付与する（実装への再付与は任意）。

`extends` / `implements` / `with` で辿れるスーパータイプに `@usecase` があれば、実装型にも同じ lint 制約が適用される（`@viewModel`→`@stateful` の同クラス OR とは別の、型階層継承）。

## いつ付けるか

* Usecase の公開 interface を新規作成・改修するとき
* 「1 ユースケース = 1 操作」として lint で構造を固定したいとき

## 付与先

* **型**（`abstract interface class` / `class` など）
* バレル `library` には付けない
* 実装型への再付与は不要（IF 側にあれば制約は継承される）

* 適用ファイルはパッケージの `lib/` 配下のみ（`test/` の Mock 等は対象外）

## 必須併記

* なし（`@internal` は役割次第。未 export の公開型なら file_layout 側の `@internal` が別途必要になりうる）

## 付与後に効く Lint

| Lint code | 要点 |
| --- | --- |
| `usecase_single_method` | public インスタンスメソッドは高々 1（`@visibleForTesting` は除外）。スーパータイプ経由も対象 |
| `usecase_method_signature` | 除外後の唯一のメソッドは引数あり・非 void。スーパータイプ経由も対象 |
| `usecase_immutable` | フィールドは `final`/`const`、`const` コンストラクタあり。スーパータイプ経由も対象 |

詳細は次の SKILL を正とする。

* `flutter-layered-architecture-linter-rule`（`references/usecase_single_method.md`）
* `flutter-layered-architecture-linter-rule`（`references/usecase_method_signature.md`）
* `flutter-layered-architecture-linter-rule`（`references/usecase_immutable.md`）

## 推奨形

* メソッド名は原則 `execute`
* 入出力は Request / Result（または単一戻り値）に寄せる
* interface と実装は別 package に分けることが多い
* テスト専用公開は `@visibleForTesting` を付けて件数・署名検査から除外する

## 良い例

```dart
import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
import 'package:meta/meta.dart';

@usecase
abstract interface class AddTodoUsecase {
  const AddTodoUsecase();

  Future<Todo> execute(AddTodoRequest request);

  @visibleForTesting
  Future<void> debugReset() async {}
}
```

## 悪い例

```dart
@usecase
abstract interface class TodoUsecase {
  Future<Todo> add(AddTodoRequest request);
  Future<void> delete(String id); // → usecase_single_method
}
```

## DO NOT

* 複数操作を 1 つの `@usecase` に詰めない（分割する）
* `@delegate` 内で `@usecase` 型を `new` しない（コンストラクタ注入）。関連: `delegate_no_usecase_instantiation`
