import 'package:analyzer/dart/ast/ast.dart';
import 'package:meta/meta.dart';

/// 検査対象とする Provider 系のルート識別子名.
///
/// element 解決は行わず、AST 上の単純名で判定する.
@internal
const Set<String> kProviderLikeRootNames = {
  'Provider',
  'FutureProvider',
  'StreamProvider',
  'StateNotifierProvider',
  'NotifierProvider',
  'AsyncNotifierProvider',
  'StreamNotifierProvider',
  'StateStreamProvider',
};

/// provider-like 呼び出しから create コールバック（最初の位置 FunctionExpression）を取る.
///
/// `.stateBy` 終わり、または該当引数が無ければ null（ルール B/C スキップ）.
///
/// Example:
/// ```dart
/// createCallbackOfProviderLike(parseInit('Provider((ref) => 1)')); // FunctionExpression
/// createCallbackOfProviderLike(parseInit('StateStreamProvider.autoDispose.stateBy(a, f)')); // null
/// ```
@internal
FunctionExpression? createCallbackOfProviderLike(Expression? expression) {
  if (endsWithStateBy(expression)) {
    return null;
  }
  final argumentList = providerArgumentList(expression);
  if (argumentList == null) {
    return null;
  }
  for (final argument in argumentList.arguments.whereType<Expression>()) {
    if (argument is FunctionExpression) {
      return argument;
    }
  }
  return null;
}

/// `dependencies:` 名前付き引数のリスト要素を、字面（`toSource().trim()`）の一覧で返す.
///
/// 引数欠落・非 ListLiteral・非 Expression 要素は空扱い（ルール C は欠落とみなす）.
///
/// Example:
/// ```dart
/// dependenciesLiteralsOf(
///   parseInit('Provider((ref) => 1, dependencies: [Other.provider])'),
/// ); // ['Other.provider']
/// ```
@internal
List<String> dependenciesLiteralsOf(Expression? expression) {
  final argumentList = providerArgumentList(expression);
  if (argumentList == null) {
    return const [];
  }
  for (final argument in argumentList.arguments.whereType<NamedArgument>()) {
    if (argument.name.lexeme != 'dependencies') {
      continue;
    }
    final list = argument.argumentExpression;
    if (list is! ListLiteral) {
      return const [];
    }
    final result = <String>[];
    for (final element in list.elements.whereType<Expression>()) {
      result.add(element.toSource().trim());
    }
    return result;
  }
  return const [];
}

/// create コールバック直下の `ref.<method>(...)` 呼び出しを列挙する.
///
/// ネストした [FunctionExpression] 内は除外する。引数式の中（例: コンストラクタ引数）は含む.
///
/// Example:
/// ```dart
/// directRefInvocations(create, 'watch');
/// directRefInvocations(create, 'read');
/// ```
@internal
Iterable<MethodInvocation> directRefInvocations(
  FunctionExpression create,
  String method,
) sync* {
  for (final node in _descendants(create.body)) {
    if (node is! MethodInvocation) {
      continue;
    }
    if (node.methodName.name != method) {
      continue;
    }
    final target = node.target;
    if (target is! SimpleIdentifier || target.name != 'ref') {
      continue;
    }
    if (!_isUnderCreateNotNestedFunction(node, create)) {
      continue;
    }
    yield node;
  }
}

/// 呼び出しが `.stateBy(...)` で終わるか（create コールバック無し扱い）.
///
/// [InstanceCreationExpression] は常に false.
///
/// Example:
/// ```dart
/// endsWithStateBy(parseInit('StateStreamProvider.autoDispose.stateBy(a, f)')); // true
/// ```
@internal
bool endsWithStateBy(Expression? expression) {
  final unwrapped = _unwrapParentheses(expression);
  return unwrapped is MethodInvocation &&
      unwrapped.methodName.name == 'stateBy';
}

/// FieldDeclaration の宿主型ノード（`field.parent?.parent`）.
///
/// analyzer 14 では Field は ClassBody 等の子、その親が ClassDeclaration 等.
///
/// Example:
/// ```dart
/// fieldHostDeclaration(field); // ClassDeclaration / MixinDeclaration / ...
/// ```
@internal
AstNode? fieldHostDeclaration(FieldDeclaration field) {
  return field.parent?.parent;
}

