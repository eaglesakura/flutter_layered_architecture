import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:meta/meta.dart';

/// 名前付き public 型の宣言情報（型名トークンとノード）.
@internal
final class PublicNamedTypeInfo {
  /// [PublicNamedTypeInfo] を生成する.
  const PublicNamedTypeInfo({
    required this.name,
    required this.node,
  });

  /// 型名トークン.
  final Token name;

  /// 宣言ノード.
  final AstNode node;
}
