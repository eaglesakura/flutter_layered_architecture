import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:flutter_layered_architecture_lint/src/architecture_lint.dart';
import 'package:flutter_layered_architecture_lint/src/avoid_builtin_record/avoid_builtin_record_checkers.dart';
import 'package:meta/meta.dart';

/// 組み込み Record 型の宣言・シグネチャ・保持を禁止する Lint.
///
/// 具体 Record（位置・名前付き・空・1 要素）を戻り値・引数・変数・フィールド等に
/// 使うと WARNING を出す. 抽象 `Record`、typedef 宣言、パターン分解、`is` / `as`、
/// 通常の名前付き引数は対象外.
/// `lib/` と `test/` 配下の `part of` でないファイルが対象.
///
/// Example:
/// ```dart
/// // (int, int) pair() => (1, 2); // → avoid_builtin_record
/// // void example({required int hoge}) {} // 診断しない
/// ```
@internal
final class AvoidBuiltinRecord extends AnalysisRule {
  /// [AvoidBuiltinRecord] の診断コード.
  static const LintCode code = LintCode(
    'avoid_builtin_record',
    'Do not use builtin Record types; use a named class, Freezed, or a '
        'private class instead.',
    severity: architectureViolationSeverity,
  );

  /// [AvoidBuiltinRecord] ルールを生成する.
  AvoidBuiltinRecord()
    : super(
        name: 'avoid_builtin_record',
        description:
            'Do not use builtin Record types in declarations, signatures, or '
            'held values; use a named class, Freezed, or a private class.',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addCompilationUnit(this, _Visitor(this, context));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidBuiltinRecord rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final path = context.currentUnit?.file.path ?? '';
    if (shouldSkipAvoidBuiltinRecordLint(path: path, unit: node)) {
      return;
    }
    for (final target in findAvoidBuiltinRecordViolations(node)) {
      rule.reportAtOffset(target.offset, target.length);
    }
  }
}