/// [expression] が SimpleIdentifier / PrefixedIdentifier / 識別子のみの PropertyAccess か.
///
/// Example:
/// ```dart
/// isIdentifierChainExpression(parseExpr('Other.provider')); // true
/// isIdentifierChainExpression(parseExpr('foo()')); // false
/// ```
@internal
bool isIdentifierChainExpression(Expression? expression) {
  final unwrapped = _unwrapParentheses(expression);
  if (unwrapped == null) {
    return false;
  }
  if (unwrapped is SimpleIdentifier) {
    return true;
  }
  if (unwrapped is PrefixedIdentifier) {
    return true;
  }
  if (unwrapped is PropertyAccess) {
    return isIdentifierChainExpression(unwrapped.target);
  }
  return false;
}

/// ルール A の適合宿主か（[ClassDeclaration] のみ. mixin class 含む）.
///
/// Example:
/// ```dart
/// isProviderHostCompatible(classNode); // true
/// isProviderHostCompatible(mixinNode); // false
/// ```
@internal
bool isProviderHostCompatible(AstNode? host) => host is ClassDeclaration;

/// [expression] が provider-like 呼び出しか（ルート名が [kProviderLikeRootNames]）.
///
/// [MethodInvocation] / [InstanceCreationExpression] /
/// [FunctionExpressionInvocation]（`.autoDispose` / `.family`）を対象とする.
///
/// Example:
/// ```dart
/// isProviderLikeExpression(parseInit('Provider<int>((ref) => 1)')); // true
/// isProviderLikeExpression(parseInit('const Provider((ref) => 1)')); // true
/// ```
@internal
bool isProviderLikeExpression(Expression? expression) {
  final root = providerRootNameFromExpression(expression);
  return root != null && kProviderLikeRootNames.contains(root);
}

/// class 系上の `static final` フィールドか.
///
/// Example:
/// ```dart
/// isStaticFinalField(field); // static final provider = ...
/// ```
@internal
bool isStaticFinalField(FieldDeclaration field) {
  return field.isStatic && field.fields.isFinal;
}

/// ルール C: [watchInvocation] が [dependenciesLiterals] に字面一致で含まれるか.
///
/// 照合字面は [watchDependencyLiteralForDependencies] の結果.
/// null（引数無し・検査スキップ）のときは true.
///
/// Example:
/// ```dart
/// // ref.watch(Other.provider.select((v) => v.x)), deps: [Other.provider]
/// isWatchListedInDependencies(watch, ['Other.provider']); // true
/// ```
@internal
bool isWatchListedInDependencies(
  MethodInvocation watchInvocation,
  List<String> dependenciesLiterals,
) {
  final literal = watchDependencyLiteralForDependencies(watchInvocation);
  if (literal == null) {
    return true;
  }
  return dependenciesLiterals.contains(literal);
}

/// provider-like 呼び出しの [ArgumentList]. 非対応なら null.
///
/// Example:
/// ```dart
/// providerArgumentList(parseInit('Provider((ref) => 1)'));
/// // Resolved: Provider.autoDispose((ref) => 1) → FunctionExpressionInvocation
/// ```
@internal
ArgumentList? providerArgumentList(Expression? expression) {
  final unwrapped = _unwrapParentheses(expression);
  if (unwrapped is MethodInvocation) {
    return unwrapped.argumentList;
  }
  if (unwrapped is InstanceCreationExpression) {
    return unwrapped.argumentList;
  }
  if (unwrapped is FunctionExpressionInvocation) {
    return unwrapped.argumentList;
  }
  return null;
}

/// ルール A: トップレベル変数が provider-like なら違反（報告対象の VariableDeclaration を返す）.
///
/// Example:
/// ```dart
/// providerLikeVariablesInTopLevel(topLevelDecl);
/// ```
@internal
Iterable<VariableDeclaration> providerLikeVariablesInTopLevel(
  TopLevelVariableDeclaration declaration,
) sync* {
  for (final variable in declaration.variables.variables) {
    if (isProviderLikeExpression(variable.initializer)) {
      yield variable;
    }
  }
}

