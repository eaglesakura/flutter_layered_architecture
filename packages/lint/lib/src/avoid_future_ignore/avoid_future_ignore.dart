import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:flutter_layered_architecture_lint/src/architecture_lint.dart';
import 'package:flutter_layered_architecture_lint/src/avoid_future_ignore/avoid_future_ignore_checkers.dart';
import 'package:meta/meta.dart';

/// `Future.ignore()` の使用を禁止する Lint.
///
/// エラーを握りつぶすため、try-catch による明示的なエラー処理へ
/// 切り替えるよう促す.
/// `lib/` 配下の `part of` でないファイルが対象.
/// `test/`・生成ファイル（`*.gen.dart` 等）・probe ファイルは対象外.
///
/// Example:
/// ```dart
/// // Future<int>.value(1).ignore(); // → avoid_future_ignore
/// // try { await future; } on FormatException catch (_) {} // 診断しない
/// ```
@internal
final class AvoidFutureIgnore extends AnalysisRule {
  /// [AvoidFutureIgnore] の診断コード.
  static const LintCode code = LintCode(
    'avoid_future_ignore',
    'Do not use Future.ignore(); handle errors with try-catch instead.',
    severity: architectureViolationSeverity,
  );

  /// [AvoidFutureIgnore] ルールを生成する.
  AvoidFutureIgnore()
    : super(
        name: 'avoid_future_ignore',
        description:
            'Do not use Future.ignore() in lib/ files; handle errors '
            'explicitly with try-catch instead.',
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

  final AvoidFutureIgnore rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final path = context.currentUnit?.file.path ?? '';
    if (shouldSkipAvoidFutureIgnoreLint(path: path, unit: node)) {
      return;
    }
    for (final target in findAvoidFutureIgnoreViolations(node)) {
      rule.reportAtOffset(target.offset, target.length);
    }
  }
}
