// ignore_for_file: flutter_layered_architecture_lint/public_type_file_name
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/dart/element/type_system.dart';
import 'package:flutter_layered_architecture_lint/src/file_layout/file_layout_checkers.dart';
import 'package:meta/meta.dart';

/// `switch_type_match` の違反種別.
@internal
enum SwitchTypeMatchViolationKind {
  /// `switch` の `default:`.
  defaultClause('do not use `default:`; list every case'),

  /// `switch` のトップレベル catch-all パターン（`_` / 全捕捉 / 変数束縛）.
  catchAllPattern('do not use a catch-all pattern; list every case'),

  /// `==` / `!=` による比較.
  equalityComparison('do not compare with `==` / `!=`; use switch'),

  /// `is` / `is!` による型判定.
  typeTest('do not test with `is` / `is!`; use switch'),

  /// `if-case` による分岐.
  ifCase('do not branch with if-case; use switch');

  const SwitchTypeMatchViolationKind(this.message);

  /// 診断メッセージの本文.
  final String message;
}

/// 違反 1 件（種別と報告位置）.
@internal
typedef SwitchTypeMatchViolation = ({
  SwitchTypeMatchViolationKind kind,
  SyntacticEntity target,
});

/// `switch_type_match` をスキップすべきファイルかを判定する.
///
/// `lib/` 配下でない、または `part of` ファイルなら true.
///
/// Example:
/// ```dart
/// shouldSkipSwitchTypeMatchLint(path: resolver.path, unit: unit);
/// ```
@internal
bool shouldSkipSwitchTypeMatchLint({
  required String path,
  required CompilationUnit unit,
}) {
  return !isUnderLibDirectory(path) || hasPartOfDirective(unit);
}

/// [type] が `enum` / `sealed class` 型（nullable・型パラメータ bound を含む）かを判定する.
///
/// 型が解決できない（`null` / `InvalidType`）ときは false.
///
/// Example:
/// ```dart
/// isEnumOrSealedType(expression.staticType, typeSystem);
/// ```
@internal
bool isEnumOrSealedType(DartType? type, TypeSystem typeSystem) {
  if (type == null || type is InvalidType) {
    return false;
  }
  final resolved = typeSystem.resolveToBound(type);
  if (resolved is! InterfaceType) {
    return false;
  }
  final element = resolved.element;
  if (element is EnumElement) {
    return true;
  }
  if (element is ClassElement) {
    return element.isSealed;
  }
  return false;
}

/// [pattern] が [subjectType] に対するトップレベルの catch-all かを判定する.
///
/// `when` ガードの有無は呼び出し側で判定する.
/// 非 null 型の全捕捉（`E _`）は `E?` に対しても catch-all とみなす.
///
/// Example:
/// ```dart
/// isCatchAllPattern(guardedPattern.pattern, subjectType, typeSystem);
/// ```
@internal
bool isCatchAllPattern(
  DartPattern pattern,
  DartType subjectType,
  TypeSystem typeSystem,
) {
  final nonNullSubject = typeSystem.promoteToNonNull(subjectType);
  return _isCatchAll(pattern, nonNullSubject, typeSystem);
}

bool _isCatchAll(
  DartPattern pattern,
  DartType subject,
  TypeSystem typeSystem,
) {
  return switch (pattern) {
    WildcardPattern(:final type) => _coversSubject(type, subject, typeSystem),
    DeclaredVariablePattern(:final type) => _coversSubject(
      type,
      subject,
      typeSystem,
    ),
    ObjectPattern(:final type, :final fields) =>
      fields.isEmpty && _coversSubject(type, subject, typeSystem),
    ParenthesizedPattern(:final pattern) => _isCatchAll(
      pattern,
      subject,
      typeSystem,
    ),
    LogicalOrPattern(:final leftOperand, :final rightOperand) =>
      _isCatchAll(leftOperand, subject, typeSystem) ||
          _isCatchAll(rightOperand, subject, typeSystem),
    LogicalAndPattern(:final leftOperand, :final rightOperand) =>
      _isCatchAll(leftOperand, subject, typeSystem) &&
          _isCatchAll(rightOperand, subject, typeSystem),
    CastPattern(:final pattern) => _isCatchAll(pattern, subject, typeSystem),
    NullCheckPattern(:final pattern) => _isCatchAll(
      pattern,
      subject,
      typeSystem,
    ),
    NullAssertPattern(:final pattern) => _isCatchAll(
      pattern,
      subject,
      typeSystem,
    ),
    AssignedVariablePattern() ||
    ConstantPattern() ||
    ListPattern() ||
    MapPattern() ||
    RecordPattern() ||
    RelationalPattern() => false,
  };
}

