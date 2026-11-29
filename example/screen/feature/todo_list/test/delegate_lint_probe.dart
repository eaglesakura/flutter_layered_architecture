import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
import 'package:meta/meta.dart';

/// Probe: 内部で Usecase を生成する.
@internal
@delegate
final class ProbeDelegateCreatesUsecase {
  const ProbeDelegateCreatesUsecase();

  void execute() {
    // expect_lint: delegate_no_usecase_instantiation
    const ProbeUsecaseForDelegate();
  }
}

/// Probe: @internal 欠落.
@delegate
// expect_lint: delegate_internal
final class ProbeDelegateMissingInternal {
  const ProbeDelegateMissingInternal();

  void execute() {}
}

/// Probe: non-final フィールドと非 const コンストラクタ.
@internal
@delegate
// expect_lint: delegate_immutable
final class ProbeDelegateMutable {
  int value;

  ProbeDelegateMutable(this.value);

  void execute() {}
}

/// Probe: execute 以外のメソッド / 複数メソッド.
@internal
@delegate
// expect_lint: delegate_execute_method
final class ProbeDelegateWrongMethod {
  const ProbeDelegateWrongMethod();

  void run() {}
}

/// Nested Delegate 検査用の内側 Delegate.
@internal
@delegate
final class ProbeInnerDelegate {
  const ProbeInnerDelegate();

  void execute() {}
}

/// Probe: 内部で別 Delegate を生成する.
@internal
@delegate
final class ProbeNestedDelegateNew {
  const ProbeNestedDelegateNew();

  void execute() {
    // expect_lint: delegate_no_nested_delegate
    const ProbeInnerDelegate();
  }
}

/// Probe: コンストラクタで別 Delegate を受け取る.
@internal
@delegate
final class ProbeNestedDelegateParam {
  final ProbeInnerDelegate inner;

  // expect_lint: delegate_no_nested_delegate
  const ProbeNestedDelegateParam(this.inner);

  void execute() {}
}

/// Usecase 生成検査用.
@usecase
final class ProbeUsecaseForDelegate {
  const ProbeUsecaseForDelegate();

  int execute(int request) => request;
}

/// 継承検査用の `@delegate` IF（実装側には付けない）.
///
/// NOTE: 本番の delegate ルール適用は `lib/` 配下のみ。本 probe は仕様ドキュメント用.
@internal
@delegate
abstract interface class ProbeInheritedDelegateBase {
  const ProbeInheritedDelegateBase();

  void execute();
}

/// Probe: base のみ `@delegate`、Impl 無アノテでも `delegate_execute_method` が効く.
@internal
// expect_lint: delegate_execute_method
final class ProbeInheritedDelegateWrongMethod
    implements ProbeInheritedDelegateBase {
  const ProbeInheritedDelegateWrongMethod();

  @override
  void execute() {}

  void run() {}
}

/// Probe: base のみ `@delegate`、Impl 無アノテでも `delegate_internal` が効く.
// expect_lint: delegate_internal
final class ProbeInheritedDelegateMissingInternal
    implements ProbeInheritedDelegateBase {
  const ProbeInheritedDelegateMissingInternal();

  @override
  void execute() {}
}

/// Probe: base のみ `@delegate`、Impl 無アノテでも `delegate_immutable` が効く.
@internal
// expect_lint: delegate_immutable
final class ProbeInheritedDelegateMutable
    implements ProbeInheritedDelegateBase {
  int value;

  ProbeInheritedDelegateMutable(this.value);

  @override
  void execute() {}
}

/// 継承した `@delegate` 実装（ネスト禁止の対象型）.
@internal
final class ProbeInheritedDelegateImpl implements ProbeInheritedDelegateBase {
  const ProbeInheritedDelegateImpl();

  @override
  void execute() {}
}

/// Probe: 継承した `@delegate` 実装をコンストラクタで受け取ると `delegate_no_nested_delegate`.
@internal
@delegate
final class ProbeNestedInheritedDelegateParam {
  final ProbeInheritedDelegateImpl inner;

  // expect_lint: delegate_no_nested_delegate
  const ProbeNestedInheritedDelegateParam(this.inner);

  void execute() {}
}

/// 継承検査用の `@usecase` IF（実装側には付けない）.
@usecase
abstract interface class ProbeInheritedUsecaseForDelegate {
  const ProbeInheritedUsecaseForDelegate();

  int execute(int request);
}

/// 継承した `@usecase` 実装（生成禁止の対象型）.
final class ProbeInheritedUsecaseImpl
    implements ProbeInheritedUsecaseForDelegate {
  const ProbeInheritedUsecaseImpl();

  @override
  int execute(int request) => request;
}

/// Probe: 継承した `@usecase` 実装の生成でも `delegate_no_usecase_instantiation`.
@internal
@delegate
final class ProbeDelegateCreatesInheritedUsecase {
  const ProbeDelegateCreatesInheritedUsecase();

  void execute() {
    // expect_lint: delegate_no_usecase_instantiation
    const ProbeInheritedUsecaseImpl();
  }
}
