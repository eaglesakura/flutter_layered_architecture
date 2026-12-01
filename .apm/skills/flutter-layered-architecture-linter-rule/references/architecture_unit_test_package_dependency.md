# Unit Test package 依存（`architecture_unit_test_package_dependency`）

`in-layer` の package について、pubspec の直接依存先が Unit Test 用（`endsWith('_test')` かつ単一 path_prefix 所属）なら警告する。

## いつ使うか

* 診断 `flutter_layered_architecture_lint/architecture_unit_test_package_dependency` の修正・抑制判断


## ルールが検証すること

### 検査対象

* 依存元: 単一 `path_prefix` 所属の package のみ（アーキテクチャ外・ambiguous はスキップ）
* 依存: `dependencies` + `dev_dependencies` の直接依存名のみ
* 依存先 Unit Test 用: `name.endsWith('_test')` かつ単一 path_prefix 所属

### 対象外

* `endsWith('_testing')` / `testing_` 接頭辞のみ
* アーキテクチャ外の `*_test` 名
* `dependency_overrides`・間接依存

### 重要度

* すべて WARNING

## 抑制コメント

```dart
// ignore: flutter_layered_architecture_lint/architecture_unit_test_package_dependency
```

## 関連

* 運用規約: `flutter-layered-architecture-design-test`
* package 所属: `flutter-layered-architecture-resolve-package-layer`
* 依存方向: `flutter-layered-architecture-linter-rule-architecture-layer-dependency`
* docs: `@flutter_layered_architecture/docs/linter-rules/architecture_unit_test_package_dependency.ja.md`
