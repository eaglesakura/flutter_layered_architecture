import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:meta/meta.dart';

/// public トップレベルシンボルの宣言情報.
@internal
final class PublicTopLevelSymbolInfo {
  /// [PublicTopLevelSymbolInfo] を生成する.
  const PublicTopLevelSymbolInfo({
    required this.name,
    required this.node,
    required this.annotated,
  });

  /// シンボル名トークン.
  final Token name;

  /// 宣言ノード（変数なら VariableDeclaration）.
  final AstNode node;

  /// アノテーション付きノード（変数なら親の TopLevelVariableDeclaration）.
  final AnnotatedNode annotated;
}
