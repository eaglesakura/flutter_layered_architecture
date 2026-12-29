import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/dart/element/type_system.dart';
import 'package:flutter_layered_architecture_lint/src/file_layout/file_layout_checkers.dart';
import 'package:meta/meta.dart';

/// `avoid_builtin_record` をスキップすべきファイルかを判定する.
///
/// `part of`、exclude 対象の basename、`lib/` でも `test/` でもないパスなら true.
///
/// Example:
/// ```dart
/// shouldSkipAvoidBuiltinRecordLint(path: resolver.path, unit: unit);
/// ```
@internal
bool shouldSkipAvoidBuiltinRecordLint({
  required String path,
  required CompilationUnit unit,
}) {
  if (hasPartOfDirective(unit)) {
    return true;
  }
  if (_matchesExcludedBasename(path)) {
    return true;
  }
  return !isUnderLibDirectory(path) && !isUnderTestDirectory(path);
}

/// [type] のどこかに具体 Record（`RecordType`）が含まれるかを判定する.
///
/// 抽象 `Record`（`InterfaceType` かつ非 `RecordType`）は false.
/// [type] が解決できない（`null` / `InvalidType`）ときも false.
/// [TypeParameterType] は [visiting] で循環を遮断しつつ bound を辿る.
///
/// Example:
/// ```dart
/// containsConcreteRecordType(annotation.type, typeSystem);
/// ```
@internal
bool containsConcreteRecordType(
  DartType? type, [
  TypeSystem? typeSystem,
  Set<DartType>? visiting,
]) {
  if (type == null || type is InvalidType) {
    return false;
  }
  if (type is RecordType) {
    return true;
  }
  if (type is TypeParameterType) {
    final seen = visiting ?? <DartType>{};
    if (!seen.add(type)) {
      return false;
    }
    final bound = typeSystem?.resolveToBound(type) ?? type.bound;
    return containsConcreteRecordType(bound, typeSystem, seen);
  }
  if (type is InterfaceType) {
    for (final argument in type.typeArguments) {
      if (containsConcreteRecordType(argument, typeSystem, visiting)) {
        return true;
      }
    }
    return false;
  }
  if (type is FunctionType) {
    if (containsConcreteRecordType(type.returnType, typeSystem, visiting)) {
      return true;
    }
    for (final parameter in type.formalParameters) {
      if (containsConcreteRecordType(parameter.type, typeSystem, visiting)) {
        return true;
      }
    }
    for (final typeParameter in type.typeParameters) {
      if (containsConcreteRecordType(
        typeParameter.bound,
        typeSystem,
        visiting,
      )) {
        return true;
      }
    }
  }
  return false;
}

/// [unit] 内の禁止位置にある具体 Record を列挙する.
///
/// 戻り値は報告ノード（型注釈、無ければ名前トークン等）. 同一オフセットは重複しない.
///
/// Example:
/// ```dart
/// final targets = findAvoidBuiltinRecordViolations(unit);
/// ```
@internal
List<SyntacticEntity> findAvoidBuiltinRecordViolations(CompilationUnit unit) {
  final targets = <SyntacticEntity>[];
  unit.accept(_Finder(targets, _typeSystemOf(unit)));
  return targets;
}

/// [path] の basename が exclude 対象（probe / `*.gen.dart`）かを判定する.
bool _matchesExcludedBasename(String path) {
  final name = fileBasename(path);
  if (name.endsWith('.gen.dart')) {
    return true;
  }
  if (name.endsWith('_lint_probe.dart')) {
    return true;
  }
  if (name.startsWith('probe_') && name.endsWith('.dart')) {
    return true;
  }
  return false;
}

/// 解決済み [unit] から [TypeSystem] を取る. 未解決なら `null`.
TypeSystem? _typeSystemOf(CompilationUnit unit) {
  return unit.declaredFragment?.element.typeSystem;
}

/// 禁止位置の具体 Record を収集する Visitor（analyzer 14.8 の V1 AST）.
final class _Finder extends RecursiveAstVisitor<void> {
  _Finder(this.targets, this.typeSystem);

  /// 報告ノードの蓄積先.
  final List<SyntacticEntity> targets;

  /// bound 解決用. 未解決 AST では `null`.
  final TypeSystem? typeSystem;

  /// 既に報告したオフセット（同一位置の二重報告を防ぐ）.
  final Set<int> reportedOffsets = <int>{};

