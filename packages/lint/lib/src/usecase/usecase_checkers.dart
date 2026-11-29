import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_layered_architecture_lint/src/ast_compat.dart';
import 'package:flutter_layered_architecture_lint/src/delegate/delegate_type_checkers.dart';
import 'package:meta/meta.dart';

/// [node] に `@usecase` / `@Usecase()` が付いているかを判定する.
///
/// 名前解決前の AST 上で、アノテーション識別子が `usecase` または `Usecase` かを見る.
/// スーパータイプ経由の適用判定は [appliesUsecaseRules] を使う.
///
/// Example:
/// ```dart
/// context.registry.addClassDeclaration((node) {
///   if (!hasUsecaseAnnotation(node)) {
///     return;
///   }
/// });
/// ```
@internal
bool hasUsecaseAnnotation(AnnotatedNode node) {
  for (final annotation in node.metadata) {
    final name = annotation.name;
    final simpleName = switch (name) {
      PrefixedIdentifier(:final identifier) => identifier.name,
      SimpleIdentifier(:final name) => name,
    };
    if (simpleName == 'usecase' || simpleName == 'Usecase') {
      return true;
    }
  }
  return false;
}

/// `@usecase` ルールの適用対象かを判定する.
///
/// 型自身に `@usecase` があるか、`extends` / `implements` / `with` で辿れる
/// スーパータイプに `@usecase` があるときに true.
/// （`@viewModel`→`@stateful` の同クラス OR とは別の、型階層継承である.）
///
/// Example:
/// ```dart
/// if (!appliesUsecaseRules(classNode)) {
///   return;
/// }
/// ```
@internal
bool appliesUsecaseRules(ClassDeclaration node) {
  if (hasUsecaseAnnotation(node)) {
    return true;
  }
  final element = classElementOf(node);
  if (element == null) {
    return false;
  }
  return interfaceOrSupertypeHasAnnotation(element, usecaseAnnotationChecker);
}

/// [node] に `@visibleForTesting` / `@VisibleForTesting()` が付いているかを判定する.
///
/// 名前解決前の AST 上で、アノテーション識別子が `visibleForTesting` または
/// `VisibleForTesting` かを見る.
///
/// Example:
/// ```dart
/// if (hasVisibleForTestingAnnotation(method)) {
///   // 件数・署名検査から除外する
/// }
/// ```
@internal
bool hasVisibleForTestingAnnotation(AnnotatedNode node) {
  for (final annotation in node.metadata) {
    final name = annotation.name;
    final simpleName = switch (name) {
      PrefixedIdentifier(:final identifier) => identifier.name,
      SimpleIdentifier(:final name) => name,
    };
    if (simpleName == 'visibleForTesting' ||
        simpleName == 'VisibleForTesting') {
      return true;
    }
  }
  return false;
}

/// [node] が持つインスタンスメソッド宣言を列挙する.
///
/// static・getter・setter は除外する.
///
/// Example:
/// ```dart
/// final methods = instanceMethodsOf(classNode).toList();
/// ```
@internal
Iterable<MethodDeclaration> instanceMethodsOf(ClassDeclaration node) {
  return classDeclarationMembers(node).whereType<MethodDeclaration>().where(
    (method) => !method.isStatic && !method.isGetter && !method.isSetter,
  );
}

/// [instanceMethodsOf] のうち `@visibleForTesting` 付きを除いたもの.
///
/// Example:
/// ```dart
/// final methods =
///     productionInstanceMethodsOf(classNode).toList(growable: false);
/// ```
@internal
Iterable<MethodDeclaration> productionInstanceMethodsOf(
  ClassDeclaration node,
) {
  return instanceMethodsOf(
    node,
  ).where((method) => !hasVisibleForTestingAnnotation(method));
}

/// [publicInstanceMethodsOf] のうち `@visibleForTesting` 付きを除いたもの.
///
/// Example:
/// ```dart
/// final publics =
///     productionPublicInstanceMethodsOf(classNode).toList(growable: false);
/// ```
@internal
Iterable<MethodDeclaration> productionPublicInstanceMethodsOf(
  ClassDeclaration node,
) {
  return publicInstanceMethodsOf(
    node,
  ).where((method) => !hasVisibleForTestingAnnotation(method));
}

/// [node] が持つ public インスタンスメソッド宣言を列挙する.
///
/// [instanceMethodsOf] のうち、名前が `_` で始まらないもの.
///
/// Example:
/// ```dart
/// final publics = publicInstanceMethodsOf(classNode).toList();
/// ```
@internal
Iterable<MethodDeclaration> publicInstanceMethodsOf(ClassDeclaration node) {
  return instanceMethodsOf(node).where(
    (method) => !method.name.lexeme.startsWith('_'),
  );
}
