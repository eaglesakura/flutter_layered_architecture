import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:flutter_layered_architecture_lint/src/type_checker.dart';
import 'package:meta/meta.dart';

/// `@Delegate` アノテーションの型チェッカー.
@internal
const delegateAnnotationChecker = TypeChecker.fromName(
  'Delegate',
  packageName: 'flutter_layered_architecture_annotations',
);

/// `@Usecase` アノテーションの型チェッカー.
@internal
const usecaseAnnotationChecker = TypeChecker.fromName(
  'Usecase',
  packageName: 'flutter_layered_architecture_annotations',
);

/// [node] を囲む [ClassDeclaration] を返す.
///
/// Example:
/// ```dart
/// final enclosing = enclosingClassOf(creation);
/// ```
@internal
ClassDeclaration? enclosingClassOf(AstNode node) {
  return node.thisOrAncestorOfType<ClassDeclaration>();
}

/// [node] のクラス宣言要素（解決済み）.
///
/// Example:
/// ```dart
/// final element = classElementOf(classNode);
/// ```
@internal
InterfaceElement? classElementOf(ClassDeclaration node) {
  return node.declaredFragment?.element;
}

/// [type] が指す [InterfaceElement] を返す.
///
/// Example:
/// ```dart
/// final element = interfaceElementOf(expression.staticType);
/// ```
@internal
InterfaceElement? interfaceElementOf(DartType? type) {
  if (type is InterfaceType) {
    return type.element;
  }
  return null;
}

/// [parameter] の解決済み型を返す.
///
/// Example:
/// ```dart
/// final type = resolvedTypeOfParameter(parameter);
/// ```
@internal
DartType? resolvedTypeOfParameter(FormalParameter parameter) {
  return parameter.declaredFragment?.element.type;
}

/// [element] 自身、または `extends` / `implements` / `with` で辿れる
/// スーパータイプのいずれかに [checker] のアノテーションがあるかを判定する.
///
/// Example:
/// ```dart
/// final ok = interfaceOrSupertypeHasAnnotation(
///   classElement,
///   usecaseAnnotationChecker,
/// );
/// ```
@internal
bool interfaceOrSupertypeHasAnnotation(
  InterfaceElement element,
  TypeChecker checker,
) {
  if (checker.hasAnnotationOf(element, throwOnUnresolved: false)) {
    return true;
  }
  for (final superType in element.allSupertypes) {
    if (checker.hasAnnotationOf(superType.element, throwOnUnresolved: false)) {
      return true;
    }
  }
  return false;
}

/// [type] の宣言クラスに [checker] のアノテーションが付いているかを判定する.
///
/// [includeSupertypes] が true のとき、`extends` / `implements` / `with` で
/// 辿れるスーパータイプのアノテーションも対象にする.
///
/// Example:
/// ```dart
/// final isDelegate = typeHasAnnotation(paramType, delegateAnnotationChecker);
/// final isUsecase = typeHasAnnotation(
///   implType,
///   usecaseAnnotationChecker,
///   includeSupertypes: true,
/// );
/// ```
@internal
bool typeHasAnnotation(
  DartType? type,
  TypeChecker checker, {
  bool includeSupertypes = false,
}) {
  final element = interfaceElementOf(type);
  if (element == null) {
    return false;
  }
  if (includeSupertypes) {
    return interfaceOrSupertypeHasAnnotation(element, checker);
  }
  return checker.hasAnnotationOf(element, throwOnUnresolved: false);
}