/// ルール A: フィールドが provider-like かつ（宿主非適合 or 非 static final）なら違反変数を返す.
///
/// Example:
/// ```dart
/// providerLikeViolatingFieldVariables(field);
/// ```
@internal
Iterable<VariableDeclaration> providerLikeViolatingFieldVariables(
  FieldDeclaration field,
) sync* {
  final host = fieldHostDeclaration(field);
  final hostOk = isProviderHostCompatible(host);
  final staticFinalOk = isStaticFinalField(field);
  for (final variable in field.fields.variables) {
    if (!isProviderLikeExpression(variable.initializer)) {
      continue;
    }
    if (!hostOk || !staticFinalOk) {
      yield variable;
    }
  }
}

/// [MethodInvocation] チェーンのルート単純名.
///
/// target が [PropertyAccess] / 括弧付きの場合も左端まで辿る.
///
/// Example:
/// ```dart
/// providerRootName(invocation); // 'Provider' / 'StateStreamProvider'
/// ```
@internal
String? providerRootName(MethodInvocation invocation) {
  final target = invocation.target;
  if (target == null) {
    return invocation.methodName.name;
  }
  return _rootNameFromTargetExpression(target);
}

/// provider-like 呼び出しからルート単純名を取る.
///
/// [MethodInvocation] / [InstanceCreationExpression] /
/// [FunctionExpressionInvocation]（`.autoDispose` / `.family` の `call`）を扱う.
/// 非対応形は null.
///
/// Example:
/// ```dart
/// providerRootNameFromExpression(parseInit('Provider<T>((ref) => 1)')); // 'Provider'
/// providerRootNameFromExpression(parseInit('const Provider((ref) => 1)')); // 'Provider'
/// // Resolved: Provider.autoDispose((ref) => 1) → FunctionExpressionInvocation → 'Provider'
/// ```
@internal
String? providerRootNameFromExpression(Expression? expression) {
  final unwrapped = _unwrapParentheses(expression);
  if (unwrapped is MethodInvocation) {
    return providerRootName(unwrapped);
  }
  if (unwrapped is InstanceCreationExpression) {
    return unwrapped.constructorName.type.name.lexeme;
  }
  if (unwrapped is FunctionExpressionInvocation) {
    return _rootNameFromTargetExpression(unwrapped.function);
  }
  return null;
}

/// [watchInvocation]（`ref.watch(X)`）の第1位置引数の字面. 無ければ null.
///
/// `.select` の有無にかかわらず、引数全体のソース字面を返す（生字面）.
///
/// Example:
/// ```dart
/// refWatchArgumentLiteral(watchNode); // 'Other.provider.select((v) => v.x)'
/// ```
@internal
String? refWatchArgumentLiteral(MethodInvocation watchInvocation) {
  final arguments = watchInvocation.argumentList.arguments;
  if (arguments.isEmpty) {
    return null;
  }
  return arguments.first.argumentExpression.toSource().trim();
}

/// [watchInvocation] を `dependencies` 照合するときの字面.
///
/// ちょうど 1 段の `.select` かつレシーバが識別子連鎖ならレシーバ字面.
/// 2 段以上の `.select` 連鎖、または非識別子レシーバの `.select` は null（検査スキップ）.
/// family 呼び出し（識別子連鎖の `family(id)` / `family.call(id)`）は family 本体字面.
/// それ以外は第1引数全体の字面.
///
/// Example:
/// ```dart
/// // ref.watch(Other.provider.select((v) => v.x))
/// watchDependencyLiteralForDependencies(watch); // 'Other.provider'
/// // ref.watch(_family(id))
/// watchDependencyLiteralForDependencies(watch); // '_family'
/// // ref.watch(Other.provider.select((v) => v.a).select((a) => a.b))
/// watchDependencyLiteralForDependencies(watch); // null（スキップ）
/// ```
@internal
String? watchDependencyLiteralForDependencies(
  MethodInvocation watchInvocation,
) {
  final arguments = watchInvocation.argumentList.arguments;
  if (arguments.isEmpty) {
    return null;
  }
  final arg = arguments.first.argumentExpression;
  final unwrapped = _unwrapParentheses(arg);
  if (unwrapped is MethodInvocation && unwrapped.methodName.name == 'select') {
    final receiver = _unwrapParentheses(unwrapped.target);
    if (receiver is MethodInvocation && receiver.methodName.name == 'select') {
      return null;
    }
    if (isIdentifierChainExpression(receiver)) {
      return receiver!.toSource().trim();
    }
    return null;
  }
  final familyLiteral = familyInvocationBaseLiteral(unwrapped);
  if (familyLiteral != null) {
    return familyLiteral;
  }
  return arg.toSource().trim();
}

