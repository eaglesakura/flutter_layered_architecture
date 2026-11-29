import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:flutter_layered_architecture_lint/src/ast_compat.dart';
import 'package:flutter_layered_architecture_lint/src/delegate/delegate_type_checkers.dart';
import 'package:flutter_layered_architecture_lint/src/stateful/stateful_checkers.dart';
import 'package:flutter_layered_architecture_lint/src/type_checker.dart';
import 'package:meta/meta.dart';

export 'package:flutter_layered_architecture_lint/src/delegate/delegate_checkers.dart'
    show hasInternalAnnotation;
export 'package:flutter_layered_architecture_lint/src/delegate/delegate_type_checkers.dart'
    show typeHasAnnotation;
export 'package:flutter_layered_architecture_lint/src/stateful/stateful_checkers.dart'
    show freezedAnnotationChecker, isFreezedAnnotatedType;

/// `@Entity` 型チェッカー.
@internal
const entityAnnotationChecker = TypeChecker.fromName(
  'Entity',
  packageName: 'flutter_layered_architecture_annotations',
);

/// `@State`（annotations package）型チェッカー.
@internal
const stateAnnotationChecker = TypeChecker.fromName(
  'State',
  packageName: 'flutter_layered_architecture_annotations',
);

/// `@state` / `@entity` いずれかが付いた型か.
///
/// Example:
/// ```dart
/// if (!appliesStateEntityGateA(classNode)) {
///   return;
/// }
/// ```
@internal
bool appliesStateEntityGateA(AnnotatedNode node) {
  return hasStateAnnotation(node) || hasEntityAnnotation(node);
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

/// クラス宣言が Freezed 付きか（要素メタデータ）.
///
/// Example:
/// ```dart
/// if (!classHasFreezedAnnotation(classNode)) {
///   reporter.atToken(classDeclarationName(classNode), code);
/// }
/// ```
@internal
bool classHasFreezedAnnotation(ClassDeclaration node) {
  final element = classElementOf(node);
  if (element == null) {
    return false;
  }
  return freezedAnnotationChecker.hasAnnotationOf(
    element,
    throwOnUnresolved: false,
  );
}

/// Freezed データ factory = `factory` かつ redirecting（`= Target`）.
///
/// unnamed（`factory Foo(...) = _Foo`）と sealed バリアント
/// （`factory Foo.bar(...) = FooBar`）の両方を含む。
///
/// Example:
/// ```dart
/// for (final factory in dataFactoriesOf(classNode)) { ... }
/// ```
@internal
Iterable<ConstructorDeclaration> dataFactoriesOf(ClassDeclaration node) {
  return classDeclarationMembers(node)
      .whereType<ConstructorDeclaration>()
      .where(
        (c) => c.factoryKeyword != null && c.redirectedConstructor != null,
      );
}

/// [node] に `@entity` / `@Entity()` が付いているか（AST）.
@internal
bool hasEntityAnnotation(AnnotatedNode node) =>
    _hasAnnotationNamed(node, {'entity', 'Entity'});

/// 同一型への `@state` と `@entity` 同時付与.
@internal
bool hasStateAndEntityAnnotation(AnnotatedNode node) =>
    hasStateAnnotation(node) && hasEntityAnnotation(node);

/// [node] に `@state` / `@State()` が付いているか（AST）.
///
/// Example:
/// ```dart
/// if (!hasStateAnnotation(classNode)) {
///   return;
/// }
/// ```
@internal
bool hasStateAnnotation(AnnotatedNode node) =>
    _hasAnnotationNamed(node, {'state', 'State'});

/// 禁止対象の named factory = `factory` かつ `name != null` かつ非 redirecting.
///
/// Freezed sealed バリアント（`factory Foo.bar(...) = FooBar`）は除外する。
/// body 付き helper（`factory Foo.zero() => ...`）のみ返す。
///
/// Example:
/// ```dart
/// for (final named in namedFactoriesOf(classNode)) { ... }
/// ```
@internal
Iterable<ConstructorDeclaration> namedFactoriesOf(ClassDeclaration node) {
  return classDeclarationMembers(node)
      .whereType<ConstructorDeclaration>()
      .where(
        (c) =>
            c.factoryKeyword != null &&
            c.name != null &&
            c.redirectedConstructor == null,
      );
}

/// データ factory パラメータで `required` でないもの（`required` キーワード欠如）.
///
/// [dataFactoriesOf] の全 factory（unnamed + sealed バリアント）を対象とする。
///
/// Example:
/// ```dart
/// for (final p in nonRequiredPrimaryFactoryParameters(classNode)) { ... }
/// ```
@internal
Iterable<FormalParameter> nonRequiredPrimaryFactoryParameters(
  ClassDeclaration node,
) sync* {
  for (final factory in dataFactoriesOf(node)) {
    for (final parameter in factory.parameters.parameters) {
      if (!parameter.isRequired) {
        yield parameter;
      }
    }
  }
}

/// Dart デフォルト引数（`DefaultFormalParameter` で defaultValue あり、かつ non-required）.
///
/// Example:
/// ```dart
/// parameterHasDartDefaultValue(parameter); // List<int> items = const []
/// ```
@internal
bool parameterHasDartDefaultValue(FormalParameter parameter) {
  return parameter.defaultClause != null && !parameter.isRequired;
}

/// パラメータ metadata に `@Default` があるか.
///
/// Example:
/// ```dart
/// parameterHasDefaultAnnotation(parameter); // @Default(0) int x
/// ```
@internal
bool parameterHasDefaultAnnotation(FormalParameter parameter) {
  for (final metadata in parameter.metadata) {
    final name = metadata.name;
    final simpleName = switch (name) {
      PrefixedIdentifier(:final identifier) => identifier.name,
      SimpleIdentifier(:final name) => name,
    };
    if (simpleName == 'Default') {
      return true;
    }
  }
  return false;
}

/// 主データ factory = `factory` かつコンストラクタ名なし（`name == null`）.
///
/// Example:
/// ```dart
/// final factory = primaryDataFactoryOf(freezedClassNode);
/// ```
@internal
ConstructorDeclaration? primaryDataFactoryOf(ClassDeclaration node) {
  for (final member in classDeclarationMembers(node)) {
    if (member is! ConstructorDeclaration) {
      continue;
    }
    if (member.factoryKeyword != null && member.name == null) {
      return member;
    }
  }
  return null;
}

/// 解決済み型に `@entity` が付いているか（参照元検査）. テスト方針は [typeHasStateAnnotation] と同じ.
@internal
bool typeHasEntityAnnotation(DartType? type) =>
    typeHasAnnotation(type, entityAnnotationChecker);

/// 解決済み型に `@state` が付いているか（参照元検査）.
///
/// NOTE: `parseString` 単体の assert では要素解決できないため **ユニットテスト対象外**。
/// 参照元検査は example 正例の `dart analyze` と probe で担保する.
@internal
bool typeHasStateAnnotation(DartType? type) =>
    typeHasAnnotation(type, stateAnnotationChecker);

bool _hasAnnotationNamed(AnnotatedNode node, Set<String> names) {
  for (final annotation in node.metadata) {
    final name = annotation.name;
    final simpleName = switch (name) {
      PrefixedIdentifier(:final identifier) => identifier.name,
      SimpleIdentifier(:final name) => name,
    };
    if (names.contains(simpleName)) {
      return true;
    }
  }
  return false;
}
