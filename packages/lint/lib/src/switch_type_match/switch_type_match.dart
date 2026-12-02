import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:flutter_layered_architecture_lint/src/architecture_lint.dart';
import 'package:flutter_layered_architecture_lint/src/switch_type_match/switch_type_match_checkers.dart';
import 'package:meta/meta.dart';

/// enum / sealed の分岐を `switch` の型マッチに限定する Lint.
///
/// - `switch` のトップレベル catch-all（`_` / `default:` / 全捕捉パターン）を禁止する
/// - `==` / `!=` / `is` / `is!` / `if-case` による分岐を禁止する
///
/// `lib/` 配下の `part of` でないファイルのみ対象.
///
/// Example:
/// ```dart
/// // switch (e) { case .a: ...; default: ... } // → switch_type_match
/// // if (e == .a) {}                           // → switch_type_match
/// ```
@internal
final class SwitchTypeMatch extends AnalysisRule {
  /// [SwitchTypeMatch] の診断コード.
  static const LintCode code = LintCode(
    'switch_type_match',
    'Use an exhaustive switch type match for enum / sealed values: {0}.',
    severity: architectureViolationSeverity,
  );

  /// [SwitchTypeMatch] ルールを生成する.
  SwitchTypeMatch()
    : super(
        name: 'switch_type_match',
        description:
            'Branch on enum / sealed values only with an exhaustive switch '
            'type match; no catch-all patterns, ==, is, or if-case.',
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

  final SwitchTypeMatch rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final path = context.currentUnit?.file.path ?? '';
    if (shouldSkipSwitchTypeMatchLint(path: path, unit: node)) {
      return;
    }
    for (final violation in findSwitchTypeMatchViolations(
      node,
      context.typeSystem,
    )) {
      rule.reportAtOffset(
        violation.target.offset,
        violation.target.length,
        arguments: [violation.kind.message],
      );
    }
  }
}
