import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';

/// Probe: missing parameters / void return.
@usecase
final class ProbeBadSignature {
  const ProbeBadSignature();

  // expect_lint: usecase_method_signature
  void execute() {}
}

/// Probe: non-final field and missing const constructor.
@usecase
// expect_lint: usecase_immutable
final class ProbeMutable {
  int value;

  ProbeMutable(this.value);

  int execute(int request) => request;
}

/// Probe: public は1つで private は許容.
@usecase
final class ProbePrivateHelperAllowed {
  const ProbePrivateHelperAllowed();

  int execute(int request) => _helper(request);

  int _helper(int value) => value;
}

/// Probe: public インスタンスメソッドが2つ以上.
@usecase
// expect_lint: usecase_single_method
final class ProbeTooManyMethods {
  const ProbeTooManyMethods();

  void a() {}

  void b() {}
}

/// 継承検査用の `@usecase` IF（実装側には付けない）.
///
/// NOTE: 本番の usecase ルール適用は `lib/` 配下のみ。本 probe は仕様ドキュメント用.
@usecase
abstract interface class ProbeInheritedUsecaseBase {
  const ProbeInheritedUsecaseBase();

  Future<int> execute(int request);
}

/// Probe: IF のみ `@usecase`、Impl 無アノテでも `usecase_single_method` が効く.
// expect_lint: usecase_single_method
final class ProbeInheritedUsecaseTooManyMethods
    implements ProbeInheritedUsecaseBase {
  const ProbeInheritedUsecaseTooManyMethods();

  @override
  Future<int> execute(int request) async => request;

  void extra() {}
}

/// Probe: IF のみ `@usecase`、Impl 無アノテでも `usecase_immutable` が効く.
// expect_lint: usecase_immutable
final class ProbeInheritedUsecaseMutable implements ProbeInheritedUsecaseBase {
  int value;

  ProbeInheritedUsecaseMutable(this.value);

  @override
  Future<int> execute(int request) async => request;
}

/// 継承検査用（シグネチャ違反用の空 `@usecase` 基底）.
@usecase
abstract class ProbeInheritedUsecaseSignatureBase {
  const ProbeInheritedUsecaseSignatureBase();
}

/// Probe: 基底のみ `@usecase`、派生無アノテでも `usecase_method_signature` が効く.
// expect_lint: usecase_method_signature
final class ProbeInheritedUsecaseBadSignature
    extends ProbeInheritedUsecaseSignatureBase {
  const ProbeInheritedUsecaseBadSignature();

  void execute() {}
}