/// [annotation] の型が [subject] を包含する（= 全捕捉）かを判定する.
///
/// 型注釈なしは全捕捉. 型が解決できないときは false（診断しない）.
bool _coversSubject(
  TypeAnnotation? annotation,
  DartType subject,
  TypeSystem typeSystem,
) {
  if (annotation == null) {
    return true;
  }
  final type = annotation.type;
  if (type == null || type is InvalidType || subject is InvalidType) {
    return false;
  }
  return typeSystem.isSubtypeOf(subject, type);
}

/// [unit] 内の違反をすべて列挙する.
///
/// Example:
/// ```dart
/// final violations = findSwitchTypeMatchViolations(unit, typeSystem);
/// ```
@internal
List<SwitchTypeMatchViolation> findSwitchTypeMatchViolations(
  CompilationUnit unit,
  TypeSystem typeSystem,
) {
  final violations = <SwitchTypeMatchViolation>[];
  unit.accept(_Finder(typeSystem, violations));
  return violations;
}

/// 違反を収集する Visitor（analyzer 14.7.0 の互換維持された V1 AST を使う）.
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

  @override
  void visitSwitchStatement(SwitchStatement node) {
    final subjectType = node.expression.staticType;
    if (subjectType != null && isEnumOrSealedType(subjectType, typeSystem)) {
      for (final member in node.members) {
        switch (member) {
          case SwitchDefault(:final keyword):
            _add(SwitchTypeMatchViolationKind.defaultClause, keyword);
          case SwitchPatternCase(:final guardedPattern):
            _checkGuardedPattern(guardedPattern, subjectType);
          case SwitchCase():
            // NOTE: Dart 3 以前の式 case。パターンではないので検査しない。
            break;
        }
      }
    }
    super.visitSwitchStatement(node);
  }

  @override
  void visitSwitchExpression(SwitchExpression node) {
    final subjectType = node.expression.staticType;
    if (subjectType != null && isEnumOrSealedType(subjectType, typeSystem)) {
      for (final switchCase in node.cases) {
        _checkGuardedPattern(switchCase.guardedPattern, subjectType);
      }
    }
    super.visitSwitchExpression(node);
  }

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final operatorType = node.operator.type;
    if (operatorType == TokenType.EQ_EQ || operatorType == TokenType.BANG_EQ) {
      final left = node.leftOperand;
      final right = node.rightOperand;
      final leftType = left.staticType;
      final rightType = right.staticType;
      final isNullComparison =
          left.unParenthesized is NullLiteral ||
          right.unParenthesized is NullLiteral;
      // NOTE: 片辺の型が解決できない（未解決識別子など）場合は診断しない。
      final isResolved =
          leftType != null &&
          leftType is! InvalidType &&
          rightType != null &&
          rightType is! InvalidType;
      if (isResolved &&
          !isNullComparison &&
          (isEnumOrSealedType(leftType, typeSystem) ||
              isEnumOrSealedType(rightType, typeSystem))) {
        _add(SwitchTypeMatchViolationKind.equalityComparison, node);
      }
    }
    super.visitBinaryExpression(node);
  }

  @override
  void visitIsExpression(IsExpression node) {
    if (isEnumOrSealedType(node.expression.staticType, typeSystem)) {
      _add(SwitchTypeMatchViolationKind.typeTest, node);
    }
    super.visitIsExpression(node);
  }

  @override
  void visitIfStatement(IfStatement node) {
    if (node.caseClause != null &&
        isEnumOrSealedType(node.expression.staticType, typeSystem)) {
      _add(SwitchTypeMatchViolationKind.ifCase, node.ifKeyword);
    }
    super.visitIfStatement(node);
  }

  @override
  void visitIfElement(IfElement node) {
    if (node.caseClause != null &&
        isEnumOrSealedType(node.expression.staticType, typeSystem)) {
      _add(SwitchTypeMatchViolationKind.ifCase, node.ifKeyword);
    }
    super.visitIfElement(node);
  }
}