  /// [type] が具体 Record を含むなら [target] を記録する.
  void _reportIfRecord(DartType? type, SyntacticEntity target) {
    if (!containsConcreteRecordType(type, typeSystem)) {
      return;
    }
    if (!reportedOffsets.add(target.offset)) {
      return;
    }
    targets.add(target);
  }

  /// [node] が typedef 宣言の配下なら true（宣言自体は許可）.
  bool _isUnderTypeAlias(AstNode node) {
    return node.thisOrAncestorOfType<TypeAlias>() != null;
  }

  /// ローカル関数宣言なら true（`FunctionDeclarationStatement` 配下）.
  bool _isLocalFunctionDeclaration(FunctionDeclaration node) {
    return node.parent is FunctionDeclarationStatement;
  }

  /// [node] が関数・メソッド・コンストラクタ本体の内側なら true.
  bool _isInsideFunctionBody(AstNode node) {
    return node.thisOrAncestorOfType<FunctionBody>() != null;
  }

  /// ローカル関数または無名関数の小スコープ内なら true.
  ///
  /// トップレベル関数・メソッド・コンストラクタ本体の直下は false.
  /// それらの内側のローカル関数・関数式のシグネチャと本体は true.
  ///
  /// Example:
  /// ```dart
  /// void outer() {
  ///   (int, int) local() => (1, 2); // true
  ///   final g = () => (1, 2); // true
  ///   (int, int) x = (1, 2); // false（外側本体）
  /// }
  /// ```
  bool _isInsideLocalFunctionOrClosure(AstNode node) {
    AstNode? current = node;
    while (current != null) {
      if (current is FunctionDeclarationStatement) {
        return true;
      }
      if (current is FunctionExpression) {
        final parent = current.parent;
        if (parent is FunctionDeclaration) {
          // トップレベル / ローカル関数の FunctionExpression.
          // ローカル関数は上で FunctionDeclarationStatement を先に見る.
          // ここでは紐づく宣言本体の直下なので、さらに外側を探す.
        } else {
          // 無名関数（クロージャ）
          return true;
        }
      }
      current = current.parent;
    }
    return false;
  }

  /// 注釈型を優先し、無ければ要素型を返す.
  DartType? _annotatedOrElementType({
    required TypeAnnotation? annotation,
    required DartType? elementType,
  }) {
    return annotation?.type ?? elementType;
  }

  /// 関数 / メソッド / getter の戻り型（注釈、無ければ要素の returnType）.
  DartType? _returnTypeOf({
    required TypeAnnotation? returnType,
    required ExecutableElement? element,
    DartType? staticType,
  }) {
    final annotated = returnType?.type;
    if (annotated != null) {
      return annotated;
    }
    if (element != null) {
      return element.returnType;
    }
    if (staticType is FunctionType) {
      return staticType.returnType;
    }
    return null;
  }

  /// 仮引数の宣言型. 関数型仮引数は要素型（FunctionType）を使う.
  DartType? _typeOfFormalParameter(FormalParameter node) {
    if (node.functionTypedSuffix != null) {
      return node.declaredFragment?.element.type ?? node.type?.type;
    }
    return _annotatedOrElementType(
      annotation: node.type,
      elementType: node.declaredFragment?.element.type,
    );
  }

  /// 戻り型の報告位置（注釈、無ければ名前）.
  SyntacticEntity _returnReportTarget({
    required TypeAnnotation? returnType,
    required SyntacticEntity name,
  }) {
    return returnType ?? name;
  }

  /// 仮引数の報告位置（型注釈、無ければ名前、それも無ければ仮引数自身）.
  SyntacticEntity _parameterReportTarget(FormalParameter node) {
    return node.type ?? node.name ?? node;
  }

  @override
  void visitGenericTypeAlias(GenericTypeAlias node) {
    // NOTE: public Record typedef 宣言は許可するため、配下は診断しない.
  }

  @override
  void visitFunctionTypeAlias(FunctionTypeAlias node) {
    // NOTE: 旧形式 typedef 宣言も同様にスキップする.
  }

