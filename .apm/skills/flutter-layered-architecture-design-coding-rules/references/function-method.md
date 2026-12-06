# 関数化・メソッド化規約

## 概要

本ドキュメントは、Dart における **処理の切り出し（関数化・メソッド化）** と **制御フローの書き方** の規約である。

* **早期 return（ガード句）** で前提条件を先に潰し、ネストした分岐を抑える
* 処理単位の **スコープを小さく** 保つ
* **class に所属する処理** は、トップレベル関数ではなく **class の private メソッド** に置く

可視性 annotation の使い分けは [code_internal.md](./code_internal.md)、
肥大化したメソッドを Delegate へ切り出す判断は [delegate-pattern.md](./delegate-pattern.md) を正とする。

## 早期 return（ガード句）

前提が満たされない場合は、その場で `return`（または失敗結果の返却）し、**本処理をネストで包まない**。

### 早期 return の補足

* 利点: 本処理がフラットに読め、else ブロックや深いインデントが増えない
* 利点: 「何を除外したか」がメソッド先頭に並び、レビューしやすい
* 注意点: 早期 return の条件は短く具体的にする。複雑な判定は private メソッドに寄せてよい
* 適用範囲: インスタンスメソッド・トップレベル関数・ローカル関数のいずれも同様
* 例外: なし

### 早期 return の実装例

無効入力を先に潰し、Usecase 呼び出し以降をネストしない。

```dart
// screen_feature_todo_list, on_add_todo_delegate.dart
Future<void> execute() async {
  final title = _state.state.draftTitle;
  if (title.trim().isEmpty) {
    return;
  }

  await _addTodoUsecase.execute(AddTodoRequest(title: title));
  final todos = await _listTodosUsecase.execute(const ListTodosRequest());
  await _state.updateWithLock((current, emitter) {
    return emitter.emit(
      current.copyWith(todos: todos, draftTitle: ''),
    );
  });
}
```

検査対象外を連続ガードで除外し、報告処理だけを残す。

```dart
// flutter_layered_architecture_lint, usecase_method_signature.dart
void visitClassDeclaration(ClassDeclaration node) {
  final path = context.currentUnit?.file.path ?? '';
  if (!isUnderLibDirectory(path)) {
    return;
  }
  if (!appliesUsecaseRules(node)) {
    return;
  }

  final methods = productionPublicInstanceMethodsOf(
    node,
  ).toList(growable: false);
  if (methods.length != 1) {
    return;
  }

  final method = methods.single;
  final parameterList = method.parameters;
  final hasParameters =
      parameterList != null && parameterList.parameters.isNotEmpty;
  final hasReturnValue = !isVoidReturnType(method.returnType);
  if (hasParameters && hasReturnValue) {
    return;
  }

  rule.reportAtToken(method.name);
}
```

## スコープを小さく保つ

長く複雑な処理は、意味のある単位に **メソッドまたは関数へ切り出す**。
呼び出し側にはオーケストレーションと意図が残るようにする。

### スコープを小さく保つの補足

* 利点: 1 ブロックの責務が明確になり、テスト・レビューの単位が揃う
* 注意点: 切り出し先の置き場所は次節（class 所属か共有ユーティリティか）で決める
* 適用範囲: 分岐・変換・検証など、名前を付けられるまとまり
* 例外: 一度きりの極短処理を無理に切り出さない。Delegate へのクラス切り出しは [delegate-pattern.md](./delegate-pattern.md)

## class 所属処理は private メソッドへ

ある class の状態・依存・ライフサイクルに紐づく処理は、
**同じ class の private メソッド（`_foo`）** に置く。

class の実装詳細を、同ファイルの **トップレベル関数**（公開・`_` private 問わず）へ逃がさない。

### class 所属処理は private メソッドへの補足

* 利点: 状態・フィールドへのアクセスがメソッド内に閉じて読みやすい
* 利点: 呼び出し元が class の責務境界を越えにくい
* 注意点: 複数型から共有される純粋な変換・判定は、トップレベル関数や別 utility 型にしてよい（class 専用ロジックではない場合）
* 適用範囲: インスタンス状態や class 固有の手順に依存する処理
* 例外: ライブラリ全体で使う純粋関数・extension・共有ヘルパーはトップレベルを許容する

### class 所属処理は private メソッドへの実装例

Visitor 固有の補助手順を、トップレベルではなく class の private メソッドに閉じる。

```dart
// flutter_layered_architecture_lint, switch_type_match_checkers.dart
final class _Finder extends RecursiveAstVisitor<void> {
  _Finder(this.typeSystem, this.violations);

  final TypeSystem typeSystem;
  final List<SwitchTypeMatchViolation> violations;

  void _add(SwitchTypeMatchViolationKind kind, SyntacticEntity target) {
    violations.add((kind: kind, target: target));
  }

  /// [guarded] がガード無しの catch-all なら違反として記録する.
  void _checkGuardedPattern(GuardedPattern guarded, DartType subjectType) {
    if (guarded.whenClause != null) {
      return;
    }
    if (isCatchAllPattern(guarded.pattern, subjectType, typeSystem)) {
      _add(SwitchTypeMatchViolationKind.catchAllPattern, guarded.pattern);
    }
  }
}
```

## ナレッジベース

### DO: 前提条件は早期 return で先に潰す

* else で本処理を包まず、ガード後のコードをフラットに保つ

```dart
// DO
Future<void> execute() async {
  final title = _state.state.draftTitle;
  if (title.trim().isEmpty) {
    return;
  }
  // 本処理
}
```

```dart
// DO NOT: 本処理を else / 深いネストに押し込む
Future<void> execute() async {
  final title = _state.state.draftTitle;
  if (title.trim().isNotEmpty) {
    // 本処理がネストする
  }
}
```

### DO: 意味のある単位へ切り出してスコープを小さくする

* 名前で意図が伝わるまとまりをメソッド／関数にする
* 肥大化がクラス単位なら [delegate-pattern.md](./delegate-pattern.md)

### DO: class に所属する処理は class の private メソッドにする

* フィールドや class 固有手順に依存するなら `_method` に置く

```dart
// DO
final class _Finder extends RecursiveAstVisitor<void> {
  void _checkGuardedPattern(GuardedPattern guarded, DartType subjectType) {
    // ...
  }
}
```

### DO NOT: class 専用ロジックをトップレベル関数へ逃がす

* 理由: class の責務がファイル全体に散り、状態との結びつきが曖昧になる
* 理由: `_` 付きでもトップレベルは「ファイル private」であり、class の所属を表さない

```dart
// DO NOT: class 専用の手順をグローバル（ファイルトップレベル）に置く
void _checkGuardedPattern(
  List<SwitchTypeMatchViolation> violations,
  TypeSystem typeSystem,
  GuardedPattern guarded,
  DartType subjectType,
) {
  // ...
}

final class _Finder extends RecursiveAstVisitor<void> {
  // _checkGuardedPattern を外から呼ぶだけになる
}
```

```dart
// DO: 同じ class の private メソッドに閉じる
final class _Finder extends RecursiveAstVisitor<void> {
  void _checkGuardedPattern(GuardedPattern guarded, DartType subjectType) {
    // ...
  }
}
```

### DO NOT: 不要な分岐のネストで本処理を隠す

* 理由: 早期 return で除外できる条件を if-else の本流に混ぜると読みにくくなる