/// family 呼び出し（`family(id)` / `family.call(id)`）から family 本体の字面を取る.
///
/// 呼び出し先が識別子連鎖のときだけ返す。非対応形は null（呼び出し側は全体字面へ戻す）.
///
/// Example:
/// ```dart
/// familyInvocationBaseLiteral(parseExpr('_family(id)')); // '_family'
/// familyInvocationBaseLiteral(parseExpr('Other.family(id)')); // 'Other.family'
/// familyInvocationBaseLiteral(parseExpr('_family.call(id)')); // '_family'
/// ```
@internal
String? familyInvocationBaseLiteral(Expression? expression) {
  final unwrapped = _unwrapParentheses(expression);
  if (unwrapped is MethodInvocation) {
    if (unwrapped.methodName.name == 'call') {
      final receiver = _unwrapParentheses(unwrapped.target);
      if (isIdentifierChainExpression(receiver)) {
        return receiver!.toSource().trim();
      }
      return null;
    }
    final target = unwrapped.target;
    if (target == null) {
      return unwrapped.methodName.name;
    }
    if (isIdentifierChainExpression(target)) {
      return '${target.toSource().trim()}.${unwrapped.methodName.name}';
    }
    return null;
  }
  if (unwrapped is FunctionExpressionInvocation) {
    final function = _unwrapParentheses(unwrapped.function);
    if (isIdentifierChainExpression(function)) {
      return function!.toSource().trim();
    }
    if (function is PropertyAccess && function.propertyName.name == 'call') {
      final receiver = _unwrapParentheses(function.target);
      if (isIdentifierChainExpression(receiver)) {
        return receiver!.toSource().trim();
      }
    }
    return null;
  }
  return null;
}

/// [root] 配下の全 AST 子孫を深さ優先で列挙する.
Iterable<AstNode> _descendants(AstNode root) sync* {
  for (final child in root.childEntities) {
    if (child is AstNode) {
      yield child;
      yield* _descendants(child);
    }
  }
}

/// [node] が [create] 配下にあり、途中の別 FunctionExpression に入っていないか.
bool _isUnderCreateNotNestedFunction(
  AstNode node,
  FunctionExpression create,
) {
  AstNode? current = node.parent;
  while (current != null) {
    if (identical(current, create)) {
      return true;
    }
    if (current is FunctionExpression && !identical(current, create)) {
      return false;
    }
    current = current.parent;
  }
  return false;
}

/// 呼び出し target 式からルート単純名を辿る.
///
/// [SimpleIdentifier] / [PrefixedIdentifier] / [PropertyAccess] /
/// [MethodInvocation] / 括弧を扱う.
String? _rootNameFromTargetExpression(Expression target) {
  final unwrapped = _unwrapParentheses(target);
  if (unwrapped is SimpleIdentifier) {
    return unwrapped.name;
  }
  if (unwrapped is PrefixedIdentifier) {
    return unwrapped.prefix.name;
  }
  if (unwrapped is PropertyAccess) {
    final inner = unwrapped.target;
    if (inner != null) {
      final nested = _rootNameFromTargetExpression(inner);
      if (nested != null) {
        return nested;
      }
    }
    return unwrapped.propertyName.name;
  }
  if (unwrapped is MethodInvocation) {
    return providerRootName(unwrapped);
  }
  return null;
}

/// 括弧を外した式を返す.
///
/// [expression] が null なら null.
Expression? _unwrapParentheses(Expression? expression) {
  var current = expression;
  while (current is ParenthesizedExpression) {
    current = current.expression;
  }
  return current;
}