  @override
  void visitClassTypeAlias(ClassTypeAlias node) {
    // NOTE: class typedef 宣言は Record 禁止位置ではない.
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    // NOTE: ローカル関数は小スコープ例外のため戻り型を診断しない.
    if (!_isUnderTypeAlias(node) && !_isLocalFunctionDeclaration(node)) {
      final element = node.declaredFragment?.element;
      _reportIfRecord(
        _returnTypeOf(
          returnType: node.returnType,
          element: element,
          staticType: node.functionExpression.staticType,
        ),
        _returnReportTarget(returnType: node.returnType, name: node.name),
      );
    }
    super.visitFunctionDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (!_isUnderTypeAlias(node)) {
      _reportIfRecord(
        _returnTypeOf(
          returnType: node.returnType,
          element: node.declaredFragment?.element,
        ),
        _returnReportTarget(returnType: node.returnType, name: node.name),
      );
    }
    super.visitMethodDeclaration(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    _visitFormalParameter(node);
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    _visitFormalParameter(node);
  }

  @override
  void visitSuperFormalParameter(SuperFormalParameter node) {
    _visitFormalParameter(node);
  }

  /// 仮引数の型を検査してから子を辿る.
  void _visitFormalParameter(FormalParameter node) {
    if (!_isUnderTypeAlias(node) && !_isInsideLocalFunctionOrClosure(node)) {
      _reportIfRecord(
        _typeOfFormalParameter(node),
        _parameterReportTarget(node),
      );
    }
    node.visitChildren(this);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.name.lexeme.isEmpty) {
      super.visitVariableDeclaration(node);
      return;
    }
    if (!_isUnderTypeAlias(node) && !_isInsideLocalFunctionOrClosure(node)) {
      final parent = node.parent;
      final declaredAnnotation = parent is VariableDeclarationList
          ? parent.type
          : null;
      // NOTE: 宣言型があるときは推論・初期化子の静的型へ落とさない
      // （`Record r = (1, 2)` を誤検知しない）.
      final type = declaredAnnotation != null
          ? declaredAnnotation.type
          : node.declaredFragment?.element.type;
      // NOTE: 外側関数本体で型注釈無しにクロージャを保持すると、変数型が
      // FunctionType（戻り・引数に Record）になることがある。無名関数側の
      // シグネチャは小スコープ例外のため、関数本体内の推論 FunctionType は
      // 診断しない。トップレベル変数・フィールド・明示注釈・`var x = (1, 2)`
      // は従来どおり診断する.
      if (declaredAnnotation == null &&
          type is FunctionType &&
          _isInsideFunctionBody(node)) {
        super.visitVariableDeclaration(node);
        return;
      }
      _reportIfRecord(type, declaredAnnotation ?? node.name);
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitPatternVariableDeclaration(PatternVariableDeclaration node) {
    // NOTE: パターン分解自体は対象外. 型注釈付き DeclaredVariablePattern は
    // visitDeclaredVariablePattern で診断する.
    super.visitPatternVariableDeclaration(node);
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    final annotation = node.type;
    if (annotation != null &&
        !_isUnderTypeAlias(node) &&
        !_isInsideLocalFunctionOrClosure(node)) {
      _reportIfRecord(annotation.type, annotation);
    }
    super.visitDeclaredVariablePattern(node);
  }

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) {
    if (!_isUnderTypeAlias(node) && !_isInsideLocalFunctionOrClosure(node)) {
      final type = _annotatedOrElementType(
        annotation: node.type,
        elementType: node.declaredFragment?.element.type,
      );
      _reportIfRecord(type, node.type ?? node.name);
    }
    super.visitDeclaredIdentifier(node);
  }

  @override
  void visitTypeParameter(TypeParameter node) {
    if (!_isUnderTypeAlias(node) && !_isInsideLocalFunctionOrClosure(node)) {
      final bound = node.bound;
      final type = bound?.type ?? node.declaredFragment?.element.bound;
      _reportIfRecord(type, bound ?? node.name);
    }
    super.visitTypeParameter(node);
  }

  /// `on` 句付き catch の例外変数をローカル変数として診断する.
  ///
  /// `on` 句無しの `catch (e)` や `on` のみ（変数無し）は対象外.
  /// ローカル関数・クロージャ内は小スコープ例外.
  @override
  void visitCatchClause(CatchClause node) {
    final exception = node.exceptionParameter;
    if (exception != null &&
        node.exceptionType != null &&
        !_isUnderTypeAlias(node) &&
        !_isInsideLocalFunctionOrClosure(node)) {
      final type =
          node.exceptionType?.type ?? exception.declaredFragment?.element.type;
      _reportIfRecord(type, node.exceptionType ?? exception.name);
    }
    super.visitCatchClause(node);
  }
}
