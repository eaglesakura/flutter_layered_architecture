import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:flutter_layered_architecture_lint/src/architecture_lint.dart';
import 'package:flutter_layered_architecture_lint/src/ast_compat.dart';
import 'package:flutter_layered_architecture_lint/src/delegate/delegate_checkers.dart';
import 'package:flutter_layered_architecture_lint/src/file_layout/file_layout_checkers.dart';
import 'package:flutter_layered_architecture_lint/src/usecase/usecase_checkers.dart';
import 'package:meta/meta.dart';

/// `@delegate` 型の public 入口が `execute` だけであることを検証する Lint.
///
/// **public** インスタンスメソッドはちょうど1つで、名前が `execute` であること.
/// private（`_` 始まり）メソッドと `@visibleForTesting` 付きメソッドは件数に含めない.
/// 戻り値型・引数の有無は任意とする.
/// `lib/` 配下のファイルのみ対象とする.
///
/// Example:
/// ```dart
/// // @internal
/// // @delegate
/// // final class Bad {
/// //   const Bad();
/// //   void run() {}
/// // }
/// // → delegate_execute_method
/// ```
@internal
final class DelegateExecuteMethod extends AnalysisRule {
  /// [DelegateExecuteMethod] の診断コード.
  static const LintCode code = LintCode(
    'delegate_execute_method',
    '@delegate types must declare exactly one public instance method named '
        'execute (private and @visibleForTesting methods are ignored).',
    severity: architectureViolationSeverity,
  );

  /// [DelegateExecuteMethod] ルールを生成する.
  DelegateExecuteMethod()
    : super(
        name: 'delegate_execute_method',
        description:
            '@delegate types must declare exactly one public instance method '
            'named execute (private and @visibleForTesting methods are '
            'ignored).',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _Visitor(this, context));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  final DelegateExecuteMethod rule;
  final RuleContext context;

  _Visitor(this.rule, this.context);

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final path = context.currentUnit?.file.path ?? '';
    if (!isUnderLibDirectory(path)) {
      return;
    }
    if (!appliesDelegateRules(node)) {
      return;
    }

    final methods = productionPublicInstanceMethodsOf(
      node,
    ).toList(growable: false);
    if (methods.length == 1 && methods.single.name.lexeme == 'execute') {
      return;
    }

    rule.reportAtToken(classDeclarationName(node));
  }
}
